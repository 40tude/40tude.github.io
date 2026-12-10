#Requires -Version 7.0
<#
.SYNOPSIS
    Remove what Install-OllamaLab.ps1 added: models, 64k variants and, if the script installed it, Ollama itself.

.DESCRIPTION
    Companion script of the article "Running Local LLMs on Windows 11" (https://www.40tude.fr).

    By default, the script reads ollama-lab-state.json (written by Install-OllamaLab.ps1) and removes
    only what was added: the models you already had before are kept, and Ollama is uninstalled only
    if Install-OllamaLab.ps1 installed it.

    With -All, it removes Ollama, ALL its models (even the ones you had before) and its data.

    The benchmark results (results folder) are kept unless -RemoveResults is given.

    Requires PowerShell 7. Asks for confirmation (use -Confirm:$false to skip it, -WhatIf to see what would happen).

.EXAMPLE
    pwsh -ExecutionPolicy Bypass -File .\Remove-OllamaLab.ps1 -WhatIf

.EXAMPLE
    pwsh -ExecutionPolicy Bypass -File .\Remove-OllamaLab.ps1

.EXAMPLE
    .\Remove-OllamaLab.ps1 -All -RemoveResults
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    # Remove Ollama, all its models and its data, whatever was there before
    [switch]$All,

    # Also delete the results folder (benchmark logs)
    [switch]$RemoveResults
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ApiUrl = 'http://127.0.0.1:11434'
$StateFile = Join-Path $PSScriptRoot 'ollama-lab-state.json'
$ResultsDir = Join-Path $PSScriptRoot 'results'
$ModelsDir = Join-Path $env:USERPROFILE '.ollama'
$LogsDir = Join-Path $env:LOCALAPPDATA 'Ollama'
$AppDir = Join-Path $env:LOCALAPPDATA 'Programs\Ollama'

function Get-OllamaExe {
    $cmd = Get-Command ollama -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $default = Join-Path $AppDir 'ollama.exe'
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

function Get-FolderSizeGB {
    param([string]$Path)
    if (-not (Test-Path $Path)) { return 0 }
    $bytes = (Get-ChildItem $Path -Recurse -File -Force -ErrorAction SilentlyContinue |
        Measure-Object -Property Length -Sum).Sum
    return [math]::Round(($bytes ?? 0) / 1GB, 1)
}

function Uninstall-Ollama {
    # 1. Stop the app (tray icon) and the server
    Get-Process -ErrorAction SilentlyContinue |
        Where-Object { $_.ProcessName -like 'ollama*' } |
        ForEach-Object {
            Write-Host "Stopping $($_.ProcessName) ($($_.Id))"
            Stop-Process -Id $_.Id -Force -Confirm:$false
        }
    Start-Sleep -Seconds 2

    # 2. Uninstaller (Inno Setup), found through the registry, else in the app folder
    $entry = Get-ChildItem 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall' -ErrorAction SilentlyContinue |
        Get-ItemProperty |
        Where-Object { $_.PSObject.Properties['DisplayName'] -and $_.DisplayName -like 'Ollama*' } |
        Select-Object -First 1
    $uninstaller = if ($entry) { ($entry.UninstallString -replace '"', '').Trim() } else { Join-Path $AppDir 'unins000.exe' }

    if (Test-Path $uninstaller) {
        Write-Host "Running the Ollama uninstaller"
        Start-Process $uninstaller -ArgumentList '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART' -Wait
    } else {
        Write-Host "No uninstaller found, deleting the folders only."
    }

    # 3. Folders left behind (the uninstaller keeps the models)
    foreach ($dir in @($ModelsDir, $LogsDir, $AppDir)) {
        if (Test-Path $dir) {
            Write-Host "Deleting $dir"
            Remove-Item -Recurse -Force $dir -Confirm:$false
        }
    }

    # 4. The installer adds the app folder to the user PATH, the uninstaller leaves it there
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if ($userPath) {
        $entries = $userPath -split ';' | Where-Object { $_ }
        $kept = $entries | Where-Object { $_.TrimEnd('\') -ne $AppDir }
        if (@($kept).Count -ne @($entries).Count) {
            Write-Host "Removing $AppDir from the user PATH"
            [Environment]::SetEnvironmentVariable('Path', ($kept -join ';'), 'User')
        }
    }
}

# ---------------------------------------------------------------------------
# Full cleanup
# ---------------------------------------------------------------------------
if ($All) {
    Write-Host 'About to remove Ollama and ALL its models, including the ones you had before:' -ForegroundColor Yellow
    Write-Host "  - Ollama app   $AppDir"
    Write-Host "  - Models       $ModelsDir ($(Get-FolderSizeGB $ModelsDir) GB)"
    Write-Host "  - Logs         $LogsDir"
    if ($PSCmdlet.ShouldProcess('Ollama, all its models and its data', 'Remove')) {
        Uninstall-Ollama
        foreach ($var in @('OLLAMA_CONTEXT_LENGTH', 'OLLAMA_MODELS', 'OLLAMA_HOST')) {
            if ([Environment]::GetEnvironmentVariable($var, 'User')) {
                Write-Host "Removing user variable $var"
                [Environment]::SetEnvironmentVariable($var, $null, 'User')
            }
        }
        if (Test-Path $StateFile) { Remove-Item $StateFile -Force -Confirm:$false }
    }
}

# ---------------------------------------------------------------------------
# Remove only what Install-OllamaLab.ps1 added
# ---------------------------------------------------------------------------
else {
    if (-not (Test-Path $StateFile)) {
        Write-Host "Nothing to do: $StateFile not found."
        Write-Host 'Either Install-OllamaLab.ps1 was never run from this folder, or everything was already removed.'
        Write-Host 'To remove Ollama and all its models anyway: .\Remove-OllamaLab.ps1 -All'
        return
    }
    $state = Get-Content $StateFile -Raw | ConvertFrom-Json
    $models = @(@($state.createdModels) + @($state.pulledModels) | Where-Object { $_ })

    if ($state.installedOllama) {
        Write-Host 'Install-OllamaLab.ps1 installed Ollama: it will be uninstalled, with all its models and data.'
        Write-Host "  - Ollama app   $AppDir"
        Write-Host "  - Models       $ModelsDir ($(Get-FolderSizeGB $ModelsDir) GB)"
        Write-Host "  - Logs         $LogsDir"
        if ($PSCmdlet.ShouldProcess('Ollama, its models and its data', 'Remove')) {
            Uninstall-Ollama
            Remove-Item $StateFile -Force -Confirm:$false
        }
    } elseif ($models.Count -eq 0) {
        Write-Host 'No model to remove.'
        Remove-Item $StateFile -Force -Confirm:$false
    } else {
        Write-Host 'Ollama was already installed before: it is kept, with the models you had.'
        Write-Host "Models added by Install-OllamaLab.ps1: $($models -join ', ')"
        if ($PSCmdlet.ShouldProcess(($models -join ', '), 'Remove the models')) {
            $ollama = Get-OllamaExe
            if (-not $ollama) { throw 'ollama.exe not found: was Ollama uninstalled in the meantime?' }
            if (-not (Test-OllamaServer)) {
                throw 'The Ollama server is not running. Start the Ollama app from the Start menu, then run the script again.'
            }
            foreach ($model in $models) {
                Write-Host "Removing $model"
                & $ollama rm $model
                # A model already removed by hand is not an error
            }
            Remove-Item $StateFile -Force -Confirm:$false
        }
    }
}

if ($RemoveResults -and (Test-Path $ResultsDir)) {
    if ($PSCmdlet.ShouldProcess($ResultsDir, 'Delete the benchmark results')) {
        Remove-Item -Recurse -Force $ResultsDir -Confirm:$false
    }
}

Write-Host ''
Write-Host 'Done.' -ForegroundColor Green
if (Test-Path $ResultsDir) { Write-Host "The benchmark results are still in $ResultsDir" }
