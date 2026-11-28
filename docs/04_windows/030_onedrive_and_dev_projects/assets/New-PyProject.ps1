# Downloaded from https://www.40tude.fr (OneDrive and Dev Projects). Adapt the paths to your setup.
<#
.SYNOPSIS
    Create a new uv-based Python project that plays nicely with OneDrive.

.DESCRIPTION
    Creates a Python project with uv (package layout: src/<name>/), configures
    mypy strict mode, adds pytest and mypy as dev dependencies, writes README,
    LICENSE, .env, .gitignore, docs/notes.md and a smoke test, and optionally
    makes an initial git commit.

    WHY THIS SCRIPT EXISTS (the OneDrive problem)
    ---------------------------------------------
    The python folder lives in OneDrive. OneDrive tries to sync every file it
    sees, and Python tooling generates thousands of small, constantly changing
    files (.git, .venv, caches, .pyc). Result: sync storms, locked files, slow
    Explorer, uv errors.

    Symlinks and junctions do NOT help: OneDrive follows both and uploads the
    content of their targets (tested 2026-11-28). So nothing here uses links.
    Each tool is told directly where to write, and everything lands in
        %USERPROFILE%\git_dirs_NEVER_TOUCH\python\<project folder name>\
            .git\            the git repository (with -GitInit)
            .venv\           the virtual environment
            .mypy_cache\     mypy cache
            .pytest_cache\   pytest cache
        %USERPROFILE%\git_dirs_NEVER_TOUCH\python\_pycache\   all .pyc files

    How each one is redirected:
      .git           "git init --separate-git-dir": the project only holds a
                     small ".git" FILE containing "gitdir: <path>". Not a link.
      .venv          UV_PROJECT_ENVIRONMENT, set per project by the "uv"
                     function of UvOneDrive.ps1 (see setup step a). This script
                     sets it itself for its own uv calls.
                     .vscode\settings.json points VS Code to that interpreter.
      .mypy_cache    cache_dir in [tool.mypy] of pyproject.toml
      .pytest_cache  cache_dir in [tool.pytest.ini_options] of pyproject.toml
      __pycache__    PYTHONPYCACHEPREFIX environment variable (setup step b)
    The cache paths are written as "$USERPROFILE/...": mypy and pytest expand
    environment variables there, and the user name stays out of GitHub.

    Backup strategy: OneDrive backs up the source files, GitHub the history
    (what has been pushed). git_dirs_NEVER_TOUCH is backed up by NOBODY:
    see its README.md before deleting anything there.

    ONE-TIME MACHINE SETUP (redo after a Windows reinstall)
    -------------------------------------------------------
    a) Load the uv wrapper from your PowerShell profile (then open a new terminal):
           Add-Content -Path $PROFILE -Value '. "$env:OneDrive\Documents\Programmation\python\UvOneDrive.ps1"'
       Check:   Get-Command uv      (CommandType must be "Function")
       Without it, "uv sync" / "uv run" typed in a project create a .venv
       inside the project, in OneDrive. The script warns if it is missing.

    b) Set PYTHONPYCACHEPREFIX for your user (then restart VS Code/terminals):
           [Environment]::SetEnvironmentVariable("PYTHONPYCACHEPREFIX", "$env:USERPROFILE\git_dirs_NEVER_TOUCH\python\_pycache", "User")
       Check:   [Environment]::GetEnvironmentVariable("PYTHONPYCACHEPREFIX", "User")
       The script warns (but continues) if it is missing.

    c) UV_LINK_MODE: no longer needed. It was set to "copy" because uv could
       not hardlink packages into a .venv reached through a symlink. The .venv
       is now a plain folder on C:, like the uv cache, so hardlinks should
       work again (faster installs, less disk). To remove it:
           [Environment]::SetEnvironmentVariable("UV_LINK_MODE", $null, "User")
       If uv then prints "Failed to hardlink files; falling back to full
       copy", nothing is broken: set it back to "copy".

    d) Optional: put this folder on the user PATH to call the script from anywhere:
           $pythonDir = "$env:USERPROFILE\OneDrive\Documents\Programmation\python"
           $currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
           [Environment]::SetEnvironmentVariable("Path", "$currentPath;$pythonDir", "User")
       Check (new terminal):   $env:Path -split ';' | Where-Object { $_ -like '*python*' }

    GOTCHAS LEARNED THE HARD WAY
    ----------------------------
    - OneDrive follows symlinks AND junctions and uploads the target content,
      including files added after the link was created. Explorer shows such
      folders as "syncing" forever, and a full rescan (OneDrive restart)
      uploads everything. Never use links to keep things out of OneDrive.
    - uv has no pyproject.toml setting for the venv location. A single global
      UV_PROJECT_ENVIRONMENT would make every project share the same venv,
      hence the per-call "uv" function. Tools that run uv.exe directly bypass
      it and create .venv inside the project: delete that folder if it shows up.
    - In OneDrive, the script passes --vcs none to uv init (a plain "git init"
      would create a .git FOLDER inside OneDrive) and runs
      "git init --separate-git-dir" itself. ".git" is then a FILE:
      Test-Path ".git" is true, but it is not a folder.
    - uv init runs "git init" by itself (unless --vcs none). Testing for a .git
      folder does not tell whether the initial commit was made; the script
      checks for a HEAD commit instead.
    - uv 0.13 switched the default layout of "uv init" to a package
      (src/<name>/, no main.py). The script passes --package explicitly so a
      future default change does not silently alter the result.
    - $ErrorActionPreference = "Stop" does NOT catch failures of native
      programs (uv, git). Every native call goes through Invoke-Native, which
      checks $LASTEXITCODE.
    - Pass native commands to Invoke-Native as a scriptblock { ... }: splatting
      "--flag" style arguments into a PowerShell function can bind them to the
      function's own parameters.

.PARAMETER PRJ_NAME
    Project name, snake_case (e.g. my_project). The console command is the same
    name with hyphens (my-project).

.PARAMETER DIR_NAME
    Directory name, if different from the project name.

.PARAMETER PythonVersion
    Python version for uv (default 3.14).

.PARAMETER Author
    Author name written in LICENSE.md.

.PARAMETER LicenseType
    MIT, Apache or None.

.PARAMETER GitInit
    Initialize a git repository and make the initial commit.

.EXAMPLE
    .\New-PyProject.ps1 my_prj -GitInit

.EXAMPLE
    .\New-PyProject.ps1 -PRJ_NAME my_project -Author "John Doe" -LicenseType Apache -GitInit

.EXAMPLE
    .\New-PyProject.ps1 -PRJ_NAME my_project -PythonVersion 3.15

.NOTES
    DELETING A PROJECT (close VS Code on that project first)
        $prj = "my_prj"
        Remove-Item $prj -Recurse -Force
        # WARNING: this also deletes the git history (.git). Push to GitHub first.
        Remove-Item "$env:USERPROFILE\git_dirs_NEVER_TOUCH\python\$prj" -Recurse -Force

    HARMLESS WARNINGS DURING A RUN
    - "Failed to hardlink files; falling back to full copy": see setup step c).
    - "VIRTUAL_ENV=... does not match the project environment path": the
      terminal still has another project's venv activated. uv ignores it.
    - "LF will be replaced by CRLF": git core.autocrlf on Windows.

    Full help:   Get-Help .\New-PyProject.ps1 -Full
#>

param (
    [Parameter(Mandatory = $true, HelpMessage = "Project name (snake_case)")]
    [string]$PRJ_NAME,

    [Parameter(Mandatory = $false, HelpMessage = "Directory name (if different from project name)")]
    [string]$DIR_NAME,

    [Parameter(Mandatory = $false, HelpMessage = "Python version to use")]
    [string]$PythonVersion = "3.14",

    [Parameter(Mandatory = $false, HelpMessage = "Author name for LICENSE")]
    [string]$Author = "Your Name",

    [Parameter(Mandatory = $false, HelpMessage = "License type: MIT, Apache, or None")]
    [ValidateSet("MIT", "Apache", "None")]
    [string]$LicenseType = "MIT",

    [Parameter(Mandatory = $false, HelpMessage = "Initialize git repository and make the initial commit")]
    [switch]$GitInit
)

# Stop execution on any PowerShell error (native programs are handled by Invoke-Native)
$ErrorActionPreference = "Stop"

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

# Run a native program and throw if it fails.
# Needed because $ErrorActionPreference does not apply to native exit codes.
# Usage: Invoke-Native { uv add --dev pytest }
# A scriptblock is used so that arguments like "--package" are passed verbatim
# to the program instead of being parsed as parameters of this function.
function Invoke-Native {
    param ([Parameter(Mandatory = $true)][scriptblock]$Command)
    & $Command
    if ($LASTEXITCODE -ne 0) {
        throw "Command failed with exit code ${LASTEXITCODE}: $($Command.ToString().Trim())"
    }
}

function New-FileIfNotExists {
    param (
        [string]$Path,
        [string]$Content = ""
    )

    if (-not (Test-Path $Path)) {
        if ($Content) {
            Set-Content -Path $Path -Value $Content -Encoding UTF8
        }
        else {
            New-Item -ItemType File -Path $Path | Out-Null
        }
        Write-Host "  Created: $Path" -ForegroundColor Green
    }
    else {
        Write-Host "  Exists: $Path" -ForegroundColor Yellow
    }
}

function New-DirectoryIfNotExists {
    param ([string]$Path)

    if (-not (Test-Path $Path)) {
        New-Item -ItemType Directory -Path $Path | Out-Null
        Write-Host "  Created: $Path" -ForegroundColor Green
    }
    else {
        Write-Host "  Exists: $Path" -ForegroundColor Yellow
    }
}

# ============================================================================
# PREREQUISITES
# ============================================================================

Write-Host "Checking PYTHONPYCACHEPREFIX..." -ForegroundColor Cyan

$PycachePrefix = [Environment]::GetEnvironmentVariable("PYTHONPYCACHEPREFIX", "User")
if ($PycachePrefix) {
    # Make sure it applies to this process too, even if the terminal predates the setting
    $env:PYTHONPYCACHEPREFIX = $PycachePrefix
    Write-Host "  .pyc files go to: $PycachePrefix" -ForegroundColor Green
}
else {
    Write-Host "  WARNING: PYTHONPYCACHEPREFIX is not set. __pycache__ folders will be created" -ForegroundColor Yellow
    Write-Host "  inside OneDrive. One-time fix (then restart VS Code/terminals):" -ForegroundColor Yellow
    Write-Host '    [Environment]::SetEnvironmentVariable("PYTHONPYCACHEPREFIX", "$env:USERPROFILE\git_dirs_NEVER_TOUCH\python\_pycache", "User")' -ForegroundColor Gray
}

Write-Host "Checking uv wrapper (UvOneDrive.ps1)..." -ForegroundColor Cyan

if (Get-Command uv -CommandType Function -ErrorAction SilentlyContinue) {
    Write-Host "  uv function loaded: .venv of OneDrive projects will stay outside OneDrive" -ForegroundColor Green
}
else {
    Write-Host "  WARNING: the uv function is not loaded. This script still works, but later" -ForegroundColor Yellow
    Write-Host "  'uv sync' / 'uv run' in the project will create .venv inside OneDrive." -ForegroundColor Yellow
    Write-Host "  One-time fix (then open a new terminal):" -ForegroundColor Yellow
    Write-Host '    Add-Content -Path $PROFILE -Value ''. "$env:OneDrive\Documents\Programmation\python\UvOneDrive.ps1"''' -ForegroundColor Gray
}

# ============================================================================
# VALIDATION
# ============================================================================

Write-Host "Validating inputs..." -ForegroundColor Cyan

# Validate PRJ_NAME follows Python naming conventions (snake_case, PEP 8)
if ($PRJ_NAME -notmatch '^[a-z][a-z0-9_]*$') {
    throw "Invalid project name '$PRJ_NAME'. Python project names should be snake_case (lowercase letters, numbers, underscores only, must start with letter)."
}

Write-Host "Checking uv installation..." -ForegroundColor Cyan
if (-not (Get-Command uv -CommandType Application -ErrorAction SilentlyContinue)) {
    throw "uv not found. Please install uv from https://docs.astral.sh/uv/getting-started/installation/"
}

if ($GitInit -and -not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "git not found, but -GitInit was requested."
}

$ProjectDir = if ($DIR_NAME) { $DIR_NAME } else { $PRJ_NAME }

if (Test-Path $ProjectDir) {
    throw "Directory '$ProjectDir' already exists. Remove it or choose another name."
}

# Everything OneDrive must not see (venv, caches, git repository) goes to
# %USERPROFILE%\git_dirs_NEVER_TOUCH\python\<project folder name>
$FullProjectPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine((Get-Location).Path, $ProjectDir))
$OneDriveBase = if ($env:OneDrive) { $env:OneDrive } else { Join-Path $env:USERPROFILE "OneDrive" }
$IsInOneDrive = $FullProjectPath.StartsWith($OneDriveBase.TrimEnd('\') + '\', [System.StringComparison]::OrdinalIgnoreCase)
$ProjectLeaf = Split-Path $FullProjectPath -Leaf
$NeverTouchBase = Join-Path $env:USERPROFILE "git_dirs_NEVER_TOUCH\python"
$TargetBase = Join-Path $NeverTouchBase $ProjectLeaf
# Same location as $TargetBase, written for pyproject.toml: forward slashes and
# a literal $USERPROFILE that mypy and pytest expand themselves
$TargetBaseToml = "`$USERPROFILE/git_dirs_NEVER_TOUCH/python/$ProjectLeaf"

if ($IsInOneDrive -and (Test-Path $TargetBase)) {
    throw "'$TargetBase' already exists (another project with the same folder name?). Choose another name or clean it up first."
}

# Console command declared by uv in [project.scripts]: underscores become hyphens
$CmdName = $PRJ_NAME -replace '_', '-'

# ============================================================================
# PROJECT CREATION
# ============================================================================

Write-Host "`nCreating Python project '$PRJ_NAME'..." -ForegroundColor Cyan

# --package : src/<name>/ layout with a console command (explicit, see GOTCHAS)
# --vcs     : in OneDrive, "none": git is initialized below with a separate
#             git dir. Elsewhere uv runs a plain "git init".
$Vcs = if ($GitInit -and -not $IsInOneDrive) { "git" } else { "none" }
$UvInitArgs = @("init", $ProjectDir, "--package", "--python", $PythonVersion, "--vcs", $Vcs)
if ($DIR_NAME) {
    $UvInitArgs += @("--name", $PRJ_NAME)
}
Invoke-Native { uv @UvInitArgs }

if (-not (Test-Path $ProjectDir)) {
    throw "Project directory '$ProjectDir' was not created."
}

# The script's own uv calls must use the venv outside OneDrive, whether or not
# the uv function of UvOneDrive.ps1 is loaded. Restored in the finally block.
$PreviousUvEnv = $env:UV_PROJECT_ENVIRONMENT
if ($IsInOneDrive) {
    New-Item -ItemType Directory -Path $TargetBase -Force | Out-Null
    $env:UV_PROJECT_ENVIRONMENT = Join-Path $TargetBase ".venv"
}

Push-Location $ProjectDir
Write-Host "Project created successfully`n" -ForegroundColor Green

try {
    # ========================================================================
    # PYPROJECT.TOML CONFIGURATION (incl. cache redirection)
    # ========================================================================

    Write-Host "`nConfiguring pyproject.toml..." -ForegroundColor Cyan

    $PyprojectPath = "pyproject.toml"
    $PyprojectContent = Get-Content $PyprojectPath -Raw

    # Cache locations outside OneDrive (no links: OneDrive would follow them)
    $MypyCacheLine = if ($IsInOneDrive) { "`ncache_dir = `"$TargetBaseToml/.mypy_cache`"" } else { "" }

    if ($PyprojectContent -notmatch '\[tool\.mypy\]') {
        $MypyConfig = @"

[tool.mypy]
python_version = "$PythonVersion"
strict = true
warn_return_any = true$MypyCacheLine
"@
        Add-Content -Path $PyprojectPath -Value $MypyConfig -Encoding UTF8
        Write-Host "  Added mypy configuration" -ForegroundColor Green
    }

    if ($IsInOneDrive -and $PyprojectContent -notmatch '\[tool\.pytest\.ini_options\]') {
        $PytestConfig = @"

[tool.pytest.ini_options]
cache_dir = "$TargetBaseToml/.pytest_cache"
"@
        Add-Content -Path $PyprojectPath -Value $PytestConfig -Encoding UTF8
        Write-Host "  Added pytest configuration (cache_dir)" -ForegroundColor Green
    }

    if ($IsInOneDrive) {
        Write-Host "  .venv, .mypy_cache, .pytest_cache go to: $TargetBase" -ForegroundColor Green
    }
    else {
        Write-Host "  Project is not in OneDrive: default locations kept" -ForegroundColor Yellow
    }

    # ========================================================================
    # GIT REPOSITORY OUTSIDE ONEDRIVE
    # ========================================================================

    if ($GitInit -and $IsInOneDrive) {
        Write-Host "`nCreating git repository outside OneDrive..." -ForegroundColor Cyan
        $GitDir = Join-Path $TargetBase ".git"
        # Writes a small ".git" FILE in the project that points to $GitDir
        Invoke-Native { git init --separate-git-dir "$GitDir" }
        Write-Host "  Git dir: $GitDir" -ForegroundColor Green
    }

    # ========================================================================
    # VS CODE INTERPRETER
    # ========================================================================

    if ($IsInOneDrive) {
        Write-Host "`nPointing VS Code to the venv..." -ForegroundColor Cyan
        New-DirectoryIfNotExists -Path ".vscode"
        $VsCodeSettingsPath = ".vscode\settings.json"
        if (-not (Test-Path $VsCodeSettingsPath)) {
            $Interpreter = Join-Path $TargetBase ".venv\Scripts\python.exe"
            # ConvertTo-Json takes care of escaping the backslashes
            @{ "python.defaultInterpreterPath" = $Interpreter } | ConvertTo-Json | Set-Content -Path $VsCodeSettingsPath -Encoding UTF8
            Write-Host "  Created: $VsCodeSettingsPath (interpreter: $Interpreter)" -ForegroundColor Green
        }
        else {
            Write-Host "  Exists: $VsCodeSettingsPath (not modified)" -ForegroundColor Yellow
        }
    }

    # ========================================================================
    # DIRECTORY STRUCTURE AND SMOKE TEST
    # ========================================================================

    Write-Host "`nCreating directory structure..." -ForegroundColor Cyan
    New-DirectoryIfNotExists -Path "docs"
    New-DirectoryIfNotExists -Path "tests"
    New-FileIfNotExists -Path "tests\__init__.py"

    # Smoke test so that "uv run pytest" passes from day one (pytest exits
    # with code 5 when it collects no test at all)
    $SmokeTestContent = @"
import pytest

from $PRJ_NAME import main


def test_main_runs(capsys: pytest.CaptureFixture[str]) -> None:
    main()
    assert capsys.readouterr().out != ""
"@
    New-FileIfNotExists -Path "tests\test_smoke.py" -Content $SmokeTestContent

    # ========================================================================
    # DOCUMENTATION FILES
    # ========================================================================

    Write-Host "`nCreating documentation files..." -ForegroundColor Cyan

    # uv init already wrote a minimal README.md: replace it with the template
    $ReadmeContent = @"
# $PRJ_NAME

## Description

[Add project description here]

## Installation

``````powershell
uv sync
``````

## Usage

``````powershell
uv run $CmdName
``````

## Testing

``````powershell
uv run pytest
``````

## Type Checking

``````powershell
uv run mypy src tests
``````

## License

$LicenseType License - see [LICENSE](LICENSE.md) for details


## Contributing
This project is developed for personal and educational purposes. Feel free to explore and use it to enhance your own learning.

Given the nature of the project, external contributions are not actively sought nor encouraged. However, constructive feedback aimed at improving the project (in terms of speed, accuracy, comprehensiveness, etc.) is welcome. Please note that this project is being created as a hobby and is unlikely to be maintained once my initial goal has been achieved.
"@
    Set-Content -Path "README.md" -Value $ReadmeContent -Encoding UTF8
    Write-Host "  Written: README.md" -ForegroundColor Green

    $NotesContent = @"
# Development Notes

## TODO

- [ ] Initial setup
- [ ] First implementation

## Ideas

[Add your ideas here]
"@
    New-FileIfNotExists -Path "docs\notes.md" -Content $NotesContent

    # ========================================================================
    # LICENSE
    # ========================================================================

    Write-Host "`nCreating LICENSE..." -ForegroundColor Cyan

    $CurrentYear = (Get-Date).Year

    if ($LicenseType -eq "MIT") {
        $LicenseContent = @"
MIT License

Copyright (c) $CurrentYear $Author

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
"@
        New-FileIfNotExists -Path "LICENSE.md" -Content $LicenseContent
    }
    elseif ($LicenseType -eq "Apache") {
        $LicenseContent = @"
Apache License
Version 2.0, January 2004
http://www.apache.org/licenses/

Copyright $CurrentYear $Author

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
"@
        New-FileIfNotExists -Path "LICENSE.md" -Content $LicenseContent
    }
    else {
        Write-Host "  No license file created (LicenseType = None)" -ForegroundColor Yellow
    }

    # ========================================================================
    # .ENV FILE
    # ========================================================================

    Write-Host "`nCreating environment file..." -ForegroundColor Cyan
    $EnvContent = @"
# Environment variables for $PRJ_NAME
# Add your sensitive configuration here
"@
    New-FileIfNotExists -Path ".env" -Content $EnvContent

    # ========================================================================
    # .GITIGNORE
    # ========================================================================

    Write-Host "`nUpdating .gitignore..." -ForegroundColor Cyan

    $GitIgnoreFile = ".gitignore"
    $GitIgnoreLines = @()
    if (Test-Path $GitIgnoreFile) {
        # Force array result even for single line
        $GitIgnoreLines = @(Get-Content $GitIgnoreFile)
    }

    # .venv and the caches normally live outside the project now, but a tool
    # that bypasses the redirection would recreate them here: keep ignoring them.
    # .vscode/settings.json holds an absolute, machine-specific interpreter path.
    $RequiredEntries = @(
        ".venv",
        ".mypy_cache",
        ".pytest_cache",
        "__pycache__/",
        "*.pyc",
        "*.egg-info/",
        "dist/",
        "build/",
        "wheels/",
        ".env",
        ".vscode/settings.json",
        "temp/"
    )

    foreach ($Entry in $RequiredEntries) {
        if ($GitIgnoreLines -notcontains $Entry) {
            $GitIgnoreLines += $Entry
        }
    }

    $GitIgnoreLines -join "`n" | Set-Content -Path $GitIgnoreFile -Encoding UTF8 -NoNewline
    Add-Content -Path $GitIgnoreFile -Value "" -Encoding UTF8
    Write-Host "  Updated .gitignore" -ForegroundColor Green

    # ========================================================================
    # DEV DEPENDENCIES AND VIRTUAL ENVIRONMENT
    # ========================================================================

    # First command that syncs: creates the venv (outside OneDrive when
    # UV_PROJECT_ENVIRONMENT is set) and uv.lock
    Write-Host "`nAdding dev dependencies and creating virtual environment..." -ForegroundColor Cyan
    Invoke-Native { uv add --dev pytest mypy }
    Write-Host "  Virtual environment ready (pytest, mypy)" -ForegroundColor Green

    if ($IsInOneDrive -and (Test-Path ".venv")) {
        Write-Host "  WARNING: a .venv folder was created INSIDE the project (OneDrive)." -ForegroundColor Yellow
        Write-Host "  Expected location: $env:UV_PROJECT_ENVIRONMENT" -ForegroundColor Yellow
    }

    # ========================================================================
    # GIT INITIALIZATION
    # ========================================================================

    if ($GitInit) {
        Write-Host "`nInitializing git repository..." -ForegroundColor Cyan

        # Outside OneDrive, uv init normally ran "git init" already. It skips it
        # when the folder is inside another git repository, hence this fallback.
        # In OneDrive, ".git" is the small FILE written by --separate-git-dir.
        if (-not (Test-Path ".git")) {
            Invoke-Native { git init }
        }

        # Test for a commit, not for a .git folder (see GOTCHAS in the help)
        git rev-parse --verify --quiet HEAD *> $null
        if ($LASTEXITCODE -ne 0) {
            Invoke-Native { git add . }
            Invoke-Native { git commit -m "init: $PRJ_NAME project setup" }
            Write-Host "  Initial commit created" -ForegroundColor Green
        }
        else {
            Write-Host "  Repository already has commits, nothing to do" -ForegroundColor Yellow
        }
    }
}
finally {
    Pop-Location
    # Assigning $null removes the variable, which is what we want if it was unset
    $env:UV_PROJECT_ENVIRONMENT = $PreviousUvEnv
}

# ============================================================================
# SUMMARY
# ============================================================================

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "Project '$PRJ_NAME' created successfully!" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Location: $(Resolve-Path $ProjectDir)" -ForegroundColor White
Write-Host "Python: $PythonVersion" -ForegroundColor White
Write-Host "Author: $Author" -ForegroundColor White
Write-Host "License: $LicenseType" -ForegroundColor White
if ($IsInOneDrive) {
    Write-Host "Outside OneDrive: $TargetBase (.venv, .mypy_cache, .pytest_cache$(if ($GitInit) { ', .git' }))" -ForegroundColor White
}
if ($GitInit) {
    Write-Host "Git: initialized with initial commit" -ForegroundColor White
}
Write-Host "`nNext steps:" -ForegroundColor Cyan
Write-Host "  1. cd $ProjectDir" -ForegroundColor White
Write-Host "  2. code ." -ForegroundColor White
Write-Host "  3. Edit README.md with project description" -ForegroundColor White
Write-Host "  4. Start coding in src\$PRJ_NAME\__init__.py" -ForegroundColor White
Write-Host "  5. uv run $CmdName  |  uv run pytest  |  uv run mypy src tests" -ForegroundColor White
Write-Host "`nHappy coding!" -ForegroundColor Cyan
