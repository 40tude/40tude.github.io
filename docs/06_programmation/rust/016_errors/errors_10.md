---
published: true
lang: en-US
layout: default
title: Rust Error Handling, Demystified - 10
description: "Rust error handling, episode 10: the path to production starts, with modules and the error types moved to error.rs."
image: docs/06_programmation/rust/016_errors/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 330
date               : 2025-09-20 18:10:00
last_modified_date : 2026-12-14 18:55:11
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span>
</h2> -->




## This is Episode 10
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **3 parts** and **13 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: The Fundamentals.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/016_errors/errors_00.md%}): Why Rust cares about errors, Bob and Alice, and setting up VS Code to debug.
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
> * [Episode 10]({%link docs/06_programmation/rust/016_errors/errors_10.md%}) **(you are here)**: Path to production, steps 00 and 01: modules and a standalone `error.rs`.
> * [Episode 11]({%link docs/06_programmation/rust/016_errors/errors_11.md%}): Steps 02 and 03: `lib.rs`, re-exports, and a `thiserror` error enum.
> * [Episode 12]({%link docs/06_programmation/rust/016_errors/errors_12.md%}): Steps 04 to 06: strict error codes and tests, the Part 3 exercises, and the conclusion.




## TL;DR
{: .no_toc }

* One small step at a time, and the code runs after each step
* Split into modules: hub file `files.rs` + `files/listing.rs`, no `mod.rs`
* The module tree matters, not the files. `cargo-modules structure` prints it
* Visibility: a child module sees what its parents hold
* `error.rs` alone holds `Result` and `Error`

<div align="center">
<img src="./assets/img00.webp" alt="Three people looking at a huge dark wall on which You Are Errors is written in white pixel letters" width="450"/><br/>
<span>Let's have a beginner-friendly conversation on Errors, Results, Options, and beyond.</span>
</div>




## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




In the [previous episode]({%link docs/06_programmation/rust/016_errors/errors_09.md%}) Alice finished her experiments with custom error messages and a template for her toolbox. Now, one step at a time, her last experiment becomes production code.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Path to Production - Step_00

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/LUapZhcsdx8?si=cxsAd5AjKMZfTm1x&amp;start=12" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/LUapZhcsdx8"
    title="IT&#x27;S SHOWTIME!"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">IT&#x27;S SHOWTIME!</figcaption>
</figure>

**Bob:** You know what? We will use the last experiment code as a starting point. Again the objective is to transition to a production ready code (at least from the error management standpoint). As it is, the code is monolithic and it looks like this:

```rust
// ex303.rs
pub type Error = Box<dyn std::error::Error>;
pub type Result<T> = std::result::Result<T, Error>;

fn main() -> Result<()> {
    let files = list_files("./01_experimentation/empty")?;
    println!("{files:#?}");
    Ok(())
}

fn list_files(path: &str) -> Result<Vec<String>> {
    let files: Vec<String> = std::fs::read_dir(path)?
        .filter_map(|re| re.ok())
        .filter(|e| e.file_type().map(|ft| ft.is_file()).unwrap_or(false))
        .filter_map(|e| e.file_name().into_string().ok())
        .collect();

    if files.is_empty() {
        return Err("Cannot list empty folder.".into());
    }
    Ok(files)
}
```
The output is:

```
Error: "Cannot list empty folder."
error: process didn't exit successfully: `target\debug\examples\ex303.exe` (exit code: 1)
```

What would you do?

**Alice:** As explained in [THE book](https://doc.rust-lang.org/book/ch07-00-managing-growing-projects-with-packages-crates-and-modules.html){:target="_blank"}, I would create a library so that `main()` acts as a consumer of the exposed API. This will also helps, later, when we will need to write tests... So first thing first, we should split the code according to the responsibilities.

**Bob:** Ok, but I would like to be very conservative here and go one step at a time. As a very first step I want you to split the code among modules (not lib) and make sure everything works again. You could create a package in a `00_project` directory and since you read the [Modules Cheat Sheet](https://doc.rust-lang.org/book/ch07-02-defining-modules-to-control-scope-and-privacy.html#modules-cheat-sheet){:target="_blank"}, use the modern way of doing meaning you're not allowed to create any `mod.rs` file. And please, explain what you do as you move forward.




{: .note-title }
> Side Note
>
> From now on, in the workspace, the projects discussed below are in the `02_production/` directory.




**Alice:** OK...
* I create a package in the `02_production/00_project/` directory
* Below you can see how files and directories are organized

```
.
│   Cargo.lock
│   Cargo.toml
│
├───empty
└───src
    │   main.rs
    │   files.rs
    │
    └───files
            listing.rs

```
* In the `Cargo.toml` the package is named `step_00` because I suppose we will have more than one step on our path to the Valhalla (production code). Here is `Cargo.toml`:

```toml
# Cargo.toml
[package]
name = "step_00"
version = "0.1.0"
edition = "2024"

[dependencies]
```
* I create a directory named `empty` to perform some tests
* Since I can't yet create a library, there is no `lib.rs` in the directory, just a `main.rs`
* Since there is a `main.rs` this means that the crate (the output of the build system) will be a binary crate, an application (`step_00.exe`)
* In `main.rs` I basically keep the minimum, a `main()` [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) with a [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) to `list_files()`. See below:

```rust
// main.rs
pub type Result<T> = std::result::Result<T, Error>;
pub type Error = Box<dyn std::error::Error>;

mod files;

use crate::files::listing;

fn main() -> Result<()> {
    let files = listing::list_files("./02_production/00_project/empty")?; // see the ? here
    println!("{files:#?}");
    Ok(())
}
```

{: .note }
> As explained in [Episode 09]({%link docs/06_programmation/rust/016_errors/errors_09.md%}), Git does not track empty folders. After a clone, create the folder by hand: `New-Item -ItemType Directory ./02_production/00_project/empty`. The same goes for the `empty` folder of each of the following projects.
* The type alias declarations for `Result` and `Error` remain unchanged.
* The line `mod files;` declares the existence and loads a module named `files` in the binary crate. It includes the content of the module found in the external file `files.rs`. A module is a namespace. The line brings its content to the local scope (crate root).
* It is **important** to understand that the module tree that we start building with the `mod files;` declaration is the only thing that matters for the build system. At the top of the tree is the crate root (binary crate here). Then, underneath there is a tree where on each branch and each leaf we have modules (not files). Modules are namespaces which organize code inside the crate. Files do not matter and this is why we can have multiple modules in one file (check what we did in `ex19.rs` with the `math_utils` module). Files are just containers of modules. Here, the module tree will look like this:

```
crate           The crate root module is stored in main.rs
└─ files        The `files`    module is stored in files.rs
   └─ listing   The `listing`  module is stored in files/listing.rs
```

* `use crate::files::listing;` is a shortcut, nothing more.
    * Rather than writing `files::listing::list_files()`, I can write `listing::list_files()`.
    * Alternatively I could write `use crate::files::listing::list_files;` and call `list_files()` directly but I prefer to write `listing::list_files()`. Indeed, 6 months from now, the code will be auto documented and easier to read. I will not have to remember in which module `list_files()` is defined, instead I will "read" that `list_files` is defined in the module named `listing`.



{: .note-title }
> Side Note
>
> If you don't feel 100% confident with crates, modules, files... You should read this short [dedicated post]({%link docs/06_programmation/rust/013_no_more_mod_rs/no_more_mod_rs.md%}){:target="_blank"}







* In the directory tree, `files.rs` is a **hub file**. I mean it is a short file that declares and loads one or more modules at a given level. Here it declares and loads the module `listing` one level below in the module tree. In other words, since de `pub mod listing;` take place in the `files` module then the `listing` module is a child of the `files` module. Review the module tree above (not the directory tree), confirm it makes sense.

```rust
// files.rs
pub mod listing;
```

* And now, ladies and gentlemen, here is the content of the file `files/listing.rs`

```rust
// listing.rs
use crate::Result;

pub fn list_files(path: &str) -> Result<Vec<String>> {
    let files: Vec<String> = std::fs::read_dir(path)?
        .filter_map(|re| re.ok())
        .filter(|e| e.file_type().map(|ft| ft.is_file()).unwrap_or(false))
        .filter_map(|e| e.file_name().into_string().ok())
        .collect();
    if files.is_empty() {
        return Err("Cannot list empty folder.".into());
    }
    Ok(files)
}
```

* At the top of the file the line `use crate::Result;` is a shortcut. I can write `Result<T>` rather than `crate::Result<T>`.
    * We know that the module `listing` is a grand-child of the crate root (check the module tree).
    * This said, if we recall that the **visibility rule** says that a private item is visible in the current module and in all its children modules
    * This explains why `crate::Result` is accessible in the module `listing`








* I had to add the `pub` access specifier at the beginning of the line`list_files()` so that the function can be called from the grand-parent module (crate root in `main.rs`)
* Other than that, there is no change

Once the code is dispatched and organized as explained I can open a terminal (CTRL+ù on a FR keyboard) at the root of the workspace and run it with:

```powershell
cargo run -p step_00
```

Here is what I can see in VSCode:

<div align="center">
<img src="./assets/img31.webp" alt="step_00 main.rs with Result and Error aliases, cargo run -p step_00 fails with Error: Cannot list empty folder, exit code 1" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

* In `main()`, `listing::list_files()` is called with an [argument]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) which is a path to an empty directory. No surprise, we print a message and the application exit.



To confirm my understanding, I did some tests.

**🦀 Test 1:**
* In `listing.rs` above, I comment the line `use crate::Result;`
* I modify the signature of `list_files()`

```rust
pub fn list_files(path: &str) -> crate::Result<Vec<String>> {...}
```
* I can build the project
* This confirms that `use crate::Result;` is nothing more than a shortcut
* I delete the modifications


**🦀 Test 2:**
* In `main.rs`, in front of the `Result` and `Error` type alias declarations I remove the `pub` access specifier
* I can build the project.
* Why? Because we are building a binary crate, nothing is accessed from the outside and so, in this context, `pub` doesn't hurt but is useless.
* Then I put the `pub` back in place because they seem important to you.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->



## Path to Production - Step_01


**Bob:** The second step should be easy. Create an `error.rs` file then copy/paste `Result` and `Error` definitions there. Explain what you do when you make the code runs as before.

**Alice:** You know what? I copy/paste/rename the previous package in a directory named `01_project`.

* I update the package name in `Cargo.toml` (`name = "step_01"`)
* I create an `error.rs` file with this content:

```rust
// error.rs
pub type Result<T> = std::result::Result<T, Error>;
pub type Error = Box<dyn std::error::Error>;
```
<!-- * I make sure that both declarations have a `pub` access modifier. Otherwise we would not be able to use them from the crate root (`main.rs`) -->
* I update the content of `main.rs`

```rust
// main.rs
mod error;
mod files;

use crate::files::listing;
use crate::error::Result;

fn main() -> Result<()> {
    let files = listing::list_files(".")?;
    println!("{files:#?}");

    let files = listing::list_files("./02_production/01_project/empty")?;
    println!("{files:#?}");
    Ok(())
}
```

* The line `mod error;` declares the existence and loads a module named `error` in the binary crate. It includes the content of the module found in the external file `error.rs`
* Since the line `mod error;` appears in the crate root, the `error` module is a child of the latter. Now, the module tree looks like this:

```
crate           The crate root module is stored in main.rs
|  error        The `error`    module is stored in error.rs
└─ files        The `files`    module is stored in files.rs
   └─ listing   The `listing`  module is stored in files/listing.rs
```


{: .note-title }
> Side Note
>
* `cargo install cargo-modules`
* `cargo-modules structure --package step_01`


<div align="center">
<img src="./assets/img34.webp" alt="cargo-modules structure --package step_01: modules error (Error, Result) and files::listing::list_files" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>





* I also add `use crate::error::Result;` so that I can write `fn main() -> Result<()> {...}` rather than `fn main() -> error::Result<()> {...}`

* For the "fun", now in `main()` we inspect 2 different directories.


Here is what I can see in the terminal

<div align="center">
<img src="./assets/img32.webp" alt="cargo run -p step_01 lists .gitignore, Cargo.lock, Cargo.toml, README.md, then fails with Cannot list empty folder" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


Again I check my understanding about what is possible and what is not with the modules and the module tree.

**🦀 Test 3:**
* The module `error` is a child of the crate root (in `main.rs`).
* Within `error` I can "see" what is in the crate root but the crate root cannot "see" what is in `error` if I don't make it public.
* So in `error.rs` I remove the `pub` access modifier in front of `Result`.
* Then I check I'm no longer able to build the project.
* I undo my modifications

**🦀 Test 4:**
* In `main.rs` I comment the line `use crate::error::Result;` and I write `fn main() -> crate::error::Result<()> {`.
* I cannot build the crate because there is a problem with `use crate::Result;` in `listing.rs` (`unresolved import 'crate::Result'`).
* Obviously, if in `listing.rs` I replace the line `use crate::Result;` with `use crate::error::Result;` then I can build again because in `error`, `Result` is public.

Now, the 1 million $ question is: "why it worked in the initial version?"

The answer goes like this:
* `Result` is public in the `error` module
* In the crate root we have `mod error` which brings `error::Result` is in the current scope, the scope of the crate root.
* If `Result` is in the scope of the crate root, it becomes visible from its children
* So  `crate::Result` is available in the scope of `listing` module (child visibility rule)
* In the `listing` namespace I can write:
    * `pub fn list_files(path: &str) -> crate::Result<Vec<String>> {...`
    * or `use crate::Result;` then `pub fn list_files(path: &str) -> Result<Vec<String>> {...`


<div align="center">
<img src="./assets/img43.webp" alt="A one-eyed girl Minion with orange pigtails and a polka-dot dress, smiling" width="225" loading="lazy"/><br/>
<span>Tadaa!</span>
</div>

It took me a while. Believe me, it's harder to write and explain than to make the changes in the code, but honestly, it's worth it. I realize how **important** it is to have the module tree in mind (or to print it as shown before) and to know the rule of visibility.



**Bob:** I’m genuinely impressed by your insight and your willingness to test ideas to strengthen your understanding. Keep it up!

You will be happy to learn that in the next step, you will create a library and expose an API... Welcome to the real world

<div align="center">
<img src="./assets/img33.webp" alt="Close-up of Morpheus's sunglasses reflecting Neo choosing between the red and blue pills, from The Matrix" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

Create a `lib.rs` file at the root of the project, put the `pub mod error;` and `pub mod files;`. Make the application run again and, as before, explain what you do.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

The code is split into modules and `error.rs` stands on its own. In [Episode 11]({%link docs/06_programmation/rust/016_errors/errors_11.md%}) Alice creates a library, and `Error` becomes a real error type.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 09: Custom error messages]({%link docs/06_programmation/rust/016_errors/errors_09.md%}) | [Episode 11: A library and thiserror →]({%link docs/06_programmation/rust/016_errors/errors_11.md%}) |
