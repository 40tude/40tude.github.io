if (Test-Path -Path './docs') {
    Remove-Item -Recurse -Force './docs'
}

# The custom CSS is declared in reveal-md.json: reveal-md copies it
# into ./docs/_assets/css/ and links it, no need to copy ./css.
reveal-md rust_code_snippets.md --static docs

# reveal-md copies only the images referenced with the Markdown syntax
# ![alt](./assets/img.webp). Images in HTML tags (<img src="./assets/...">)
# are not copied, so copy the whole assets folder ourselves.
# The online page lives in ./docs and looks for ./docs/assets/...
Copy-Item -Recurse -Force assets docs
