<!--
Edit and watch the slides locally (live reload):
    reveal-md slides_02.md --watch
Custom styles, if needed: ./css/custom.css

Build the slides before committing and pushing to GitHub:
    ./build-slides.ps1 slides_02
-->

<link rel="stylesheet" href="css/custom.css">

# Welcome !

---

## Slide II

This is a   **Reveal.js** presentation written in Markdown.

---

## Code !

```python
def hello():
    print("Bonjour Pr Falken")
```

---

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
