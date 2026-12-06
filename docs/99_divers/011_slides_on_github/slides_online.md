---
layout: default
lang: en-US
title: "Publish Slides On GitHub with revealjs"
description: "Write slides in Markdown, turn them into a Reveal.js deck with reveal-md, and publish them on GitHub Pages. Step by step, from Node.js to the static export."
image: docs/99_divers/011_slides_on_github/assets/img_00.webp
parent: "Divers"
#math: mathjax
date:               2025-03-27 19:00:00
last_modified_date: 2026-12-06 22:33:56
---

# Publish Slides On GitHub with revealjs

<div align="center">
<img src="./assets/img_99.webp" alt="The reveal.js logo, a yellow and pink slide shape next to the words reveal js" width="900"/>
</div>


## 1. Install Node.js & Check
In an Admin terminal

```powershell
choco install nodejs-lts -y
```

<div align="center">
<img src="./assets/img_00.webp" alt="PowerShell running choco install nodejs-lts -y, which installs nodejs-lts 22.14.0" width="900" loading="lazy"/>
</div>



```powershell
refreshenv
node -v
npm -v

```
<div align="center">
<img src="./assets/img_01.webp" alt="After refreshenv, node -v prints v22.14.0 and npm -v prints 10.9.2" width="900" loading="lazy"/>
</div>

Close the terminal


## 2. Install reveal-md
* Open a terminal (no need to be Admin)
* Install ``reveal-md`` tool globally. It converts a Markdown file into a Reveal.js presentation.

```powershell
npm install -g reveal-md
```

<div align="center">
<img src="./assets/img_02.webp" alt="npm install -g reveal-md adds 449 packages, with a notice that npm 11.2.0 is available" width="900" loading="lazy"/>
</div>

If one day you need to update : `npm i -g reveal-md`







## 3. Create slides

~~~markdown
# Welcome !

---

## Slide II

This is a **Reveal.js** presentation written in Markdown.

---

## Code !

```python
def hello():
    print("Bonjour Pr Falken")
```
~~~





## 4. Local Check

Let's run the slides in a local server

```powershell
reveal-md slide_deck.md
```


<div align="center">
<img src="./assets/img_03.webp" alt="VS Code with slide_deck.md and a terminal where reveal-md serves the slides at localhost:1948" width="900" loading="lazy"/>
</div>

**TADAA !**

<div align="center">
<img src="./assets/img_04.webp" alt="Browser showing the third slide, CODE !, with a Python hello function printing Bonjour Pr Falken" width="900" loading="lazy"/>
</div>

While editing, add ``--watch``: the browser reloads the slides every time the Markdown file is saved.

```powershell
reveal-md slide_deck.md --watch
```




## Push the slides to GitHub

### Set up directories.

In my case I want to extend [40tude.fr](https://www.40tude.fr/) with some presentations. The web site is already hosted on GitHub. It is based on Jekyll and a ``Just The Docs`` theme. Everything works fine and I don't want to break anything !

As you can see below, I added a `slides` directory, with one directory per presentation. Each presentation directory holds the Markdown file of the slides, a ``css/`` directory for the custom styles, an ``assets/`` directory for the images, a ``build-slides.ps1`` script and a ``./docs`` sub-directory. The latter contains the static export of the slides, including an ``index.html`` file. More info about ``./docs`` in the next paragraph.

<div align="center">
<img src="./assets/img_06.webp" alt="VS Code Explorer showing slides/presentation_1 with assets, css, docs, build-slides.ps1 and slides_01.md; docs holds assets, css, dist, plugin, favicon.ico, index.html and slides_01.html" loading="lazy"/>
</div>

A presentation directory does not have to live under ``slides/``. When slides go with an article, I put them right next to it, for example in ``docs/03_maths/022_interets_composes/slides/``. Everything works the same way, since all the paths are relative.



### Generate the content of the ./docs directory

Open a terminal where the markdown of the slides presentation is. According to the previous screen capture, I open a terminal in ``../slides/presentation_1``. This can and should be done within VSCode.

Then issue the following command.

```powershell
reveal-md .\slides_01.md --static docs
```

<div align="center">
<img src="./assets/img_05.webp" alt="Terminal running reveal-md slides_01.md --static docs, which writes the static site into docs" width="900" loading="lazy"/>
</div>

This creates a local ``./docs`` directory which contains what needs to be committed to GitHub.

If the slides only contain text and code, it is just a matter of commit/push to GitHub. If they use images or a custom style sheet, read the next section first: ``reveal-md`` does not copy everything, and I use a small ``build-slides.ps1`` script instead of the command above.



### Images: local path vs online path
{: .no_toc }

There is a trap with images. In ``slides_01.md`` I insert images with an HTML tag, because it lets me set the width:

```html
<img src="./assets/img_01.webp" alt="The C++ logo" width="225" loading="lazy"/>
```

The path ``./assets/img_01.webp`` is **relative**: the browser resolves it from the directory of the page that displays it. And the page is not in the same directory locally and online.

**Locally, everything works.** Here is the source directory of the presentation, the one I work in:

```text
slides/presentation_1/
    assets/
        img_01.webp            <- the image used by the slides
    css/
        custom.css             <- my custom styles
    build-slides.ps1           <- builds ./docs (see below)
    slides_01.md               <- the slides, with <link href="css/custom.css">
                                  and <img src="./assets/img_01.webp">
```

There is no ``./docs`` directory involved. ``reveal-md .\slides_01.md`` serves ``presentation_1/`` and the page lives there, so ``./assets/img_01.webp`` points to ``presentation_1/assets/img_01.webp``. The file exists, the image shows up.

**Online, the image was missing.** GitHub Pages does not serve ``slides_01.md``, it serves the static export in ``./docs``. Here is that directory once the export is done:

```text
slides/presentation_1/docs/
    assets/
        img_01.webp            <- copied by build-slides.ps1, NOT by reveal-md
    css/
        custom.css             <- copied by build-slides.ps1, NOT by reveal-md
        highlight/
            base16/
                zenburn.css    <- code highlighting theme, provided by reveal-md
    dist/                      <- reveal.js itself
    plugin/                    <- reveal.js plugins
    favicon.ico
    index.html                 <- same content as slides_01.html
    slides_01.html             <- the page, still with the same <link> and <img>
```

The page is now ``presentation_1/docs/slides_01.html``, so the same relative path points to ``presentation_1/docs/assets/img_01.webp``. The catch is that ``reveal-md --static`` only copies the images referenced with the Markdown syntax ``![alt](./assets/img_01.webp)``. It does not look inside HTML tags. Without help, ``docs/assets/`` does not exist: the image is on GitHub, just not where the page looks for it. The same goes for the style sheet, loaded with an HTML ``<link>`` tag at the top of ``slides_01.md``: without help, ``docs/css/custom.css`` does not exist.

We have two solutions:
1. Use the Markdown syntax ``![alt](./assets/img_01.webp)``. ``reveal-md`` then copies the image into ``./docs/assets/``. Simple, but setting the width is less direct than with an HTML tag.
1. Keep the HTML tags and copy the ``assets`` and ``css`` directories ourselves, right after the export.

I chose the second option, with a small ``build-slides.ps1`` script next to the Markdown file of the slides. It takes the name of the Markdown file as a parameter, with or without the ``.md`` extension:

```powershell
./build-slides.ps1 slides_01
```

Here it is:

```powershell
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
```

One last trap, the one I fell into. ``reveal-md`` can also load the style sheet for us: declare it in a ``reveal-md.json`` file (``{ "css": "css/custom.css" }``) and it copies it into ``./docs/_assets/css/``. Locally, it works perfectly. Online, the style sheet returns a 404. The reason: **Jekyll ignores every directory whose name starts with an underscore**, so ``_assets/`` is never published. Since the slides live inside a Jekyll site, I stick to the ``<link>`` tag and the copy made by ``build-slides.ps1``. The ``docs/css/`` directory then holds both our ``custom.css`` and the highlighting theme provided by ``reveal-md``.

From now on, I no longer call ``reveal-md --static`` directly. I run ``./build-slides.ps1 slides_01``, check that ``./docs/assets/`` and ``./docs/css/custom.css`` are there, then commit/push the ``./docs`` directory.

## Testing

### Test the static export locally
{: .no_toc }

Before pushing, test the content of ``./docs`` the way GitHub Pages will serve it. ``reveal-md slides_01.md`` is not enough: it serves the source directory, so it hides the path problems described above. Instead, serve the ``./docs`` directory alone:

```powershell
./build-slides.ps1 slides_01
uv run python -m http.server 8000 -d docs
```

Then open ``http://localhost:8000/slides_01.html``. If an image or a style is missing here, it will be missing online too. Any static web server will do, I use the one that comes with Python.

### Test online
{: .no_toc }

The 2 links below help me to test the links and the organization of the directories.
* [Slidedeck 1]({%link slides/presentation_1/docs/slides_01.html%}){:target="_blank"}
* [Slidedeck 2]({%link slides/presentation_2/docs/slides_02.html%}){:target="_blank"}



## Mobile: code in black and white

On my phone, the first version of the slides had a strange behavior. In portrait mode, everything was fine. As soon as I rotated the phone to landscape, the code of the slides lost its colors and showed up in black and white. Rotating back to portrait did not help: the code stayed in black and white.

The culprit is the **scroll view** introduced in reveal.js 5. When the presentation is narrower than 435 pixels (a phone in portrait mode), reveal.js no longer shows one slide at a time: the slides are stacked and we scroll through them vertically. To switch back to the normal view later, reveal.js saves a copy of the HTML of the slides when it activates the scroll view.

The problem is the timing. This copy is made **before** ``reveal-md`` colors the code, so the copy is in black and white. Here is what happens on the phone:
1. The page opens in portrait mode, the scroll view is activated and the black and white copy is saved. Then the code is colored. Everything looks fine.
1. In landscape mode, the scroll view is deactivated and reveal.js restores the saved copy: the colors are gone.
1. Back in portrait mode, the scroll view saves a new copy... of the black and white version.

The fix is to disable the scroll view. With ``reveal-md``, the options of reveal.js go in a ``reveal.json`` file, next to the Markdown file of the slides:

```json
{
    "scrollActivationWidth": null
}
```

``reveal-md`` injects these options directly in the HTML page, both locally and in the static export. Nothing is copied into ``_assets/``, so the Jekyll trap described above does not apply here. Do not forget to run ``./build-slides.ps1`` again.

The trade-off: in portrait mode, there is no vertical scrolling anymore. Each slide is displayed in full, just smaller, and we swipe to move from one slide to the next. In practice, I prefer it this way: the behavior is the same in portrait and landscape mode, and the code keeps its colors.

The source directory of a presentation now looks like this:

```text
slides/presentation_1/
    assets/
    css/
        custom.css
    docs/
    build-slides.ps1
    reveal.json                <- options of reveal.js
    slides_01.md
```



## Notes
1. Works like a charm on cell phone.
    * Portrait and landscape modes behave the same way (see above), but landscape mode makes the slides bigger.
    * Swipe up or down or tap at the top of the screen to close the tab of the browser (not always obvious)
1. I didn't find out yet an easy way to leave the slides and come back to the page where the link to the presentation was.
1. [revealjs](https://revealjs.com/) web site for much more info

