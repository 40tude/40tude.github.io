---
name: refresh-article
description: Bring an existing 40tude.fr article up to the current article template (front matter, title and lead, image and video blocks, links, section separators, language), commit it, then record follow-ups and an opinion in a GitHub issue. Use when the user asks to refresh, update, modernize or "mettre au gout du jour" an article of the site, or types /refresh-article <path>.
argument-hint: <path/to/article.md>
---

# refresh-article

Refresh ONE article per run. The article keeps its structure and its author's voice; only its
form is aligned on the current template, and its language errors are fixed.

## Sources of truth (read, do not copy)

* `assets/_article_template.md`: target shape.
* `CLAUDE.md` (project): commits, front matter, kramdown rules.
* `_notes/edition.md`: sections "Vidéo avec légende", "Image avec légende", "Liens et ancres",
  "Front matter", "Template d'article".
* `tools/alt_text/INSTRUCTIONS.md`, section 2: how to write an alt text.
* `checklist.md` (this folder): every rule this skill applies. The canonical blocks are there.
* `lessons.md` (this folder): mistakes made in past runs. Read it before starting.

## Workflow

1. **Preflight.** `git status --short <article>`: if the file already has uncommitted changes,
   stop and ask. Never `git add -A` (the OneDrive repo holds unrelated edits).
2. **Read** the article in full, `checklist.md` and `lessons.md`. View every image of the
   article (the Read tool renders `.webp`) before judging its alt and caption.
3. **Inventory** what the article has: front matter keys, title/lead, TL;DR, TOC, conclusion,
   headings by level, images (format used, hero or not), videos, links, math, footnotes.
4. **Edit** following `checklist.md`, in this order: front matter, title and lead, separators
   and `{: .no_toc }`, images, videos, links, language.
   * Separators: run `uv run python .claude/skills/refresh-article/scripts/separators.py <article>`
     (idempotent) instead of placing them by hand.
   * Many repetitive edits (long article): a throwaway Python script in `$env:TEMP` with a list of
     `(old, new)` pairs that each must match exactly once. Delete it after the commit.
   * Never add a section the article does not have (TL;DR, TOC, prologue, conclusion...).
     Suggest it in the opinion instead.
   * Targeted fixes only. Rewriting more than a sentence or two, or a whole paragraph: propose
     it in the chat and wait.
   * An obvious error in a formula or a fact (typo in a variable, wrong sign) is fixed and
     listed in the report. A doubtful one is only reported.
5. **Check** `git diff <article>`: every hunk must be explained by a checklist rule or a listed
   language/content fix. Verify that `image:` points to an existing file.
6. **Commit** the article and any asset it needed, by path:
   `git add <article.md> [<asset>...]` then
   `git commit -m "docs(<scope>): refresh to article template"` + attribution line.
   Scope = short article name already used in `git log` for that file (check with
   `git log --oneline -5 -- <article>`). The pre-commit hook bumps `last_modified_date` and
   may add a thumbnail (`THUMB ...`): that is expected. Never push.
7. **Follow-up issue.** Draft the GitHub issue (see "Follow-up issue" below), show it in the
   chat, and create it only after the user says OK. No follow-up to record: no issue.
8. **Report** in the chat (French), see "Report" below.
9. **Improve the skill, only if there is something to learn.** Most runs should add nothing:
   no lesson is the normal outcome, never look for one to fill the section. Propose a lesson
   (two at most) only if it would change what the skill does next time: a rule missed, a rule
   that was wrong, a new case. First check that `checklist.md` and `lessons.md` do not already
   cover it, even in other words; an error found by applying an existing rule is not a lesson.
   Write it to `lessons.md` or `checklist.md` only after the user agrees. A lesson that keeps
   coming back becomes a checklist rule.
10. **Log the run** in the history table of `_notes/refresh-article.md` (date, scope, commit,
    issue, one-line remark).

## Follow-up issue

The repo is public: factual tone, no gratuitous judgment. One issue per article, US English.

* Title: `refresh(<scope>): follow-ups`
* Label: `refresh` (create it once with `gh label create refresh --color 0e8a16
  --description "Follow-ups from the refresh-article skill"` if missing). Add `series-split`
  or `content-outdated` when relevant (same creation rule).
* Create with `gh issue create --title ... --label refresh --body-file <file>`, the body file
  in `$env:TEMP\40tude_refresh\`, deleted afterward.
* Body:

```markdown
Article: `docs/<path>/<article>.md`
Refresh commit: <sha>

## Done
- Short bullets grouped by area, plus the content fixes worth knowing (wrong formula...).

## Follow-ups
- [ ] One actionable item per box (add a TL;DR, convert img.png to webp, split into a series...)

## Flagged, not changed
- Doubtful content, dated data, dead links without replacement, early embeds.

## Opinion
- A few frank bullets: strengths, weaknesses, how a reader sees it today.
```

* A later commit that completes the follow-ups closes it with `Closes #<n>` in the commit
  body (the 50-char title rule stays).

## Report

Short, telegraphic, in French, in the chat:

* Three lines: what was done, the content errors fixed, the main follow-up.
* Link to the issue (or the draft if not yet created).
* **Leçons proposées** : the step 9 proposals. Nothing to propose: leave this line out.
* Commit hash.
