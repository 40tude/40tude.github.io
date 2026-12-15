# split-article checklist

Every rule the skill applies. Examples use a French article; the English variant of each
label is given in brackets. The article language is its `lang` front matter.

## 1. Special cases

* **Bilingual pair** (same article in two languages, e.g. `premiere_fois_sur_circuit.md` and
  `first_track_day.md`): split both in the same run, at the same headings, same number of
  episodes. One commit per language.
* **Article already an episode** of a series (`errors_06.md`, `traits_00.md`, SOS2 episodes):
  sub-episodes, as in `how_attention_works_02_00.md`, `_02_01.md`.
  * The original file keeps its name and becomes sub-episode `.00`; new files are
    `<slug>_01.md`, `_02.md` (so `errors_06.md` -> `errors_06_01.md`).
  * Titles: `<series title> - 06.00`, `- 06.01`...
  * The callout lists the sub-episodes only. Add one line pointing to the series' first
    episode (or the next one, as in SOS2 Episode 0) only if the article has no series
    list of its own: SOS2 Episode 1 keeps its "Les épisodes de la série" list, so the author
    removed that line. The other episodes of the series are not modified.
* **Draft** (`published: false`): split it like the others; new episodes are drafts too.

## 2. Planning the cut

* Cut only between two `##` sections. Never inside a section, a demonstration, an example,
  a dialogue or a code walkthrough.
* Target ~3,000 words per episode, balanced across episodes. N = round(total / 3,000), at
  least 2. An episode between 2,000 and 4,000 words is acceptable when it keeps a subject
  whole.
* Count ~400 words of glue per episode in the plan (5-item callout, TL;DR, recap, "À suivre",
  table): a 3,600-word section ends near 4,000 once published.
* No cut with N episodes keeps every episode under ~4,000 words once the glue is added: use
  N + 1, even if one episode then falls under 2,000 words. Say so in the plan and the #93
  comment.
* A single `##` section longer than ~4,000 words is never cut: its episode goes over the
  limit. Go on without stopping, and say so in the plan, the report and the #93 comment.
* Each episode must have one clear subject that fits in one line.
* Words per section: write each `##` section to its own file in `$env:TEMP\40tude_split\` and
  run `words2read` on it. `words2read` is the reference: if it counts badly, report it, do
  not work around it.
* Introduction, TL;DR, prerequisites stay in episode 00. Conclusion, webliography and
  anything after them go to the last episode.

## 3. Files and front matter

* Same folder as the original. Original file name unchanged (episode 00, external links keep
  working). New files `<slug>_01.md`, `<slug>_02.md`... Assets stay in `assets/`, shared;
  `./assets/...` paths stay valid.
* Start each new episode from a copy of the original front matter, then:
  * `title`: `"<original title> - 00"` on the original, `- 01`, `- 02`... on the others
    (two digits). Strip a previous subtitle only if it described the whole article; keep the
    title otherwise.
  * `description`: one per episode, about that episode, 70 to 160 characters, one line, no
    `<...>`. Episode 00 gets a new one too.
  * `image`: same value as the original in every episode. The author chose it for the Open
    Graph card and the home page thumbnail; the home page shows one card per series, often
    the newest episode, so a per-episode figure would replace that choice. Never pick
    another figure, even if it seems more representative. This rule covers the `image:`
    line only: the episode's hero is chosen from its own figures (section 4). Exception:
    an image the author made on purpose for an episode (crible-eratosthene) stays.
  * `nav_order`: original value + `.1`, `.2`... (`2` -> `2.1`, `2.2`). Sub-episodes: append
    one more digit (`2.1` -> `2.11`, `2.12`). No `nav_order` in the original: none in the
    episodes.
  * `date`: original date + 1 minute per episode (`- 01` = +1 min, `- 02` = +2 min).
    Never change the original's date.
  * `last_modified_date`: never touch it, on any file. The pre-commit hook handles it.
  * `lang`, `parent`, `math`, `published`, `author`, `layout`, `twitter`: copied as is.

## 4. Top of each episode

Order, matching `pourcentages.md`:

1. Front matter.
2. `# {{ page.title }}` + `{: .no_toc }`, then `{{ page.description }}` + `{: .lead }` (as in the
   original after its refresh).
3. Episode heading and series callout:

```markdown
## Épisode 00
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **3 épisodes**. <One sentence on the whole series.>
>
> * [Épisode 00]({%link docs/<path>/<slug>.md%}) **(vous êtes ici)** : <what this episode covers>.
> * [Épisode 01]({%link docs/<path>/<slug>_01.md%}) : <what episode 01 covers>.
> * [Épisode 02]({%link docs/<path>/<slug>_02.md%}) : <what episode 02 covers>.
```

   English: `## Episode 00`, "This post is a series of **3 episodes**.", `**(you are here)**`.
   French article that says "tu" to the reader: `**(tu es ici)**`, to keep its voice.
   The callout is identical in every episode except the "you are here" marker. Links
   between episodes of the split (callout, opening paragraph, "À suivre", navigation
   table) carry no `{:target="_blank"}`: moving through the parts stays in the same tab.
   This is the only exception, with CS vocabulary links (#82), to "every link opens in a
   new tab" (author, 2026-12-14).
4. TL;DR: only if the original had one. Each episode gets its own TL;DR (3 to 5 bullets) about
   that episode only. Episode 00 keeps the original bullets that concern its content.
5. Hero figure, without `loading="lazy"`; all other figures keep `loading="lazy"`.
   * Episode 00 keeps the original's hero where it is.
   * Episodes 01 and later: a copy of one of the episode's own figures, the most
     representative one, from mid-episode or later so the two copies are far apart. It is
     not tied to `image:` (section 3), which stays the original's.
   * An episode with no figure of its own reuses a figure from an earlier episode as hero;
     say so in the report and suggest a new figure in the follow-up issue.
   * Episode with no hero copy (its first figure is too close to the top, as in episode 00
     of course-a-pied): that first figure has no `loading="lazy"` instead.
6. TOC block, copied from the original (same heading, `- TOC` + `{:toc}`), only if the
   original had one.
7. Episodes 01 and later: an opening paragraph of 2 to 4 sentences recalling the previous
   episode ("Dans l'épisode précédent..." / "In the previous episode..."), with a link to it.

## 5. Body

* Sections moved verbatim. No rewording, no reordering, no fix outside the glue (typos found
  while moving: list them in the report, do not fix them in the split commit).
* Separators before `##` (3 lines `<!-- ### -->`) kept with their section.
* A sentence that announces "later in this article" something now in another episode: adapt
  it to "dans l'épisode 02" with a link. That is glue, allowed.

## 6. Bottom of each episode

1. All episodes but the last: a `## À suivre` (`## To be continued`) section, 2 or 3 sentences
   that make the reader want the next episode, with a link to it. Vary the openings across the
   series: never start them all with "In [Episode 0N]..." / "Dans l'[épisode 0N]...". Start
   from a question left open, a result to challenge, what the reader can now do... and place
   the link where it falls naturally.
2. Navigation table, after a `----` line:

```markdown
----

| Épisode précédent | Épisode suivant |
|:---|---:|
| [← Épisode 00 : <short title>]({%link docs/<path>/<slug>.md%}) | [Épisode 02 : <short title> →]({%link docs/<path>/<slug>_02.md%}) |
```

   * English header: `| Previous episode | Next episode |`.
   * Episode 00: left cell empty (no "previous": the reader must start at the beginning).
   * Last episode: right cell points back to episode 00:
     `[Retour à l'épisode 00 : <short title> ↺](...)` / `[Back to episode 00: <short title> ↺](...)`.
   * Short title = the one-line subject of the episode, 2 to 6 words.
   * No `{:target="_blank"}` (links between episodes of the split, section 4).
3. Footnote definitions of that episode, after the table (see section 7).

## 7. Repairs

* **Anchors inside the article**: a `[text](#anchor)` whose target section moved to another
  episode becomes `[text]({%link docs/<path>/<slug>_0N.md%}#anchor)`.
* **Anchor form**: plain accented text works (`#pourquoi-lintérieur-compte-quand-même`,
  `#et-lipv6-` for `Et l'IPv6 ?`), no URL encoding needed. Check the ids in the built HTML.
* **Anchors from other articles**: `grep -rn "<slug>.md *%}#" docs` (also with spaces inside
  `{% link ... %}`). Each link whose section moved: point it to the right episode. These files
  go into the split commit.
* **Footnotes**: each `[^n]` and its definition go to the episode where the reference sits.
  Renumber from `[^1]` in each episode. A footnote referenced in two episodes: duplicate it.
* **Images numbering**: unchanged. Never rename assets.
* **Math, code, `{% raw %}`**: blocks move whole; a `{% raw %}` opened in one episode is closed
  in the same one.

## 8. Checks before commit

* `words2read` on every episode; table in the report.
* Diff of the body: concatenating the episodes' bodies (glue removed) gives back the original
  body. A quick check: every line of the original (outside front matter, title, lead, TOC,
  TL;DR, footnotes) appears in exactly one episode.
* Every `{%link ...%}` in the touched files points to an existing file.
* Each `image:` path exists.
* Local build: `wsl -d Ubuntu-26.04 -- bash tools/local/jekyll-local.sh build`, expect
  `done in xx seconds` (a broken `{%link%}` fails the build). Sass deprecation warnings are
  normal.
