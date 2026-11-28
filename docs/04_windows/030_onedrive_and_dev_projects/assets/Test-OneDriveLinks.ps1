# Downloaded from https://www.40tude.fr (OneDrive and Dev Projects). Adapt the paths to your setup.
<#
.SYNOPSIS
    Check whether OneDrive uploads the content of a junction and of a symlink.

.DESCRIPTION
    Creates, inside OneDrive, a junction and a directory symlink pointing to two
    folders OUTSIDE OneDrive, then forces OneDrive to rescan (quit + restart).
    The decisive check is on onedrive.live.com, a few minutes later:
        Documents\Tmp\test_links\via_junction   -> content uploaded?
        Documents\Tmp\test_links\via_symlink    -> content uploaded?

    Run it again with -Cleanup to remove everything (links first, targets after).
#>
param ([switch]$Cleanup)

$ErrorActionPreference = "Stop"

$testDir = Join-Path $env:OneDrive "Documents\Tmp\test_links"
$targetBase = Join-Path $env:USERPROFILE "onedrive_link_test_targets"
$links = @{
    via_junction = @{ Type = "Junction"; Target = Join-Path $targetBase "junction_target" }
    via_symlink  = @{ Type = "SymbolicLink"; Target = Join-Path $targetBase "symlink_target" }
}

function Remove-LinkOnly([string]$Path) {
    # Deletes the link itself, never the target content (safe on PS 5 and 7)
    $item = Get-Item $Path -Force
    $item.Attributes = $item.Attributes -band (-bnot [IO.FileAttributes]::ReadOnly)
    [IO.Directory]::Delete($item.FullName, $false)
}

if ($Cleanup) {
    foreach ($name in $links.Keys) {
        $link = Join-Path $testDir $name
        if (Test-Path $link) { Remove-LinkOnly $link; Write-Host "Removed link: $link" }
    }
    Remove-Item $testDir -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item $targetBase -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "Cleanup done" -ForegroundColor Green
    return
}

New-Item -ItemType Directory -Path $testDir -Force | Out-Null

foreach ($name in $links.Keys) {
    $spec = $links[$name]
    $link = Join-Path $testDir $name
    New-Item -ItemType Directory -Path $spec.Target -Force | Out-Null
    Set-Content -Path (Join-Path $spec.Target "before_link.txt") -Value "Created before the link at $(Get-Date)"
    if (Test-Path $link) { Remove-LinkOnly $link }
    New-Item -ItemType $spec.Type -Path $link -Target $spec.Target | Out-Null
    # File added after the link exists: the case of a .venv or cache filled later
    Set-Content -Path (Join-Path $spec.Target "after_link.txt") -Value "Created after the link at $(Get-Date)"
}

Write-Host "`n=== Links ===" -ForegroundColor Cyan
Get-ChildItem $testDir -Force | Select-Object Name, LinkType, Target | Format-Table -AutoSize

# Force a full rescan: OneDrive gets no change notifications from link targets,
# so files may only be picked up when it restarts and walks the tree.
$oneDriveExe = (Get-Process OneDrive -ErrorAction SilentlyContinue | Select-Object -First 1).Path
if (-not $oneDriveExe) { $oneDriveExe = "C:\Program Files\Microsoft OneDrive\OneDrive.exe" }
Write-Host "Restarting OneDrive to force a rescan..." -ForegroundColor Cyan
& $oneDriveExe /shutdown
Start-Sleep -Seconds 5
Start-Process $oneDriveExe

Write-Host "`nWait 3-5 minutes, then check onedrive.live.com:" -ForegroundColor Yellow
Write-Host "  Documents > Tmp > test_links > via_junction  and  via_symlink" -ForegroundColor Yellow
Write-Host "  before_link.txt / after_link.txt present online = OneDrive follows that link type" -ForegroundColor Yellow
Write-Host "`nThen clean up with:  .\Test-OneDriveLinks.ps1 -Cleanup" -ForegroundColor Gray
