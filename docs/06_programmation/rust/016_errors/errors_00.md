---
published: true
lang: en-US
layout: default
title: Rust Error Handling, Demystified - 00
description: "Rust error handling, episode 00: why Rust has no exceptions, and setting up VS Code to debug our code. A beginner-friendly conversation."
image: docs/06_programmation/rust/016_errors/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 320
date               : 2025-09-20 18:00:00
last_modified_date : 2026-12-14 18:55:11
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span>
</h2> -->




## This is Episode 00
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **3 parts** and **13 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: The Fundamentals.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/016_errors/errors_00.md%}) **(you are here)**: Why Rust cares about errors, Bob and Alice, and setting up VS Code to debug.
> * [Episode 01]({%link docs/06_programmation/rust/016_errors/errors_01.md%}): First tests with `File::open()`: `match` is an expression, and how to read the docs.
> * [Episode 02]({%link docs/06_programmation/rust/016_errors/errors_02.md%}): The `Result<T, E>` type: `match`, `.unwrap()` vs `.expect()`, and fallback values.
> * [Episode 03]({%link docs/06_programmation/rust/016_errors/errors_03.md%}): Propagating errors with `?`, and `main()` returning a `Result<T, E>`.
> * [Episode 04]({%link docs/06_programmation/rust/016_errors/errors_04.md%}): `Option<T>` vs `Result<T, E>`: choosing the right type.
> * [Episode 05]({%link docs/06_programmation/rust/016_errors/errors_05.md%}): When to `panic!()` and when not to, and the end of Part 1.
>
> **🔵 Part 2: Custom Error Types**
> * [Episode 06]({%link docs/06_programmation/rust/016_errors/errors_06.md%}): Custom error enums, `Display` and `Error`, `.map_err()`, errors across modules.
> * [Episode 07]({%link docs/06_programmation/rust/016_errors/errors_07.md%}): `anyhow` for binaries, `thiserror` for libraries, a binary refactored step by step.
>
> **🔴 Part 3: From Experimentation to Production**
> * [Episode 08]({%link docs/06_programmation/rust/016_errors/errors_08.md%}): Our wish list, a code template for experiments, and the first experiments.
> * [Episode 09]({%link docs/06_programmation/rust/016_errors/errors_09.md%}): Listing files with custom error messages, and the Experimentation exercises.
> * [Episode 10]({%link docs/06_programmation/rust/016_errors/errors_10.md%}): Path to production, steps 00 and 01: modules and a standalone `error.rs`.
> * [Episode 11]({%link docs/06_programmation/rust/016_errors/errors_11.md%}): Steps 02 and 03: `lib.rs`, re-exports, and a `thiserror` error enum.
> * [Episode 12]({%link docs/06_programmation/rust/016_errors/errors_12.md%}): Steps 04 to 06: strict error codes and tests, the Part 3 exercises, and the conclusion.




## TL;DR
{: .no_toc }

* For beginners, tinkerers, hobbyists, amateurs, and early-career developers...
* The code is on [GitHub](https://github.com/40tude/err_for_blog_post){:target="_blank"}.
* 3 parts, colored like ski slopes: 🟢 easy, 🔵 intermediate, 🔴 difficult. New to Rust? Part 1 (Episodes 00 to 05) is enough
* Rust has no exceptions: **recoverable** errors -> `Result<T, E>`, **unrecoverable** errors -> `panic!()`
* The compiler won't let us ignore a `Result<T, E>`: we handle it or we deliberately crash
* Before writing a function, ask "can it fail?" If yes, return `Result<T, E>` (or `Option<T>`)
* `panic = "abort"` in `[profile.release]`: no unwinding, no cleanup, smaller binary
* Debug in VS Code: CodeLLDB or MSVC + `command-variable`, `F9` breakpoint, `F5` run, `F10` step

<!--
* **Keep in mind**

```rust
use std::fs::File;
use std::io::Read;

pub type Error = Box<dyn std::error::Error>;
pub type Result<T> = std::result::Result<T, Error>;

fn main() -> Result<()> {
    let f = File::open("foo.txt")?;
    let mut data = vec![];
    f.File.read_to_end(&mut data)?;
    Ok(())
}
```
-->

<div align="center">
<img src="./assets/img00.webp" alt="Three people looking at a huge dark wall on which You Are Errors is written in white pixel letters" width="450"/><br/>
<span>Let's have a beginner-friendly conversation on Errors, Results, Options, and beyond.</span>
</div>




## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->


## Why Alice and Bob are here?
A long time ago (2010, may be) I read a `.pdf` about the N-Body Simulations. Too bad, I can't find it on the web anymore, but here's a copy of [volume 1]({%link docs/06_programmation/rust/016_errors/assets/volume1.pdf%}){:target="_blank"}. It was based on Ruby but it was great, easy to follow etc. One thing was that it was written as a conversation between **Bob** and **Alice**. Later the code was re-written in Python and the set of `.pdf` was merged into an expensive printed book (55$ when I bought my copy). Today (sept 2025) you can find it on [AMZN](https://www.amazon.fr/Moving-Planets-Around-Introduction-Exoplanetary/dp/0262539349){:target="_blank"} for 28€.

<div align="center">
<img src="./assets/img07.webp" alt="Cover of Moving Planets Around, An Introduction to N-Body Simulations Applied to Exoplanetary Systems" width="225" loading="lazy"/><br/>
<span>Moving Planets Around</span>
</div>

Last week I start reading `The Basics of Bitcoins and Blockchains` ([AMZN](https://www.amazon.fr/dp/1642506737?ref=ppx_yo2ov_dt_b_fed_asin_title){:target="_blank"}).

<div align="center">
<img src="./assets/img08.webp" alt="Cover of The Basics of Bitcoins and Blockchains by Antony Lewis" width="225" loading="lazy"/><br/>
<span>The Basics of Bitcoins and Blockchains</span>
</div>


In the third part of the book, there is a section `Why Alice and Bob`. Believe it or not, I then discovered where [they came from](https://en.wikipedia.org/wiki/Alice_and_Bob){:target="_blank"}.

I like to write in a conversational tone, so let's imagine a discussion between Bob and Alice and let's see how it goes...






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## How This Series Is Organized

Like on ski slopes, colors tell the difficulty. The series has **3 parts**, spread over **13 episodes**:

| Part | Level | Episodes | What we learn | For whom |
|------|-------|----------|---------------|----------|
| 🟢 Part 1: The Fundamentals | Easy | [00]({%link docs/06_programmation/rust/016_errors/errors_00.md%}), [01]({%link docs/06_programmation/rust/016_errors/errors_01.md%}), [02]({%link docs/06_programmation/rust/016_errors/errors_02.md%}), [03]({%link docs/06_programmation/rust/016_errors/errors_03.md%}), [04]({%link docs/06_programmation/rust/016_errors/errors_04.md%}), [05]({%link docs/06_programmation/rust/016_errors/errors_05.md%}) | Recoverable vs unrecoverable errors, `Result<T, E>`, the `?` operator, `Option<T>` vs `Result<T, E>`, when to `panic!()` | Everyone |
| 🔵 Part 2: Custom Error Types | Intermediate | [06]({%link docs/06_programmation/rust/016_errors/errors_06.md%}), [07]({%link docs/06_programmation/rust/016_errors/errors_07.md%}) | Custom error enums, the `Error` trait, the `anyhow` and `thiserror` crates | Those who write libraries or bigger programs |
| 🔴 Part 3: From Experimentation to Production | Difficult | [08]({%link docs/06_programmation/rust/016_errors/errors_08.md%}), [09]({%link docs/06_programmation/rust/016_errors/errors_09.md%}), [10]({%link docs/06_programmation/rust/016_errors/errors_10.md%}), [11]({%link docs/06_programmation/rust/016_errors/errors_11.md%}), [12]({%link docs/06_programmation/rust/016_errors/errors_12.md%}) | A code template for experiments, then 7 steps to production: modules, `lib.rs`, re-exports, a custom error enum, tests | Those who want their weekend projects to grow up |

{: .important }
> Just starting with Rust? Read Part 1 (Episodes [00]({%link docs/06_programmation/rust/016_errors/errors_00.md%}) to [05]({%link docs/06_programmation/rust/016_errors/errors_05.md%})), then stop. Write code, meet your first errors, and come back for Parts 2 and 3 later. One exception: the Experimentation half of Part 3 (Episodes [08]({%link docs/06_programmation/rust/016_errors/errors_08.md%}) and [09]({%link docs/06_programmation/rust/016_errors/errors_09.md%})) only needs Part 1, and it gives us a code template we can use right away in our own experiments.

Each section ends with a **summary** and **exercises**. The code of the examples is in the [GitHub repo](https://github.com/40tude/err_for_blog_post){:target="_blank"}, presented in the setup below.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Introduction: Why Rust Cares About Errors

**Alice:** I ran a Rust code snippet and it **forced** me to handle an error – it wouldn’t even compile until I did! What’s going here?

**Bob:** The compiler (`rustc`) makes sure we acknowledge and handle errors properly before our code even runs. This helps prevent crashes at runtime.



**Alice:** There are no exceptions at all?

**Bob:** Exactly. Rust doesn’t have exceptions. Instead, it has a different model for errors. Essentially, Rust groups errors into two categories: **recoverable** and **unrecoverable**.
* **Recoverable** errors are things we expect might happen and can be dealt with (like a file not found – we might just create the file or use a default). These are handled with the `Result<T, E>` type.
* **Unrecoverable** errors are bugs on our side or unexpected conditions (like indexing past the end of an array – something’s really bad if that happens). For these cases Rust provides the `panic!()` macro to stop the program.



**Alice:** So `Result<T, E>` is for errors I can handle, and `panic!()` is for the program-halting ones?

**Bob:** Yes!
* Think of `Result<T, E>` as Rust’s way of saying "operation might succeed or fail". We then decide what to do if it fails.
* Whereas a `panic!()` is Rust saying "I can’t deal with this, I must crash now".

By making error handling explicit with `Result`, Rust ensures we don’t just ignore errors. It won’t let us compile unless we either handle the `Result<T, E>` (e.g. [exempli gratia], check for an error) or explicitly choose to crash (like using `.unwrap()` which triggers a `panic!()` if there’s an error). This leads to more robust programs because we're less likely to have an error go unnoticed.



**Alice:** Um... This may be a silly question but, if I know my function can succeed or fail, can it return `Result<T, E>`?

**Bob:** Yes, absolutely! Returning a `Result<T, E>` is not limited to functions of the std library. Oh, by the way, do you know how to read the [documentation of the std lib?]({%link docs/06_programmation/rust/021_doc/doc_00.md%}){:target="_blank"}. Anyway... All your functions, even `main()` can return `Result<T, E>` and it is a very good practice. Before writing any function code, ask yourselves "can this function fail? Should it return `Result<T, E>` (or `Option<T>`)?". Then work on the rest of the function's signature.




<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/nLSm3Haxz0I?si=k8Xtc_AofCBs3H_T" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/nLSm3Haxz0I"
    title="Correct by Construction: APIs That Are Easy to Use and Hard to Misuse - Matt Godbolt [ C++ on Sea ]"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">Correct by Construction: APIs That Are Easy to Use and Hard to Misuse - Matt Godbolt [ C++ on Sea ]</figcaption>
</figure>


**Alice:** It’s a bit scary that the program can just crash with `panic!()` though.

**Bob:** Again, `panic!()` is for cases that are **not supposed to happen** like an invariant being broken. And even when a `panic!()` occurs, Rust will unwind the stack and cleanup (or we can opt to abort immediately). Most of the time, you’ll use `Result<T, E>` for possible errors and only `panic!()` on bugs that are your responsibility. We’ll talk more about choosing between them [later]({%link docs/06_programmation/rust/016_errors/errors_05.md%}).




**Alice:** This may be too early but how can I opt to abort immediately?

**Bob:** You're right, it's too early but your wishes are my commands. In `Cargo.toml` add the following section:

```toml
[profile.release]
panic = "abort"
```
The default is `unwind`. With `abort` opted in:
* No cleanup: at the first panic, the program terminates immediately with an `abort()`.
* No destructor (Drop) is [invoked]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke).
* This reduces the binary size and the build time (fewer symbols to generate)



**Alice:** Ok... So Rust wants me to handle every error. This will be a pain... How do I actually do that with `Result<T, E>`? What does a `Result<T, E>` look like?

**Bob:** That's a good question. We'll answer it by examining how `Result<T, E>` works and how to use it, but before that, it's time to recap and practice a little.







### Summary – Introduction
{: .no_toc }

{: .new-title }
> Summary – Introduction
>
* Rust requires we handle errors explicitly. Code that can fail must return a `Result<T, E>` (or `Option<T>`), forcing the caller to address the possibility of failure.
* Rust distinguishes
    * **recoverable errors** (e.g. file not found, invalid input – handled with `Result`)
    * **unrecoverable errors** (bugs like out-of-bounds access – handled with `panic!()`).
* No exceptions are used. This language design decision helps prevent unchecked errors. We either deal with the error or deliberately choose to `panic!()`/`.unwrap()`, making error handling clear in the code.






### Exercises – Introduction
{: .no_toc }

1. **Identify Error Types:** Think of two scenarios in programming:
    * one that would be a ***recoverable error***
    * one that would be an ***unrecoverable error***

    For each scenario, explain whether we would use Rust’s `Result<T, E>` or a `panic!()`, and why.

   <details markdown="1">
   <summary>Solution</summary>

   Many answers are possible. For example:

   * **Recoverable:** the user types `abc` where the program expects a number, or a configuration file is missing. The program can ask again or use a default value. The function returns a `Result<T, E>` and lets the caller decide what to do.
   * **Unrecoverable:** an index computed by our own code falls outside a vector, or an invariant of a data structure no longer holds. This is a bug: going on would produce wrong results. A `panic!()` stops the program and points to the faulty line.

   </details>

2. **Compile-time Check:** Write a Rust code that attempts to open a non-existent file with `std::fs::File::open(foo.txt)` without handling the returned `Result<T, E>`. Observe the compiler error or warning. Then, fix it by handling the `Result<T, E>` (for now, we can just use a simple `panic!()` or print an error message in case of `Err`). One can read [this page](https://doc.rust-lang.org/book/ch09-02-recoverable-errors-with-result.html){:target="_blank"}

   <details markdown="1">
   <summary>Solution</summary>

   The solution is detailed in [Episode 01]({%link docs/06_programmation/rust/016_errors/errors_01.md%}#solution-to-exercise-2).

   </details>






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Setting Up our Development Environment

Let's make sure we can Debug our code. If your IDE is already set up and you know how to execute your code step by step, jump over this section and check your [Solution to Exercise #2]({%link docs/06_programmation/rust/016_errors/errors_01.md%}#solution-to-exercise-2)







<!-- ###################################################################### -->
### Let's install what we need
{: .no_toc }

**Requirements:**
* I expect either
    1. `CodeLLDB` extension (`code --install-extension vadimcn.vscode-lldb`)
    2. **or** the `Build Tools for Visual Studio` to be installed.

`CodeLLDB` might be faster and easier to install (after all, it is "just" a VSCode extension). Both can be installed on your PC if you wish or need (this is my case). We will see how to use one or the other. We need them to debug our code.

* I also expect the `command-variable` extension to be installed. We need it also to debug our code.
    * `code --install-extension rioj7.command-variable`

This said, I use VSCode under Windows 11 and I wrote a post about [my setup]({%link docs/06_programmation/rust/005_my_rust_setup_win11/my_rust_setup_win11.md%}){:target="_blank"}. Here I use a [workspace](https://doc.rust-lang.org/book/ch14-03-cargo-workspaces.html){:target="_blank"} because I can have more than one package in a single "space". Think of workspaces as meta-package.

Now, having this in mind here is what I do and why.

* Get a copy of the repo from [GitHub](https://github.com/40tude/err_for_blog_post){:target="_blank"}
* Right click  the directory name then select `Open with Code`
* Once in VSCode, click on `00_u_are_errors/examples/ex00.rs` in the VSCode editor

At the time of writing here is what I see:

<div align="center">
<img src="./assets/img01.webp" alt="VS Code with the 00_u_are_errors project, examples ex00.rs to ex07.rs, and ex00.rs open with a breakpoint on line 5" width="450" loading="lazy"/><br/>
<span>Click on the image to zoom in</span>
</div>

* Just for testing purpose, delete the `target/` directory if it exists (at this point it shouldn't exist yet since you just got the workspace from GitHub)

* Press `CTRL+SHIFT+B`. This should build a debug version of the code
    * Check `target/debug/examples/`. It should contains `ex00.exe`
    * If `CTRL+SHIFT+B` does not work, open a terminal (CTRL+ù on a French keyboard) and use this command: `cargo build -p u_are_errors --example ex00`
    * You need `-p u_are_errors` because in a workspace we need to indicate the name of the package (which you find in `Cargo.toml`)










<!-- ###################################################################### -->
### Using the debugger
{: .no_toc }

**If and only if** `(LLDB || Build Tools for Visual Studio) && command-variable` are installed

* Set the cursor on line 5 then press `F9`
* This set a breakpoint on line 5. See below:

<div align="center">
<img src="./assets/img02.webp" alt="ex00.rs in VS Code: let bob = 5 and println, a red breakpoint on line 5" width="450" loading="lazy"/>
</div>


* Open the `Run & Debug` tab on the side (`CTRL+SHIFT+D`)
* In the list box, select the option corresponding to your configuration (LLDB or MSVC). See below:

<div align="center">
<img src="./assets/img05.webp" alt="VS Code Run and Debug configuration list: Debug (MSVC), Release (MSVC) and Debug (CodeLLDB)" width="450" loading="lazy"/>
</div>



* Press `F5`
    * This starts the debug session
    * If needed the application is built (not the case here because it is already built)
    * The execution stops on line 5. See below:

<div align="center">
<img src="./assets/img03.webp" alt="Debugger stopped on line 5 of ex00.rs, Local variables still empty" width="450" loading="lazy"/>
</div>

* Press `F10` to move forward
    * Line 5 is executed
    * On the left hand side, in the Local subset of variables, we can check that `bob` is now equal to 5. See below:

<div align="center">
<img src="./assets/img04.webp" alt="After one step the debugger is on line 6 and the Local view shows bob = 5" width="450" loading="lazy"/>
</div>

* Press `F5` to continue and reach the end  of the code

Let's make a last test. Just to make sure...
* Delete the `target/` directory
    * Select it then press `DELETE`
* `ex00.rs` should still be open in the editor with a breakpoint set on line 5
* Press `F5`
    * The `ex00.exe` is built
    * The debug session starts
    * Execution stops on line 5 as before








<!-- ###################################################################### -->
### The making of
{: .no_toc }

If you read this post for the first time, **skip this section** and come back to it later when you really need to understand how compilation and debugging tasks work.

The secret ingredient lies in `.vscode/tasks.json` and `.vscode/launch.json`




**1. `.vscode/tasks.json`:**

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "cargo-build-debug",
      "type": "cargo",
      "command": "build",
      "args": [
        "-p",
        "${input:packageName}",
        "--example",
        "${fileBasenameNoExtension}"
      ],
      "problemMatcher": ["$rustc"],
      "group": { "kind": "build", "isDefault": true }
    },
    {
      "label": "cargo-build-release",
      "type": "cargo",
      "command": "build",
      "args": [
        "--release",
        "-p",
        "${input:packageName}",
        "--example",
        "${fileBasenameNoExtension}"
      ],
      "problemMatcher": ["$rustc"]
    },
  ],
  "inputs": [
    {
      "id": "packageName",
      "type": "command",
      "command": "extension.commandvariable.transform",
      "args": {
        "text": "${relativeFileDirname}",
        "find": "^(.{3})([^\\\\/]+)(?:[\\\\/].*)?$",
        "replace": "$2"
      }
    }
  ]
}
```

* In the first object of the array `tasks`, the key named `group` helps to make the task the one by default. This explains how and why `CTRL+SHIFT+B` worked.
* Note that since the source code to compile is in the `examples/` directory, we pass `--example` and the name of the file (see `${fileBasenameNoExtension}`, e.g. `ex00`) in the `args` array.
* Since we are in a workspace we need `-p` followed by the name of the package (`input:packageName`)
* If you get lost, just review the build command you enter in the terminal before. What we do here is exactly the same thing: `cargo build -p u_are_errors --example ex00`. Except that we want to discover the name of the package dynamically. Indeed not all the source code are in the `u_are_errors` package. You may have seen the 2 other directories: `01_experimentation` and `02_production` for example.
    * In `01_experimentation/`, in `Cargo.toml`, the name of the package is `experimentation` for example
* Finding out the name of the package is done in the `inputs` array and this is where the `command-variable` extension shines. Indeed we create a variable `packageName` which is initialized with the output of a command which is a regular expression applied to the `${relativeFileDirname}` of the source code opened in the editor.
    * To make a long story short from `01_experimentation/examples/` it extracts `experimentation`
* Then the `${input:packageName}` variable can be used in the build tasks.




To see the list of `tasks`, in VSCode, press `ALT+T` then press `R`. Below we can see both tasks:
* `cargo-build-debug`
* and `cargo-build-release`



<div align="center">
<img src="./assets/img06.webp" alt="VS Code Run Task picker with cargo-build-release and cargo-build-debug at the top" width="450" loading="lazy"/>
</div>











**2. `.vscode/launch.json`:**

```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "type": "cppvsdbg",
            "request": "launch",
            "name": "Debug (MSVC)",
            "program": "${workspaceFolder}/target/debug/examples/${fileBasenameNoExtension}.exe",
            "args": [],
            "cwd": "${workspaceFolder}",
            "environment": [
                {
                    "name": "RUST_BACKTRACE",
                    "value": "short"
                }
            ],
            "preLaunchTask": "cargo-build-debug"
        },
        {
            "type": "cppvsdbg",
            "request": "launch",
            "name": "Release (MSVC)",
            "program": "${workspaceFolder}/target/release/examples/${fileBasenameNoExtension}.exe",
            "args": [],
            "cwd": "${workspaceFolder}",
            "environment": [
                {
                    "name": "RUST_BACKTRACE",
                    "value": "short"
                }
            ],
            "preLaunchTask": "cargo-build-release"
        },
        {
            "type": "lldb",
            "request": "launch",
            "name": "Debug (CodeLLDB)",
            "program": "${workspaceFolder}/target/debug/examples/${fileBasenameNoExtension}.exe",
            "args": [],
            "cwd": "${workspaceFolder}",
            "sourceLanguages": ["rust"],
            "preLaunchTask": "cargo-build-debug"
        }
    ]
}
```

* There are 3 objects in the array `configurations`. This is why we can debug code with LLDB or MSVC. The third helps to launch the release version.
* In each object of the array `configurations`, the path in the `program` key, points to the executable created at the end of the build (do you see `${fileBasenameNoExtension}`?)
* Note the `preLaunchTask` key. It explains why we can press F5 (debug) even if the executable is not yet built. In such case, the task `cargo-build-debug` is executed then the debug session starts.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

Our environment is ready. In [Episode 01]({%link docs/06_programmation/rust/016_errors/errors_01.md%}) we solve the second exercise together: we open a file, watch the compiler complain, and fix it, one small program at a time.




----

| Previous episode | Next episode |
|:---|---:|
|  | [Episode 01: Opening a file →]({%link docs/06_programmation/rust/016_errors/errors_01.md%}) |
