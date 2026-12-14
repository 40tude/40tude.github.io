---
published: true
lang: en-US
layout: default
title: Microsoft Pragmatic Rust Guidelines with Claude - History
description: How the ms-rust Claude skill started in 2025, why it was split, and the bugs found in 2026 before it became a plugin.
image: docs/06_programmation/rust/019_ms_rust/assets/img00.webp
twitter:
  card: summary_large_image
parent: Rust
#math: mathjax
nav_order: 601
date               : 2026-12-07 15:00:00
last_modified_date : 2026-12-14 09:49:54
---



# Microsoft Pragmatic Rust Guidelines with Claude - History
{: .no_toc }

From a hand-copied text file to a Claude Code plugin: one year of turning the Microsoft Pragmatic Rust Guidelines into something Claude actually uses
{: .lead }




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* This page tells the story behind the `ms-rust` plugin. To install and use it, read the [main article]({%link docs/06_programmation/rust/019_ms_rust/ms_rust.md%}) instead.
* Nov. 2025: one `SKILL.md` + Microsoft's `all.txt`, copied by hand in `~/.claude/skills`
* Nov. 2025: `all.txt` gets too big for Claude's `Read` tool, a PowerShell script splits it into 12 files
* Feb.-Apr. 2026: more cleaning (images, links), a GitHub repo
* Dec. 2026: the review for the plugin version finds 4 bugs in the old skill. Everything is rebuilt.

<div align="center">
<img src="./assets/img00.webp" alt="Judge Dredd in his helmet above the words Follow the Rules" width="600"/><br/>
<span>Rules evolve. So do the tools that enforce them.</span>
</div>



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## November 2025: one file and a SKILL.md

Claude Code had just introduced **skills**, and Microsoft offered its Pragmatic Rust Guidelines as a single text file for AI agents. Putting the two together was tempting. The first recipe was short:

```powershell
New-Item "$env:USERPROFILE/.claude/skills/ms-rust" -ItemType Directory
cd "$env:USERPROFILE/.claude/skills/ms-rust"
Invoke-WebRequest -Uri "https://microsoft.github.io/rust-guidelines/agents/all.txt" -OutFile "./rust-guidelines.txt"
code .
```

<div align="center">
<img src="./assets/img01.webp" alt="Windows File Explorer with %USERPROFILE% typed in the address bar" width="600" loading="lazy"/><br/>
<span>%USERPROFILE% in File Explorer, the GUI way to the .claude folder.</span>
</div>

Next to the text file, a `SKILL.md`:

```markdown
---
name: ms-rust
description: ALWAYS use this skill BEFORE writing or modifying ANY Rust code (.rs files), even for simple Hello World programs. Enforces Microsoft Rust coding guidelines, applies M-CANONICAL-DOCS documentation, adds compliance comments, and validates against rust-guidelines.txt. This skill is MANDATORY for all Rust development.
---

# Rust Development
This skill automatically enforces Rust coding standards and best practices when creating or modifying Rust code.

## Instructions

**CRITICAL**: This skill MUST be invoked for ANY Rust code operation, including:
- Creating new .rs files (even simple examples like Hello World)
- Modifying existing .rs files (any change, no matter how small)
- Reviewing Rust code
- Refactoring Rust code

**Process**:
1. Read the [rust-guidelines.txt](rust-guidelines.txt) to understand all compliance requirements
2. Before writing/modifying ANY Rust code, ensure edits are conformant to the guidelines
3. Apply proper M-CANONICAL-DOCS documentation format
4. Add compliance comments
5. Comments must ALWAYS be written in American English, unless the user explicitly requests 'write comments in French' or provides another clear instruction specifying a different comment language.
6. If the file is fully compliant, add a comment: `// Rust guideline compliant {date}`
```

Notice the capitals. At the time, I was convinced that ALWAYS, ANY, MUST and CRITICAL made a difference. A year later, a calm description triggers the skill just as well (see [What I learned]({%link docs/06_programmation/rust/019_ms_rust/ms_rust_01.md%}#7-what-i-learned)).

It worked. Claude asked permission to read the skill, then the guidelines, and the Fibonacci example came back documented, in English, with its `// Rust guideline compliant 2025-11-18` stamp. Notice also the `{date}`: nothing told Claude which date to put there, so the stamp said when the code was written, not which version of the rules it followed.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## November 28, 2025: 25,000 tokens

Then, one day, in red:

```text
Error: File content (25630 tokens) exceeds maximum allowed tokens (25000).
Please use offset and limit parameters to read specific portions of the file,
or use the GrepTool to search for specific content.
```

The guidelines had grown past what Claude's `Read` tool accepts in one go. I got in touch with the people in charge of the guidelines at Microsoft. Their answer, perfectly reasonable: the file will grow, not shrink.

So the file had to be split, and Claude had to discover the pieces as needed. A PowerShell script, `new-skill.ps1`, cut `all.txt` on its `---` separators, named each piece after its title, and copied a hand-written `SKILL.md` next to them.

<div align="center">
<img src="./assets/img03.webp" alt="PowerShell running new-skills.ps1: it writes 12 guideline files into ms-rust and copies SKILL.md, then asks to review it" width="600" loading="lazy"/><br/>
<span>The 2025 script: 12 files, then "review SKILL.md and copy the folder yourself".</span>
</div>

The result was copied by hand into `%USERPROFILE%\.claude\skills\`:

<div align="center">
<img src="./assets/img02.webp" alt="File Explorer on .claude skills ms-rust listing the 12 guideline files and SKILL.md" width="600" loading="lazy"/><br/>
<span>The skill folder: 12 numbered guideline files and SKILL.md.</span>
</div>

The new `SKILL.md` listed the 12 files with a few "use when" bullets each. That was the right idea, and it survived: the current plugin still works this way, with a generated index.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## February to April 2026: polishing

Claude Code evolved: custom slash commands were merged into skills, `SKILL.md` gained new frontmatter fields, skills followed the [Agent Skills](https://agentskills.io){:target="_blank"} open standard. I added two of the new fields:

```yaml
context: fork
user-invocable: false
```

The idea: run the skill in an isolated subagent, to keep the main conversation clean. It sounded smart. It was the worst change of the year, as we will see.

In April 2026, the script got more cleaning steps:
- the 5 images (`.png`) of the guidelines were replaced by a text description, since Claude cannot see them through a file read,
- links were removed, since Claude cannot follow them,
- 6 lints were commented out in the lint list, "not needed with edition 2024".

And the whole thing went to a [GitHub repo](https://github.com/40tude/ms_rust_skill){:target="_blank"}.

One more thing, on Microsoft's side this time. I had asked them for a date in `all.txt`, and the file now starts with `It was last generated on: ...`. That line became the version of the plugin.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## December 2026: the review

When I decided to turn the skill into a plugin, I first asked Claude to check everything. It had been a while, and I had forgotten a good part of it. Four bugs came out. All four were in the skill I used every day.

**1. The code examples were broken.** The link cleaning removed empty parentheses `()` left behind by deleted links. Everywhere. Code included. For months, Claude read examples like these:

```text
fn start_application -> Result<> {
pub fn foo {}
fn new -> Self {}
```

instead of `fn start_application() -> Result<(), AppError>`, `pub fn foo() {}`, `fn new() -> Self {}`.

**2. The guideline ids were gone.** The anchor cleaning also removed the id from every title: `## Magic Values are Documented (M-DOCUMENTED-MAGIC)` had become `## Magic Values are Documented`. The text cites ids everywhere ("see M-PANIC-ON-BUG"), and a reviewer needs them to point at a rule.

**3. The edition 2024 lints were wrong.** I checked each of the 6 commented lints on rustc and clippy 1.100:
- `ambiguous_negative_literals` and `redundant_imports` are `allow` by default. Not redundant at all.
- `redundant_type_annotations` and `renamed_function_params` belong to the `restriction` group, not to `pedantic`. Enabling `pedantic` alone does not fire them (tested).
- The only defensible point was `correctness`: the list lowers it from `deny` to `warn`.

So 4 useful lints out of 6 were disabled.

**4. `context: fork` hid the rules.** A forked skill runs in a subagent. That subagent read the guidelines, but it is the *main* agent that writes the code. The [official doc](https://code.claude.com/docs/en/skills){:target="_blank"} now says it plainly: reference content runs inline, and a fork that receives guidelines without a task "returns without meaningful output".

Meanwhile, Microsoft's file had moved on: from 90 KB to 136 KB, three new sections (Correctness, Macros, Project), two sections now empty (Library, Safety, whose content moved to Correctness). With numbered file names, inserting a section would have shifted every number, and broken every reference in `SKILL.md`. And `05_library_guidelines.md` was already an empty file.

None of these bugs made Claude fail visibly. It kept writing decent Rust, stamped "compliant". That is precisely why they lasted so long.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## What became of all this

Everything was rebuilt as a plugin: a build script that never touches code blocks, keeps the ids, uses stable file names, reads the date, and copies the lints verbatim. The skill runs inline, the lints moved to a dedicated command, and a reviewer subagent was added for audits. The [main article]({%link docs/06_programmation/rust/019_ms_rust/ms_rust.md%}) describes it.

The 2025-2026 version is not deleted. It lives in the [`legacy/`](https://github.com/40tude/ms_rust_skill/tree/main/legacy){:target="_blank"} folder of the repo: `new-skill.ps1`, its input, and the generated skill, bugs included.

You're welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions){:target="_blank"} on GitHub to help improve this article.
