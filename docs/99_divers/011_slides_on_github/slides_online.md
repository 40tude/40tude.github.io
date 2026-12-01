---
layout: default
lang: en-US
title: "Publish Slides On GitHub with revealjs"
description: "Write slides in Markdown, turn them into a Reveal.js deck with reveal-md, and publish them on GitHub Pages. Step by step, from Node.js to the static export."
image: docs/99_divers/011_slides_on_github/assets/img_00.webp
parent: "Divers"
#math: mathjax
date:               2025-03-27 19:00:00
last_modified_date: 2025-03-27 19:00:00
---

# Publish Slides On GitHub with revealjs

<div align="center">
<img src="./assets/img_99.webp" alt="The reveal.js logo, a yellow and pink slide shape next to the words reveal js" width="900" loading="lazy"/>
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









## 3. Create slides

```markdown
# Welcome !

---

## Slide II

This is a   **Reveal.js** presentation written in Markdown.

---

## Code !

```python
def hello():
    print("Hi Pr Falken")
```





## 4. Local Check

Let's run the slides in a local server

```powershell
reveal-md slides.md
```


<div align="center">
<img src="./assets/img_03.webp" alt="VS Code with slide_deck.md and a terminal where reveal-md serves the slides at localhost:1948" width="900" loading="lazy"/>
</div>

**TADAA !**

<div align="center">
<img src="./assets/img_04.webp" alt="Browser showing the third slide, CODE !, with a Python hello function printing Bonjour Pr Falken" width="900" loading="lazy"/>
</div>




## Push the slides to GitHub

### Set up directories. 

In my case I want to extend [40tude.fr](https://www.40tude.fr/) with some presentations. The web site is already hosted on GitHub. It is based on Jekyll and a ``Just The Docs`` theme. Everything work fine and I don't want to break anything !

As you can see below, I added a `slides` directory. I have one directory per presentation. Each directory will have one ``./docs`` sub-directory and one ``index.html`` file. More info about ``./docs`` in the next paragraph.

<div align="center">
<img src="./assets/img_06.webp" alt="VS Code Explorer of the 40tude.github.io repo with a slides folder holding presentation_1 and its docs" loading="lazy"/>
</div>



### Generate the content of the ./docs directory 

Open a terminal where the markdown of the slides presentation is. According the previous screen capture I open a terminal in ``../slides/presentation_1``. This can and should be done within VSCode. 

Then issue the following command. 

```powershell
reveal-md .\slides_01.md --static docs
```

<div align="center">
<img src="./assets/img_05.webp" alt="Terminal running reveal-md slides_01.md --static docs, which writes the static site into docs" width="900" loading="lazy"/>
</div>

This create a local ``./docs`` dir which contains whats need to be committed onto GitHub. 

At this step, it is just a matter of commit/push to GitHub 

## Testing
The 2 links help me to test the links and the organization of the directories.

### Open the slides in the current tab
* [Slidedeck 1]({%link slides/presentation_1/docs/slides_01.html%})
* [Slidedeck 2]({%link slides/presentation_2/docs/slides_02.html%})

### Open the slides in a new tab
* <a href="{% link slides/presentation_1/docs/slides_01.html %}" target="_blank">Slidedeck 1</a>
* <a href="{% link slides/presentation_2/docs/slides_02.html %}" target="_blank">Slidedeck 2</a>


## Notes
1. Works like a charm on cell phone. 
    * Make sure to be landscape oriented. 
    * Swipe up or down or tap at the top of the screen to close the tab of the browser (not always obvious)
1. I did'nt find out yet an easy way to leave the slides and come back to the page where the link to the presentation was.  
1. [revealjs](https://revealjs.com/) web site for much more info

