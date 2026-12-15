# split-article lessons

Mistakes and surprises from past runs, newest first. One line each, with the article and the
date. Promote a lesson to `checklist.md` once it proves general, then strike it here.

## Open questions

* 2026-12-13 equa-diff (author): the "To be continued" paragraphs all open with "In
  [Episode 0N]...". Same message, more varied openings? No proposal yet.

## Lessons

* 2026-12-15 premiere-fois-circuit (author): the article promised a short, printable guide and
  ran to ~13,900 words. When an article is too long for its own promise, propose a condensed
  episode 00 (~2,500 words, one link per section to the detail), drafted and reread by the
  author before the split; the detailed text moves verbatim to episodes 01 and later, where
  each section starts with a link back to its condensed version.
* 2026-12-15 gauss: under ~4,500 words (N = 2 forced), two cuts were possible: balanced
  (1,675 / 2,334) or by subject (2,456 / 1,553). Show both with their word counts in the
  plan and keep the one that follows the subject.
* 2026-12-14 rsv4-001 (author): WordPress import with a single `##` holding ~90% of the
  text, so no cut between sections was possible. Propose new `##` headings at the breaks of
  the story (no rewording, author's OK first), then plan the cut on them.
* 2026-12-14 zx6r-000: the article had been aligned on the template (12/12) but was missing
  from the refresh-article history; the refresh still found 11 WordPress NBSPs and 8 French
  errors. A template-aligned article not in the history table is still refreshed first.
* 2026-12-14 zx6r-000: the article ended with "la suite au prochain épisode", meaning the
  next post of its blog series (ZX6R diary), which collides with the split's episodes. Flag
  such closing lines in the plan (extends the gradient-descent-nd lesson on `Episode`).
* 2026-12-14 traits (author): re-split where one `##` section ("Blanket Implementation",
  ~31 min displayed) held six `###` sub-sections, each a complete demo (running, code,
  explanations, exercise, summary). Instead of an oversized episode, propose promoting the
  `###` to `##` (and their `####` to `###`), then cut between them. It is a cut inside a
  section: ask the author first. Anchors do not change, kramdown derives the ids from the
  heading text. Result: 19 and 16 min instead of one ~34-min episode.
* 2026-12-14 traits: re-split of an existing series by script. Take each episode's body
  after `{:toc}`, drop the part-marker H2s and the old `## To Be Continued`, split on `## `,
  and regenerate all the glue (front matter, callout, TL;DR, previous paragraph, part H2,
  "To be continued", table). Then compare the non-empty lines before and after (multiset
  difference): only replaced glue and repaired links may be missing. That check was enough
  for 10 episodes.

* 2026-12-14 errors: displayed reading time of a code-heavy series. Jekyll's
  `number_of_words` counts the rendered HTML, highlighted code included (its `<span class>`
  attributes too): 1.4 to 1.7 times the Markdown words. To plan on the displayed time,
  build locally, split each built page on `<h2 ` and count whitespace tokens per section
  (minutes = (words - 180 + 225) / 225, floored); it matched the displayed times within
  1 min. Markdown counts underestimate.
* 2026-12-14 errors: after the split, check the anchors on the built HTML with a script:
  every `href="#..."` must have its `id` in the same page, every `errors_NN#...` its `id` in
  the target page. A same-page link (`[Solution to Exercice #2](#solution-to-exercice-2)`)
  whose section moved to the next episode was only caught that way, not by grep.
* 2026-12-14 doc (author): re-split of a series already in episodes (5 -> 7). Treat the
  whole series as one long article: renumber the files (`doc_00` to `doc_06`), keep the
  existing `date` values (new files only get +N min), renumber the side files that carry
  the episode number (Cargo examples `epNN_*`, their header comments and the mentions in
  the text), and fix the series index page ("5 episodes").
* 2026-12-14 doc (author): code-heavy series. `words2read` ignores code, so the rule gave
  4-5 episodes while the displayed reading time (`_includes/reading-time.html`, all words
  at 225/min, folded solutions included) reached 34 min. The author set the target on the
  displayed time instead. For such articles, estimate both in the plan, and record the
  choice as a deliberate gap in the plan and the #93 comment.
* 2026-12-14 gradient-descent-nd: the body already called the other articles of its series
  "Episode 1" and "Episode 2" (1D, 2D), which collides with the split's "Episode 00/01".
  While planning, grep the body for `Episode|Épisode|Part ` and flag such a collision in
  the plan and the report.
* 2026-12-14 ollama: 5 forward references ("below", "later", "at the end of the article")
  pointed across the cut. Before building, grep the article for `below|later|above|end of
  the article|plus loin|ci-dessous|à la fin` to apply checklist section 5 systematically.
* 2026-12-14 premier-contact: the article belongs to a series of named files (snowboard),
  with a series list at the top and a previous/next line at the bottom, but is not a
  numbered episode: plain `_01` split, not sub-episodes. The series list stays in episode
  00 (body moved verbatim), the previous/next line ends the last episode above the episode
  table, and the callout adds one sentence linking to the series index page.
* 2026-12-14 premier-contact (author): `image:` was a per-episode figure (deraper.webp),
  overriding the image the author chose; the home page shows one card per series, often
  episode 01. Now `image:` stays the original's in every episode (checklist section 3).
  First applied too broadly: the heroes of episodes 01+ were also replaced by the
  original's hero, in 23 episodes, then restored. The author asked for the front matter
  line only: when a request names one field, change that field and nothing else. Earlier
  splits aligned (`image:` only), crible-eratosthene kept as an exception.
* 2026-12-14 ms-rust: the refresh follow-up issue was drafted, then its OK asked together
  with the split report instead of pausing mid-run. Author agreed: one pause per run is
  enough, the issue does not block the split.
* 2026-12-14 ms-rust: from Git Bash, `wsl -d Ubuntu-26.04 -- grep /home/...` turns the
  Linux path into `C:/Program Files/Git/home/...`. Prefix the command with
  `MSYS_NO_PATHCONV=1` to check anchor ids in the built HTML.
* 2026-12-14 power-laws: a Bash heredoc writing the split script tripped the `rm` safety
  check (false positive). Write throwaway scripts with the Write tool, then run them.
* 2026-12-14 50-percent-dev: the article held two `## 07 - Conclusion` sections (an old
  draft and its rewrite, both published). While planning, look for duplicate `##` sections
  (same number, close titles) and ask the author which to keep before cutting.
* 2026-12-13 crible-eratosthene: single-figure article; episode 00's hero copies img1, which
  sits ~400 words below in the body (sos-2-ep0 skipped the hero for the same reason). Second
  time: candidate rule "no hero in an episode whose only figure is close to the top".
* 2026-12-13 windows-10-debloat: `words2read` 0.2.0 did not strip multi-line `<img>` and
  `<iframe>` tags (alt, style, title counted): 8,928 words instead of 6,089 after the
  refresh, so 3 episodes (2,476, 2,118, 1,995 words) where 2 would have done. Fixed in
  `words2read` (alt and iframe title excluded, figcaption counted, with tests). Earlier
  splits of refreshed articles were overestimated the same way. Always count after the
  refresh: figcaptions it adds are real words.
* 2026-12-13 dette-france: 2 episodes left one over 4,000 words whatever the cut, so 3
  were made (episode 00 at 1,652 words); episode 02 had no figure (hero reuses img_02).
  Both now in checklist sections 2 and 3.
* 2026-12-13 sos-2-ep0: article already episode 0 of its series, so the callout's series line
  points to episode 1. Now in checklist section 1.
* 2026-12-13 nmap: "(tu es ici)" in a "tu" article; accented anchors work unencoded. Both now
  in checklist sections 4 and 7.
* 2026-12-13 interets-composes: glue added ~400 words per episode, pushing episodes 01 and 03
  to 3,990 words. Now in checklist section 2.
* 2026-12-13 equa-diff: the hero figure duplicated a body figure a few paragraphs below
  (img05 in episode 02); episode 00 went over 4,000 words because of one ~3,500-word section.
  Both now in checklist sections 2, 3 and 4.
