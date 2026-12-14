---
published: true
author: 40tude
lang: en-US
layout: default
title: "Claude Code Rust Skill: Microsoft Rust Guidelines Plugin - 01"
description: "Behind the ms-rust Claude Code plugin: the PowerShell build script, a daily GitHub Action watching Microsoft's all.txt, and lessons learned."
image: docs/06_programmation/rust/019_ms_rust/assets/img36_02.webp
twitter:
  card: summary_large_image
parent: Rust
#math: mathjax
nav_order: 600.1
date               : 2025-11-19 01:01:00
last_modified_date : 2026-12-14 09:49:54
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Episode 01
{: .no_toc .fs-5 }


{: .note }
> This post is a series of **2 episodes**. How to make Claude Code follow the Microsoft Pragmatic Rust Guidelines with the `ms-rust` plugin, from the user's checklist to the maintainer's workshop.
>
> * [Episode 00]({%link docs/06_programmation/rust/019_ms_rust/ms_rust.md%}): why a plugin, what it contains, then how to install, test, update and remove it, step by step.
> * [Episode 01]({%link docs/06_programmation/rust/019_ms_rust/ms_rust_01.md%}) **(you are here)**: how the plugin is built from Microsoft's `all.txt`, the GitHub Action that watches for new guidelines, and what I learned.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* `ms-rust` is not written by hand: a PowerShell script, `build.ps1`, generates it from Microsoft's `all.txt`, which is versioned in the repo
* A daily GitHub Action watches Microsoft's `all.txt` and opens a pull request when the guidelines change
* The check ignores the date line of `all.txt`: Microsoft republishes the book, and changes that date, even when no rule changed
* Nothing is merged automatically: each update is validated with `claude plugin validate` and tested with `--plugin-dir` before a push
* Lessons learned: the stamp is a claim, not a proof; reference skills run inline; clean the prose, never the code



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img36_02.webp"
    alt="VS Code after the prompt. In the editor, main.rs starts with the comment Rust guideline compliant 2026-11-30, highlighted. In the Claude panel, the steps read: ms-rust:ms-rust skill (highlighted), Read main.rs, Read universal.md, Read Cargo.toml, Write main.rs, then cargo run"
    style="max-width: 100%; height: auto;"
/>
<figcaption>The skill at work, as seen in episode 00. The date of the stamp on line 1 is the version that the build script of this episode writes.</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}

- TOC
{:toc}




In the [previous episode]({%link docs/06_programmation/rust/019_ms_rust/ms_rust.md%}), we installed the `ms-rust` plugin, watched Claude read the guidelines before writing a single line of Rust, added the Microsoft lints, asked for a review, then saw how to update and remove the plugin. Time to look behind the scenes: how the plugin is built, how a robot tells me when Microsoft changes the guidelines, and what I learned along the way.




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

The tree above omits one folder: `.github/workflows/`. It holds the robot that watches Microsoft for me. It gets its own subsection below, right after the update loop.


<!-- ###################################################################### -->
### The update loop
{: .no_toc }

When Microsoft publishes a new `all.txt`, a pull request usually shows up on its own (see [the next subsection](#watching-alltxt-with-a-github-action)), with steps 1 and 2 already done. Here is the full loop, by hand:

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
- [ ] Test (see below), then commit and push. Users get the new version with the commands of [section 4]({%link docs/06_programmation/rust/019_ms_rust/ms_rust.md%}#4-six-months-later-update-the-plugin).


<!-- ###################################################################### -->
### Watching all.txt with a GitHub Action
{: .no_toc }

The loop above has a weak spot: its first line. "When Microsoft publishes a new `all.txt`"... how do I know? Microsoft sends no notification, and their repo has no releases, so the GitHub "Watch > Releases" button never fires. Worse, `all.txt` is not even stored in their repo: a script builds it each time they publish the book. Checking the page by hand every week? I know myself, I would forget after a month.

So I handed the job to a robot: a **GitHub Action**. I had never written one for a real need, so here is the walkthrough I would have liked to read.

**What a GitHub Action is.** GitHub lends us a brand-new virtual machine (a **runner**, here an Ubuntu), runs the commands we describe, then throws the machine away. The description lives in a YAML file in the `.github/workflows/` folder of the repo. As soon as the file is pushed, GitHub picks it up. On a public repo, it is free.

I had actually used one before, without paying much attention. My GitHub profile page shows a stats card, and that card is an SVG regenerated every night by a workflow in the [40tude/40tude](https://github.com/40tude/40tude){:target="_blank"} repo: start at 03:17 UTC, clone the repo, run a Python script that redraws the SVG, commit it if it changed. Same skeleton here, with one difference: the stats card can go straight to `main`, a new version of the guidelines cannot. A human (me) must read it first. So instead of committing, the robot opens a **pull request**, and GitHub emails me about it.

**The vocabulary**, in the order it appears in the file:
- **Workflow**: the whole YAML file, here `check-upstream.yml`.
- **Trigger** (`on:`): what starts the workflow. Here, two triggers: `schedule`, a timer in cron [syntax]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic), and `workflow_dispatch`, which adds a "Run workflow" button in the **Actions** tab of the repo. Very handy to test without waiting for tomorrow.
- **Permissions**: each run receives a temporary key, the `GITHUB_TOKEN`, valid on this repo only. By default it can only read. The workflow asks for exactly what it needs: push a branch, open a pull request.
- **Job**: a group of steps running on the same machine. One is enough here.
- **Step**: one action. Either a shell command (`run:`), or a ready-made brick published by someone else (`uses:`).

**The date trap.** Before the file itself, one subtlety. The obvious test is "is Microsoft's `all.txt` different from mine?". It does not work. Remember the line `It was last generated on: 2026-11-30`? It is not the date of the last change in the guidelines, it is the date of the last *publication of the book*. Microsoft republishes on every push to their repo: a typo fixed in their README, a CI tweak... and `all.txt` gets a new date while not a single rule changed. Comparing the raw files would raise false alarms. So the workflow compares the files **without the date line**:

| What changed at Microsoft | Content without the date | Result |
|---|---|---|
| README, CI, book style | identical | nothing, no email |
| A guideline | different | rebuild, pull request |

The date is not thrown away, though. It is ignored only to *decide* whether to act. When there is something to do, `build.ps1` reads it as usual, and it becomes the new plugin version.

**The workflow.** Here is the file, with fewer comments than the [real one](https://github.com/40tude/ms_rust_skill/blob/main/.github/workflows/check-upstream.yml){:target="_blank"}:

{% raw %}
```yaml
name: Check upstream all.txt

on:
  schedule:
    - cron: "17 6 * * *"        # every day, 06:17 UTC
  workflow_dispatch:            # "Run workflow" button

permissions:
  contents: write               # push a branch
  pull-requests: write          # open a pull request

jobs:
  check:
    runs-on: ubuntu-latest
    defaults:
      run:
        shell: bash
    steps:
      - name: Checkout
        uses: actions/checkout@v7

      - name: Compare with upstream
        id: compare
        run: |
          url=https://microsoft.github.io/rust-guidelines/agents/all.txt
          curl -fsSL "$url" -o "$RUNNER_TEMP/all.txt"
          strip() { grep -v '^It was last generated on:' "$1"; }
          if diff -q --strip-trailing-cr <(strip tools/all.txt) <(strip "$RUNNER_TEMP/all.txt") > /dev/null; then
            echo "Guidelines unchanged."
            echo "changed=false" >> "$GITHUB_OUTPUT"
          else
            date=$(grep -oP 'It was last generated on:\s*\K\d{4}-\d{2}-\d{2}' "$RUNNER_TEMP/all.txt")
            echo "changed=true" >> "$GITHUB_OUTPUT"
            echo "date=$date" >> "$GITHUB_OUTPUT"
          fi

      - name: Rebuild plugin
        if: steps.compare.outputs.changed == 'true'
        run: |
          cp "$RUNNER_TEMP/all.txt" tools/all.txt
          pwsh -NoProfile -File tools/build.ps1 2>&1 | tee "$RUNNER_TEMP/build.log"

      - name: Write PR body
        if: steps.compare.outputs.changed == 'true'
        run: |
          # checklist + build log -> $RUNNER_TEMP/pr-body.md (see the real file)

      - name: Open or update pull request
        if: steps.compare.outputs.changed == 'true'
        uses: peter-evans/create-pull-request@v8
        with:
          branch: upstream/all-txt
          title: "Rebuild from all.txt of ${{ steps.compare.outputs.date }}"
          commit-message: "feat: rebuild from all.txt of ${{ steps.compare.outputs.date }}"
          body-path: ${{ runner.temp }}/pr-body.md
          labels: upstream-update
          assignees: 40tude
```
{% endraw %}

Let's read it from top to bottom:

1. **`cron: "17 6 * * *"`**: five fields, minute, hour, day of month, month, day of week, always in UTC. So 06:17 every day. Why 17 and not 00? Many workflows in the world start on the hour, and GitHub then delays them. An odd minute avoids the rush. The stats card uses the same trick.
2. **Checkout**: the runner starts empty. `actions/checkout` is the official brick that clones our repo into it. The `@v7` pins its major version.
3. **Compare with upstream**: plain bash. `curl` downloads `all.txt` into `$RUNNER_TEMP`, a scratch folder of the runner, outside the repo. The small `strip` function removes the date line, `diff -q` compares (`--strip-trailing-cr` ignores Windows vs Linux line endings). The interesting part is `$GITHUB_OUTPUT`: writing `changed=true` into it is **how a step passes a value to the next ones**. They read it back as `steps.compare.outputs.changed`, thanks to the `id: compare` of the step.
4. **`if:` on the next steps**: when the guidelines did not change, the three last steps are skipped (grayed out in the Actions tab), and the run ends green, silently. That is the case most days.
5. **Rebuild plugin**: PowerShell 7 is preinstalled on GitHub's Ubuntu runners, so `build.ps1` runs as is. I copy the file just compared rather than calling `-Download`: we build exactly what we compared, no second download. `tee` shows the output in the log *and* saves it for the pull request. The final `claude plugin validate` of the script is skipped on its own, since Claude Code is not installed on the runner. Validation happens later, on my machine.
6. **Write PR body**: prepares the description of the pull request: a checklist (read the warnings, review the diff, validate and test) plus the build log in a foldable block.
7. **Open or update pull request**: [peter-evans/create-pull-request](https://github.com/peter-evans/create-pull-request){:target="_blank"} is a widely used brick that creates the branch, commits, pushes, and opens the pull request. The branch name is fixed (`upstream/all-txt`): if a pull request from a previous run is still open, it is **updated** instead of opening a new one every morning. `assignees` makes sure GitHub emails me.

**Two emails, zero code.** GitHub sends an email when a pull request is assigned to me: that is the "new guidelines" alert. And if the workflow fails one day (say Microsoft changes the format and `build.ps1` stops with "No 'It was last generated on' line"), GitHub emails too: failed scheduled runs are reported to the person who set them up. Both cases are covered without writing a single line of mail code.

**One-time setup.** By default, GitHub forbids workflows from opening pull requests. The switch is in the repo settings: *Settings > Actions > General > Allow GitHub Actions to create and approve pull requests*. The label `upstream-update` must also exist (*Issues > Labels*, or `gh label create`).

**How I tested it.** First a manual run with the "Run workflow" button: green, "Guidelines unchanged.", expected since my `all.txt` was up to date. That proves the no-news path, not the interesting one. To trigger a pull request without waiting for Microsoft, I created a throwaway branch, `test/upstream-check`, added a fake line at the end of its `tools/all.txt`, and started the workflow *on that branch*:

```powershell
gh workflow run check-upstream.yml --ref test/upstream-check
```

The workflow saw a difference, rebuilt, and opened a pull request **into the test branch**, not into `main`. The email arrived. Then I closed the pull request and deleted both branches.

That test taught me one more thing. The pull request modified a single file: `tools/all.txt` (the fake line was gone). Every generated file was byte-identical to the one built on my Windows machine. Good news: on a real update, the diff will show Microsoft's changes, not noise caused by Linux vs Windows.

**When the email arrives**, the update loop shrinks. I fetch the branch of the pull request, then validate and test:

```powershell
gh pr checkout <number>
claude plugin validate .
```

Then the tests of the next subsections, and I merge the pull request on GitHub. Nothing is ever merged automatically.

{: .warning }
> **The 60-day rule.** On a public repo, GitHub pauses scheduled workflows after 60 days without activity (no commit, no merged pull request). It sends a warning email first. A quiet repo that waits for Microsoft is exactly that case. To resume: **Actions** tab, "Check upstream all.txt", **Enable workflow**. It is written in the README, because I will forget.


<!-- ###################################################################### -->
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


<!-- ###################################################################### -->
### When the script complains
{: .no_toc }

The script warns instead of guessing:
- **`New section '...': add a hint to $ReadWhen`**: Microsoft added a section. The file is generated and listed in the index, but without a "Read when" hint. I add one line to the `$ReadWhen` table at the top of `build.ps1`, then rebuild.
- **`Image pattern not found`** or **`Images left`**: an image was added or changed. I describe it in text in the `$ImageReplacements` table.
- **`... is ~N tokens (limit 20000): split it`**: a section became too big for Claude's `Read` tool. Not the case today (the largest is about 6.4k tokens).


<!-- ###################################################################### -->
### A fix without a new all.txt
{: .no_toc }

If I improve the plugin itself (a better hint, a fix in `rust-reviewer`) while Microsoft has not published anything new, the version must still change, otherwise nobody gets the fix:

```powershell
./tools/build.ps1 -Revision 1     # version 2026.11.30.1
```


<!-- ###################################################################### -->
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

**Compare the content, not the stamp.** My first idea for the robot was "alert me when `all.txt` changes". But its date changes every time Microsoft republishes the book, even for a typo in their README. A version stamp tells *when* a file was produced, not *whether* its content changed. To detect a real change, compare without the stamp, then use the stamp to name the new version.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 8. Webliography

The plugin
* [40tude/ms_rust_skill](https://github.com/40tude/ms_rust_skill){:target="_blank"}: the plugin, the build script, the legacy version
* [History page]({%link docs/06_programmation/rust/019_ms_rust/ms_rust_history.md%}){:target="_blank"}: how it started, and the bugs of the first version

Microsoft
* [Pragmatic Rust Guidelines](https://microsoft.github.io/rust-guidelines/guidelines/index.html){:target="_blank"}: the book online
* [Agents & LLMs](https://microsoft.github.io/rust-guidelines/agents/index.html){:target="_blank"}: `all.txt`, the source of truth
* [microsoft/rust-guidelines](https://github.com/microsoft/rust-guidelines){:target="_blank"} on GitHub

GitHub Actions
* [Understanding GitHub Actions](https://docs.github.com/en/actions/get-started/understand-github-actions){:target="_blank"}: the vocabulary (workflow, job, step, runner)
* [check-upstream.yml](https://github.com/40tude/ms_rust_skill/blob/main/.github/workflows/check-upstream.yml){:target="_blank"}: the workflow of this article, fully commented
* [peter-evans/create-pull-request](https://github.com/peter-evans/create-pull-request){:target="_blank"}: the brick that opens the pull request
* [40tude/40tude](https://github.com/40tude/40tude){:target="_blank"}: another daily workflow, the stats card of my GitHub profile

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
        title="Mark Russinovich: From Blue Screens to Orange Crabs, Microsoft's Rusty Revolution (RustConf 2025)"
        style="position: absolute; inset: 0; width: 100%; height: 100%;"
        allowfullscreen>
        </iframe>
    </div>
    <figcaption style="text-align: center;">The Pragmatic Rust Guidelines are presented at the end of the talk.</figcaption>
</figure>

You're welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions){:target="_blank"} on GitHub to help improve this article.





----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 00: Install and use the plugin]({%link docs/06_programmation/rust/019_ms_rust/ms_rust.md%}) | [Back to episode 00: Install and use the plugin ↺]({%link docs/06_programmation/rust/019_ms_rust/ms_rust.md%}) |
