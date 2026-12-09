# refresh-article lessons

Mistakes and surprises from past runs, newest first. One line each, with the article and the
date. Promote a lesson to `checklist.md` once it proves general, then strike it here.

## Open questions

* 2026-12-09: video blocks already in the `vid` shape but with `loading` before `src` were left
  as is (same rendering). Reorder or not?

## Lessons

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
