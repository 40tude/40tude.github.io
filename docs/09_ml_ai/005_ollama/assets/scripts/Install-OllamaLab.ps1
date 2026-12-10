#Requires -Version 7.0
<#
.SYNOPSIS
    Install Ollama and a few models, create 64k context variants, then benchmark them.

.DESCRIPTION
    Companion script of the article "Running Local LLMs on Windows 11" (https://www.40tude.fr).

    1. Checks the PC: free disk space, NVIDIA GPU (optional, but CPU only is slow).
    2. Installs Ollama (user scope, no admin) if it is missing.
    3. Downloads the models (default: qwen3.5:9b and gemma4:e4b, about 13 GB).
    4. Creates a 64k context variant of each model with a Modelfile
       (qwen3.5:9b -> qwen3.5-9b-64k, gemma4:e4b -> gemma4-e4b-64k).
    5. Sends the same prompt to every model through the Ollama API and records:
       generation speed, tokens generated, thinking length, CPU/GPU split, context, VRAM used.

    Results go in the "results" folder next to this script (log + CSV).
    What the script installs is recorded in ollama-lab-state.json, so that
    Remove-OllamaLab.ps1 removes only what was added (and nothing you had before).

    Requires PowerShell 7 (winget install Microsoft.PowerShell).

.EXAMPLE
    pwsh -ExecutionPolicy Bypass -File .\Install-OllamaLab.ps1

.EXAMPLE
    .\Install-OllamaLab.ps1 -BenchOnly -Prompt "Explain Rust ownership in 5 lines"

.EXAMPLE
    .\Install-OllamaLab.ps1 -Models qwen2.5:3b -ContextSize 32768
#>
[CmdletBinding()]
param(
    # Models to download and benchmark (tags of https://ollama.com/library)
    [string[]]$Models = @('qwen3.5:9b', 'gemma4:e4b'),

    # Context size of the variants created with a Modelfile
    [int]$ContextSize = 65536,

    # Prompt sent to every model
    [string]$Prompt = 'Write a Python function that returns the first 10 odd numbers. Answer with the code only.',

    # Maximum number of tokens generated per answer (thinking included)
    [int]$MaxTokens = 8192,

    # Skip the installation and the downloads, only run the benchmark
    [switch]$BenchOnly,

    # Install everything, but do not run the benchmark
    [switch]$SkipBench
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ApiUrl = 'http://127.0.0.1:11434'           # 127.0.0.1, not localhost: localhost may try IPv6 first and time out
$StateFile = Join-Path $PSScriptRoot 'ollama-lab-state.json'
$ResultsDir = Join-Path $PSScriptRoot 'results'
$MinFreeGB = 20

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
function Write-Step {
    param([string]$Text)
    Write-Host ''
    Write-Host "==> $Text" -ForegroundColor Cyan
}

function Write-Log {
    param([string]$Text = '')
    Write-Host $Text
    Add-Content -Path $script:LogFile -Value $Text -Encoding UTF8
}

function Get-VariantName {
    # qwen3.5:9b -> qwen3.5-9b-64k
    param([string]$Model)
    return ($Model -replace ':', '-') + '-' + [int]($ContextSize / 1024) + 'k'
}

function Format-Duration {
    param([double]$Seconds)
    if ($Seconds -lt 60) { return ('{0:N1} s' -f $Seconds) }
    return ('{0} min {1:00} s' -f [math]::Floor($Seconds / 60), [math]::Floor($Seconds % 60))
}

function Get-OllamaExe {
    $cmd = Get-Command ollama -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $default = Join-Path $env:LOCALAPPDATA 'Programs\Ollama\ollama.exe'
    if (Test-Path $default) { return $default }
    return $null
}

function Test-OllamaServer {
    try {
        Invoke-RestMethod -Uri "$ApiUrl/api/version" -TimeoutSec 5 | Out-Null
        return $true
    } catch {
        return $false
    }
}

function Wait-OllamaServer {
    param([int]$TimeoutSec = 90)
    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    while ((Get-Date) -lt $deadline) {
        if (Test-OllamaServer) { return }
        Start-Sleep -Seconds 2
    }
    throw "The Ollama server does not answer on $ApiUrl after $TimeoutSec s. Start the Ollama app from the Start menu, then run the script again."
}

function Get-LocalModels {
    $tags = Invoke-RestMethod -Uri "$ApiUrl/api/tags" -TimeoutSec 30
    return @($tags.models | ForEach-Object { $_.name })
}

function Test-ModelPresent {
    param([string]$Model, [string[]]$Installed)
    # "gemma4-e4b-64k" is listed as "gemma4-e4b-64k:latest"
    $full = if ($Model -like '*:*') { $Model } else { "${Model}:latest" }
    return ($Installed -contains $full)
}

function Read-State {
    if (Test-Path $StateFile) {
        $s = Get-Content $StateFile -Raw | ConvertFrom-Json
        return [ordered]@{
            installedOllama = [bool]$s.installedOllama
            pulledModels    = @($s.pulledModels | Where-Object { $_ })
            createdModels   = @($s.createdModels | Where-Object { $_ })
        }
    }
    return [ordered]@{ installedOllama = $false; pulledModels = @(); createdModels = @() }
}

function Save-State {
    param($State)
    $State | ConvertTo-Json | Set-Content -Path $StateFile -Encoding UTF8
}

function Stop-AllModels {
    # Unload every model so that each benchmark starts with an empty GPU
    $ps = Invoke-RestMethod -Uri "$ApiUrl/api/ps" -TimeoutSec 30
    foreach ($m in @($ps.models)) {
        if (-not $m) { continue }
        $body = @{ model = $m.name; keep_alive = 0 } | ConvertTo-Json
        Invoke-RestMethod -Method Post -Uri "$ApiUrl/api/generate" -Body $body -ContentType 'application/json' -TimeoutSec 120 | Out-Null
    }
    Start-Sleep -Seconds 3
}

function Get-VramUsedMiB {
    if (-not $script:HasNvidia) { return $null }
    $value = (& nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits | Select-Object -First 1)
    return [int]$value.Trim()
}

# ---------------------------------------------------------------------------
# 1. Checks
# ---------------------------------------------------------------------------
Write-Step 'Checking the PC'

$script:HasNvidia = [bool](Get-Command nvidia-smi -ErrorAction SilentlyContinue)
if ($script:HasNvidia) {
    $gpu = (& nvidia-smi --query-gpu=name,memory.total --format=csv,noheader | Select-Object -First 1)
    Write-Host "NVIDIA GPU: $gpu"
} else {
    Write-Host 'No NVIDIA GPU detected (nvidia-smi not found). Ollama will run on the CPU: it works, but it is slow.' -ForegroundColor Yellow
}

if (-not $BenchOnly) {
    $drive = (Split-Path -Qualifier $env:USERPROFILE).TrimEnd(':')
    $freeGB = [math]::Round((Get-PSDrive $drive).Free / 1GB, 1)
    Write-Host "Free space on ${drive}: $freeGB GB (models are stored in $env:USERPROFILE\.ollama)"
    if ($freeGB -lt $MinFreeGB) {
        throw "Not enough free space: $freeGB GB, at least $MinFreeGB GB needed."
    }
}

$state = Read-State

# ---------------------------------------------------------------------------
# 2. Ollama
# ---------------------------------------------------------------------------
$ollama = Get-OllamaExe
if (-not $ollama) {
    if ($BenchOnly) { throw 'Ollama is not installed. Run the script without -BenchOnly.' }
    Write-Step 'Installing Ollama (no admin needed)'
    Invoke-RestMethod https://ollama.com/install.ps1 | Invoke-Expression
    # The installer updates the user PATH in the registry, not in this session
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
    $ollama = Get-OllamaExe
    if (-not $ollama) { throw 'Ollama installation failed: ollama.exe not found.' }
    $state.installedOllama = $true
    Save-State $state
} else {
    Write-Host "Ollama found: $ollama"
}

Write-Step 'Starting the Ollama server'
if (-not (Test-OllamaServer)) {
    $app = Join-Path (Split-Path $ollama) 'ollama app.exe'
    if (Test-Path $app) {
        Start-Process $app
    } else {
        Start-Process $ollama -ArgumentList 'serve' -WindowStyle Hidden
    }
    Wait-OllamaServer
}
$version = (Invoke-RestMethod -Uri "$ApiUrl/api/version").version
Write-Host "Ollama $version is running on $ApiUrl"

# ---------------------------------------------------------------------------
# 3. Models
# ---------------------------------------------------------------------------
if (-not $BenchOnly) {
    $installed = Get-LocalModels

    foreach ($model in $Models) {
        if (Test-ModelPresent $model $installed) {
            Write-Host "$model already downloaded"
            continue
        }
        Write-Step "Downloading $model (can be long: several GB)"
        & $ollama pull $model
        if ($LASTEXITCODE -ne 0) { throw "ollama pull $model failed. Check the model name on https://ollama.com/library, then run the script again (downloads resume)." }
        $state.pulledModels = @($state.pulledModels + $model | Select-Object -Unique)
        Save-State $state
    }

    $workDir = Join-Path $env:TEMP 'ollama-lab'
    New-Item -ItemType Directory -Force -Path $workDir | Out-Null
    foreach ($model in $Models) {
        $variant = Get-VariantName $model
        Write-Step "Creating $variant ($model with a $ContextSize token context)"
        $modelfile = Join-Path $workDir "Modelfile_$variant"
        "FROM $model`nPARAMETER num_ctx $ContextSize" | Set-Content -Path $modelfile -Encoding utf8NoBOM
        & $ollama create $variant -f $modelfile
        if ($LASTEXITCODE -ne 0) { throw "ollama create $variant failed" }
        $state.createdModels = @($state.createdModels + $variant | Select-Object -Unique)
        Save-State $state
    }
    Remove-Item -Recurse -Force $workDir
}

if ($SkipBench) {
    Write-Step 'Done (benchmark skipped)'
    return
}

# ---------------------------------------------------------------------------
# 4. Benchmark
# ---------------------------------------------------------------------------
New-Item -ItemType Directory -Force -Path $ResultsDir | Out-Null
$stamp = Get-Date -Format 'yyyy-MM-dd_HH-mm'
$script:LogFile = Join-Path $ResultsDir "bench_$stamp.log"
$csvFile = Join-Path $ResultsDir "bench_$stamp.csv"

$installed = Get-LocalModels
$testModels = foreach ($model in $Models) { $model; Get-VariantName $model }

Write-Step 'Benchmark'
Write-Log "Ollama benchmark - $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
Write-Log "Ollama version: $version"
if ($script:HasNvidia) { Write-Log "GPU: $gpu" } else { Write-Log 'GPU: none (CPU only)' }
Write-Log "Prompt: $Prompt"
Write-Log "Max tokens per answer: $MaxTokens"

$summary = @()
foreach ($model in $testModels) {
    if (-not (Test-ModelPresent $model $installed)) {
        Write-Host "$model is not installed, skipped. Run the script without -BenchOnly." -ForegroundColor Yellow
        continue
    }

    Write-Log ''
    Write-Log ('=' * 78)
    Write-Log "Model: $model"
    Write-Log ('=' * 78)

    Stop-AllModels
    Write-Host "Loading the model and generating the answer (up to several minutes, be patient)..." -ForegroundColor DarkGray

    $body = @{
        model   = $model
        prompt  = $Prompt
        stream  = $false
        options = @{ num_predict = $MaxTokens }
    } | ConvertTo-Json
    $start = Get-Date
    $r = Invoke-RestMethod -Method Post -Uri "$ApiUrl/api/generate" -Body $body -ContentType 'application/json' -TimeoutSec 7200
    $wall = ((Get-Date) - $start).TotalSeconds

    # The model stays loaded after the answer: capture its state now
    $ps = (Invoke-RestMethod -Uri "$ApiUrl/api/ps").models | Where-Object { $_.name -eq $model -or $_.name -eq "${model}:latest" } | Select-Object -First 1
    $vram = Get-VramUsedMiB

    $thinking = ''
    if ($r.PSObject.Properties['thinking'] -and $r.thinking) { $thinking = [string]$r.thinking }
    $evalSec = $r.eval_duration / 1e9
    $speed = if ($evalSec -gt 0) { [math]::Round($r.eval_count / $evalSec, 1) } else { 0 }

    $processor = 'n/a'
    $context = 'n/a'
    if ($ps) {
        if ($ps.size -gt 0) {
            $gpuPct = [math]::Round(100 * $ps.size_vram / $ps.size)
            if ($gpuPct -ge 100) { $processor = '100% GPU' }
            elseif ($gpuPct -le 0) { $processor = '100% CPU' }
            else { $processor = "$(100 - $gpuPct)%/$gpuPct% CPU/GPU" }
        }
        if ($ps.PSObject.Properties['context_length']) { $context = $ps.context_length }
    }

    Write-Log ''
    Write-Log '--- Answer'
    Write-Log ([string]$r.response).Trim()
    Write-Log ''
    Write-Log '--- Statistics'
    Write-Log ("Load time:         {0}" -f (Format-Duration ($r.load_duration / 1e9)))
    Write-Log ("Prompt tokens:     {0}" -f $r.prompt_eval_count)
    Write-Log ("Generated tokens:  {0} (thinking included, stop reason: {1})" -f $r.eval_count, $r.done_reason)
    Write-Log ("Thinking:          {0} characters" -f $thinking.Length)
    Write-Log ("Generation time:   {0}" -f (Format-Duration $evalSec))
    Write-Log ("Generation speed:  {0} tokens/s" -f $speed)
    Write-Log ("Total time:        {0}" -f (Format-Duration $wall))
    Write-Log ("Processor:         {0}" -f $processor)
    Write-Log ("Context:           {0}" -f $context)
    if ($null -ne $vram) { Write-Log ("VRAM used:         {0} MiB (whole GPU)" -f $vram) }

    $summary += [pscustomobject]@{
        Model          = $model
        Context        = $context
        Processor      = $processor
        'VRAM (MiB)'   = $vram
        'Tokens/s'     = $speed
        Tokens         = $r.eval_count
        'Thinking (chars)' = $thinking.Length
        'Generation'   = Format-Duration $evalSec
    }
}

Stop-AllModels

Write-Log ''
Write-Log ('=' * 78)
Write-Log 'Summary'
Write-Log ('=' * 78)
Write-Log (($summary | Format-Table -AutoSize | Out-String -Width 200).TrimEnd())
$summary | Export-Csv -Path $csvFile -Encoding utf8

Write-Host ''
Write-Host "Log: $script:LogFile" -ForegroundColor Green
Write-Host "CSV: $csvFile" -ForegroundColor Green
$variant = Get-VariantName $Models[-1]
Write-Host ''
Write-Host 'What next? A few ideas:'
Write-Host "  ollama run $variant                  -> chat in the terminal (/bye to exit)"
Write-Host '  ollama ps                            -> in a second terminal: CPU/GPU split, context'
Write-Host "  ollama launch claude --model $variant -> Claude Code driven by the local model"
Write-Host 'When you are done, Remove-OllamaLab.ps1 removes everything this script added.'

