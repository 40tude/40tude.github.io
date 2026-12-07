---
published: true
lang: en-US
layout: default
title: Microsoft Pragmatic Rust Guidelines with Claude
description: Make Claude Code follow the Microsoft Pragmatic Rust Guidelines. Install the ms-rust plugin, test it, keep it up to date.
image: docs/06_programmation/rust/019_ms_rust/assets/img00.webp
twitter:
  card: summary_large_image
parent: Rust
#math: mathjax
nav_order: 600
date               : 2025-11-19 01:00:00
last_modified_date : 2026-12-07 12:28:19
---



# Microsoft Pragmatic Rust Guidelines with Claude
{: .no_toc }

Make Claude Code follow the Microsoft Pragmatic Rust Guidelines, with a plugin we install in one command
{: .lead }




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* `ms-rust` is a Claude Code plugin built from the Microsoft Pragmatic Rust Guidelines. Before Claude writes or reviews Rust code, it reads the rules that apply to the task.
* One command installs it: `claude plugin install ms-rust --marketplace 40tude/ms_rust_skill`
* It also brings `/ms-rust:setup-lints` (the Microsoft lint set in `Cargo.toml`) and `rust-reviewer` (a read-only code reviewer)
* The plugin version is the date of the guidelines (`2026.11.30`). One command updates it, two commands remove it.
* Source on [GitHub](https://github.com/40tude/ms_rust_skill){:target="_blank"}. How it all started in 2025: [History page]({%link docs/06_programmation/rust/019_ms_rust/ms_rust_history.md%})
* Win11 + VS Code. Should work elsewhere but not tested.

<div align="center">
<img src="./assets/img00.webp" alt="Judge Dredd in his helmet above the words Follow the Rules" width="600"/><br/>
<span>Claude, meet the rules.</span>
</div>

{: .note }
> In a hurry? Jump to the [checklist](#3-checklist-install-and-test-the-plugin). Everything else explains what happens behind it.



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
## 1. Why?

Microsoft publishes the [Pragmatic Rust Guidelines](https://microsoft.github.io/rust-guidelines/guidelines/index.html){:target="_blank"}. Before being a set of rules for AI, it is a well-written book: about 90 guidelines, each with an id (`M-PANIC-ON-BUG`, `M-PUBLIC-DEBUG`...), a one-line "why", and examples. Think of the C++ Core Guidelines, but for Rust and much shorter.

Left alone, Claude writes Rust that compiles and works. But "works" is not "idiomatic", and it is certainly not "the way your team agreed to write Rust". Should this function panic or return an error? Does this public type implement `Debug`? Is this magic number explained? Claude will make a choice. We want it to make *the* choice described in the guidelines, and to tell us when it deviates.

The obvious idea is to paste the guidelines into every conversation. It doesn't scale. Microsoft offers the whole book as a single text file, `all.txt`, for AI agents. That file is about 34k tokens. Loading it in full at every Rust task is expensive, and too big for Claude's `Read` tool anyway (it stops at about 25k tokens).

What we want instead:
- Claude knows the guidelines **exist**, at almost no cost.
- When a Rust task shows up, it loads a short index.
- From that index it reads only the sections that matter: panics and `unsafe` for this function, documentation for that public API, and so on.

This is exactly what Claude Code **skills** are made for. And a **plugin** is the way to ship a skill (plus a few friends) so that anybody can install and update it with one command.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 2. What is in the plugin

The plugin is named `ms-rust`. It lives in a marketplace named `40tude`, which is simply my GitHub repo [40tude/ms_rust_skill](https://github.com/40tude/ms_rust_skill){:target="_blank"}. It contains three things:

| Component | Name in Claude Code | Who triggers it | What it does |
|---|---|---|---|
| Skill | `ms-rust:ms-rust` | Claude, automatically | Points Claude to the guideline files that match the task |
| Command | `/ms-rust:setup-lints` | You, once per project | Adds the Microsoft lint set to `Cargo.toml`, runs `cargo clippy` |
| Subagent | `ms-rust:rust-reviewer` | You, on request | Reviews Rust code, reports findings with guideline ids. Never edits files |



### How a skill works
{: .no_toc }

A skill is a folder with a `SKILL.md` file and, optionally, other files next to it. Here is what happens in a Claude Code session:

1. **At startup**, Claude only sees the **name** and the **description** of each skill. Ours says: *"Use BEFORE writing, modifying, refactoring or reviewing any Rust code (.rs files) or Cargo.toml..."*. A few dozen tokens.
2. **When we ask for Rust work**, Claude recognizes that the description matches and calls the skill. Only then is the full `SKILL.md` loaded: how to apply the rules, and an index of the 13 guideline files.
3. **Then Claude reads** `universal.md` (always), plus the files whose "Read when" matches the task. For a CLI tool that reads a file, that's typically `application.md`, `correctness.md` and `documentation.md`. Not the FFI or macro rules.

Here is one entry of that index, as Claude sees it:

```markdown
### `guidelines/correctness.md` - Correctness Guidelines
- Read when: Panics vs errors, panic messages, any `unsafe` code, soundness.
- Ids: M-PANIC-CONTINUATION, M-PANIC-IS-STOP, M-PANIC-MESSAGE, M-PANIC-ON-BUG, M-UNSAFE-IMPLIES-UB, M-UNSAFE, M-UNSOUND
```

This is called *progressive disclosure*: the 34k tokens are there, but Claude pays only for the part it needs.

The skill is a **reference** skill: it gives knowledge to the agent that writes the code. So it runs *inline*, in the main conversation. I insist on this point because my first version ran it in a separate subagent (`context: fork`), and that was a mistake: the subagent read the rules, and the agent writing the code never saw them. More on this in [section 7](#7-what-i-learned).



### The version is a date
{: .no_toc }

Microsoft now writes a line at the top of `all.txt`:

```text
It was last generated on: 2026-11-30
```

This date is the version of everything:
- the plugin version is `2026.11.30`,
- the skill tells Claude which guidelines date it applies,
- and Claude adds a stamp at the top of each compliant file: `// Rust guideline compliant 2026-11-30`.

Six months from now, one look at a source file tells us which edition of the rules it followed.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 3. Checklist: install and test the plugin

This is the part to follow line by line. I assume:
- Windows 11
- Rust installed (`rustup`, `cargo`)
- VS Code with the **Claude Code** extension, and you are logged in

Every command goes in a PowerShell terminal: WIN+X, then I. You can also use the terminal inside VS Code (CTRL+ù on a French keyboard, CTRL+` on a US one).



### 3.1 Check the prerequisites
{: .no_toc }

- [ ] Check Rust:

```powershell
cargo --version
```

- [ ] Expected: something like `cargo 1.100.1 (...)`. If the command is unknown, install Rust from [rustup.rs](https://rustup.rs/){:target="_blank"} first.

- [ ] Check the Claude Code command line (CLI):

```powershell
claude --version
```

- [ ] Expected: something like `2.1.330 (Claude Code)`.
- [ ] If the command is unknown: the VS Code extension does not always put `claude` in the PATH. Install the CLI, then **close and reopen** the terminal:

```powershell
irm https://claude.ai/install.ps1 | iex
```

- [ ] Run `claude --version` again. If `claude` asks you to log in at some point, follow the prompt: it is the same account as in VS Code.



### 3.2 Remove an old version of the skill (only if you followed the 2025 version of this article)
{: .no_toc }

- [ ] Check whether a hand-copied skill exists:

```powershell
Test-Path "$env:USERPROFILE\.claude\skills\ms-rust"
```

- [ ] If the answer is `True`, delete it. Otherwise Claude would have two Rust skills, and the old one has known bugs (see the [History page]({%link docs/06_programmation/rust/019_ms_rust/ms_rust_history.md%})):

```powershell
Remove-Item -Recurse -Force "$env:USERPROFILE\.claude\skills\ms-rust"
```



### 3.3 Install the plugin
{: .no_toc }

- [ ] Run:

```powershell
claude plugin install ms-rust --marketplace 40tude/ms_rust_skill
```

- [ ] Expected, at the end:

```text
Successfully added marketplace: 40tude (declared in user settings)
Successfully installed plugin: ms-rust@40tude (scope: user)
```

In one go, this command declares the marketplace `40tude` (my GitHub repo), downloads it, and installs the plugin for your user account. It is then active in **all** your projects.

{: .note }
> With a Claude Code older than 2.1.275, the one-step form does not exist. Use two commands instead: `claude plugin marketplace add 40tude/ms_rust_skill`, then `claude plugin install ms-rust@40tude`.



### 3.4 Check the installation
{: .no_toc }

- [ ] Run:

```powershell
claude plugin list
```

- [ ] Expected, among other plugins:

```text
  > ms-rust@40tude
    Version: 2026.11.30
    Scope: user
    Status: enabled
```

The version may be more recent than `2026.11.30`: it is the date of the latest guidelines.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img34.webp"
    alt="VS Code terminal showing the output of claude plugin list: ms-rust@40tude, version 2026.11.30, scope user, status enabled, followed by two other plugins"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Step 3.4: ms-rust@40tude is installed and enabled. Your list may show other plugins, or none.</figcaption>
</figure>



### 3.5 Create a test project
{: .no_toc }

- [ ] Run:

```powershell
cd $env:TEMP
cargo new test_ms_rust
code test_ms_rust
```

- [ ] VS Code opens on the project. If it was already open, the extension must start a **new** Claude session to see the plugin: close the Claude panel and open a new one.



### 3.6 Ask Claude for some Rust code
{: .no_toc }

- [ ] Open `src/main.rs`.
- [ ] Open the Claude panel and type:

```text
Modify main.rs to display the first 10 Fibonacci numbers.
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img36_01.webp"
    alt="VS Code with the default Hello World main.rs on the left and a new Claude Code panel on the right, the prompt Modify main.rs to display the first 10 Fibonacci numbers typed in the input box"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Step 3.6: a fresh project, a new Claude session, and the prompt ready to send. Click to zoom in.</figcaption>
</figure>

- [ ] Watch the steps Claude displays. In this order, we should see:
    - a call to the skill `ms-rust:ms-rust`,
    - the reading of `guidelines/universal.md`, then one or two other guideline files (`application.md`, `correctness.md`...),
    - only then, the edit of `main.rs`.
- [ ] Claude may ask permission to read files under `.claude\plugins\cache\40tude\...`: accept. These are the guideline files.
- [ ] Check the first line of `main.rs`:

```rust
// Rust guideline compliant 2026-11-30
```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img36_02.webp"
    alt="VS Code after the prompt. In the editor, main.rs starts with the comment Rust guideline compliant 2026-11-30, highlighted. In the Claude panel, the steps read: ms-rust:ms-rust skill (highlighted), Read main.rs, Read universal.md, Read Cargo.toml, Write main.rs, then cargo run"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Step 3.6: the skill is called first, universal.md is read, and only then is main.rs written. The stamp is on line 1.</figcaption>
</figure>



- [ ] Read Claude's summary. It usually names a few guideline ids (`M-DOCUMENTED-MAGIC` for a named constant, for example) and explains any rule it chose not to apply. During my tests it skipped `M-MIMALLOC-APPS` (use the mimalloc allocator) for a tiny program, and said why.
- [ ] Run the program:

```powershell
cargo run
```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img36_03.webp"
    alt="VS Code terminal below the generated main.rs: cargo run prints F(0) = 0 up to F(9) = 34"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Step 3.6: cargo run prints the first 10 Fibonacci numbers.</figcaption>
</figure>



### 3.7 Add the Microsoft lints
{: .no_toc }

- [ ] In the Claude panel, type:

```text
/ms-rust:setup-lints
```

- [ ] Claude adds `[lints.rust]` and `[lints.clippy]` to `Cargo.toml`, copied from Microsoft's list, then runs `cargo clippy` and reports the warnings.
- [ ] On a fresh project, expect warnings from `clippy::cargo_common_metadata`: `Cargo.toml` has no `description`, `license`, `repository`... Claude explains how to add them, or how to opt out for a private program. It does not fix anything without asking.


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img37.webp"
    alt="VS Code after /ms-rust:setup-lints. In the editor, Cargo.toml now holds [lints.rust] and [lints.clippy] sections. In the Claude panel, a summary: lint set added, cargo clippy reports 5 cargo_common_metadata warnings for missing description, license, repository, keywords and categories, nothing fixed, and a question about how to handle them"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Step 3.7: the Microsoft lints are in Cargo.toml. Claude reports the 5 metadata warnings and asks before fixing anything.</figcaption>
</figure>





### 3.8 Ask for a review
{: .no_toc }

- [ ] In the Claude panel, type:

```text
Review this crate with rust-reviewer.
```

- [ ] Claude hands the job to the `rust-reviewer` subagent. It reads the guidelines, the code, runs `cargo clippy`, and returns a report: **Must fix**, **Should fix**, **Consider**, each finding with a file, a line, and a guideline id.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img38.webp"
    alt="Claude panel showing the review requested with the prompt Review this crate with rust-reviewer (highlighted). The report lists under Should fix the 5 cargo_common_metadata warnings with three ways to clear them, then optional suggestions citing M-MIMALLOC-APPS and M-MSRV, and a note on the overflow limit of the sequence"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Step 3.8: the rust-reviewer report. Each suggestion cites a guideline id (M-MIMALLOC-APPS, M-MSRV) or a lint name.</figcaption>
</figure>



### If something does not work
{: .no_toc }

- `claude plugin list` does not show `ms-rust@40tude`: run the install command of step 3.3 again and read its error message.
- The plugin is listed but Claude never calls the skill: open a **new** Claude session (the list of skills is built at startup). In the panel, type `/` and look for `ms-rust:ms-rust` in the list.
- The skill is called but no guideline file is read: check that you accepted the read permission of step 3.6.
- Still stuck? Open a [discussion](https://github.com/40tude/40tude.github.io/discussions){:target="_blank"}.

That's it. From now on, every Rust task in every project goes through the guidelines.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 4. Six months later: update the plugin

Microsoft keeps working on the guidelines. Between February and November 2026, `all.txt` grew from 90 to 136 KB and gained three sections (Correctness, Macros, Project). When a new version comes out, I rebuild the plugin ([section 6](#6-behind-the-scenes-how-i-maintain-the-plugin)). On your side, here is what to do.



### Which version do I have?
{: .no_toc }

Two ways:
- `claude plugin list` shows `Version: 2026.11.30`.
- The stamp at the top of the files Claude wrote: `// Rust guideline compliant 2026-11-30`.

The latest date is the one written on Microsoft's [Agents & LLMs page](https://microsoft.github.io/rust-guidelines/agents/index.html){:target="_blank"}, in `all.txt`, and in the [README](https://github.com/40tude/ms_rust_skill){:target="_blank"} of the repo.



### Update by hand
{: .no_toc }

- [ ] Refresh the marketplace (download the latest version of the repo):

```powershell
claude plugin marketplace update 40tude
```

- [ ] Update the plugin:

```powershell
claude plugin update ms-rust@40tude
```

- [ ] Check with `claude plugin list`, then open a new Claude session.



### Or let Claude Code do it
{: .no_toc }

Auto-update is on by default for Anthropic's marketplaces, but **off** for third-party ones like `40tude`. To turn it on:
- [ ] Run `claude` in a terminal (the interactive CLI), then type `/plugin`.
- [ ] Go to the **Marketplaces** tab, select `40tude`, and enable auto-update.

Claude Code then checks for a new version at startup.



### What about my existing files?
{: .no_toc }

Nothing breaks. Files stamped `2026-11-30` stay as they are. The next time Claude modifies one of them, it applies the new rules and updates the date of the stamp. No need to rewrite a whole project.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 5. Nine months later: remove the plugin

Maybe the rules do not fit your projects. Maybe you found something better. Either way, you are not locked in: the plugin leaves in two commands, and it leaves nothing behind in your code.



### Just a pause?
{: .no_toc }

If you only want to see how Claude writes Rust *without* the guidelines, don't uninstall. Disable:

```powershell
claude plugin disable ms-rust@40tude
```

Then open a new Claude session. To come back, run `claude plugin enable ms-rust@40tude` and open a new session again.



### Remove it for good
{: .no_toc }

- [ ] Uninstall the plugin:

```powershell
claude plugin uninstall ms-rust@40tude
```

- [ ] Expected:

```text
Successfully uninstalled plugin: ms-rust (scope: user)
```

- [ ] Forget the marketplace (my GitHub repo), so that Claude Code no longer checks it for updates:

```powershell
claude plugin marketplace remove 40tude
```

- [ ] Expected:

```text
Successfully removed marketplace: 40tude
```

- [ ] Check with `claude plugin list`: `ms-rust@40tude` is gone. Open a new Claude session.
- [ ] Optional: a copy of the downloaded files may stay on disk. It is no longer used. To delete it:

```powershell
Remove-Item -Recurse -Force "$env:USERPROFILE\.claude\plugins\cache\40tude"
```



### What stays in my projects?
{: .no_toc }

Only what you accepted along the way, and all of it is plain Rust:
- the `// Rust guideline compliant 2026-11-30` stamps at the top of the files. They are comments, so the compiler ignores them. Keep them as a trace, or delete them.
- the `[lints.rust]` and `[lints.clippy]` sections added by `/ms-rust:setup-lints`. They do not depend on the plugin: `cargo clippy` keeps using them. If you don't want them anymore, delete the two sections from `Cargo.toml`.

Changed your mind? The install command of [step 3.3](#33-install-the-plugin) brings everything back.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 6. Behind the scenes: how I maintain the plugin

This section is for the curious, and for future me. The plugin is not written by hand: a PowerShell 7 script builds it from Microsoft's `all.txt`. Here is the layout of the repo:

```text
ms_rust_skill/
│   README.md
├───.claude-plugin/
│       marketplace.json              the "40tude" marketplace, lists the plugin
├───plugins/ms-rust/
│   ├───.claude-plugin/plugin.json    name, version (the date)
│   ├───skills/ms-rust/
│   │       SKILL.md                  generated: rules + index
│   │       guidelines/*.md           generated: one file per section
│   ├───skills/setup-lints/
│   │       SKILL.md
│   │       lints.toml                generated: Microsoft's lint set, verbatim
│   └───agents/rust-reviewer.md
├───tools/
│       build.ps1                     the build script
│       SKILL.template.md             template of the generated SKILL.md
│       all.txt                       the source, versioned with the rest
└───legacy/                           the 2025-2026 version, for the record
```



### The update loop
{: .no_toc }

When Microsoft publishes a new `all.txt`:

- [ ] Download it and rebuild everything:

```powershell
./tools/build.ps1 -Download
```

- [ ] Read the output. A normal run looks like this:

```text
Guidelines date: 2026-11-30 -> plugin version 2026.11.30
Wrote lints.toml
Wrote guidelines/ai.md                         5 ids  ~ 1802 tokens
...
Wrote guidelines/libs_ux.md                   14 ids  ~ 6410 tokens
Wrote SKILL.md (78 lines)
plugin.json version: 2026.11.30
Done: 13 guideline files, 90 ids, ~32189 tokens in total.
√ Validation passed
```

- [ ] Review the changes with `git diff`. Since `all.txt` is versioned too, the diff shows exactly what Microsoft changed, and how it landed in the plugin.
- [ ] Test (see below), then commit and push. Users get the new version with the commands of [section 4](#4-six-months-later-update-the-plugin).



### What the script does
{: .no_toc }

1. **Reads the date.** It looks for the line `It was last generated on: YYYY-MM-DD` by pattern, not by line number. No date, no build: the script stops instead of shipping an unversioned plugin.
2. **Extracts the lint set.** The two TOML blocks (`[lints.rust]`, `[lints.clippy]`) are copied verbatim into `lints.toml`, before any cleaning.
3. **Cleans the prose, never the code.** Links become plain text (Claude cannot follow them), the 5 images become a text description, mdBook tags and anchors go away. Code blocks are copied untouched. This matters, see [section 7](#7-what-i-learned).
4. **Splits by section.** One file per section, skipping empty ones. File names are stable (`universal.md`, `libs_ux.md`), with no number: when Microsoft inserts a section, nothing shifts.
5. **Generates `SKILL.md`** from the template: the date, plus the index (title, "Read when", ids) of each file.
6. **Writes the version** in `plugin.json` and runs `claude plugin validate`.

Here is the heart of step 3, the function that applies a cleaning only outside code blocks:

```powershell
function Update-Prose([string[]]$Lines, [scriptblock]$Transform) {
    $out = [System.Collections.Generic.List[string]]::new()
    $prose = [System.Collections.Generic.List[string]]::new()
    $inFence = $false
    foreach ($line in $Lines) {
        $isFence = $line -match '^\s*(>\s*)*```'
        if ($inFence) {
            $out.Add($line)
            if ($isFence) { $inFence = $false }
            continue
        }
        if ($isFence) {
            if ($prose.Count) { $out.AddRange([string[]]((& $Transform ($prose -join "`n")) -split "`n")); $prose.Clear() }
            $out.Add($line)
            $inFence = $true
            continue
        }
        $prose.Add($line)
    }
    if ($prose.Count) { $out.AddRange([string[]]((& $Transform ($prose -join "`n")) -split "`n")) }
    return , $out.ToArray()
}
```



### When the script complains
{: .no_toc }

The script warns instead of guessing:
- **`New section '...': add a hint to $ReadWhen`**: Microsoft added a section. The file is generated and listed in the index, but without a "Read when" hint. I add one line to the `$ReadWhen` table at the top of `build.ps1`, then rebuild.
- **`Image pattern not found`** or **`Images left`**: an image was added or changed. I describe it in text in the `$ImageReplacements` table.
- **`... is ~N tokens (limit 20000): split it`**: a section became too big for Claude's `Read` tool. Not the case today (the largest is about 6.4k tokens).



### A fix without a new all.txt
{: .no_toc }

If I improve the plugin itself (a better hint, a fix in `rust-reviewer`) while Microsoft has not published anything new, the version must still change, otherwise nobody gets the fix:

```powershell
./tools/build.ps1 -Revision 1     # version 2026.11.30.1
```



### Testing before a push
{: .no_toc }

Claude Code can load a plugin straight from a folder, without installing it, with `--plugin-dir`. Combined with `-p` (non-interactive mode), it makes a quick test. I first disable the installed copy, so the two do not compete:

```powershell
claude plugin disable ms-rust@40tude
cd $env:TEMP
cargo new test_plugin
cd test_plugin
claude -p "Modify src/main.rs to display the first 10 Fibonacci numbers." --plugin-dir C:\path\to\ms_rust_skill\plugins\ms-rust
claude plugin enable ms-rust@40tude
```

Then I check the same things as in the checklist: the skill is called, `universal.md` is read, the stamp has the new date. Before the first release I ran four scenarios: an edit in an existing project, a new project from an empty folder, `/ms-rust:setup-lints`, and a review with `rust-reviewer`. They cost about 1.70 USD in total.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 7. What I learned

**The stamp is a claim, not a proof.** During the tests, Claude created a small CLI, stamped it `Rust guideline compliant`, and moved on. Then I asked `rust-reviewer` to check that same code. It enabled the Microsoft lints for its check, found two warnings in the tests (`assertions_on_result_states`), and pointed out that the stamp was premature. Fair enough. The stamp says *which* rules Claude tried to follow. The lints (`/ms-rust:setup-lints`) and the reviewer say whether it actually did. Use them.

**Reference content runs inline.** My previous version declared `context: fork` in `SKILL.md`, which runs a skill in a separate subagent. Good idea for a task ("go audit this folder"), bad idea for knowledge. The [official doc](https://code.claude.com/docs/en/skills){:target="_blank"} says it plainly: a forked subagent that receives guidelines but no task "returns without meaningful output". The agent writing the code needs the rules in *its* context.

**Shouting is not needed.** The 2025 version used ALWAYS, MANDATORY, CRITICAL everywhere. The current description is calm and precise ("Use BEFORE writing, modifying, refactoring or reviewing any Rust code"), and the skill triggered in every test, including in an empty folder where no `.rs` file existed yet.

**Write rules that last.** Claude does not re-read a skill at every turn. So `SKILL.md` gives *standing* instructions ("these rules apply to every Rust change for the rest of the conversation") rather than one-time steps.

**Clean the prose, not the code.** My 2025 script removed `()` to clean up links... everywhere, code included. For months, Claude read examples like `fn main {` and `Result<>`. Nobody noticed, Claude included. Lesson: when a script transforms a document, check that what must not change did not change. The new build counts function calls and `()` in the source and in the output: 144/144, 163/163.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 8. Webliography

The plugin
* [40tude/ms_rust_skill](https://github.com/40tude/ms_rust_skill){:target="_blank"}: the plugin, the build script, the legacy version
* [History page]({%link docs/06_programmation/rust/019_ms_rust/ms_rust_history.md%}): how it started, and the bugs of the first version

Microsoft
* [Pragmatic Rust Guidelines](https://microsoft.github.io/rust-guidelines/guidelines/index.html){:target="_blank"}: the book online
* [Agents & LLMs](https://microsoft.github.io/rust-guidelines/agents/index.html){:target="_blank"}: `all.txt`, the source of truth
* [microsoft/rust-guidelines](https://github.com/microsoft/rust-guidelines){:target="_blank"} on GitHub

Claude Code
* [Extend Claude with skills](https://code.claude.com/docs/en/skills){:target="_blank"}
* [Plugins](https://code.claude.com/docs/en/plugins){:target="_blank"} and [plugin marketplaces](https://code.claude.com/docs/en/plugin-marketplaces){:target="_blank"}
* [Subagents](https://code.claude.com/docs/en/sub-agents){:target="_blank"}

Rust and C++
* [Rust API Guidelines Checklist](https://rust-lang.github.io/api-guidelines/checklist.html){:target="_blank"}
* [C++ Core Guidelines](https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines){:target="_blank"}

The talk where the Pragmatic Rust Guidelines are presented (the end of the video):

<figure style="max-width: 560px; margin: auto;">
    <div style="position: relative; padding-bottom: 56.25%; height: 0;">
        <iframe loading="lazy"
        src="https://www.youtube.com/embed/uDtMuS7BExE"
        title="Talk presenting the Microsoft Pragmatic Rust Guidelines"
        style="position: absolute; inset: 0; width: 100%; height: 100%;"
        allowfullscreen>
        </iframe>
    </div>
    <figcaption style="text-align: center;">The Pragmatic Rust Guidelines are presented at the end of the talk.</figcaption>
</figure>

You're welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions){:target="_blank"} on GitHub to help improve this article.
