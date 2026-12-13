#Requires -Version 7.0

# setup_notebook.ps1
#
# Downloads a Jupyter notebook into a folder under $env:TEMP, installs uv and
# VS Code with winget if they are missing, creates a Python environment (.venv)
# next to the notebook, installs the VS Code Python and Jupyter extensions,
# then opens the notebook in VS Code.
#
# Requires PowerShell 7 or later (pwsh). If missing:
#   winget install --id Microsoft.PowerShell -e
#
# Usage (from the folder where this script was saved):
#   pwsh -ExecutionPolicy Bypass -File .\setup_notebook.ps1
#
# Running it twice is safe: what is already installed is skipped.

# Notebook to download: adjust this line from one article to another.
$NoteBook = "https://raw.githubusercontent.com/40tude/40tude.github.io/master/docs/06_programmation/002_algorithmie_en_classe/assets/second_degre.ipynb"

# Python packages installed in .venv (ipykernel is required by VS Code).
$Packages = @("ipykernel", "numpy", "matplotlib", "scipy")

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"   # makes Invoke-WebRequest faster

# winget exit code when the package is already installed
$WingetAlreadyInstalled = -1978335189

function Write-Step([string]$Message) {
    Write-Host "`n==> $Message" -ForegroundColor Cyan
}

function Test-Command([string]$Command) {
    [bool](Get-Command $Command -ErrorAction SilentlyContinue)
}

function Update-SessionPath {
    # Reload PATH so that uv and code are found without opening a new terminal.
    $machine = [Environment]::GetEnvironmentVariable("Path", "Machine")
    $user = [Environment]::GetEnvironmentVariable("Path", "User")
    $env:Path = "$machine;$user"
}

function Invoke-Native([scriptblock]$Block) {
    # Runs an external command (uv, code...) and stops the script if it fails.
    & $Block
    if ($LASTEXITCODE -ne 0) {
        throw "Command failed (exit code $LASTEXITCODE): $Block"
    }
}

function Install-WithWinget([string]$Id, [string]$Command) {
    if (Test-Command $Command) {
        Write-Host "$Command already installed, skipped."
        return
    }
    # winget returns a non-zero code for "already installed": accept it too.
    winget install --id $Id -e --accept-source-agreements --accept-package-agreements
    if ($LASTEXITCODE -notin 0, $WingetAlreadyInstalled) {
        throw "winget failed to install $Id (exit code $LASTEXITCODE)."
    }
    Update-SessionPath
    if (-not (Test-Command $Command)) {
        throw "$Command is still not found. Close the terminal, open a new one and run the script again."
    }
}

# 0. Check winget
if (-not (Test-Command "winget")) {
    throw "winget not found. Update 'App Installer' from the Microsoft Store, then run the script again."
}

# 1. Download the notebook into its own folder under $env:TEMP
$FileName = Split-Path ([uri]$NoteBook).AbsolutePath -Leaf
$WorkDir = Join-Path $env:TEMP ([System.IO.Path]::GetFileNameWithoutExtension($FileName))

Write-Step "Downloading $FileName into $WorkDir"
New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null
Set-Location $WorkDir
Invoke-WebRequest -Uri $NoteBook -OutFile $FileName

# 2. Install uv
Write-Step "Installing uv"
Install-WithWinget -Id "astral-sh.uv" -Command "uv"

# 3. Install VS Code
Write-Step "Installing VS Code"
Install-WithWinget -Id "Microsoft.VisualStudioCode" -Command "code"

# 4. Create the Python environment and install the packages
Write-Step "Creating the Python environment (.venv)"
if (Test-Path ".venv") {
    Write-Host ".venv already exists, skipped."
}
else {
    Invoke-Native { uv venv }
}
Invoke-Native { uv pip install @Packages }

# 5. Install the VS Code extensions
Write-Step "Installing the VS Code Python and Jupyter extensions"
Invoke-Native { code --install-extension ms-python.python }
Invoke-Native { code --install-extension ms-toolsai.jupyter }

# 6. Point VS Code to .venv so it is suggested first as the notebook kernel
$SettingsFile = Join-Path $WorkDir ".vscode/settings.json"
if (-not (Test-Path $SettingsFile)) {
    New-Item -ItemType Directory -Force -Path (Split-Path $SettingsFile) | Out-Null
    $Settings = '{ "python.defaultInterpreterPath": "${workspaceFolder}\\.venv\\Scripts\\python.exe" }'
    Set-Content -Path $SettingsFile -Value $Settings   # UTF-8 without BOM in pwsh
}

# 7. Open the folder and the notebook in VS Code
Write-Step "Opening $FileName in VS Code"
code . $FileName

Write-Host "`nDone. In VS Code: trust the folder if asked, then 'Select Kernel' > 'Python Environments...' > '.venv'." -ForegroundColor Green
Write-Host "Notebook folder: $WorkDir"
