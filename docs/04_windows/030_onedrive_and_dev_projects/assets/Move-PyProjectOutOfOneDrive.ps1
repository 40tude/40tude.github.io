# Downloaded from https://www.40tude.fr (OneDrive and Dev Projects). Adapt the paths to your setup.
<#
.SYNOPSIS
    Move the git repository, venv and caches of an EXISTING project out of OneDrive.

.DESCRIPTION
    Brings an existing project (in OneDrive) to the same layout as the ones
    created by New-PyProject.ps1:

        <project in OneDrive>\                    source files only (backed up)
            .git                                  small FILE: "gitdir: <path>"
        %USERPROFILE%\git_dirs_NEVER_TOUCH\python\<project folder name>\
            .git\  .venv\  .mypy_cache\  .pytest_cache\

    Steps (each one checked, the script stops at the first problem):
      1. Checks: project in OneDrive, git repository sane (git fsck), no
         submodules/worktrees, other config files that would win over
         pyproject.toml.
      2. Backup: git bundle of all refs in
             %USERPROFILE%\git_dirs_NEVER_TOUCH\_migration_backups\
      3. Clean: removes .venv / .mypy_cache / .pytest_cache from the project
         (symlinks: the link only; real folders: deleted, they are rebuilt)
         and every __pycache__ folder.
      4. Git: quits OneDrive, moves .git out, writes the .git FILE, checks git
         sees the moved repository (rolls back if not), restarts OneDrive.
      5. Config (only with pyproject.toml): cache_dir for mypy and pytest in
         pyproject.toml, .vscode\settings.json interpreter, .gitignore.
      6. Venv (only with pyproject.toml): "uv sync" into the new location,
         then "uv run pytest" if a tests folder exists.
      7. Verification and summary.

    Projects without pyproject.toml (old pip/conda projects) only get steps
    1-4 and 7: git moved out, caches cleaned.

    Safe to run twice: what is already done is detected and skipped.

    PREREQUISITES
    - OneDrive RUNNING at start: git fsck must be able to read every file of
      .git (cloud-only files are downloaded on access, not when OneDrive is off).
    - VS Code and terminals CLOSED on this project (open files block the move).
    - Recommended: everything pushed ("git push") before migrating.
    - UvOneDrive.ps1 loaded from the profile, for the "uv" calls you type later.

.PARAMETER Path
    Project folder. Default: current directory.

.PARAMETER DryRun
    Run the checks (step 1, read-only) and print what would be done. Changes nothing.

.PARAMETER SkipTests
    Do not run "uv run pytest" at the end.

.EXAMPLE
    .\Move-PyProjectOutOfOneDrive.ps1 .\py_yt_transcripts -DryRun

.EXAMPLE
    .\Move-PyProjectOutOfOneDrive.ps1 .\py_yt_transcripts

.NOTES
    ROLLBACK (if something looks wrong afterwards), OneDrive quit, VS Code closed:
        $prj = "py_yt_transcripts"
        Set-Location "$env:OneDrive\Documents\Programmation\python\$prj"
        Remove-Item .git -Force                    # the small FILE
        Move-Item "$env:USERPROFILE\git_dirs_NEVER_TOUCH\python\$prj\.git" .\.git
    And as a last resort, the bundle of step 2:
        git clone <bundle file> <new folder>
#>

[CmdletBinding()]
param (
    [Parameter(Position = 0)]
    [string]$Path = ".",

    [switch]$DryRun,

    [switch]$SkipTests
)

$ErrorActionPreference = "Stop"

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

# Run a native program and throw if it fails ($ErrorActionPreference does not
# apply to native exit codes). Pass the command as a scriptblock.
function Invoke-Native {
    param ([Parameter(Mandatory = $true)][scriptblock]$Command)
    & $Command
    if ($LASTEXITCODE -ne 0) {
        throw "Command failed with exit code ${LASTEXITCODE}: $($Command.ToString().Trim())"
    }
}

function Write-Step([string]$Text) { Write-Host "`n=== $Text" -ForegroundColor Cyan }
function Write-Ok([string]$Text) { Write-Host "  $Text" -ForegroundColor Green }
function Write-Info([string]$Text) { Write-Host "  $Text" }
function Write-Warn([string]$Text) { Write-Host "  WARNING: $Text" -ForegroundColor Yellow }

# Deletes a symlink/junction itself, never the content of its target.
# OneDrive may set the read-only flag on links, which blocks a plain delete.
function Remove-LinkOnly([string]$LinkPath) {
    $item = Get-Item -LiteralPath $LinkPath -Force
    $item.Attributes = $item.Attributes -band (-bnot [IO.FileAttributes]::ReadOnly)
    [IO.Directory]::Delete($item.FullName, $false)
}

# Normalizes a path for comparison: forward slashes, no trailing slash
function Get-NormalizedPath([string]$P) {
    return ($P -replace '\\', '/').TrimEnd('/')
}

# Returns the body of a TOML section (text between its header and the next
# header), or $null if the section does not exist
function Get-TomlSectionBody([string]$Text, [string]$Section) {
    $pattern = '(?ms)^\[' + [regex]::Escape($Section) + '\][ \t]*\r?\n(.*?)(?=^\[|\z)'
    $m = [regex]::Match($Text, $pattern)
    if ($m.Success) { return $m.Groups[1].Value }
    return $null
}

# Inserts $Line right after the [$Section] header, or appends the section.
# Keeps the file's own newline style ($NL).
function Add-TomlLine([string]$Text, [string]$Section, [string]$Line, [string]$NL) {
    # Header text only, without the trailing \r: the insertion happens before
    # the original line break, so CRLF files stay consistent
    $pattern = '(?m)^\[' + [regex]::Escape($Section) + '\][ \t]*(?=\r?$)'
    $m = [regex]::Match($Text, $pattern)
    if ($m.Success) {
        $at = $m.Index + $m.Length
        return $Text.Substring(0, $at) + $NL + $Line + $Text.Substring($at)
    }
    $sep = if ($Text.EndsWith("`n")) { "" } else { $NL }
    return $Text + $sep + $NL + "[$Section]" + $NL + $Line + $NL
}

# ============================================================================
# PATHS AND STATE
# ============================================================================

$ProjectPath = (Resolve-Path -LiteralPath $Path).Path
$Leaf = Split-Path $ProjectPath -Leaf
$OneDriveBase = if ($env:OneDrive) { $env:OneDrive } else { Join-Path $env:USERPROFILE "OneDrive" }
$IsInOneDrive = $ProjectPath.StartsWith($OneDriveBase.TrimEnd('\') + '\', [System.StringComparison]::OrdinalIgnoreCase)

$NeverTouchRoot = Join-Path $env:USERPROFILE "git_dirs_NEVER_TOUCH"
$TargetBase = Join-Path $NeverTouchRoot "python\$Leaf"
$TargetGitDir = Join-Path $TargetBase ".git"
$TargetVenv = Join-Path $TargetBase ".venv"
# Literal $USERPROFILE: mypy and pytest expand it themselves (keeps the user name out of git)
$TargetBaseToml = "`$USERPROFILE/git_dirs_NEVER_TOUCH/python/$Leaf"
$BackupDir = Join-Path $NeverTouchRoot "_migration_backups"

$GitPath = Join-Path $ProjectPath ".git"
$GitItem = Get-Item -LiteralPath $GitPath -Force -ErrorAction SilentlyContinue
$GitState = if (-not $GitItem) { "none" } elseif ($GitItem.PSIsContainer) { "folder" } else { "file" }
$HasPyproject = Test-Path -LiteralPath (Join-Path $ProjectPath "pyproject.toml")
$ThrowawayNames = @(".venv", ".mypy_cache", ".pytest_cache")

Write-Host "Project : $ProjectPath" -ForegroundColor White
Write-Host "Target  : $TargetBase" -ForegroundColor White
Write-Host "Git     : $GitState    pyproject.toml: $HasPyproject    DryRun: $DryRun" -ForegroundColor White

if (-not $IsInOneDrive) {
    throw "The project is not inside OneDrive ($OneDriveBase): nothing to migrate."
}

$PreviousUvEnv = $env:UV_PROJECT_ENVIRONMENT
$OneDriveExe = $null
$OneDriveStopped = $false

function Stop-OneDrive {
    $proc = Get-Process OneDrive -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $proc) { return }
    $script:OneDriveExe = $proc.Path
    Write-Info "Quitting OneDrive..."
    & $script:OneDriveExe /shutdown
    for ($i = 0; $i -lt 30 -and (Get-Process OneDrive -ErrorAction SilentlyContinue); $i++) {
        Start-Sleep -Seconds 1
    }
    if (Get-Process OneDrive -ErrorAction SilentlyContinue) {
        throw "OneDrive did not quit within 30 s. Quit it by hand and run the script again."
    }
    $script:OneDriveStopped = $true
}

function Start-OneDriveIfStopped {
    if ($script:OneDriveStopped -and $script:OneDriveExe) {
        Write-Info "Restarting OneDrive..."
        Start-Process $script:OneDriveExe
        $script:OneDriveStopped = $false
    }
}

Push-Location $ProjectPath
try {
    # ========================================================================
    # 1. CHECKS (read-only)
    # ========================================================================

    Write-Step "1/7 Checks"

    if (-not (Get-Process OneDrive -ErrorAction SilentlyContinue)) {
        Write-Warn "OneDrive is not running. If some files of .git are cloud-only, git fsck will fail."
    }

    $HasCommits = $false
    if ($GitState -eq "folder") {
        if (Test-Path -LiteralPath $TargetGitDir) {
            throw "'$TargetGitDir' already exists (another project with the same folder name?). Nothing was changed."
        }
        if (Test-Path -LiteralPath ".gitmodules") {
            throw "This repository uses submodules: not handled by this script. Nothing was changed."
        }
        if (Test-Path -LiteralPath ".git\worktrees") {
            throw "This repository has linked worktrees: not handled by this script. Nothing was changed."
        }
        $coreWorktree = git config --get core.worktree
        if ($coreWorktree) {
            throw "core.worktree is set ($coreWorktree): not handled by this script. Nothing was changed."
        }

        git rev-parse --verify --quiet HEAD *> $null
        $HasCommits = ($LASTEXITCODE -eq 0)

        $dirty = @(git status --porcelain)
        if ($dirty.Count -gt 0) {
            Write-Warn "$($dirty.Count) uncommitted change(s). They stay in the working tree: nothing is lost."
        }
        if ($HasCommits) {
            $unpushed = @(git log --branches --not --remotes --oneline)
            if ($unpushed.Count -gt 0) {
                Write-Warn "$($unpushed.Count) commit(s) not pushed. They move with .git and go into the bundle, but 'git push' first is safer."
            }
        }

        Write-Info "git fsck --full (reads every object)..."
        Invoke-Native { git fsck --full --no-progress }
        Write-Ok "git fsck OK"
    }
    elseif ($GitState -eq "file") {
        Write-Ok "Git already migrated: $((Get-Content -LiteralPath $GitPath -Raw).Trim())"
    }
    else {
        Write-Info "No git repository: git steps skipped."
    }

    # Config files that mypy or pytest read BEFORE pyproject.toml
    foreach ($f in @("mypy.ini", ".mypy.ini", "pytest.ini", ".pytest.ini", "setup.cfg", "tox.ini")) {
        if (Test-Path -LiteralPath $f) {
            Write-Warn "$f exists: mypy/pytest may read it instead of pyproject.toml. Set cache_dir there by hand if needed."
        }
    }

    $SettingsTracked = $false
    if ($GitState -ne "none") {
        $SettingsTracked = [bool](git ls-files -- ".vscode/settings.json")
    }

    if ($DryRun) {
        Write-Step "DRY RUN: what would be done"
        if ($GitState -eq "folder" -and $HasCommits) { Write-Info "2. Bundle all refs into $BackupDir" }
        foreach ($n in $ThrowawayNames) {
            $it = Get-Item -LiteralPath $n -Force -ErrorAction SilentlyContinue
            if ($it -and $it.LinkType) { Write-Info "3. Remove link $n (-> $($it.Target))" }
            elseif ($it) { Write-Info "3. Delete folder $n (rebuilt later)" }
        }
        $pyc = @(Get-ChildItem -Directory -Recurse -Force -Filter "__pycache__" -ErrorAction SilentlyContinue)
        if ($pyc.Count -gt 0) { Write-Info "3. Delete $($pyc.Count) __pycache__ folder(s)" }
        if ($GitState -eq "folder") { Write-Info "4. Quit OneDrive, move .git to $TargetGitDir, write the .git file, restart OneDrive" }
        if ($HasPyproject) {
            Write-Info "5. pyproject.toml: cache_dir for mypy and pytest; .vscode\settings.json; .gitignore"
            if ($SettingsTracked) { Write-Info "   .vscode\settings.json is tracked by git: it would NOT be modified" }
            Write-Info "6. uv sync into $TargetVenv$(if (-not $SkipTests -and (Test-Path tests)) { ', then uv run pytest' })"
        }
        Write-Host "`nNothing was changed." -ForegroundColor Green
        return
    }

    # ========================================================================
    # 2. BACKUP
    # ========================================================================

    Write-Step "2/7 Backup"

    $Bundle = $null
    if ($GitState -eq "folder" -and $HasCommits) {
        New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
        $Bundle = Join-Path $BackupDir ("{0}-{1}.bundle" -f $Leaf, (Get-Date -Format "yyyyMMdd-HHmmss"))
        Invoke-Native { git bundle create "$Bundle" --all }
        Invoke-Native { git bundle verify --quiet "$Bundle" }
        Write-Ok "Bundle: $Bundle"
    }
    else {
        Write-Info "Nothing to bundle."
    }

    # ========================================================================
    # 3. CLEAN THROWAWAY FOLDERS INSIDE THE PROJECT
    # ========================================================================

    Write-Step "3/7 Removing venv/caches from the project"

    foreach ($n in $ThrowawayNames) {
        $it = Get-Item -LiteralPath $n -Force -ErrorAction SilentlyContinue
        if (-not $it) { continue }
        if ($it.LinkType) {
            # Read the target BEFORE deleting: .Target is resolved on access
            $linkTarget = "$($it.Target)"
            Remove-LinkOnly $it.FullName
            Write-Ok "Removed link $n (target untouched: $linkTarget)"
        }
        else {
            Remove-Item -LiteralPath $it.FullName -Recurse -Force
            Write-Ok "Deleted folder $n"
        }
    }

    # Leftovers from before PYTHONPYCACHEPREFIX. Sorted deepest first so a
    # parent is never deleted before one of its children is enumerated.
    $pyc = @(Get-ChildItem -Directory -Recurse -Force -Filter "__pycache__" -ErrorAction SilentlyContinue |
        Sort-Object { $_.FullName.Length } -Descending)
    foreach ($d in $pyc) {
        if (Test-Path -LiteralPath $d.FullName) { Remove-Item -LiteralPath $d.FullName -Recurse -Force }
    }
    Write-Ok "Deleted $($pyc.Count) __pycache__ folder(s)"

    # ========================================================================
    # 4. MOVE .GIT OUT OF ONEDRIVE
    # ========================================================================

    Write-Step "4/7 Moving the git repository"

    if ($GitState -eq "folder") {
        Stop-OneDrive
        New-Item -ItemType Directory -Path $TargetBase -Force | Out-Null

        # Same volume (C:): Move-Item is a rename, either it fully happens or not at all
        Move-Item -LiteralPath $GitPath -Destination $TargetGitDir -Force
        try {
            $gitdirValue = Get-NormalizedPath $TargetGitDir
            # .NET writes UTF-8 without BOM, which git expects
            [IO.File]::WriteAllText($GitPath, "gitdir: $gitdirValue`n")
            (Get-Item -LiteralPath $GitPath -Force).Attributes = [IO.FileAttributes]::Hidden -bor [IO.FileAttributes]::Archive

            $seen = git rev-parse --absolute-git-dir
            if ($LASTEXITCODE -ne 0 -or (Get-NormalizedPath $seen) -ne $gitdirValue) {
                throw "git sees '$seen' instead of '$gitdirValue'"
            }
            Invoke-Native { git status --short | Out-Null }
            Write-Ok "Git dir: $TargetGitDir"
        }
        catch {
            Write-Warn "Problem after the move, rolling back: $_"
            if (Test-Path -LiteralPath $GitPath -PathType Leaf) { Remove-Item -LiteralPath $GitPath -Force }
            Move-Item -LiteralPath $TargetGitDir -Destination $GitPath -Force
            throw "Git move rolled back, the project is as before (except steps 2-3). Cause: $_"
        }
        finally {
            Start-OneDriveIfStopped
        }
    }
    else {
        Write-Info "Nothing to move ($GitState)."
    }

    # ========================================================================
    # 5. CONFIGURATION (pyproject.toml, VS Code, .gitignore)
    # ========================================================================

    Write-Step "5/7 Configuration"

    if ($HasPyproject) {
        $pyproject = Join-Path $ProjectPath "pyproject.toml"
        $text = [IO.File]::ReadAllText($pyproject)
        $nl = if ($text -match "`r`n") { "`r`n" } else { "`n" }
        $changed = $false

        foreach ($spec in @(
                @{ Section = "tool.mypy"; Line = "cache_dir = `"$TargetBaseToml/.mypy_cache`"" },
                @{ Section = "tool.pytest.ini_options"; Line = "cache_dir = `"$TargetBaseToml/.pytest_cache`"" }
            )) {
            $body = Get-TomlSectionBody $text $spec.Section
            if ($null -ne $body -and $body -match '(?m)^\s*cache_dir\s*=') {
                Write-Info "[$($spec.Section)] already has a cache_dir: left as is"
                continue
            }
            $text = Add-TomlLine $text $spec.Section $spec.Line $nl
            $changed = $true
            Write-Ok "[$($spec.Section)] $($spec.Line)"
        }
        if ($changed) {
            # UTF-8 without BOM, like uv writes it
            [IO.File]::WriteAllText($pyproject, $text)
        }

        # VS Code interpreter
        $interpreter = Join-Path $TargetVenv "Scripts\python.exe"
        $settingsPath = Join-Path $ProjectPath ".vscode\settings.json"
        if ($SettingsTracked) {
            Write-Warn ".vscode\settings.json is tracked by git: not modified. Set by hand:"
            Write-Info "  `"python.defaultInterpreterPath`": `"$($interpreter -replace '\\', '\\')`""
        }
        elseif (Test-Path -LiteralPath $settingsPath) {
            try {
                $settings = Get-Content -LiteralPath $settingsPath -Raw | ConvertFrom-Json -AsHashtable
                if ($null -eq $settings) { $settings = @{} }
                $settings["python.defaultInterpreterPath"] = $interpreter
                $settings | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath $settingsPath -Encoding utf8NoBOM
                Write-Ok "Updated .vscode\settings.json (comments, if any, are lost)"
            }
            catch {
                Write-Warn "Could not parse .vscode\settings.json ($_). Set by hand:"
                Write-Info "  `"python.defaultInterpreterPath`": `"$($interpreter -replace '\\', '\\')`""
            }
        }
        else {
            New-Item -ItemType Directory -Path (Split-Path $settingsPath) -Force | Out-Null
            @{ "python.defaultInterpreterPath" = $interpreter } | ConvertTo-Json | Set-Content -LiteralPath $settingsPath -Encoding utf8NoBOM
            Write-Ok "Created .vscode\settings.json"
        }
    }
    else {
        Write-Info "No pyproject.toml: no mypy/pytest/VS Code configuration."
    }

    # .gitignore: throwaway folders (in case a tool recreates them here) and
    # the machine-specific VS Code settings
    if ($GitState -ne "none") {
        $gitignore = Join-Path $ProjectPath ".gitignore"
        $lines = if (Test-Path -LiteralPath $gitignore) { @(Get-Content -LiteralPath $gitignore) } else { @() }
        $wanted = @(".venv", ".mypy_cache", ".pytest_cache", "__pycache__/")
        if ($HasPyproject -and -not $SettingsTracked) { $wanted += ".vscode/settings.json" }
        $missing = @($wanted | Where-Object { $lines -notcontains $_ -and $lines -notcontains "$_/" })
        if ($missing.Count -gt 0) {
            $toWrite = $missing
            # Add-Content does not start a new line: add one if the file lacks a final newline
            if ((Test-Path -LiteralPath $gitignore) -and -not ([IO.File]::ReadAllText($gitignore)).EndsWith("`n")) {
                $toWrite = @("") + $missing
            }
            Add-Content -LiteralPath $gitignore -Value $toWrite -Encoding utf8NoBOM
            Write-Ok ".gitignore: added $($missing -join ', ')"
        }
        else {
            Write-Info ".gitignore already complete"
        }
    }

    # ========================================================================
    # 6. VIRTUAL ENVIRONMENT
    # ========================================================================

    Write-Step "6/7 Virtual environment"

    if ($HasPyproject) {
        # Explicit, whether or not the uv function of UvOneDrive.ps1 is loaded
        $env:UV_PROJECT_ENVIRONMENT = $TargetVenv
        Invoke-Native { uv sync }
        Write-Ok "Venv: $TargetVenv"

        if (-not $SkipTests -and (Test-Path -LiteralPath "tests")) {
            Write-Info "uv run pytest -q..."
            uv run pytest -q
            switch ($LASTEXITCODE) {
                0 { Write-Ok "Tests passed" }
                5 { Write-Info "No test collected" }
                default { Write-Warn "pytest exit code $LASTEXITCODE (the migration itself is done)" }
            }
        }
    }
    else {
        Write-Info "No pyproject.toml: no uv venv to create."
    }

    # ========================================================================
    # 7. VERIFICATION
    # ========================================================================

    Write-Step "7/7 Verification"

    $leftovers = @($ThrowawayNames | Where-Object { Test-Path -LiteralPath $_ })
    if ($leftovers.Count -gt 0) {
        Write-Warn "Still in the project (OneDrive): $($leftovers -join ', ')"
    }
    else {
        Write-Ok "No venv/cache folder left in the project"
    }

    if (Test-Path -LiteralPath $TargetBase) {
        Write-Info "Outside OneDrive:"
        Get-ChildItem -LiteralPath $TargetBase -Force | ForEach-Object { Write-Info "  $($_.Name)" }
    }

    if ($GitState -ne "none") {
        Write-Info "Last commit: $(git log -1 --oneline)"
    }
}
finally {
    Start-OneDriveIfStopped
    Pop-Location
    # Assigning $null removes the variable, which is what we want if it was unset
    $env:UV_PROJECT_ENVIRONMENT = $PreviousUvEnv
}

Write-Host "`nMigration done." -ForegroundColor Green
if ($Bundle) { Write-Host "Backup bundle: $Bundle" -ForegroundColor White }
Write-Host "Next: open the project in VS Code, check the interpreter and Source Control," -ForegroundColor White
Write-Host "then check on onedrive.live.com that no .venv/cache is left online." -ForegroundColor White
