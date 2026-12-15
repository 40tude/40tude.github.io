# refresh-article checklist

Every rule applied by the skill. Add a rule here when a lesson in `lessons.md` proves general.

## 1. Front matter

Key order of the template, missing keys added, existing values kept:

```yaml
---
published: true
author: 40tude
lang: fr            # or en-US: follow the prose of the article
layout: default
title: "..."
description: "..."
image: docs/<category>/<article>/assets/<hero>.webp
twitter:
  card: summary_large_image
parent: "..."
#nav_order: 2       # keep as found (commented or not)
math: mathjax       # only if the article contains $$...$$
date:               2012-06-17 17:37:16
last_modified_date: 2022-11-26 18:59:20
---
```

* `published: true` unless the article is already `false` (then leave it).
* `lang`: `fr` or `en-US`, from the prose.
* `description`: one line, 70 to 160 characters, no `<` or `>` (jekyll-seo-tag strips them).
  Improve it only if it is missing, empty, too short or wrong.
* `image`: full path from the repo root, must exist. If missing, use the first image of the
  article. If there is no image at all, leave the key out and say so in the report.
* Never touch `date` or `last_modified_date`. Never add `last_modified_at`.
* Other keys found (`permalink`, `nav_order`, `has_children`...): keep them, after `parent`.
* Fix typography in `title` (French capital accents: "Équations", not "Equations").

## 2. Title and lead

```markdown
# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }
```

* A literal `# Title` is replaced by `# {{ page.title }}` once `title:` says the same thing.
* A lead paragraph that already exists and differs from the description: keep it as text, add
  the `{{ page.description }}` lead above it only if it reads well; otherwise ask.

## 3. Separators and headings

Right before each heading, after two or three blank lines:

```markdown
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Level 2

<!-- ###################################################################### -->
### Level 3
{: .no_toc }

<!-- ---------------------------------------------------------------------- -->
#### Level 4
{: .no_toc }
```

* Each line is `<!-- ` + 70 `#` (or `-`) + ` -->`.
* `{: .no_toc }` under every `###` and deeper, TOC or not.
* No trailing colon in a heading.
* Do not rename sections (a "Liens" section stays "Liens").

## 4. Images

Canonical block (VS Code snippet `fig`):

```html
<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="..."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>...</figcaption>
</figure>
```

* Convert the old `<div align="center"><img ... width="N"/><br/><span>...</span></div>` format:
  `width="N"` becomes `max-width: Npx` on `<figure>` (900 px if no width), the `<span>` or the
  sentence right under the image becomes the `<figcaption>`.
* Convert Markdown images `![alt](path)` to the same block.
* `style` on `<img>`: `max-width: 100%`, never `width: 100%` (see `_notes/edition.md`).
* **Hero** = first image of the article when it comes within the first ~300 words of text,
  whatever the headings above it (`## Table of Contents`, `## Introduction`, TL;DR...): no
  `loading="lazy"`. Every other image has it. An article whose first image is far down has
  no hero: all images lazy. (course-a-pied: img1 right under `## Introduction` was wrongly
  lazy because the old rule said "before the first `##`".)
* `image:` may differ from the hero (pourcentages uses a chart for OG): keep the author's
  choice, just check the file exists.
* `alt`: rules of `tools/alt_text/INSTRUCTIONS.md` section 2 (look at the image, article
  language, 60 to 200 chars, plain text, no "Image of"). Fix it if wrong or vague.
* `<figcaption>`: always present, in the article language, short, says why the image is there.
  Never a copy of the alt.
* Image files: `.webp` expected. A `.png`/`.jpg` is reported, not converted (the conversion
  needs the author's choice of quality).
* Files in `assets/` referenced nowhere in the article (thumbnails `*_thumb.webp` aside):
  list them in the issue, do not delete them.

## 5. Videos

Canonical block (VS Code snippet `vid`):

```html
<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    src="https://www.youtube.com/embed/<ID>?start=0"
    loading="lazy"
    title="..."
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    ...
</figcaption>
</figure>
```

* Every `<iframe>` must carry `loading="lazy"` (perf tests of 2026-12-02: an eager embed loads
  ~1 MB of YouTube JS). Its position among the attributes does not matter: do not reorder a
  block that already has it.
* Any `<iframe>` with fixed `width`/`height`, or a bare YouTube link presented as a video,
  becomes this block. Keep the video ID and the `start` time.
* `title` = what the video is (accessibility), `figcaption` = why it is there.
* An embed before ~1,000 words of text: report it, do not move it.
* Blocks inside `<!-- ... -->` are left as they are. A regex that converts images or videos
  must skip them (e.g. a `(?<!<!-- )` lookbehind), and the script asserts the expected
  number of matches so a commented copy cannot slip through.
* Before converting, query `https://www.youtube.com/oembed?url=https://www.youtube.com/watch?v=<ID>&format=json`
  for each ID: a 200 gives the real video title (use it for `title`); a 403 means the owner
  blocks embedding (or the video is gone): report it in the issue, do not remove the block.

## 6. Links

* Every link gets `{:target="_blank"}`: external URLs and internal `{%link ...%}` links alike
  (snippet `lnk`, `_notes/edition.md`). Exceptions: same-page anchors `(#...)` and footnotes.
  Exception too: links to `computer_science_vocabulary.md` (issue #82) carry no target, like
  the ~640 others on the site. Leave them as they are.
  Exception too: navigation between the parts of a split post (split-article: callout at
  the top, opening paragraph, "À suivre", navigation table at the bottom) stays in the
  same tab. Any other link between articles, series lists included, gets the target.
* Internal links between articles: `{%link docs/...md%}`, never a raw relative `.md` link.
* `http://` URLs: switch to `https://` when the site supports it.
* Dead link or URL shortener: replace with the obvious canonical page (Wikipedia, official
  doc) when there is one; otherwise report it.
* Bare autolinks `<https://...>` cannot carry `{:target}`: turn them into
  `[https://...](https://...){:target="_blank"}`.
* Strip Chrome text fragments `#:~:text=...` from URLs: they are long, fragile, and their
  parentheses break the Markdown link.
* When adding the target with a regex, remember `{% link ... %}` contains spaces: check
  internal links by hand afterward (`grep '](' | grep -v target`).
* Anchor to a heading with an accent: use the URL-encoded form already used on the site,
  `## À propos de...` gives `#%C3%A0-propos-de...`.

## 7. Language

* Follow the article language (`lang`). Fix spelling, grammar, typography. Keep the voice.
* French: "réécrire" (not "ré-écrire"), "quoi qu'il en soit", capital accents (É, À), spaces
  before `: ; ! ?` as the author types them (regular space). Words in
  `.vscode/ltex.dictionary.fr.txt` are intentional.
* Math written as plain text in a sentence (`yn` for y to the n) goes into `$$...$$`.
* In math: `\ln`, `\sin`, `\exp` rather than `ln`, `sin`; `\cdot` rather than `*` for a product
  (only inside `$$...$$`: `*` outside is Markdown).
* Integrals carry their differential with a thin space: add `\, dt` where it is missing or
  broken (`, dt`, `  dt`). Keep the article's existing notation (`dt` or `\mathrm{d}t`): do
  not convert every integral.
* Stray non-breaking spaces (U+00A0) left by the WordPress import, inside formulas or between
  words, become regular spaces. They show up in the diff as lines that look unchanged.
  Normalize to NFC at the same time: the import may hold decomposed accents (NFD, `e` +
  U+0301) that make exact `(old, new)` replacements fail. Count NBSPs in Python
  (`s.count('\xa0')`), never with `grep -P '\xa0'`: it also matches the second byte of `à`.
  NBSPs before `% € : ; ? !` are intended French typography (recent articles are full of
  them): keep them, and keep them in replacement text too.
* Check the math as you read: the three first runs each found a real error (wrong `dy`, wrong
  variable, wrong side of an equation).
* **Recompute every number** with `uv run` (`--with numpy` for matrices): tables, derivations,
  worked examples, and the steps given without their calculation ("Step 10 is about 100.07").
  Compare them with the values printed in the figures. Propagate a fix to every later step that
  uses the value. A wrong figure is reported in the issue, not edited.
* Check that percentages presented as a whole add up (sums in the text, totals of tables).
  A wrong sum is reported, not fixed, when it is unclear which figure is wrong.
* No en dash or em dash added by the skill.
* Notes typed as consecutive lines with no blank line between them render as one paragraph:
  turn them into a bullet list (bold label for a numbered sub-topic), without rewording.
