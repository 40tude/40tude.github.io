# Alt text backfill: instructions for an agent

Goal: give every `<img>` in the published articles a real `alt` text, one article at a time,
without changing anything else. The work is resumable: an image with `alt=""` is still to do,
an image with a non-empty `alt` is done. There is no other progress file.

Reference style: `docs/09_ml_ai/009_how_attention_works/` and the pilot
`docs/09_ml_ai/003_confusion_matrix/` (done on 2026-11-30).

## 1. Find the next article

```powershell
Get-ChildItem docs -Recurse -Filter *.md |
  Where-Object { $_.FullName -notmatch '\\raw_assets\\' -and $_.Name -notmatch '^_' } |
  Select-String -Pattern 'alt=""' -List |
  Select-Object -ExpandProperty Path
```

Skip articles with `published: false`. Take the first path, or finish a whole series
(same folder) before moving to the next one.

## 2. For each image of the article

1. Look at the image itself (open the file under `./assets/`). Never write an alt from the file name.
2. Read the context: the paragraph before, the caption (`<figcaption>` or the `<span>` under the
   image), the article title.
3. Write the alt text:
   * **Language of the article**: `lang: en-US` -> English, `lang: fr` or no `lang` -> French.
   * Describe what the image shows and why it is there, in one sentence, 60 to 200 characters.
   * Key labels and numbers that the text relies on (axis names, matrix values, a terminal result)
     belong in the alt. Do not transcribe a whole screenshot.
   * No "Image of", "Picture of", "Screenshot showing". Start with the subject.
     "PowerShell running titanic.py: ..." is fine.
   * Plain text only: no double quotes, no Markdown, no HTML, no emojis, no en/em dashes.
   * Decorative images (separators, logos repeated on every page) keep `alt=""`. Say so in the
     report rather than inventing a description.
   * Characters from films or brands may be named (Remy from Ratatouille, a Minion).
4. The same file used several times (e.g. `img00.webp` in every episode) gets the same alt.

## 3. Apply

Put the alts in a JSON map `{ "img03.webp": "..." }` in `temp/`, then:

```powershell
uv run python tools/alt_text/apply_alt.py temp/alt_map.json <article.md> [<other episode.md> ...]
```

The script only fills `alt=""` on images whose file name is in the map. It never touches other
attributes or text.

## 4. Check, then commit one article per commit

* `git diff` must show only `alt="..."` changes. Anything else: stop and report.
* Commit format (see `CLAUDE.md`): `fix(<article-scope>): add image alt texts`, for example
  `fix(confusion-matrix): add image alt texts`. One commit per article. A series whose episodes
  share the same images may be one commit per series.
* The pre-commit hook keeps `last_modified_date` when only alt values changed. If its output says
  the date was updated, something else changed: investigate before going on.
* Do not push. The author reviews and pushes.

## 5. Stop and report when

* an image cannot be opened or does not match its context;
* a page needs a judgment call (diagram you cannot read, personal photo, legal doubt);
* the diff contains anything other than alt values.

At the end of a session, report: articles done, images done, images left (`alt=""` count),
and the list of doubtful cases.
