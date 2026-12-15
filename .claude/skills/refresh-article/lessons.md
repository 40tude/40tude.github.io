# refresh-article lessons

Mistakes and surprises from past runs, newest first. One line each, with the article and the
date. Promote a lesson to `checklist.md` once it proves general, then strike it here.

## Open questions

(none)

## Lessons

* 2026-12-15 gradient-descent: the values of a simulation given without the calculation
  ("Step 10 is about 100.07") were wrong, and the output printed in a figure of the same
  article (img06) contradicted them. Recompute the skipped steps and compare with the figures.
* 2026-12-15 gradient-descent: a proof based on a figure used `y` for the cost (vertical axis
  of the curve) and for the position (in the formula). When a proof relies on a figure, check
  what each axis carries before reading the algebra.
* 2026-12-15 gauss: a figure with computed values (`Div.webp`) showed a divergence of 1 at
  x = 1 where the text's 2x gives 2. Recompute the values printed on figures from the
  formula in the text; a wrong figure is reported in the issue, not edited.
* 2026-12-14 rsv4-001: in the moto WordPress imports, a `### Note` heading often covers only
  its first paragraph and the story goes on below it. Flag it in the follow-up issue, do not
  restructure.
* 2026-12-14 architecture-rt-cvi: WordPress left `<b>...</b>` inside two code blocks, where
  they render literally. Grep fenced blocks for HTML tags (`<b>`, `<i>`, `<br>`) and remove
  them.
* 2026-12-14 architecture-rt-cvi: the text said StartCallback sends the command "to the host"
  instead of "to the target". In client/server articles, check the direction of every
  send/receive described in the prose against the code.
* 2026-12-14 gradient-descent-nd: a matrix product in a worked example was wrong (21.5 shown
  as 18), and the commented-out "by hand" check beside it repeated the same error. Recompute
  every matrix/vector product of a worked example with numpy (`uv run --with numpy`), and
  propagate the fix to every later step that uses the value.
* 2026-12-14 ollama: a recent article had escaped the alt text backfill (alts under 60
  characters, identical to their captions). Such alts mean the article is not covered:
  view every image and rewrite alt and caption.
* 2026-12-14 sos-2-ep1 (author): every link opens in a new tab, with two exceptions only:
  CS vocabulary links (#82), and navigation between the parts of a split post (callout at
  the top, opening paragraph, "À suivre", navigation table at the bottom), which stays in
  the same tab. Now in checklist section 6.
* 2026-12-14 power-laws: two numeric errors in the Kleiber example (a power miscomputed in a
  table, regression values contradicting the figure legend). Recompute every number of a
  table or derivation (`uv run`) and compare it with the values shown in figure legends.
* 2026-12-14 power-laws: a Bash heredoc writing a Python script tripped the `rm` safety check
  (false positive). Write throwaway scripts with the Write tool, then run them.
* 2026-12-14 50-percent-dev: the active YouTube embed had lost the `start=3059` of its
  commented-out predecessor. When a commented copy of an embed sits next to the active one,
  compare their `start` and report a difference.
* 2026-12-13 course-a-pied: the regex converting legacy `<div><iframe>` blocks also caught a
  commented-out copy (`<!-- <div align="center"><iframe ...> -->`); the script's assert
  stopped it. Now in checklist section 5.
* 2026-12-13 crible-eratosthene: auto-tagging bare fences (`text` if the first line starts
  with a digit) mislabeled the C snippet `1<<offset`; old articles also tag assembly as
  `bash`. Review every auto-tagged fence by hand.
* 2026-12-13 windows-10-debloat: bare autolinks `<https://...>` take no `{:target}`. Now in
  checklist section 6.
* 2026-12-13 dette-france: "90% (89 = 50 + 26 + 23)" sums to 99 and the summary table to
  109 %; caught by chance. Now in checklist section 7.
* 2026-12-13 sos-2-ep0: `separators.py` already adds a blank line after `{: .no_toc }`;
  a manual "blank line before the list" fix under a heading then fails to match. Run the
  script first, then write the replacements against its output.
* 2026-12-13 interets-composes: 488 NBSPs, all intended French typography before `% € : ?`
  (not a WordPress import). Now in checklist section 7.
* 2026-12-13 equa-diff: the `\, \mathrm{d}t` rule was ambiguous (convert all or fix missing
  ones); unused images in `assets/` went unnoticed until the split. Both now in checklist
  sections 7 and 4.
* 2026-12-13 sucre: YouTube oEmbed check (real titles, 403 = embed blocked) and consecutive
  note lines collapsing into one paragraph. Both now in checklist sections 5 and 7.
* 2026-12-13 alimentation-sport: NFD accents in video captions broke exact replacements;
  `grep -P '\xa0'` miscounted NBSPs (matches `à`). Both now in checklist section 7. Author WIP
  (hero placeholder) folded into the refresh commit since it was the start of the same work.
* 2026-12-12 algorithmie: CS vocabulary links (#82) have no target; accented heading anchors
  are URL-encoded. Both now in checklist section 6. Author WIP edits found at preflight:
  committed first as a separate commit, on the author's choice.
* 2026-12-09 (author): `loading="lazy"` is mandatory on every iframe and on every image except
  the hero (perf tests). Attribute order is irrelevant. Now in checklist sections 4 and 5.
* 2026-12-09 (author): `{:target="_blank"}` on every link, internal ones included. Template
  Webliography updated accordingly.
* 2026-12-09 (author): when the alts were written recently after viewing each image, captions
  may be written from alt + context without re-viewing every image.
* 2026-12-09 pourcentages: regex for links skipped `{% link ... %}` (spaces); text fragments
  `#:~:text=` with parentheses broke two links. Both now in checklist section 6.
* 2026-12-09 rust-fp: a commented-out code fence (`<!-- ```rust`) desynchronized the fence
  detection of the separator script. Fixed in `scripts/separators.py`.
* 2026-12-09 bernoulli, pourcentages: WordPress NBSPs inside formulas. Now in checklist
  section 7.
* 2026-12-09 rust-fp: hero image sits inside the TL;DR, not before the first `##`. Hero rule
  rewritten in checklist section 4.
