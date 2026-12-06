<#
.SYNOPSIS
    Build the static version of a reveal-md slide deck into ./docs.

.EXAMPLE
    ./build-slides.ps1 slides        # builds slides.md
    ./build-slides.ps1 slides.md     # same thing
#>
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Name
)

$ErrorActionPreference = 'Stop'

# Work next to this script, wherever it is called from
Push-Location $PSScriptRoot
try {
    $md = if ($Name.EndsWith('.md')) { $Name } else { "$Name.md" }
    if (-not (Test-Path -Path $md)) {
        throw "File not found: $PSScriptRoot\$md"
    }
    if (-not (Get-Command reveal-md -ErrorAction SilentlyContinue)) {
        throw "reveal-md not found. Install it with: npm install -g reveal-md"
    }

    if (Test-Path -Path './docs') {
        Remove-Item -Recurse -Force './docs'
    }

    reveal-md $md --static docs
    if ($LASTEXITCODE -ne 0) {
        throw "reveal-md failed (exit code $LASTEXITCODE)"
    }

    # reveal-md does not copy the files used by HTML tags in the .md:
    # - <link rel="stylesheet" href="css/custom.css">
    # - <img src="./assets/img.webp">
    # The online page lives in ./docs, so it looks for ./docs/css/...
    # and ./docs/assets/... Copy both folders ourselves.
    # (Do not declare the CSS in reveal-md.json: reveal-md would put it
    # in ./docs/_assets/, a folder Jekyll ignores, hence a 404 online.)
    foreach ($dir in 'css', 'assets') {
        if (Test-Path -Path $dir) {
            New-Item -ItemType Directory -Force -Path "docs/$dir" | Out-Null
            Copy-Item -Recurse -Force -Path "$dir/*" -Destination "docs/$dir"
        }
    }

    Write-Host "Done: ./docs/$([IO.Path]::GetFileNameWithoutExtension($md)).html"
}
finally {
    Pop-Location
}
