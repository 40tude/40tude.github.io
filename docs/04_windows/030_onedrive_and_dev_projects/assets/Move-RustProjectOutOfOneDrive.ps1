# Downloaded from https://www.40tude.fr (OneDrive and Dev Projects). Adapt the paths to your setup.
# The rust root is assumed to be $env:OneDrive\Documents\Programmation\rust (see $RustRoot).
<#
.SYNOPSIS
    Move the git repository and the cargo build output of an EXISTING Rust project out of OneDrive.

.DESCRIPTION
    Target layout (same idea as the Python projects):

        <project in OneDrive>\                        source files only (backed up)
            .git                                      small FILE: "gitdir: <path>"
            .cargo\config.toml                        target-dir = ".../target"
        %USERPROFILE%\git_dirs_NEVER_TOUCH\rust\<path relative to the rust folder>\
            .git\       PRECIOUS
            target\     throwaway (cargo rebuilds it)

    The path relative to the rust folder is mirrored (01_xp\024_sha256, ...)
    because Rust projects are nested and leaf names can repeat.

    No links anywhere: OneDrive follows symlinks AND junctions and uploads the
    target content. target/ is redirected by "target-dir" in .cargo/config.toml,
    .git by a ".git" FILE ("git init --separate-git-dir" layout).

    Steps (each one checked, the script stops at the first problem):
      1. Checks: project under the rust folder, git repository sane (git fsck),
         no submodules/worktrees. Lists nested repositories (migrate them
         separately) and the .cargo\config.toml files found.
      2. Backup: git bundle of all refs in git_dirs_NEVER_TOUCH\_migration_backups\
      3. Clean: deletes the cargo "target" folders inside the project (only
         folders that look like cargo output: CACHEDIR.TAG or .rustc_info.json).
      4. Git: quits OneDrive, moves .git out, writes the .git file, checks git
         sees the moved repository (rolls back if not), restarts OneDrive.
      5. Cargo config: target-dir of the project's .cargo\config.toml (created
         if missing) and of every nested .cargo\config.toml that sets one, each
         pointing to git_dirs_NEVER_TOUCH\rust\<its own relative path>\target.
         Old target folders under %USERPROFILE%\rust_builds are deleted
         (throwaway build output).
      6. Verification: "cargo metadata" must report the new target directory.
         With -Build, also runs "cargo build" and checks no target/ reappears.
      7. Summary.

    Safe to run twice: what is already done is detected and skipped.

    PREREQUISITES
    - OneDrive RUNNING at start (git fsck must be able to read every .git file).
    - VS Code, terminals and rust-analyzer CLOSED on this project (open
      handles block the move, and rust-analyzer would rebuild target/).
    - Recommended: everything pushed ("git push") before migrating.

.PARAMETER Path
    Project folder. Default: current directory.

.PARAMETER DryRun
    Run the checks (step 1, read-only) and print what would be done. Changes nothing.

.PARAMETER Build
    Also run "cargo build" at the end (slower, full rebuild).

.EXAMPLE
    .\Move-RustProjectOutOfOneDrive.ps1 .\01_xp\024_sha256 -DryRun

.EXAMPLE
    .\Move-RustProjectOutOfOneDrive.ps1 .\01_xp\024_sha256 -Build

.NOTES
    ROLLBACK of the git move (OneDrive quit, VS Code closed):
        $rel = "01_xp\024_sha256"
        Set-Location "$env:OneDrive\Documents\Programmation\rust\$rel"
        Remove-Item .git -Force                    # the small FILE
        Move-Item "$env:USERPROFILE\git_dirs_NEVER_TOUCH\rust\$rel\.git" .\.git
    And as a last resort, the bundle of step 2:  git clone <bundle file> <new folder>
#>

[CmdletBinding()]
param (
    [Parameter(Position = 0)]
    [string]$Path = ".",

    [switch]$DryRun,

    [switch]$Build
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

# Normalizes a path for comparison: forward slashes, no trailing slash
function Get-NormalizedPath([string]$P) {
    return ($P -replace '\\', '/').TrimEnd('/')
}

# Path of $Full relative to $Base (both absolute, $Full inside $Base)
function Get-RelativePath([string]$Base, [string]$Full) {
    return $Full.Substring($Base.TrimEnd('\').Length).TrimStart('\')
}

# Walks the project tree WITHOUT entering target/, .git/, node_modules/ or any
# link, and collects: cargo target folders, nested .git folders, cargo configs.
function Find-ProjectItems([string]$Root) {
    $found = [System.Collections.Generic.List[object]]::new()
    $stack = [System.Collections.Generic.Stack[string]]::new()
    $stack.Push($Root)
    while ($stack.Count -gt 0) {
        $dir = $stack.Pop()
        $cargoConfig = Join-Path $dir ".cargo\config.toml"
        if ([IO.File]::Exists($cargoConfig)) {
            $found.Add([pscustomobject]@{ Kind = "config"; Path = $cargoConfig; Dir = $dir })
        }
        foreach ($sub in [IO.Directory]::EnumerateDirectories($dir)) {
            $name = [IO.Path]::GetFileName($sub)
            # Skip symlinks/junctions only. Do NOT test the ReparsePoint attribute:
            # OneDrive (Files On-Demand) sets it on its own ordinary folders too.
            if ($null -ne [IO.DirectoryInfo]::new($sub).LinkTarget) { continue }
            switch ($name) {
                "target" { $found.Add([pscustomobject]@{ Kind = "target"; Path = $sub; Dir = $dir }); continue }
                ".git" { $found.Add([pscustomobject]@{ Kind = "git"; Path = $sub; Dir = $dir }); continue }
                "node_modules" { continue }
                default { $stack.Push($sub) }
            }
        }
    }
    return $found
}

# True if the folder looks like cargo output (never delete a user folder named "target"):
# - real cargo output: CACHEDIR.TAG or .rustc_info.json
# - rust-analyzer leftovers only: target\rust-analyzer\flycheck*\{stdout,stderr}.
#   rust-analyzer writes these logs in <workspace>\target even when cargo's
#   target-dir points elsewhere (known rust-analyzer bug), so they reappear.
function Test-CargoTargetDir([string]$Dir) {
    if ((Test-Path -LiteralPath (Join-Path $Dir "CACHEDIR.TAG")) -or
        (Test-Path -LiteralPath (Join-Path $Dir ".rustc_info.json"))) {
        return $true
    }
    $children = @(Get-ChildItem -LiteralPath $Dir -Force)
    if ($children.Count -ne 1 -or $children[0].Name -ne "rust-analyzer") { return $false }
    $files = @(Get-ChildItem -LiteralPath $children[0].FullName -Recurse -File -Force)
    $others = @($files | Where-Object { $_.Directory.Name -notlike "flycheck*" -or $_.Name -notin @("stdout", "stderr") })
    return ($others.Count -eq 0)
}

# Inserts $Line right after the [$Section] header, or appends the section.
# Keeps the file's own newline style ($NL).
function Add-TomlLine([string]$Text, [string]$Section, [string]$Line, [string]$NL) {
    $pattern = '(?m)^\[' + [regex]::Escape($Section) + '\][ \t]*(?=\r?$)'
    $m = [regex]::Match($Text, $pattern)
    if ($m.Success) {
        $at = $m.Index + $m.Length
        return $Text.Substring(0, $at) + $NL + $Line + $Text.Substring($at)
    }
    $sep = if ($Text.Length -eq 0 -or $Text.EndsWith("`n")) { "" } else { $NL }
    $lead = if ($Text.Length -eq 0) { "" } else { $NL }
    return $Text + $sep + $lead + "[$Section]" + $NL + $Line + $NL
}

# Sets build.target-dir in a cargo config file (created if missing).
# Returns the previous value ($null if none) and whether the file changed.
function Set-CargoTargetDir([string]$ConfigPath, [string]$NewTargetDir) {
    $text = if (Test-Path -LiteralPath $ConfigPath) { [IO.File]::ReadAllText($ConfigPath) } else { "" }
    $nl = if ($text -match "`r`n") { "`r`n" } else { "`n" }
    $line = "target-dir = `"$NewTargetDir`""
    $m = [regex]::Match($text, '(?m)^[ \t]*target-dir[ \t]*=[ \t]*(["''])(.*?)\1[ \t]*(?=\r?$)')
    $old = $null
    if ($m.Success) {
        $old = $m.Groups[2].Value
        if ((Get-NormalizedPath $old) -eq (Get-NormalizedPath $NewTargetDir)) {
            return [pscustomobject]@{ Old = $old; Changed = $false }
        }
        $text = $text.Substring(0, $m.Index) + $line + $text.Substring($m.Index + $m.Length)
    }
    else {
        $text = Add-TomlLine $text "build" "# Build output outside OneDrive (see git_dirs_NEVER_TOUCH\README.md)$nl$line" $nl
    }
    New-Item -ItemType Directory -Path (Split-Path $ConfigPath) -Force | Out-Null
    # UTF-8 without BOM
    [IO.File]::WriteAllText($ConfigPath, $text)
    return [pscustomobject]@{ Old = $old; Changed = $true }
}

# ============================================================================
# PATHS AND STATE
# ============================================================================

$ProjectPath = (Resolve-Path -LiteralPath $Path).Path
$OneDriveBase = if ($env:OneDrive) { $env:OneDrive } else { Join-Path $env:USERPROFILE "OneDrive" }
$RustRoot = Join-Path $OneDriveBase "Documents\Programmation\rust"
if (-not $ProjectPath.StartsWith($RustRoot.TrimEnd('\') + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "The project must be inside $RustRoot (got $ProjectPath)."
}

$RelPath = Get-RelativePath $RustRoot $ProjectPath
$NeverTouchRoot = Join-Path $env:USERPROFILE "git_dirs_NEVER_TOUCH"
$NeverTouchRust = Join-Path $NeverTouchRoot "rust"
$TargetBase = Join-Path $NeverTouchRust $RelPath
$TargetGitDir = Join-Path $TargetBase ".git"
$OldBuildsRoot = Join-Path $env:USERPROFILE "rust_builds"
$BackupDir = Join-Path $NeverTouchRoot "_migration_backups"

# TOML value (forward slashes) of the target dir for a folder of the project tree
function Get-NewTargetDir([string]$Dir) {
    $rel = Get-RelativePath $RustRoot $Dir
    return Get-NormalizedPath (Join-Path (Join-Path $NeverTouchRust $rel) "target")
}

$GitPath = Join-Path $ProjectPath ".git"
$GitItem = Get-Item -LiteralPath $GitPath -Force -ErrorAction SilentlyContinue
$GitState = if (-not $GitItem) { "none" } elseif ($GitItem.PSIsContainer) { "folder" } else { "file" }
$HasCargoToml = Test-Path -LiteralPath (Join-Path $ProjectPath "Cargo.toml")
$RootConfig = Join-Path $ProjectPath ".cargo\config.toml"

Write-Host "Project : $ProjectPath" -ForegroundColor White
Write-Host "Target  : $TargetBase" -ForegroundColor White
Write-Host "Git     : $GitState    Cargo.toml: $HasCargoToml    DryRun: $DryRun" -ForegroundColor White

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
    if (Get-Process rust-analyzer -ErrorAction SilentlyContinue) {
        Write-Warn "rust-analyzer is running (VS Code open?). Close VS Code on this project: it may lock .git or rebuild target/."
    }

    Write-Info "Scanning the project tree (target/ and .git/ are not entered)..."
    $items = Find-ProjectItems $ProjectPath
    $targets = @($items | Where-Object Kind -eq "target")
    $configs = @($items | Where-Object Kind -eq "config")
    $nestedGits = @($items | Where-Object { $_.Kind -eq "git" -and $_.Path -ne $GitPath })

    foreach ($g in $nestedGits) {
        Write-Warn "Nested repository NOT handled here, migrate it separately: $(Get-RelativePath $RustRoot $g.Dir)"
    }

    $HasCommits = $false
    if ($GitState -eq "folder") {
        if (Test-Path -LiteralPath $TargetGitDir) {
            throw "'$TargetGitDir' already exists. Nothing was changed."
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
        Write-Info "No git repository at the project root: git steps skipped."
    }

    # Cargo configs to update: the root one (always) + nested ones that set target-dir
    $configPlan = [System.Collections.Generic.List[object]]::new()
    $configPlan.Add([pscustomobject]@{ Path = $RootConfig; Dir = $ProjectPath })
    foreach ($c in $configs) {
        if ($c.Path -eq $RootConfig) { continue }
        if ([IO.File]::ReadAllText($c.Path) -match '(?m)^[ \t]*target-dir[ \t]*=') {
            $configPlan.Add([pscustomobject]@{ Path = $c.Path; Dir = $c.Dir })
        }
    }

    if ($DryRun) {
        Write-Step "DRY RUN: what would be done"
        if ($GitState -eq "folder" -and $HasCommits) { Write-Info "2. Bundle all refs into $BackupDir" }
        foreach ($t in $targets) {
            $rel = Get-RelativePath $ProjectPath $t.Path
            if (Test-CargoTargetDir $t.Path) { Write-Info "3. Delete cargo output folder $rel" }
            else { Write-Info "3. KEEP $rel (neither cargo output nor rust-analyzer logs: check by hand)" }
        }
        if ($GitState -eq "folder") { Write-Info "4. Quit OneDrive, move .git to $TargetGitDir, write the .git file, restart OneDrive" }
        foreach ($c in $configPlan) {
            $exists = if (Test-Path -LiteralPath $c.Path) { "update" } else { "create" }
            Write-Info "5. $exists $(Get-RelativePath $ProjectPath $c.Path): target-dir = $(Get-NewTargetDir $c.Dir)"
            if ($exists -eq "update") {
                $m = [regex]::Match([IO.File]::ReadAllText($c.Path), '(?m)^[ \t]*target-dir[ \t]*=[ \t]*(["''])(.*?)\1')
                if ($m.Success) {
                    $oldWin = $m.Groups[2].Value -replace '/', '\'
                    if ($oldWin.StartsWith($OldBuildsRoot + '\', [System.StringComparison]::OrdinalIgnoreCase) -and (Test-Path -LiteralPath $oldWin)) {
                        Write-Info "   and delete the old build output $oldWin"
                    }
                }
            }
        }
        if ($HasCargoToml) { Write-Info "6. cargo metadata must report the new target dir$(if ($Build) { ', then cargo build' })" }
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
        $bundleName = "rust_{0}-{1}.bundle" -f ($RelPath -replace '[\\/]', '__'), (Get-Date -Format "yyyyMMdd-HHmmss")
        $Bundle = Join-Path $BackupDir $bundleName
        Invoke-Native { git bundle create "$Bundle" --all }
        Invoke-Native { git bundle verify --quiet "$Bundle" }
        Write-Ok "Bundle: $Bundle"
    }
    else {
        Write-Info "Nothing to bundle."
    }

    # ========================================================================
    # 3. DELETE CARGO OUTPUT INSIDE THE PROJECT
    # ========================================================================

    Write-Step "3/7 Removing target/ folders from the project"

    if ($targets.Count -eq 0) { Write-Info "None found." }
    foreach ($t in $targets) {
        $rel = Get-RelativePath $ProjectPath $t.Path
        if (Test-CargoTargetDir $t.Path) {
            Remove-Item -LiteralPath $t.Path -Recurse -Force
            Write-Ok "Deleted $rel"
        }
        else {
            Write-Warn "Kept $rel (neither cargo output nor rust-analyzer logs: check by hand)"
        }
    }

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
    # 5. CARGO CONFIG (target-dir)
    # ========================================================================

    Write-Step "5/7 Cargo target-dir"

    foreach ($c in $configPlan) {
        $newDir = Get-NewTargetDir $c.Dir
        $rel = Get-RelativePath $ProjectPath $c.Path
        $result = Set-CargoTargetDir $c.Path $newDir
        if ($result.Changed) { Write-Ok "$rel : target-dir = $newDir" }
        else { Write-Info "$rel already points to $newDir" }

        # Old build output under rust_builds: throwaway, delete it
        if ($result.Changed -and $result.Old) {
            $oldWin = $result.Old -replace '/', '\'
            if ($oldWin.StartsWith($OldBuildsRoot + '\', [System.StringComparison]::OrdinalIgnoreCase) -and (Test-Path -LiteralPath $oldWin)) {
                Remove-Item -LiteralPath $oldWin -Recurse -Force
                Write-Ok "Deleted old build output $oldWin"
            }
        }
    }

    # ========================================================================
    # 6. VERIFICATION WITH CARGO
    # ========================================================================

    Write-Step "6/7 Cargo check"

    if ($HasCargoToml) {
        $expected = Get-NewTargetDir $ProjectPath
        $meta = cargo metadata --format-version 1 --no-deps --offline | ConvertFrom-Json
        if ($LASTEXITCODE -ne 0) { throw "cargo metadata failed" }
        if ((Get-NormalizedPath $meta.target_directory) -eq $expected) {
            Write-Ok "cargo uses $($meta.target_directory)"
        }
        else {
            Write-Warn "cargo reports '$($meta.target_directory)', expected '$expected' (another config overrides it?)"
        }

        if ($Build) {
            Write-Info "cargo build..."
            Invoke-Native { cargo build }
            if (Test-Path -LiteralPath (Join-Path $ProjectPath "target")) {
                Write-Warn "target/ was recreated inside the project"
            }
            else {
                Write-Ok "Build OK, no target/ in the project"
            }
        }
    }
    else {
        Write-Info "No Cargo.toml at the project root: check sub-crates by hand (cargo metadata in their folder)."
    }

    # ========================================================================
    # 7. SUMMARY
    # ========================================================================

    Write-Step "7/7 Verification"

    if (Test-Path -LiteralPath (Join-Path $ProjectPath "target")) {
        Write-Warn "A target/ folder is still in the project (OneDrive)"
    }
    if (Test-Path -LiteralPath $TargetBase) {
        Write-Info "Outside OneDrive ($TargetBase):"
        Get-ChildItem -LiteralPath $TargetBase -Force | ForEach-Object { Write-Info "  $($_.Name)" }
    }
    if ($GitState -ne "none") {
        Write-Info "Last commit: $(git log -1 --oneline)"
    }
    if ($nestedGits.Count -gt 0) {
        Write-Warn "$($nestedGits.Count) nested repository(ies) still in OneDrive (see step 1)"
    }
}
finally {
    Start-OneDriveIfStopped
    Pop-Location
}

Write-Host "`nMigration done." -ForegroundColor Green
if ($Bundle) { Write-Host "Backup bundle: $Bundle" -ForegroundColor White }
Write-Host "Next: commit the .cargo\config.toml change, open VS Code, cargo build/run/test," -ForegroundColor White
Write-Host "then check on onedrive.live.com that no target/ is left online and .git is a small file." -ForegroundColor White
