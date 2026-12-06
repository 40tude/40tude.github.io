if (Test-Path -Path './docs') {
    Remove-Item -Recurse -Force './docs'
}

reveal-md rust_code_snippets.md --static docs

# reveal-md copies only the images referenced with the Markdown syntax
# ![alt](./assets/img.webp). Images in HTML tags (<img src="./assets/...">)
# are not copied, so copy the whole assets folder ourselves.
# The online page lives in ./docs and looks for ./docs/assets/...
Copy-Item -Recurse -Force css docs
Copy-Item -Recurse -Force assets docs
