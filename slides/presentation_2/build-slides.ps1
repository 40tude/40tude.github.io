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

    # Mermaid diagrams: the page loads ./mermaid/dist/mermaid.min.js but
    # reveal-md --static never copies it. Copy it from the reveal-md install,
    # only when the page uses it ("mermaid": false in reveal-md.json removes it).
    $html = Join-Path 'docs' ([IO.Path]::ChangeExtension($md, '.html'))
    if (Select-String -Path $html -Pattern 'mermaid/dist/mermaid.min.js' -SimpleMatch -Quiet) {
        $npmRoot = (npm root -g).Trim()
        $candidates = @(
            (Join-Path $npmRoot 'reveal-md/node_modules/mermaid/dist/mermaid.min.js'),
            (Join-Path $npmRoot 'mermaid/dist/mermaid.min.js')
        )
        $src = $candidates | Where-Object { Test-Path -Path $_ } | Select-Object -First 1
        if (-not $src) {
            throw "mermaid.min.js not found under $npmRoot"
        }
        New-Item -ItemType Directory -Force -Path 'docs/mermaid/dist' | Out-Null
        Copy-Item -Force -Path $src -Destination 'docs/mermaid/dist'

        # reveal-md 6.1.2 only renders diagrams found in vertical slides
        # ('.stack.present>.present'). Target the current slide, whatever it is.
        $old = "'.stack.present>.present pre code.mermaid'"
        $new = "'.slides section.present:not(.stack) pre code.mermaid'"
        foreach ($page in Get-ChildItem -Path 'docs' -Filter '*.html') {
            $content = [IO.File]::ReadAllText($page.FullName)
            if ($content.Contains($old)) {
                [IO.File]::WriteAllText($page.FullName, $content.Replace($old, $new))
            }
        }
    }

    Write-Host "Done: ./docs/$([IO.Path]::GetFileNameWithoutExtension($md)).html"
}
finally {
    Pop-Location
}
