---
published: true
lang: en-US
layout: default
title: "From Zero to Ready to Contribute: Illustrated with Microsoft Edit - 00"
description: A beginner-friendly guide from our first fork to our first pull request.
image: docs/06_programmation/rust/018_msedit/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 460
date               : 2025-11-07 13:00:00
last_modified_date : 2026-12-12 22:16:39
---



# From Zero to Ready to Contribute: Illustrated with Microsoft Edit
{: .no_toc }

A beginner-friendly guide from our first fork to our first pull request.
{: .lead }




<!-- <h2 align="center">
## This is Episode 00
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **2 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/018_msedit/ms_edit.md%}) **(you are here)**: Fork, Rust nightly toolchain, first build, branches, staying in sync, project structure, error handling, and debugging.
> * [Episode 01]({%link docs/06_programmation/rust/018_msedit/ms_edit_01.md%}): Creating a pull request, from the first commit to the merge.

<span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span>
</h2> -->





## TL;DR
{: .no_toc }

* A step-by-step guide to go from *zero* to your first open-source contribution using **Microsoft Edit** as a practical example.
* You install Rust (stable + nightly), clone **your own fork**, build the project, explore the codebase, debug, and understand the overall structure.
* You learn the daily workflow: keeping your fork in sync, creating clean branches, making changes, and preparing a proper PR.
* The exercises take you from simply reading code to submitting an actual contribution.
* Environment used: **Windows 11 + VSCode + GitHub**.






<div align="center">
<img src="./assets/img00.webp" alt="The WOPR War Operation Plan Response screen from WarGames listing games from Chess to Global Thermonuclear War" width="900" loading="lazy"/><br/>
<span>From Zero to Ready to Contribute: Illustrated with Microsoft Edit.</span>
</div>





## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}












<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 00. Progress Checklist

- [ ] I forked the project
- [ ] I installed the nightly Rust toolchain
- [ ] I read `README.md` carefully
- [ ] I successfully compiled the project
- [ ] I ran the application in debug and release mode
- [ ] I ran the tests
- [ ] I created a branch `xyz_docs/discover`
- [ ] I know the "morning routine" to stay in sync with the original project
- [ ] I read `main.rs`
- [ ] I explored at least 3 other modules
- [ ] I understood the general structure
- [ ] I identified where error handling is located
- [ ] I found an example of `Result<>`
- [ ] I found an example of `unsafe`
- [ ] I installed `CodeLLDB`, set a breakpoint and moved
- [ ] I read an issue on GitHub
- [ ] I created a test branch
- [ ] I'm ready to contribute!



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 01. Exercises

### Level 00: Reading
{: .no_toc }

1. Read `src/main.rs` entirely
2. Understand the program flow (from `main()` to the main loop)
3. Identify all [functions]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) [called]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) from `main()`

### Level 01: Exploration
{: .no_toc }

1. Choose a module file (ex: `fuzzy.rs`)
2. Read all functions
3. Document what each function does (with comments)

### Level 02: Modification
{: .no_toc }

1. Add a debug message when opening a file
2. Compile and test
3. Submit a PR to fix a typo in a comment

### Level 03: Contribution
{: .no_toc }

1. Look at the [Issues](https://github.com/microsoft/edit/issues) with the `E-help-wanted` label
2. Choose a simple issue (ex: improve documentation)
3. Create a branch, make modifications, and submit a PR

<div align="center">
<img src="./assets/img01.webp" alt="GitHub issues page of microsoft/edit with 110 open issues, such as Add Shift+Ctrl+Home and Ctrl+End support" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>













<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 02. Prerequisites

I suppose:
* You run Windows 11
* [VSCode](https://code.visualstudio.com/) is installed
* [Git](https://git-scm.com/install/windows) is installed
* You have a GitHub account

Now, from the [Install Rust page](https://rust-lang.org/tools/install/), download `rustup-init.exe (64b)`.

Then open a terminal (`WIN+X then I`)

```powershell
rustup-init.exe # this installs rust
rustc --version # just to make sure everything is OK.

# Result:
#       rustc 1.90.0 (1159e78c4 2025-09-14)
```

Regarding setting up Rust on Windows, you can read [dedicated post]({%link docs/06_programmation/rust/005_my_rust_setup_win11/my_rust_setup_win11.md%}#install-rust)


And if you dont know it yet, here how edit looks like:

<div align="center">
<img src="./assets/img02.webp" alt="Microsoft Edit running in a terminal window, editing a Rust main.rs file" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 03. Creating a fork

* On `https://github.com/microsoft/edit.git`, click the "Fork" button at the top right
* This creates a copy of the project on **YOUR** GitHub account.

<div align="center">
<img src="./assets/img03.webp" alt="GitHub repo header of microsoft/edit with the Fork button framed in green, 575 forks and 12.8k stars" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

* Clone **YOUR** fork on your local disk. Repeat after me...I clone **MY** forked version, not the original.

```powershell
# The terminal should still be open
git clone https://github.com/YOUR_NAME/edit.git
```

At this point it might be a good idea to move to `microsoft_edit/` directory, open code and open a terminal in VSCode.

```powershell
cd microsoft_edit/
code .
# CTRL + ù to open an integrated terminal
```


**The first time**

```powershell
git switch main # normally we are on the main branch
git remote -v # to check
git remote add upstream https://github.com/microsoft/edit.git
git remote -v # to check again
```


The before last command adds a new "remote" to our local Git repository:
- `git remote add`: adds a new reference to the distant repo
- `upstream`: the name we're giving to this remote
- `https://github.com/microsoft/edit.git`: the URL of the distant repo

This will help to keep our repo in sync with the original.


<div align="center">
<img src="./assets/img03_01.webp" alt="git remote -v in the edit folder: origin points to 40tude/edit, upstream to microsoft/edit" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 04. Installing the Rust nightly toolchain

We need it to compile Microsoft Edit. We can have both Rust toolchains (stable and nightly) installed side by side on the same PC.

```powershell
rustup install nightly
```



### Check what is installed
{: .no_toc }

```powershell
rustup toolchain list
# Result:
#       stable-x86_64-pc-windows-msvc (active, default)
#       nightly-x86_64-pc-windows-msvc
```


Move to the `microsoft_edit/` directory then verify that `rust-toolchain.toml` exists and that it specifies "nightly"

```powershell
Get-Content rust-toolchain.toml
# Result:
#       [toolchain]
#       channel = "nightly"
```


* When we will run `cargo build` in the `microsoft_edit/` folder, `Cargo` will automatically use the "nightly" version of the compiler
* When we run `cargo build` in one of our folders (one without `rust-toolchain.toml`), `Cargo` will use the "stable" version (our default Rust compiler version)



### What is the active Rust version?
{: .no_toc }

```powershell
rustc --version
# In the `microsoft_edit/` folder:
#       rustc 1.93.0-nightly (c90bcb957 2025-11-06)

# In another folder:
#       rustc 1.90.0 (1159e78c4 2025-09-14)
```


### Display which toolchain will be used
{: .no_toc }

```powershell
rustup show

# Result in `microsoft_edit/` with nightly override:
#       Default host: x86_64-pc-windows-msvc
#       rustup home:  C:\Users\phili\.rustup
#
#       installed toolchains
#       --------------------
#       stable-x86_64-pc-windows-msvc (default)
#       nightly-x86_64-pc-windows-msvc (active)
#
#       active toolchain
#       ----------------
#       name: nightly-x86_64-pc-windows-msvc
#       active because: overridden by 'C:\Users\phili\OneDrive\Documents\Programmation\rust\02_xt\004_edit\rust-toolchain.toml'
#       installed targets:
#         x86_64-pc-windows-msvc


# Result in one of our projects:
#       Default host: x86_64-pc-windows-msvc
#       rustup home:  C:\Users\phili\.rustup
#
#       installed toolchains
#       --------------------
#       stable-x86_64-pc-windows-msvc (active, default)
#       nightly-x86_64-pc-windows-msvc
#
#       active toolchain
#       ----------------
#       name: stable-x86_64-pc-windows-msvc
#       active because: it's the default toolchain
#       installed targets:
#         x86_64-pc-windows-msvc
```

### How to get the up to date version?
{: .no_toc }

Indeed, three days from now, before to "touch" Microsoft Edit, we need to get the latest version:

```powershell
rustup update nightly
```










<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 05. Read `README.md`

* No one can do it for you
* Then take 2 minutes to read `CONTRIBUTING.md`











<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 06. Compile for the first time on the `main` branch (just to check)

If you are not yet in VSCode, move to the `microsoft_edit/` directory otherwise use the integrated terminal which is already open or open a new one.

### Check the code without compiling
{: .no_toc }

```powershell
cargo check
```

### Compile (development build) and run
{: .no_toc }

```powershell
cargo build
# Increase the height of the terminal in VSCode
cargo run
```

<div align="center">
<img src="./assets/img06.webp" alt="cargo build in the 004_edit folder compiles edit v1.2.1 in debug mode" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>



**Launch the editor**
```powershell
./target/debug/edit
```

**Launch with a file**
```powershell
cargo run -- README.md # README.md is at the root of the Edit project
cargo run -- do_not_exist.md

# or directly
./target/debug/edit README.md
./target/debug/edit do_not_exist.md
```

<div align="center">
<img src="./assets/img06_01.webp" alt="Microsoft Edit opened from the VS Code terminal on the project README.md" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>




**Run the tests**
```powershell
cargo test
```




### Compile (optimized release build) and run
{: .no_toc }


Since you read the `README.md` you know that you have to use this command:

```powershell
cargo build --config .cargo/release-nightly.toml --release
```
**Launch the editor**
```powershell
./target/release/edit
```


**Launch it with a file**
```powershell
cargo run -- release -- README.md # README.md is at the root of the Edit project
cargo run -- release -- do_not_exist.md

# or directly
./target/release/edit README.md
./target/release/edit do_not_exist.md
```





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 07. Create a branch and discover the project

* We are in VSCode
* One terminal is open (the tests are done)
* We can either create the branch from the console or with the GUI

**Side Note:** Below, the 3 letters "bcr" is the trigram for my last name. Use your own.

```powershell
git switch -c bcr_docs/discover # creates and switches to the `bcr_docs/discover` branch

# Then we can use git switch bcr_docs/discover
```

Normally we plan to behave like visitors, in read-only-ninja mode and we have no intention to make any modification.


### If we break everything
{: .no_toc }

No panic, `git` is our friend.

```powershell
git switch main                 # return to a clean state
git branch -D bcr_docs/discover # delete the branch
git switch -c bcr_docs/discover # start over
```



### I would like to rename the branch
```powershell
git branch -m fix-menu-demo
```



### If you want to make any modifications
{: .no_toc }

Think twice **BEFORE**. I strongly recommend to create another branch.

```powershell
git switch main
git switch -c other_branch_name

# Or
git switch -c other_branch_name main # pay attention to the `main` at the end
```

If at the end we don't want to keep the branch

```powershell
git switch main                 # return to clean state
git branch -D other_branch_name # delete the branch
```



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 08. Stay in sync with the original project

Tomorrow morning for example. Move to the `microsoft_edit/` directory.

```powershell
rustup update nightly   # do you remember why?

git fetch upstream      # fetch the updates
git switch main         # leave the branch where we are and go to main
git merge upstream/main # merge the updates
git push origin main    # push to our repo

git switch my_branch                         # return to our branch
git rebase main                              # integrate the latest changes into our branch
git push --force-with-lease origin my_branch # work then push to our repo
```

Most of the git command can be executed using the GUI. See below an example with `git fetch upstream`:

<div align="center">
<img src="./assets/fetch.gif" alt="Animation of VS Code Source Control: running git fetch upstream from the menus instead of the terminal" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

**Side Note:** Regarding `--force-with-lease` I'll give much more detail with wonderful drawings (😡) in this [section]({%link docs/06_programmation/rust/018_msedit/ms_edit_01.md%}#3-pull-request) of Episode 01.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 09. Project Structure

Move to the `microsoft_edit/` directory

```powershell
code .
git switch bcr_docs/discover # return to our branch
```


Here is the simplified structure of the Rust project:

```
.
│   .gitignore
│   Cargo.toml
│   README.md
├───.cargo
│       release-nightly.toml
├───benches
│       lib.rs
├───i18n
│       edit.toml
├───src
│   │   framebuffer.rs
│   │   fuzzy.rs
│   │   lib.rs
│   ├───bin
│   │   └───edit
│   │           main.rs
│   ├───simd
│   │       lines_bwd.rs
│   │       lines_fwd.rs
│   │       memchr2.rs
│   │       memset.rs
│   ├───sys
│   │       unix.rs
│   │       windows.rs
│   └───unicode
│           utf8.rs
│
└───tools
```

Build your own tree and add your comments

```powershell
cargo clean
tree /F
```


### Explore `main.rs`
{: .no_toc }


This is the entry point of the application. Look at:
- The `fn main()` function
- How [arguments]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) are parsed
- How the editor is initialized

### Identify key modules
{: .no_toc }

arena, buffer, simd, sys, unicode...















<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 10. Points of attention

### Modular architecture
{: .no_toc }

How the project is organized into modules?

Checkout the `mod` and `use` in the code

```rust
// In src/bin/edit/main.rs
mod draw_editor;
mod state;


// In src/lib.rs
mod fuzzy;     // Import fuzzy.rs
mod sys;        // Import the sys/ folder
```



### `unsafe` code
{: .no_toc }

The project uses a lot of `unsafe` to interact with system APIs (C). This is a good example of FFI (Foreign Function Interface) in Rust.

`CTRL+SHIFT+F` then search for `unsafe`

**Files to look at:**
- `src/sys/unix.rs`
- `src/sys/windows.rs`



### Terminal management
{: .no_toc }

How do they manipulate the terminal?
Look for color for example.


### Algorithms
{: .no_toc }

Fuzzy search and other [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm)

**File to look at:**
- `src/fuzzy.rs`













<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 11. Study error handling

This is an example of topic to study.

### 1. Search in the code
{: .no_toc }

With VSCode, select `src/` then `SHIFT+ALT+F`

* `Result<`
* `unwrap`
* `expect`
* `enum.*Error` Activate regular expression (ALT+R)
* `struct.*Error` Activate regular expression (ALT+R)

In VSCode, `F12` (Go to Definition), `SHIFT+F12` (Go to Reference) and `CTRL+F12` (Go to Implementation) are our best friends here.





### 2. Interesting files for errors
{: .no_toc }

* `src/sys/unix.rs` and `src/sys/windows.rs`: System errors (I/O, terminal)
* Look for `Result<T, E>` in function signatures
* See how they use `.unwrap()`, `.expect()`, or the `?` operator










<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 12. Debugging

* Install `CodeLLDB` extension
* Set a breakpoint (`F9`) in `src/bin/edit/main.rs` for example
* Start Debugging (`F5`)
* Move forward line by line (`F10`)
* Inspect variables values on the left hand side

<div align="center">
<img src="./assets/img12.webp" alt="VS Code debugging edit with LLDB, stopped on line 62 of main.rs at sys::init(), local variables listed on the left" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>



Enable logs with `env_logger`

```powershell
$env:RUST_LOG='debug'; cargo run; Remove-Item env:RUST_LOG
```
Does it work? Do you know why?











<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

We now have a fork, a working build, a clean branch, and a fairly good idea of how the project is organized. In [Episode 01]({%link docs/06_programmation/rust/018_msedit/ms_edit_01.md%}) we put all of this to work and go all the way to our first pull request.
