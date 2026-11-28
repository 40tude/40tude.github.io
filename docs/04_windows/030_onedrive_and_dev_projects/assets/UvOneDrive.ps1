# Downloaded from https://www.40tude.fr (OneDrive and Dev Projects). Adapt the paths to your setup.
<#
.SYNOPSIS
    uv wrapper that keeps the .venv of OneDrive projects outside OneDrive.

.DESCRIPTION
    OneDrive uploads the content of symlinks AND junctions (tested 2026-11-28),
    so a .venv link does not keep a virtual environment out of the cloud.
    uv has no pyproject.toml setting for the venv location, only the
    UV_PROJECT_ENVIRONMENT environment variable, and one fixed value would make
    all projects share (and overwrite) the same venv.

    This file defines a "uv" function that, for each call:
      1. finds the project root (first folder containing pyproject.toml,
         walking up from the current directory),
      2. if that root is inside OneDrive, sets UV_PROJECT_ENVIRONMENT to
             %USERPROFILE%\git_dirs_NEVER_TOUCH\python\<project folder name>\.venv
      3. runs the real uv.exe with the same arguments,
      4. restores UV_PROJECT_ENVIRONMENT to its previous value.
    Projects outside OneDrive are not affected.

    INSTALL (once): load this file from your PowerShell profile
        Add-Content -Path $PROFILE -Value '. "$env:OneDrive\Documents\Programmation\python\UvOneDrive.ps1"'
    Then open a new terminal and check:
        Get-Command uv            # CommandType must be "Function"
        Get-UvOneDriveEnvPath     # inside a project: the venv path outside OneDrive

    LIMITS
    - Only calls typed in PowerShell go through this function. Anything that
      runs uv.exe directly (a bash shell, some VS Code tasks, other tools) does
      not, and uv then creates a .venv INSIDE the project (in OneDrive).
      If that happens: delete that .venv folder.
    - "uv --directory <dir>" / "uv --project <dir>" are not inspected: the
      project is always found from the current directory.
#>

function Get-UvOneDriveEnvPath {
    # Returns the venv path outside OneDrive for the project containing
    # $StartDir, or $null when there is no project or it is not in OneDrive.
    param ([string]$StartDir = (Get-Location -PSProvider FileSystem).Path)

    if (-not $env:OneDrive) { return $null }

    # Walk up to the first folder that holds a pyproject.toml
    $dir = $StartDir
    while ($dir) {
        if (Test-Path -LiteralPath (Join-Path $dir 'pyproject.toml')) { break }
        $dir = Split-Path $dir -Parent
    }
    if (-not $dir) { return $null }

    $oneDriveRoot = $env:OneDrive.TrimEnd('\') + '\'
    if (-not $dir.StartsWith($oneDriveRoot, [System.StringComparison]::OrdinalIgnoreCase)) { return $null }

    $leaf = Split-Path $dir -Leaf
    return Join-Path $env:USERPROFILE "git_dirs_NEVER_TOUCH\python\$leaf\.venv"
}

function uv {
    $venv = Get-UvOneDriveEnvPath
    $previous = $env:UV_PROJECT_ENVIRONMENT
    try {
        if ($venv) { $env:UV_PROJECT_ENVIRONMENT = $venv }
        # $LASTEXITCODE of uv.exe is left as is for the caller
        uv.exe @args
    }
    finally {
        # Assigning $null removes the variable, which is what we want if it was unset
        $env:UV_PROJECT_ENVIRONMENT = $previous
    }
}
