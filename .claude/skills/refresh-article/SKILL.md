---
name: refresh-article
description: Bring an existing 40tude.fr article up to the current article template (front matter, title and lead, image and video blocks, links, section separators, language), commit it, then give an opinion on the article. Use when the user asks to refresh, update, modernize or "mettre au gout du jour" an article of the site, or types /refresh-article <path>.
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
7. **Report** in the chat (French), see "Report" below.
8. **Improve the skill.** Propose at most two lessons from this run (a rule missed, a rule that
   was wrong, a new case). Write them to `lessons.md` or `checklist.md` only after the user
   agrees. A lesson that keeps coming back becomes a checklist rule.

## Report

Short, telegraphic, in French:

* **Fait** : what changed, grouped by checklist area, plus each language or content fix worth
  mentioning (not every comma).
* **Signalé, non modifié** : doubtful content, early video embeds, broken or dead links that
  had no obvious replacement, oversized images.
* **Avis** : the article as a reader would see it today. Strengths, weaknesses, what would make
  it better (missing TL;DR or conclusion, outdated content, length vs ~3,000 words, a
  diagram that would help, a series split). Be frank, a few bullets.
* **Leçons proposées** : the step 8 proposals.
* Commit hash.
