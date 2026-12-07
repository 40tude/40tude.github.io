---
published: true
lang: en-US
layout: default
title: "From Zero to Ready to Contribute: Illustrated with Microsoft Edit - 01"
description: "From zero to ready to contribute, episode 01: preparing, opening and updating our first pull request on the Microsoft Edit project."
image: docs/06_programmation/rust/018_msedit/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 461
date               : 2025-11-07 13:00:00
last_modified_date : 2026-12-07 09:12:03
---


# From Zero to Ready to Contribute: Illustrated with Microsoft Edit
{: .no_toc }


From zero to ready to contribute, episode 01: preparing, opening and updating our first pull request on the Microsoft Edit project.
{: .lead }



## This is Episode 01
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **2 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/018_msedit/ms_edit.md%}): Fork, Rust nightly toolchain, first build, branches, staying in sync, project structure, error handling, and debugging.
> * [Episode 01]({%link docs/06_programmation/rust/018_msedit/ms_edit_01.md%}) **(you are here)**: Creating a pull request, from the first commit to the merge.


## TL;DR
{: .no_toc }

* In [Episode 00]({%link docs/06_programmation/rust/018_msedit/ms_edit.md%}) we forked Microsoft Edit, installed the nightly toolchain, built the project, explored the codebase and learned to debug it
* Now we create our first pull request and learn how to keep it up to date
* Environment used: **Windows 11 + VSCode + GitHub**.

<div align="center">
<img src="./assets/img00.webp" alt="The WOPR War Operation Plan Response screen from WarGames listing games from Chess to Global Thermonuclear War" width="900" loading="lazy"/><br/>
<span>From Zero to Ready to Contribute: Illustrated with Microsoft Edit.</span>
</div>


## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}



## 13. Create a Pull Request

No, the plan is NOT to spam the team but to study a scenario.

It is Sunday morning. It is raining... Ok, let's open a terminal in VSCode.



Below I call:

| Term                 | Description                                             |
|----------------------|---------------------------------------------------------|
| upstream             | Original project on GitHub (source)                     |
| origin               | The fork in my personal GitHub repo                     |
| local                | The local repository on the PC                          |
| A, B, C...           | Commits in Git history                                  |
| main                 | Main branch                                             |
| xyz_docs/typos       | The branch for documentation                            |
| main@local           | main branch in local repository (my hard disk)          |
| main@origin          | main branch in the fork (my GitHub repo)                |
| main@upstream        | main branch in the original project (their GitHub repo) |
| xyz_docs/typos@local | Feature branch in local repository                      |
| xyz_docs/typos@origin| Feature branch in the fork (origin)                     |



### 1. Starting point
{: .no_toc }

```
A --- B --- C
            │
          main@local
          main@origin
```

Before to work on a branch let's make sure `local` and `origin` are in sync with `upstream`.

```powershell
git fetch upstream # fetch the updates from upstream where main@upstream = A B C D E
                   # Does NOT change the current branch
                   # Saves the new items locally in remote branches such as upstream/main
git switch main    # main@local = A B C
```

The 2 lines above could be replaced with:

```powershell
git pull upstream main
```

Now we merge the commits and we update `origin`.

```powershell
git merge upstream/main # main@local = A B C D E
git push origin main    # main@origin = A B C D E
```


The situation becomes:

```
A --- B --- C --- D --- E
                        │
                      main@local
                      main@origin
                      main@upstream
```


### 2. Working on the branch
{: .no_toc }


```powershell
git switch -c xyz_docs/typos # create & switch to the branch. xyz_docs/typos@local = A B C D E
```

When the job is done on the branch we may have multiple commits on it. The situation looks like this:


```
                      main@origin
                      main@local
                        │
A --- B --- C --- D --- E
                         \
                          X --- Y
                                │
                          xyz_docs/typos@local
```


Now we push the branch to origin.


```powershell
git status
git add .
git commit -m "docs: Fix typos in documentation"  # xyz_docs/typos@local = A B C D E X Y
git push origin xyz_docs/typos                    # push the branch to the repo. xyz_docs/typos@origin = A B C D E X Y
```

Here is the situation. There is a branch `xyz_docs/typos@local` and a branch `xyz_docs/typos@origin`.

```
                      main@origin
                      main@local
                        │
A --- B --- C --- D --- E
                         \
                          X --- Y
                                │
                          xyz_docs/typos@local
                          xyz_docs/typos@origin
```






### 3. Pull Request
{: .no_toc }


`main@upstream` has evolved, commits have been pulled and it looks like `A - B - C - D - E - F - G - H`

Before merging `main@upstream` into the branch, it is **strongly recommended** to:
* switch to `main@local`
* update it
* rebase the feature branch onto this new `main@local`


```powershell
git fetch upstream
git switch main
git merge upstream/main
```


The branches are now dispatched this way:


```

                                      main@local
                    main@origin       main@upstream
                        │                 │
A --- B --- C --- D --- E --- F --- G --- H
                         \
                          X --- Y
                                │
                          xyz_docs/typos@local
                          xyz_docs/typos@origin
```

We can switch to `xyz_docs/typos` and `rebase` it:

```powershell
git switch xyz_docs/typos
git rebase main
```

The branch `xyz_docs/typos@local` is moved to the end of the history. The history has been re-written but it is linear and easier to understand. The `xyz_docs/typos@origin` did'nt move yet. Note `X'` and `Y'` notation because they are copies of `X` and `Y` but not `X` and `Y` themselves.

```
                                      main@local
                    main@origin       main@upstream
                        │                 │
A --- B --- C --- D --- E --- F --- G --- H
                         \                 \
                          X --- Y           X' --- Y'
                                │                 │
                  xyz_docs/typos@origin   xyz_docs/typos@local
```

It is time to synchronize `xyz_docs/typos@local` and `xyz_docs/typos@origin` because locally we have `A-B-C-D-E-F-G-H-X'-Y'` while we have `A-B-C-D-E-X-Y` on `origin`. To do the sync we use `--force-with-lease` because before forcing the push, Git will check that the remote branch is exactly in the state we last retrieved. If someone else (me from another PC) has pushed commits in the meantime, the command will fail and warn us. This is a security. You can [read this post](https://stackoverflow.com/questions/52823692/git-push-force-with-lease-vs-force).

```powershell
git push --force-with-lease origin xyz_docs/typos
```

Finally we have:

```
                                      main@local
                    main@origin       main@upstream
                        │                 │
A --- B --- C --- D --- E --- F --- G --- H
                                           \
                                           X --- Y
                                                 │
                                   xyz_docs/typos@local
                                   xyz_docs/typos@origin
```


**Tadaa!** It is time to go to the GitHub web page of our repo and to open a **pull request**. Press the green button. We review carefully what will be sent then we press OK. When this is done, the PR is then a proposal to merge branch `xyz_docs/typos@origin` of the fork into the main branch of the original project `main@upstream`.





### 4. The days after
{: .no_toc }

<div align="center">
<img src="./assets/img13_01.webp" alt="New York buried under snow and ice with a frozen Statue of Liberty, from The Day After Tomorrow" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

**Task 1:** While waiting our PR to be accepted/rejected, every morning we should continue to synchronize and update `main@local` and `main@origin` which may becomes late otherwise. Indeed `main@uptream` continue to evolve.


```powershell
git fetch upstream              # fetch the updates from upstream where main@upstream = A B C D E F G H I J K
git switch main                 # main@local = A B C D E

git merge upstream/main         # main@local = A B C D E F G H I J K
git push origin main            # main@origin = A B C D E F G H I J K
```

Here is the situation:

```
                                                        main@local
                                                        main@origin
                                                        main@upstream
                                                            │
A --- B --- C --- D --- E --- F --- G --- H --- I --- J --- K
                                           \
                                           X --- Y
                                                 │
                                   xyz_docs/typos@local
                                   xyz_docs/typos@origin
```

And yes, we leave the branch where it is connected because what matters for the reviewers is the diff between `H` and `Y`. If we move forward the branch and connect `X` to `K` this is a very bad idea.

**Side Note:** Yup, confirmed — I hate ASCII art. 😡

**Task 2:** If reviewers request more modifications before acceptance... We go back to `xyz_docs/typos@local`, do what need to be done then commit and push onto `xyz_docs/typos@origin`. Our new commits are added to your branch. The PR automatically updates with the new commits. Reviewers see the changes directly in the PR. No manual action required on GitHub—everything is synchronized.

```powershell
git switch xyz_docs/typos
git status
git add .
git commit -m "docs: Address reviewers comments"
git push origin xyz_docs/typos
```
If the PR is accepted, `Y` will be merged with `H`.



### 5. This is the end
{: .no_toc }


<div align="center">
<img src="./assets/img13_02.webp" alt="Helicopters flying in front of a huge orange sun over a jungle, from Apocalypse Now" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


If the PR is accepted, we are all good we can delete the branch and get in sync with origine. Otherwise, if the PR is definitively rejected we may decide to keep the branch because it contains some code we would like to reuse, blah blah blah.

To delete the branch `xyz_docs/typos` you can do:

```powershell
git switch main
git branch -D xyz_docs/typos            # delete the branch locally
git push origin --delete xyz_docs/typos # delete the branch on origin
git fetch --prune origin                # clean no longer used references
git branch                              # check
git branch -r                           # check on origin
```
Once deleted, you can reuse the name `xyz_docs/typos` to create a new branch tomorrow morning if you want to correct typos.

### 6. Summary
{: .no_toc }

```powershell
# sync main@local & main@origin with upstream
git fetch upstream
git switch main
git merge upstream/main
git push origin main

# work on and push the branch
git switch -c xyz_docs/typos
git status
git add .
git commit -m "docs: Fix typos in documentation"
git push origin xyz_docs/typos

# PR
git fetch upstream
git switch main
git merge upstream/main
git switch xyz_docs/typos
git rebase main
git push --force-with-lease origin xyz_docs/typos
# open a PR via GitHub

# add modifications to the PR
git switch xyz_docs/typos
git status
git add .
git commit -m "docs: Address reviewers comments"
git push origin xyz_docs/typos

# sync main@local & main@origin with upstream
git fetch upstream
git switch main
git merge upstream/main
git push origin main

# delete the branch
git switch main
git branch -D xyz_docs/typos
git push origin --delete xyz_docs/typos
git fetch --prune origin
git branch
git branch -r
```




### 7. This script may help
{: .no_toc }

Name it `sync-fork.ps1`, use this command and read (again, I can't do it for you)

```powershell
Get-Help ./sync-fork.ps1 -Full
```

```powershell
<#
.SYNOPSIS
    Fork Synchronization Script - Keeps your fork and branches in sync with upstream

.DESCRIPTION
    1. Drop this script at the root of the project and add it to `.gitignore`
    2. Edit the variable `$upstreamUrl` in the code

    The idea behind this script is to have a Swiss Army knife usable in the following 4 scenarios:

    1. I've created a fork. I just want to synchronize `main@local` and `main@origin` with `main@upstream`. I invoke the script without a branch name parameter. Example: ./sync-fork.ps1

    2. I want to test some things and start a new branch. I invoke the script with a branch name parameter. `main@local` and `main@origin` are first synchronized with `main@upstream`. The branch is then created. At the end, I've switched to the branch and can start working. Example: ./sync-fork.ps1 -BranchName feature/new_feature

    3. I've started working on the branch and probably made commits on `my_branch@origin`. I want to stay in sync with `upstream`. I invoke the script with my branch name parameter. `main@local` and `main@origin` are first synchronized with `main@upstream`. Then my branch is rebased on top of `main@local`. At the end of the script, I've switched to the branch and can continue working. Example: ./sync-fork.ps1 -BranchName feature/new_feature

    4. I think my branch is ready. I've made commits on `my_branch@origin`. I want to create a PR. I invoke the script with my branch name parameter. `main@local` and `main@origin` are first synchronized with `main@upstream`. Then my branch is rebased on top of `main@local`. At the end of the script, I've switched to the branch and can confidently proceed to create my PR on GitHub (or in VSCode). Example: ./sync-fork.ps1 -BranchName feature/new_feature

    This script automates synchronizing a Git fork with the upstream repository.
    It performs the following operations:
    - Adds upstream remote if missing
    - Fetches latest changes from upstream
    - Updates local main branch
    - Optionally creates or updates a working branch and rebases it on local main


.PARAMETER BranchName
    (Optional) The name of the working branch to update or create.
    If omitted, only the main branch and origin are synchronized.

.PARAMETER DryRun
    When specified, no Git commands are executed — they are only displayed.

.EXAMPLE
    Get-Help ./sync-fork.ps1 -Full
    Displays complete help for this script.

.EXAMPLE
    ./sync-fork.ps1
    Synchronizes only main@local and main@origin with main@upstream.

.EXAMPLE
    ./sync-fork.ps1 -BranchName feature/new_feature
    Synchronizes main@local and main@origin with main@upstream.
    Then updates or creates the feature/new_feature branch with the latest upstream changes.

.EXAMPLE
    ./sync-fork.ps1 -BranchName fix/typos -DryRun
    Simulates all operations without executing any Git commands.

.NOTES
    Author: 40tude
    Version: 1.5
    Required: PowerShell 5.1+
#>

param(
    [Parameter(Position = 0)]
    [string]$BranchName,

    [switch]$DryRun
)

# --- CONFIGURATION ---
$upstreamUrl = "https://github.com/<NAME>/<PROJECT>.git"  # Change this URL to your upstream repo

# --- HELPER FUNCTION ---
function Run-Git {
    param([string]$Command, [string]$Step)

    if ($DryRun) {
        Write-Host "[DryRun] git $Command" -ForegroundColor DarkGray
    } else {
        Write-Host "$Step..." -ForegroundColor Cyan
        Invoke-Expression "git $Command"
        if ($LASTEXITCODE -ne 0) {
            Write-Host "Error during step: $Step" -ForegroundColor Red
            exit 1
        }
    }
}

# --- STEP 1: Ensure origin and upstream remotes exist ---
$remotes = git remote
if ($remotes -notcontains "origin") {
    Write-Host "Error: 'origin' remote is missing. Please check your repository setup." -ForegroundColor Red
    exit 1
}

if ($remotes -notcontains "upstream") {
    Write-Host "Adding upstream remote..." -ForegroundColor Yellow
    Run-Git "remote add upstream $upstreamUrl" "Add upstream remote"
} else {
    Write-Host "Upstream remote already exists." -ForegroundColor Green
}

# --- STEP 2: Sync local main and origin with upstream ---
Run-Git "fetch upstream" "Fetching from upstream"
Run-Git "switch main" "Switching to main branch"
Run-Git "merge upstream/main" "Merging upstream/main into local main"
Run-Git "push origin main" "Pushing updated main to origin"

# --- CONDITIONAL: only continue if a branch name was provided ---
if (-not [string]::IsNullOrEmpty($BranchName)) {
    Write-Host "`nProcessing branch '$BranchName'..." -ForegroundColor Cyan

    $branchExists = git branch --list $BranchName

    if (-not $branchExists) {
        Run-Git "switch -c $BranchName" "Creating new branch '$BranchName'"
    } else {
        Run-Git "switch $BranchName" "Switching to existing branch '$BranchName'"
    }

    Run-Git "rebase main" "Rebasing '$BranchName' on main"
    Run-Git "push --force-with-lease origin $BranchName" "Pushing '$BranchName' to origin"

    Write-Host "`nBranch '$BranchName' is now up to date and ready for a Pull Request." -ForegroundColor Green
}
else {
    Write-Host "`nNo branch name provided. Only main and origin were synchronized with upstream." -ForegroundColor Green
}
```






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 14. Webliography

- [edit GitHub page](https://github.com/microsoft/edit/)
- [Project Issues](https://github.com/microsoft/edit/issues)
- [Discussions](https://github.com/microsoft/edit/discussions)
- [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/)
- [Commit Messages](https://www.conventionalcommits.org/en/v1.0.0/)
- [Commit Messages](https://medium.com/@iambonitheuri/the-art-of-writing-meaningful-git-commit-messages-a56887a4cb49)
- [Cargo Book](https://doc.rust-lang.org/cargo/)
- You’re welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions) on GitHub to help improve this article.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

<!-- ## 14. Conclusion

Microsoft Edit is an excellent project to learn:
- ✅ Structure of a real Rust project
- ✅ OS interaction (unsafe, FFI)
- ✅ Error handling in Rust
- ✅ Open source contribution -->
