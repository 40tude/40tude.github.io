---
layout: default
lang: en-US
title: "Publish Slides On GitHub with revealjs"
description: "Write slides in Markdown, turn them into a Reveal.js deck with reveal-md, and publish them on GitHub Pages. Step by step, from Node.js to the static export."
image: docs/99_divers/011_slides_on_github/assets/img_00.webp
parent: "Divers"
#math: mathjax
date:               2025-03-27 19:00:00
last_modified_date: 2026-12-07 08:16:22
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

If one day you need to update it: `npm i -g reveal-md`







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

### Set up directories

In my case I want to extend [40tude.fr](https://www.40tude.fr/) with some presentations. The web site is already hosted on GitHub. It is based on Jekyll and a ``Just The Docs`` theme. Everything works fine and I don't want to break anything!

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
```

The last part of the script, about Mermaid, is explained further down, in the section dedicated to Mermaid diagrams.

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


### Example online
{: .no_toc }

* [Slides about compound interest (FR)]({%link docs/03_maths/022_interets_composes/slides/docs/slides.html%}){:target="_blank"}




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
    reveal-md.json             <- options of reveal-md (see next section)
    reveal.json                <- options of reveal.js
    slides_01.md
```



## Mermaid diagrams

### The 404 on mermaid.min.js
{: .no_toc }

In the console of the browser, every presentation showed a 404 error on ``./mermaid/dist/mermaid.min.js``, followed by a ``mermaid is not defined`` error. ``reveal-md`` adds this script to every page, in order to draw [Mermaid](https://mermaid.js.org/){:target="_blank"} diagrams. Locally, its server provides the file. With ``--static``, at least with version 6.1.2 of ``reveal-md``, the file is never copied into ``./docs``.

Two cases: either the slides do not use Mermaid, or they do.

### Slides without diagrams: disable Mermaid
{: .no_toc }

This is the case of ``presentation_1``. There is no diagram, so I simply disable Mermaid. Unlike ``reveal.json`` (options of reveal.js), ``reveal-md.json`` holds the options of ``reveal-md`` itself:

```json
{
    "title": "Reveal.js demo: presentation 1",
    "mermaid": false
}
```

Then run ``./build-slides.ps1`` again: the Mermaid script is gone from the page and so are the errors.

While we are in this file, the ``title`` option sets the title shown in the browser tab, which otherwise reads "reveal-md" for every presentation. ``reveal-md`` also accepts it in a YAML front matter at the top of the ``.md`` file, but inside a Jekyll site this is a bad idea: a ``.md`` file that starts with ``---`` is turned into a page of the site by Jekyll, instead of being left alone as a plain file.

### Slides with diagrams: the presentation_2 example
{: .no_toc }

Now let's imagine we want to show diagrams in ``presentation_2``. Typically, a flowchart on a regular slide and a sequence diagram on a vertical slide (``----`` is the vertical separator of ``reveal-md``):

~~~markdown
## Mermaid

```mermaid
flowchart LR
    A[slides_02.md] -->|build-slides.ps1| B[docs/]
    B -->|git push| C[GitHub Pages]
    C --> D((Browser))
```

----

## Mermaid (vertical slide)

```mermaid
sequenceDiagram
    Falken->>WOPR: Shall we play a game?
    WOPR-->>Falken: How about Global Thermonuclear War?
```
~~~

Locally, with ``reveal-md slides_02.md``, the diagrams show up. Online, it is another story. Three things are needed to get them right.

**1. Enable Mermaid, with a dark theme.** In ``reveal-md.json``, instead of ``false``, the ``mermaid`` option receives the configuration of Mermaid. The default theme draws dark arrows, almost invisible on the black background of the slides. The ``dark`` theme fixes that:

```json
{
    "mermaid": {
        "theme": "dark"
    }
}
```

**2. Copy mermaid.min.js into ./docs.** Since ``--static`` does not do it, ``build-slides.ps1`` does. The file comes with ``reveal-md``: the script finds it in the global npm directory (``npm root -g``) and copies it into ``./docs/mermaid/dist/``. It only does so when the generated page loads Mermaid, so the presentations with ``"mermaid": false`` are not affected. Be aware that the file weighs about 3.3 MB, and that it is committed with every presentation that uses Mermaid.

**3. Work around a bug of reveal-md.** Once the file was copied, both diagrams of ``presentation_2`` showed up. But during my tests, a diagram on a regular slide, with no vertical slide below it, showed the raw Mermaid code instead of the diagram. In the page generated by ``reveal-md`` 6.1.2, the script that draws the diagrams only looks for them in ``.stack.present>.present``, that is, in the current slide *of a vertical stack*. In ``presentation_2``, the first Mermaid slide is followed by a vertical slide, so it is part of a stack and it works. By luck. But a diagram on a regular slide, with no vertical slide below it, is never drawn. In the generated HTML, ``build-slides.ps1`` replaces this selector with ``.slides section.present:not(.stack)``, which targets the current slide, whatever it is.

Here is the Mermaid part of ``build-slides.ps1``:

```powershell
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
```

After ``./build-slides.ps1 slides_02``, the ``./docs`` directory of ``presentation_2`` gets one more sub-directory:

```text
slides/presentation_2/docs/
    css/
    dist/
    mermaid/
        dist/
            mermaid.min.js     <- copied by build-slides.ps1
    plugin/
    index.html
    slides_02.html
```

Then, as usual, test the static export locally with ``uv run python -m http.server 8000 -d docs`` and go through the slides. Both diagrams must show up, on the regular slide and on the vertical one.

One last remark: the selector fix only applies to the static export. With ``reveal-md slides_02.md --watch``, a diagram on a regular slide without vertical slides may still show up as raw code. This is not a problem of the slides: the final check is the one made on ``./docs``.



## Notes
1. Works like a charm on cell phone.
    * Portrait and landscape modes behave the same way (see above), but landscape mode makes the slides bigger.
    * Swipe up or down or tap at the top of the screen to close the tab of the browser (not always obvious)
1. I haven't found an easy way yet to leave the slides and come back to the page where the link to the presentation was.
1. [revealjs](https://revealjs.com/) web site for much more info

