# split-article lessons

What past runs taught and `checklist.md` does not say yet. Each entry is an action, followed by
the article(s) it comes from. Keep it short: merge a new case into an existing entry when one
fits, and delete an entry once it is in `checklist.md`.

## Open questions

* 2026-12-13 equa-diff (author): the "To be continued" paragraphs all open with "In
  [Episode 0N]...". Same message, more varied openings? No proposal yet.

## Planning the cut

* **Count after the refresh**: the figcaptions it adds are real words. (windows-10-debloat)
* **Grep the headings and the body first**:
  * Two `##` sections with the same number or close titles may be a draft and its rewrite, both
    published: ask the author which to keep. (50-percent-dev)
  * `Episode|Épisode|Part ` already used for other articles ("Episode 1", "la suite au prochain
    épisode") collides with the split's episodes: flag it in the plan and the report.
    (gradient-descent-nd, zx6r-000)
  * `below|later|above|end of the article|plus loin|ci-dessous|à la fin`: list the references
    that will point across the cut, to adapt them (checklist section 5). (ollama)
* **Two possible cuts**, balanced or by subject: show both with their word counts, keep the one
  that follows the subject. (gauss)
* **No usable `##` boundary**: do not settle for an oversized episode, propose new boundaries and
  wait for the author's OK. Either new `##` headings at the breaks of the story, without
  rewording (rsv4-001), or `###` sub-sections that stand alone promoted to `##`, and their
  `####` to `###` (traits). Anchors do not change: the ids come from the heading text.
* **Article too long for its own promise** (a "short, printable guide" of 13,900 words): propose
  a condensed episode 00 (~2,500 words, one link per section to the detail), reread by the
  author before the split. The detailed text moves verbatim to episodes 01 and later, each
  section starting with a link back to its condensed version. (premiere-fois-circuit)
* **Code-heavy article**: `words2read` ignores code, the displayed reading time
  (`_includes/reading-time.html`) does not, and can be far longer. Give both in the plan, let the
  author choose the target, and record the choice in the #93 comment. To estimate the displayed
  time: build locally, split the built page on `<h2 `, count the whitespace tokens per section,
  minutes = (words - 180 + 225) / 225, floored. (doc, errors)

## Series

* **Re-split of a series already in episodes**: treat it as one long article. (doc, traits)
  * Renumber the files, keep the existing `date` values (new files only get +N min).
  * Renumber the side files that carry the episode number (Cargo examples, their comments, the
    mentions in the text) and fix the episode count on the series index page.
  * By script: take each body after `{:toc}`, drop the old glue, split on `## `, regenerate all
    the glue. Then compare the non-empty lines before and after (multiset difference): only
    replaced glue and repaired links may be missing.
* **Article of a series of named files** (not a numbered episode): plain `_01` split, not
  sub-episodes. The series list stays in episode 00, the previous/next line ends the last
  episode above the episode table, and the callout links to the series index page.
  (premier-contact)

## Checks and method

* **Anchors, by script on the built HTML**: every `href="#..."` has its `id` in the same page,
  every `<slug>_NN#...` its `id` in the target page. Grep misses same-page links whose section
  moved. (errors)
* From Git Bash, prefix `wsl` commands that take a `/home/...` path with `MSYS_NO_PATHCONV=1`,
  otherwise the path is rewritten. (ms-rust)
* Write throwaway scripts with the Write tool, not a Bash heredoc, which can trip the `rm` safety
  check. (power-laws)
