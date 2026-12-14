---
published: true
lang: en-US
layout: default
title: Rust Error Handling, Demystified - 00
description: "Rust error handling, episode 00: why Rust has no exceptions, setting up VS Code to debug, and a first look at Result. A beginner-friendly conversation."
image: docs/06_programmation/rust/016_errors/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 320
date               : 2025-09-20 18:00:00
last_modified_date : 2026-12-14 17:56:36
---

<!--
TODO:
* Fournir tous les codes de toutes les solutions
-->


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
> This post is a series in **3 parts** and **7 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: The Fundamentals.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/016_errors/errors_00.md%}) **(you are here)**: Why Rust cares about errors, setting up VS Code to debug, opening a file and reading the docs.
> * [Episode 01]({%link docs/06_programmation/rust/016_errors/errors_01.md%}): The `Result<T, E>` type, `.unwrap()` vs `.expect()`, propagating errors with `?`.
> * [Episode 02]({%link docs/06_programmation/rust/016_errors/errors_02.md%}): `Option<T>` vs `Result<T, E>`, when to `panic!()` and when not to, and the Part 1 exercises.
>
> **🔵 Part 2: Custom Error Types**
> * [Episode 03]({%link docs/06_programmation/rust/016_errors/errors_03.md%}): Custom error enums, `Display` and `Error`, `.map_err()`, errors across modules.
> * [Episode 04]({%link docs/06_programmation/rust/016_errors/errors_04.md%}): `anyhow` for binaries, `thiserror` for libraries, a binary refactored step by step, and the Part 2 exercises.
>
> **🔴 Part 3: From Experimentation to Production**
> * [Episode 05]({%link docs/06_programmation/rust/016_errors/errors_05.md%}): A code template for experiments, six experiments, custom error messages, and the Experimentation exercises.
> * [Episode 06]({%link docs/06_programmation/rust/016_errors/errors_06.md%}): Seven steps to production (modules, `lib.rs`, re-exports, a `thiserror` enum, tests), the Part 3 exercises, and the conclusion.




## TL;DR
{: .no_toc }

* For beginners, tinkerers, hobbyists, amateurs, and early-career developers...
* The code is on [GitHub](https://github.com/40tude/err_for_blog_post).
* 3 parts, colored like ski slopes: 🟢 easy, 🔵 intermediate, 🔴 difficult. New to Rust? Part 1 (Episodes 00 to 02) is enough
* Rust has no exceptions: **recoverable** errors -> `Result<T, E>`, **unrecoverable** errors -> `panic!()`
* The compiler won't let us ignore a `Result<T, E>`: we handle it or we deliberately crash
* Before writing a function, ask "can it fail?" If yes, return `Result<T, E>` (or `Option<T>`)
* `panic = "abort"` in `[profile.release]`: no unwinding, no cleanup, smaller binary
* Debug in VS Code: CodeLLDB or MSVC + `command-variable`, `F9` breakpoint, `F5` run, `F10` step
* `File::open()` returns a `Result<File, io::Error>`, not a `File`
* `match` is an expression: it destructures the `Result<T, E>` and its value can be assigned
* `panic!()` has the "never" type `!`: the `Err` arm never returns
* `io::Result<T>` is a type alias for `Result<T, io::Error>`: `F12` or the std docs tell us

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
A long time ago (2010, may be) I read a `.pdf` about the N-Body Simulations. Too bad, I can't find it on the web anymore, but here's a copy of [volume 1]({%link docs/06_programmation/rust/016_errors/assets/volume1.pdf%}). It was based on Ruby but it was great, easy to follow etc. One thing was that it was written as a conversation between **Bob** and **Alice**. Later the code was re-written in Python and the set of `.pdf` was merged into an expensive printed book (55$ when I bought my copy). Today (sept 2025) you can find it on [AMZN](https://www.amazon.fr/Moving-Planets-Around-Introduction-Exoplanetary/dp/0262539349) for 28€.

<div align="center">
<img src="./assets/img07.webp" alt="Cover of Moving Planets Around, An Introduction to N-Body Simulations Applied to Exoplanetary Systems" width="225" loading="lazy"/><br/>
<span>Moving Planets Around</span>
</div>

Last week I start reading `The Basics of Bitcoins and Blockchains` ([AMZN](https://www.amazon.fr/dp/1642506737?ref=ppx_yo2ov_dt_b_fed_asin_title)).

<div align="center">
<img src="./assets/img08.webp" alt="Cover of The Basics of Bitcoins and Blockchains by Antony Lewis" width="225" loading="lazy"/><br/>
<span>The Basics of Bitcoins and Blockchains</span>
</div>


In the third part of the book, there is a section `Why Alice and Bob`. Believe it or not, I then discovered where [they came from](https://en.wikipedia.org/wiki/Alice_and_Bob).

I like to write in a conversational tone, so let's imagine a discussion between Bob and Alice and let's see how it goes...







<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## How This Series Is Organized

Like on ski slopes, colors tell the difficulty. The series has **3 parts**, spread over **7 episodes**:

| Part | Level | Episodes | What we learn | For whom |
|------|-------|----------|---------------|----------|
| 🟢 Part 1: The Fundamentals | Easy | [00]({%link docs/06_programmation/rust/016_errors/errors_00.md%}), [01]({%link docs/06_programmation/rust/016_errors/errors_01.md%}), [02]({%link docs/06_programmation/rust/016_errors/errors_02.md%}) | Recoverable vs unrecoverable errors, `Result<T, E>`, the `?` operator, `Option<T>` vs `Result<T, E>`, when to `panic!()` | Everyone |
| 🔵 Part 2: Custom Error Types | Intermediate | [03]({%link docs/06_programmation/rust/016_errors/errors_03.md%}), [04]({%link docs/06_programmation/rust/016_errors/errors_04.md%}) | Custom error enums, the `Error` trait, the `anyhow` and `thiserror` crates | Those who write libraries or bigger programs |
| 🔴 Part 3: From Experimentation to Production | Difficult | [05]({%link docs/06_programmation/rust/016_errors/errors_05.md%}), [06]({%link docs/06_programmation/rust/016_errors/errors_06.md%}) | A code template for experiments, then 7 steps to production: modules, `lib.rs`, re-exports, a custom error enum, tests | Those who want their weekend projects to grow up |

{: .important }
> Just starting with Rust? Read Part 1 (Episodes [00]({%link docs/06_programmation/rust/016_errors/errors_00.md%}) to [02]({%link docs/06_programmation/rust/016_errors/errors_02.md%})), then stop. Write code, meet your first errors, and come back for Parts 2 and 3 later. One exception: the Experimentation half of Part 3 ([Episode 05]({%link docs/06_programmation/rust/016_errors/errors_05.md%})) only needs Part 1, and it gives us a code template we can use right away in our own experiments.

Each section ends with a **summary** and **exercises**. The code of the examples is in the [GitHub repo](https://github.com/40tude/err_for_blog_post), presented in the setup below.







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



**Alice:** Um... This is may be a silly question but, if I know my function can succeed or fail, can it returns `Result<T, E>`.

**Bob:** Yes, absolutely! Returning a `Result<T, E>` is not limited to functions of the std library. Oh, by the way, do you know how to read the [documentation of the std lib?]({%link docs/06_programmation/rust/021_doc/doc_00.md%}). Anyway... All your functions, even `main()` can return `Result<T, E>` and it is a very good practice. Before writing any function code, ask yourselves "can this function fail? Should it return `Result<T, E>` (or `Option<T>`)?". Then work on the rest of the function's signature.




<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/nLSm3Haxz0I?si=k8Xtc_AofCBs3H_T" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/nLSm3Haxz0I"
    title=""
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;"></figcaption>
</figure>


**Alice:** It’s a bit scary that the program can just crash with `panic!()` though.

**Bob:** Again, `panic!()` is for cases that are **not supposed to happen** like an invariant being broken. And even when a `panic!()` occurs, Rust will unwind the stack and cleanup (or we can opt to abort immediately). Most of the time, you’ll use `Result<T, E>` for possible errors and only `panic!()` on bugs that are your responsibility. We’ll talk more about choosing between them later.




**Alice:** This is may be too early but how can I opt to abort immediately?

**Bob:** Your're right, it's too early but your wishes are my commands. In `Cargo.toml` add the following section:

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

2. **Compile-time Check:** Write a Rust code that attempts to open a non-existent file with `std::fs::File::open(foo.txt)` without handling the returned `Result<T, E>`. Observe the compiler error or warning. Then, fix it by handling the `Result<T, E>` (for now, we can just use a simple `panic!()` or print an error message in case of `Err`). One can read [this page](https://doc.rust-lang.org/book/ch09-02-recoverable-errors-with-result.html#:~:text=fn%20main%28%29%20,hello.txt)




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Setting Up our Development Environment

Let's make sure we can Debug our code. If your IDE is already set up and you know how to execute your code step by step, jump over this section and check your [Solution to Exercice #2](#solution-to-exercice-2)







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

This said, I use VSCode under Windows 11 and I wrote a post about [my setup]({%link docs/06_programmation/rust/005_my_rust_setup_win11/my_rust_setup_win11.md%}). Here I use a [workspace](https://doc.rust-lang.org/book/ch14-03-cargo-workspaces.html) because I can have more than one package in a single "space". Think of workspaces as meta-package.

Now, having this in mind here is what I do and why.

* Get a copy of the repo from [GitHub](https://github.com/40tude/err_for_blog_post)
* Right click  the directory name then select `Open with Code`
* Once in VSCode, click on `00_u_are_errors/examples/ex00.rs` in the VSCode editor

At the time of writing here is what I see:

<div align="center">
<img src="./assets/img01.webp" alt="VS Code with the 00_u_are_errors project, examples ex00.rs to ex07.rs, and ex00.rs open with a breakpoint on line 5" width="450" loading="lazy"/><br/>
<span>Click on the image to zoom in</span>
</div>

* Just for testing purpose, delete the `target/` directory if it exists (at this point it should'nt exist yet since you just got the workspace from GitHub)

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


* Open de `Run & Debug` tab on the side (`CTRL+SHIFT+D`)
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
* `exe00.rs` should still be open in the editor with a breakpoint set on line 5
* Press `F5`
    * The `ex00.exe` is built
    * The debug session starts
    * Execution stops on line 5 as before








<!-- ###################################################################### -->
### The making of
{: .no_toc }

If you read this post for the first time, **skip this section** and come back to it later when you really need to understand how compilation and debugging tasks work.

The secret ingredient lies in `./vscode/task.json` and `./vscode/launch.json`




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

## Solution to Exercice #2

Let's take some time and see how one could work on the second exercice. If I search "Rust open txt file" on Google, one of the links drive me to the excellent [Rust By Example](https://doc.rust-lang.org/rust-by-example/std_misc/file/open.html). See below:

<div align="center">
<img src="./assets/img09.webp" alt="Rust By Example page on std::fs::File::open with its read-only open and read_to_string example" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

This is great because on line 11 it uses `std::fs::File::open()` but the code is a little bit too complex for me and it seems it handles errors while I want the compiler to complain then fix the errors.









<!-- ###################################################################### -->
### Let's make a first test
{: .no_toc }

Copy/paste/save the file as `ex01.rs` or open your eyes: the code is already in `00_u_are_errors/examples/ex01.rs`. To make sure the code works as expected I can press F5 or open a terminal then enter `cargo run -p u_are_errors --example ex01`. Here is what I see in the Debug Console once I pressed F5:

<div align="center">
<img src="./assets/img10.webp" alt="DEBUG CONSOLE: thread main panicked at examples/ex01.rs:12:21, couldn't open hello.txt, os error 2" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

The code cannot find `hello.txt` and `panic!()`.







<!-- ###################################################################### -->
### Let's try something else
{: .no_toc }

Copy/paste/save the file as `ex02.rs`. From the previous code, I just keep what I need:

```rust
// ex02.rs
fn main() {
    let f = std::fs::File::open("foo.txt");
    println!("'f' after std::fs::File::open() =  {:?}", f);
}
```

Surprisingly if I press F5, it builds and runs in a debug session without complain.

```
------------------------------------------------------------------------------
You may only use the C/C++ Extension for Visual Studio Code with Visual Studio
Code, Visual Studio or Visual Studio for Mac software to help you develop and
test your applications.
------------------------------------------------------------------------------
ex02.exe (30708): Loaded 'C:\Users\phili\OneDrive\Documents\Programmation\rust\01_xp\018_err_for_blog_post\u_are_errors\target\debug\examples\ex02.exe'. Symbols loaded.
ex02.exe (30708): Loaded 'C:\Windows\System32\ntdll.dll'.
ex02.exe (30708): Loaded 'C:\Windows\System32\kernel32.dll'.
ex02.exe (30708): Loaded 'C:\Windows\System32\KernelBase.dll'.
ex02.exe (30708): Loaded 'C:\Windows\System32\ucrtbase.dll'.
ex02.exe (30708): Loaded 'C:\Windows\System32\vcruntime140.dll'.
'f' after std::fs::File::open() =  Err(Os { code: 2, kind: NotFound, message: "Le fichier sp├®cifi├® est introuvable." })
ex02.exe (30708): Loaded 'C:\Windows\System32\kernel.appcore.dll'.
ex02.exe (30708): Loaded 'C:\Windows\System32\msvcrt.dll'.
The program '[30708] ex02.exe' has exited with code 0 (0x0).
```

In fact, with [my setup]({%link docs/06_programmation/rust/005_my_rust_setup_win11/my_rust_setup_win11.md%}), if I press `CTRL+ALT` I can reveal the datatype. Click on the screen capture below and look for the data type in gray:

<div align="center">
<img loading="lazy" src="./assets/img11.webp" alt="ex02.rs with inlay hints: f is a Result<File, Error> returned by std::fs::File::open(foo.txt)" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

We can see that `f` is a `Result<File, Error>`. It is a `Result<T, E>` but what happens, is that when I asked to print it with `{:?}`, Rust displays the content of the `Result<T, E>` and this is why we can see:

```
'f' after std::fs::File::open() =  Err(Os { code: 2, kind: NotFound, message: "Le fichier sp├®cifi├® est introuvable." })
```

In fact despite ourselves, we cheat. We [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) a function returning `Result<T, E>` in a context that expects a file `f` without using it (e.g. trying to read something).






<!-- ###################################################################### -->
### Let's make sure the build system complains
{: .no_toc }


Copy/paste/save the file as `ex03.rs`. Let's make sure the build system complains. Modify the previous code with the one below:

```rust
// ex03.rs
fn main() {
    let f: std::fs::File = std::fs::File::open("foo.txt");
    println!("{:?}", f);
}
```
On the lhs of the equal sign, I express my expectation. I expect a `std::fs::File`. Obviously this does not fly very well. We don't even need to try to build. Indeed, the red squiggles warn us and if we hover them with the cursor we get a clear explanation and some advises. See below:

<div align="center">
<img loading="lazy" src="./assets/img12.webp" alt="Compiler error in ex03.rs: mismatched types, expected std::fs::File, found Result<File, io::Error>, with a hint to use expect" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>







<!-- ###################################################################### -->
### Let's fix it
{: .no_toc }

Copy/paste/save the file as `ex04.rs`. Let's find a solution. Modify the previous code with the one below:

```rust
// ex04.rs
use std::fs::File;

fn main() {
    let result_file = File::open("00_u_are_errors/foo.txt");

    match result_file {
        Ok(file) => println!("Successfully opened file: {:?}", file),
        Err(why) => panic!("Panic! opening the file: {:?}", why),
    }
}
```

* `result_file` is a `Result<T, E>`, it is **not** a `File`. It took me a moment to realize that when reading the code.
* `match` is an expression. It is not a statement. This one is easy because almost everything is an expression in Rust.
    * If the difference between [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions) and [statement]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#statement) is not crystal clear follow and read the 2 previous links.
* The `match` expression forces us to handle all possible cases
* Set a break point on the line with `match` expression (F9)
* Press F5 and step forward with F10
* The code starts from the directory at the root of the workspace. This explains why I need to specify `00_u_are_errors/foo.txt` to test the `OK()` arm (with `foo.txt` in `../workspace_directory/00_u_are_errors/foo.txt`)






<!-- ###################################################################### -->
### `match` is an expression
{: .no_toc }


Copy/paste/save the file as `ex05.rs`. Let's take advantage of the fact that `match` is an expression. Modify the previous code with the one below:

```rust
// ex05.rs
use std::fs::File;
use std::io::Read;

fn main() {
    let result_file = File::open("00_u_are_errors/foo.txt");
    let mut bob = match result_file {
        Ok(alice) => alice,
        Err(why) => panic!("Panic! opening the file: {:?}", why),
    };
    println!("{:?}", bob);

    let mut s = String::new();
    match bob.read_to_string(&mut s) {
        Ok(_) => print!("Content:\n{}", s),
        Err(why) => panic!("Panic! reading the file: {:?}", why),
    }
}
```


{: .note-title }
> Side Note
>
> I know, `bob` and `alice` are weird variable names in this context. I just want to make clear that `alice` exists only inside the body of `match` while `bob` exists outside the `match`. Remember from the [Rust By Example](https://doc.rust-lang.org/rust-by-example/) we had **variable shadowing** on the `file` variable. We had:
>
```rust
let mut file = match File::open(&path) {
    Err(why) => panic!("couldn't open {}: {}", display, why),
    Ok(file) => file,
};
```
>
>* The outer `let mut file = …;` declares a new variable `file` in the current scope.
>* Inside the `Ok(file)` match arm, the name `file` is a **pattern variable** that temporarily binds the `File` object contained in the `Ok()` variant.
>* That inner `file` variable is [shadowing](https://doc.rust-lang.org/book/ch03-01-variables-and-mutability.html?highlight=shadowing#shadowing) the outer one just for the right-hand side of the [initialization]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#assignment-vs-initialization).
>* Once the match expression finishes evaluating, the *inner* `file` is moved out of the `Ok(file)` pattern and becomes the value assigned to the *outer* `file`.
>* This is a case of variable shadowing.
>* The `file` in the match pattern and the `file` bound by the `let` are two distinct variables with the same name, in different scopes.




This said, let's go back to the source code:

* As before, `std::fs::File::open()` returns a `Result<File, io::Error>`, that we store in `result_file`.
* Since `match` is an expression, it evaluates to a value, and with the first `match` we assign that value to `bob`.
* It is **important** to understand that `match` **destructures** the `Result<T, E>`. So that the body of the `match` can be read as:
    * If the `Result<File, io::Error>` in `result_file` matches the pattern `Ok(alice)`, then the inner `File` is bound to the variable `alice`, and that `File` is returned from the `match`. This means `bob` now owns the file handle.
    * If it matches `Err(why)`, the program calls `panic!`. The `panic!` macro has the special “never” type (`!`) which never resolve to any value at all. So this arm never returns. This allows the entire `match` expression to still have type `File`. This arm prints a short message then... "[Don't press the little button on the joystick](https://www.youtube.com/watch?v=yG0vY5lT9yE), abort! abort! abort!"

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/yG0vY5lT9yE?start=0"
    title="Têtes à claques  - Pilote d&#x27;avion"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Don't push the little button on the joystick
</figcaption>
</figure>





<!-- <div align="center">
<img src="./assets/img13.webp" alt="Two grinning puppet airline pilots in a cockpit, illustrating the advice not to push the little button on the joystick" width="450" loading="lazy"/><br/>
<span>Don't push the little button on the joystick</span>
</div> -->

Run the code (F5) to see it in `panic!()`

<div align="center">
<img src="./assets/img14.webp" alt="ex05.rs panics in the DEBUG CONSOLE: Panic! opening the file, Os code 2, NotFound, file not found" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

Now rename the file `foo.txt.bak` at the root of the directory (`00_u_are_errors/`) to `foo.txt` and run the code (F5)

<div align="center">
<img src="./assets/img15.webp" alt="Once foo.txt exists, ex05.rs prints the File handle then the lorem ipsum content and exits with code 0" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


* When the code doesn’t `panic!` on `open()`, we first `println!()` the `Debug` representation of `bob`.
* Then we call `read_to_string()` on `bob`. The method returns an `io::Result<usize>`, which is just a type alias for `Result<usize, io::Error>`. On success, the `usize` is the number of bytes read.
* In the second `match` we don’t care about this number, so we use `_` to ignore it. Instead, we just `println!()` the contents of the `String s`.
* On `Err`, the code calls `panic!` again, prints a message, and the program aborts.













<!-- ###################################################################### -->
### Um... And how do I know `io::Result<usize>` is a type alias for `Result<usize, io::Error>`?
{: .no_toc }

**Green Slope:**
1. Set the cursor on `read_to_string`
1. Press F12 (Go To Definition)
1. We can see the function signature: `fn read_to_string(&mut self, buf: &mut String) -> io::Result<usize>`
1. Hover `io::Result<usize>`
1. We get access to the type alias `pub type Result<T> = result::Result<T, Error>`

<div align="center">
<img loading="lazy" src="./assets/img16.webp" alt="Hover on io::Result in the Read trait source: pub type Result<T> = result::Result<T, Error>, a specialized Result for I/O" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

**North Face:**
1. Open the [std web page](https://doc.rust-lang.org/std/index.html)
1. On the left, find the **Crates** section
1. Click on **std**
1. Look for and click on **io**
1. On the right, go down to the **Type Aliases** section
1. Click on **Result**
1. The page Type Alias Result page explains what is going on: `pub type Result<T> = Result<T, Error>;`


**K12**
1. Open the [std web page](https://doc.rust-lang.org/std/index.html)
1. On the left, find the **Crates** section
1. Click on **std**
1. Look for and click on **io**
1. On the right side, go down and find the **Traits** section
    * I know I must reach the **Traits** section and not the **Functions** section (where there is a `read_to_string`)
    * Because at the top of the source code if I hover the line `use std::io::Read;` I'm told `Read` is a trait.

<div align="center">
<img src="./assets/img17.webp" alt="Hover on use std::io::Read in ex05.rs: pub trait Read, the trait for reading bytes from a source" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

6. Click on **Read**
7. At the top you see the function signature: `fn read_to_string(&mut self, buf: &mut String) -> Result<usize> { ... }`
8. At the very end click on `Result<usize>`
9. The page Type Alias Result page explains what is going on: `pub type Result<T> = Result<T, Error>;`


I know what you think. But we need to **invest** time in learning [how to navigate and read the documentation]({%link docs/06_programmation/rust/021_doc/doc_00.md%}). No one can do it for us.

For example instead of asking Google or ChatGPT, I may want to spend time and loose myself in the documentation of std looking for functions to read a `.txt` file. Or I can look for a sample code in [Rust By Example](https://doc.rust-lang.org/rust-by-example/) then search for the function signature in the std documentation... Read and navigate the documentation the ROI is high.

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/ODk38qJ1A3U?si=tQ9bd1UiqDBiWW-c" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/ODk38qJ1A3U"
    title=""
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;"></figcaption>
</figure>

It took us some time to reach that point but from now on I consider we know:
* How to play with code of the [repo](https://github.com/40tude/err_for_blog_post)
* How to build (CTRL+SHIFT+B)
* How to set breakpoint (F9) and how to debug (F5)
* How to navigate the documentation (good luck!)

It is time to move on and to read [Episode 01]({%link docs/06_programmation/rust/016_errors/errors_01.md%}) and to dive in `Result<T, E>`.

































<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

#### Posts
{: .no_toc }
* [Episode 00]({%link docs/06_programmation/rust/016_errors/errors_00.md%})
* [Episode 01]({%link docs/06_programmation/rust/016_errors/errors_01.md%})
* [Episode 02]({%link docs/06_programmation/rust/016_errors/errors_02.md%})
* [Episode 03]({%link docs/06_programmation/rust/016_errors/errors_03.md%})
* [Episode 04]({%link docs/06_programmation/rust/016_errors/errors_04.md%})
* [Episode 05]({%link docs/06_programmation/rust/016_errors/errors_05.md%})
* [Episode 06]({%link docs/06_programmation/rust/016_errors/errors_06.md%})
