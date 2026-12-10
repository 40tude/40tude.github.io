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

# Strict mode: using an undefined variable is an error, not a silent $null
Set-StrictMode -Version Latest
# Any error stops the script, instead of displaying a red message and going on
$ErrorActionPreference = 'Stop'

# The Ollama server listens on port 11434 and exposes a REST API (JSON over HTTP).
# We use 127.0.0.1, not localhost: under Windows, localhost is first resolved as ::1 (IPv6),
# Ollama only listens on IPv4, and each request then loses 2 seconds before falling back.
$ApiUrl = 'http://127.0.0.1:11434'

# $PSScriptRoot is the folder of this script: the state file and the results live next to it
$StateFile = Join-Path $PSScriptRoot 'ollama-lab-state.json'
$ResultsDir = Join-Path $PSScriptRoot 'results'

# Two models of about 6.6 GB each, plus some margin
$MinFreeGB = 20

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

# Display a title for each step of the script
function Write-Step {
    param([string]$Text)
    Write-Host ''
    Write-Host "==> $Text" -ForegroundColor Cyan
}

# Display a line AND append it to the log file of the benchmark
function Write-Log {
    param([string]$Text = '')
    Write-Host $Text
    Add-Content -Path $script:LogFile -Value $Text -Encoding UTF8
}

# Name of the large context variant of a model: qwen3.5:9b -> qwen3.5-9b-64k
# (":" separates the name and the tag in Ollama, so it cannot appear in our new name)
function Get-VariantName {
    param([string]$Model)
    return ($Model -replace ':', '-') + '-' + [int]($ContextSize / 1024) + 'k'
}

# 75.3 -> "1 min 15 s", 4.2 -> "4.2 s"
function Format-Duration {
    param([double]$Seconds)
    if ($Seconds -lt 60) { return ('{0:N1} s' -f $Seconds) }
    return ('{0} min {1:00} s' -f [math]::Floor($Seconds / 60), [math]::Floor($Seconds % 60))
}

# Full path of ollama.exe. Right after the installation, ollama is not yet in the PATH
# of this session, so we also look in the default installation folder.
function Get-OllamaExe {
    $cmd = Get-Command ollama -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $default = Join-Path $env:LOCALAPPDATA 'Programs\Ollama\ollama.exe'
    if (Test-Path $default) { return $default }
    return $null
}

# Is the server running? /api/version is the cheapest request of the API.
function Test-OllamaServer {
    try {
        Invoke-RestMethod -Uri "$ApiUrl/api/version" -TimeoutSec 5 | Out-Null
        return $true
    } catch {
        return $false
    }
}

# After the installation or a start, the server needs a few seconds (it detects the GPUs)
function Wait-OllamaServer {
    param([int]$TimeoutSec = 90)
    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    while ((Get-Date) -lt $deadline) {
        if (Test-OllamaServer) { return }
        Start-Sleep -Seconds 2
    }
    throw "The Ollama server does not answer on $ApiUrl after $TimeoutSec s. Start the Ollama app from the Start menu, then run the script again."
}

# Names of the models already on the disk (same as "ollama list"), e.g. "gemma4:e4b"
function Get-LocalModels {
    $tags = Invoke-RestMethod -Uri "$ApiUrl/api/tags" -TimeoutSec 30
    return @($tags.models | ForEach-Object { $_.name })
}

# Is a model in the list returned by Get-LocalModels?
function Test-ModelPresent {
    param([string]$Model, [string[]]$Installed)
    # A model created without a tag gets the "latest" tag: "gemma4-e4b-64k" is listed as "gemma4-e4b-64k:latest"
    $full = if ($Model -like '*:*') { $Model } else { "${Model}:latest" }
    return ($Installed -contains $full)
}

# The state file records what THIS script added: did it install Ollama, which models did it
# download or create? Remove-OllamaLab.ps1 reads it to remove only that, and to keep what was
# already on the PC. It is saved after each step, so it stays right even if the script stops midway.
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

# Unload every model so that each benchmark starts with an empty GPU.
# /api/ps lists the loaded models (same as "ollama ps"). A generate request with keep_alive = 0
# and no prompt asks Ollama to unload the model right now, instead of after 5 minutes.
function Stop-AllModels {
    $ps = Invoke-RestMethod -Uri "$ApiUrl/api/ps" -TimeoutSec 30
    foreach ($m in @($ps.models)) {
        if (-not $m) { continue }
        $body = @{ model = $m.name; keep_alive = 0 } | ConvertTo-Json
        Invoke-RestMethod -Method Post -Uri "$ApiUrl/api/generate" -Body $body -ContentType 'application/json' -TimeoutSec 120 | Out-Null
    }
    Start-Sleep -Seconds 3
}

# VRAM used on the whole GPU, according to the NVIDIA driver. More reliable than the "size"
# returned by Ollama, which is wrong for some models (about 400 MB for gemma4:e4b).
function Get-VramUsedMiB {
    if (-not $script:HasNvidia) { return $null }
    $value = (& nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits | Select-Object -First 1)
    return [int]$value.Trim()
}

# ---------------------------------------------------------------------------
# 1. Checks
# ---------------------------------------------------------------------------
Write-Step 'Checking the PC'

# nvidia-smi comes with the NVIDIA driver: if it is there, there is an NVIDIA GPU
$script:HasNvidia = [bool](Get-Command nvidia-smi -ErrorAction SilentlyContinue)
if ($script:HasNvidia) {
    $gpu = (& nvidia-smi --query-gpu=name,memory.total --format=csv,noheader | Select-Object -First 1)
    Write-Host "NVIDIA GPU: $gpu"
} else {
    Write-Host 'No NVIDIA GPU detected (nvidia-smi not found). Ollama will run on the CPU: it works, but it is slow.' -ForegroundColor Yellow
}

# The models are stored in %USERPROFILE%\.ollama: check the free space on that drive
if (-not $BenchOnly) {
    $drive = (Split-Path -Qualifier $env:USERPROFILE).TrimEnd(':')
    $freeGB = [math]::Round((Get-PSDrive $drive).Free / 1GB, 1)
    Write-Host "Free space on ${drive}: $freeGB GB (models are stored in $env:USERPROFILE\.ollama)"
    if ($freeGB -lt $MinFreeGB) {
        throw "Not enough free space: $freeGB GB, at least $MinFreeGB GB needed."
    }
}

# What a previous run of this script already added (empty on the first run)
$state = Read-State

# ---------------------------------------------------------------------------
# 2. Ollama
# ---------------------------------------------------------------------------
$ollama = Get-OllamaExe
if (-not $ollama) {
    if ($BenchOnly) { throw 'Ollama is not installed. Run the script without -BenchOnly.' }
    Write-Step 'Installing Ollama (no admin needed)'
    # Official one-line installer of Ollama (the command given on ollama.com): it downloads the
    # installer and installs Ollama in %LOCALAPPDATA%\Programs\Ollama, for the current user only.
    Invoke-RestMethod https://ollama.com/install.ps1 | Invoke-Expression
    # The installer updates the user PATH in the registry, not in this session
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
    $ollama = Get-OllamaExe
    if (-not $ollama) { throw 'Ollama installation failed: ollama.exe not found.' }
    # Record it: Remove-OllamaLab.ps1 will uninstall Ollama only in this case
    $state.installedOllama = $true
    Save-State $state
} else {
    Write-Host "Ollama found: $ollama"
}

# The installer usually starts the Ollama app (icon in the taskbar), which starts the server.
# If the server is not running (app closed, PC restarted...), start the app, or the bare
# server ("ollama serve") if the app is not found.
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

    # Download the models that are not on the disk yet. "ollama pull" displays its own progress bar,
    # and an interrupted download resumes where it stopped when the script is run again.
    foreach ($model in $Models) {
        if (Test-ModelPresent $model $installed) {
            Write-Host "$model already downloaded"
            continue
        }
        Write-Step "Downloading $model (can be long: several GB)"
        & $ollama pull $model
        if ($LASTEXITCODE -ne 0) { throw "ollama pull $model failed. Check the model name on https://ollama.com/library, then run the script again (downloads resume)." }
        # Record it: a model you already had before is not recorded, so it will not be removed
        $state.pulledModels = @($state.pulledModels + $model | Select-Object -Unique)
        Save-State $state
    }

    # Create the large context variants. By default, Ollama picks the context according to the VRAM
    # (4k under 24 GB), far too small for a coding agent. A Modelfile is a small text file that
    # describes a new model from an existing one: here, same weights (FROM), larger context (num_ctx).
    # No download, no copy of the weights: the variant shares the files of the original model
    # ("ollama list" shows the same size for both, but the disk space is used only once).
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
    # The Modelfiles are no longer needed once the variants are created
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

# Each model is tested twice: with the default context, then with its large context variant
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

    # Start from an empty GPU, otherwise the previous model would take some VRAM
    Stop-AllModels
    Write-Host "Loading the model and generating the answer (up to several minutes, be patient)..." -ForegroundColor DarkGray

    # /api/generate sends one prompt and returns the answer with its statistics.
    # stream = $false: wait for the whole answer instead of receiving it token by token.
    # num_predict: maximum number of tokens generated, so that a model that thinks forever
    # cannot block the benchmark (the answer then stops with done_reason = "length").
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

    # Thinking models (Qwen 3.5...) return their reasoning in a separate "thinking" field
    $thinking = ''
    if ($r.PSObject.Properties['thinking'] -and $r.thinking) { $thinking = [string]$r.thinking }
    # The API gives durations in nanoseconds. eval_count is the number of tokens generated
    # (thinking included) and eval_duration the time spent generating them: their ratio is the
    # generation speed, the "eval rate" displayed by "ollama run --verbose".
    $evalSec = $r.eval_duration / 1e9
    $speed = if ($evalSec -gt 0) { [math]::Round($r.eval_count / $evalSec, 1) } else { 0 }

    # Same CPU/GPU split as the PROCESSOR column of "ollama ps": size is the memory used by the
    # model, size_vram the part of it in the VRAM. What does not fit in the VRAM runs on the CPU.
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

# Free the GPU at the end of the benchmark
Stop-AllModels

# Summary table on screen and in the log, and the same data in a CSV file (for Excel)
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
$ideas = [ordered]@{
    "ollama run $variant"                  = 'chat in the terminal (/bye to exit)'
    'ollama ps'                            = 'in a second terminal: CPU/GPU split, context'
    "ollama launch claude --model $variant" = 'Claude Code driven by the local model'
}
$width = ($ideas.Keys | Measure-Object -Property Length -Maximum).Maximum
foreach ($cmd in $ideas.Keys) { Write-Host ("  {0} -> {1}" -f $cmd.PadRight($width), $ideas[$cmd]) }
Write-Host 'When you are done, Remove-OllamaLab.ps1 removes everything this script added.'

