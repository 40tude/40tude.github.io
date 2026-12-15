---
name: split-article
description: Split a 40tude.fr article longer than ~3,000 words into a series of episodes in the same folder (original file kept as episode 00), with a series callout at the top, a previous/next table at the bottom, per-episode front matter, fixed anchors and footnotes, then commit and tick it in the series-split tracking issue. Refreshes the article first if needed. Use when the user asks to split, cut or "découper en épisodes" an article, or types /split-article <path>.
argument-hint: <path/to/article.md>
---

# split-article

Split ONE article per run into episodes of about 3,000 words. The author's text is moved, not
rewritten: the only new prose is the glue between episodes (callout summaries, recap, "to be
continued", TL;DRs, navigation).

## Sources of truth (read, do not copy)

* `CLAUDE.md` (project): commits, front matter, kramdown rules.
* `checklist.md` (this folder): every rule this skill applies, with the canonical blocks.
* `lessons.md` (this folder): mistakes made in past runs. Read it before starting.
* Reference series: `docs/03_maths/002_pourcentages/` (`pourcentages.md`, `_01`, `_02`).
* Tracking issue: #93 (label `series-split`), one checkbox per article to split.

## Workflow

1. **Preflight.**
   * `git status --short <folder>`: uncommitted changes in the article folder, stop and ask.
     Never `git add -A` (the OneDrive repo holds unrelated edits).
   * `words2read <article>`: under ~3,600 words (3,000 + 20%), stop and say so.
   * Work on a branch `split/<scope>`: on `master`, create it (`git switch -c split/<scope>`);
     if it exists, switch to it. Already on another branch: stay there and say so. Never
     split on `master` itself. Uncommitted unrelated edits follow the switch: harmless, as
     long as nothing is added with `-A`.
2. **Refresh first.** If the article is not in the history table of `_notes/refresh-article.md`,
   invoke the `refresh-article` skill on it (Skill tool) and let it run to its end (its own
   commit; do not pause for its follow-up
   issue: ask for the OK together with the split report). Re-read the
   article afterward: it changed.
3. **Special cases** (see checklist section 1): bilingual pair, article already an episode of
   a series. Decide the file names before going further.
4. **Plan the cut.** Read the article in full, `checklist.md`, `lessons.md`. List the `##`
   sections with their word count (script in `$env:TEMP\40tude_split\`, see checklist
   section 2). Group consecutive sections into N episodes of ~3,000 words each. Write the plan
   in the chat as a table (episode, sections, words, one-line subject) and go on without
   waiting, unless a cut can only fall inside a section: then stop and ask.
5. **Build the episodes** following `checklist.md` sections 3 to 7: files and front matter,
   top of each episode, body, bottom of each episode, repairs (anchors, footnotes, heroes).
   Long, repetitive work: a throwaway Python script in `$env:TEMP\40tude_split\` that splits
   by heading lines, run with `uv run --no-project python`. Delete it after the commit.
6. **Check** (checklist section 8): words per episode, body unchanged except the glue, every
   `{%link%}` target exists, local build through WSL passes.
7. **Commit** the article and the new episodes by path:
   `git add <folder>/<slug>*.md [<other files with fixed anchors>]`, then
   `git commit -m "docs(<scope>): split into series"` + attribution line. Scope = short name
   already used in `git log --oneline -5 -- <article>`. Never push.
8. **Tracking issue.** In #93, tick the article's box (`gh issue view 93 --json body`, replace
   `- [ ]` by `- [x]` on the line holding the path, `gh issue edit 93 --body-file`), then add a
   comment: commit sha and the episode table (file, words, subject). Bilingual pair: tick both.
   Before `gh issue edit`, check that the new body differs from the old one by exactly one
   `- [ ]` -> `- [x]` on the line holding the path (two for a bilingual pair); otherwise stop
   and report. A silent no-op once left SOS2 Episode 0 unticked.
9. **Report** in the chat (French), see below.
10. **Improve the skill, only if there is something to learn.** Most runs should add nothing:
    no lesson is the normal outcome, never look for one to fill the section. Propose a lesson
    (two at most) only if it would change what the skill does next time: a rule missed, a rule
    that was wrong, a new case. First check that `checklist.md` and `lessons.md` do not already
    cover it, even in other words; an error found by applying an existing rule is not a lesson.
    Write it to `lessons.md` or `checklist.md` only after the user agrees.
11. **Log the run** in the history table of `_notes/split-article.md` (date, scope, episodes,
    commit, one-line remark), commit it (`notes: log <scope> refresh and split`), and the
    skill files changed at step 10 in a separate `chore:` commit.
12. **Merge and publish**, only after the author has reread locally and explicitly said to
    merge and push: `git switch master`, `git merge --ff-only split/<scope>`, `git push`
    (push = publish), `git branch -d split/<scope>`. `master` moved meanwhile and the
    fast-forward fails: stop and ask (rebase or merge commit).

## Report

Short, telegraphic, in French:

* The episode table (file, words, subject).
* What was repaired (anchors in other articles, footnotes, heroes).
* What the author should reread first: the glue prose (callout summaries, recaps, TL;DRs).
* **Leçons proposées** : the step 10 proposals. Nothing to propose: leave this line out.
* Commit hashes (refresh, split) and branch. End by asking whether to merge and push (step 12).
