---
published: true
lang: en-US
layout: default
title: Rust Error Handling, Demystified - 11
description: "Rust error handling, episode 11: a library and a binary in one package, re-exports, and a thiserror error enum."
image: docs/06_programmation/rust/016_errors/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 331
date               : 2025-09-20 18:11:00
last_modified_date : 2026-12-14 18:25:09
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span>
</h2> -->




## This is Episode 11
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
> * [Episode 10]({%link docs/06_programmation/rust/016_errors/errors_10.md%}): Path to production, steps 00 and 01: modules and a standalone `error.rs`.
> * [Episode 11]({%link docs/06_programmation/rust/016_errors/errors_11.md%}) **(you are here)**: Steps 02 and 03: `lib.rs`, re-exports, and a `thiserror` error enum.
> * [Episode 12]({%link docs/06_programmation/rust/016_errors/errors_12.md%}): Steps 04 to 06: strict error codes and tests, the Part 3 exercises, and the conclusion.




## TL;DR
{: .no_toc }

* `lib.rs` + `main.rs`: the binary uses the library by its name (`step_02::...`, or `[lib] name`)
* Re-export in `lib.rs`: `pub use self::error::{Error, Result};`
* `self::` = path relative to the current module, `crate::` = absolute path from the crate root
* `Error` becomes a `thiserror` enum: `Io(#[from] std::io::Error)` with `#[error(transparent)]`
* Thanks to the `Error` alias, changing its type does not touch the rest of the code

<div align="center">
<img src="./assets/img00.webp" alt="Three people looking at a huge dark wall on which You Are Errors is written in white pixel letters" width="450"/><br/>
<span>Let's have a beginner-friendly conversation on Errors, Results, Options, and beyond.</span>
</div>




## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




In the [previous episode]({%link docs/06_programmation/rust/016_errors/errors_10.md%}) Alice split her monolithic code into modules and moved `Result` and `Error` into `error.rs`, checking the module tree and the visibility rules at each step. Now she creates a library.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->


## Path to Production - Step_02


**Alice:** Um... Ok... I start with a copy/paste/rename of the previous directory (`02_project/`)

* I recall that if in the directory there is a `lib.rs` and a `main.rs`
    * The build system builds the library crate then the binary crate.
    * The lib is automatically linked to the binary.
    * Ideally I want to keep `main()` as short as possible. It should validate some stuff then call a `run()` function from the library.
    * Here I will keep `list_file()` in main as before.

Once the copy of the directory is done:
* I update the package name in `Cargo.toml` (`name = "step_02"`)
* I create a `lib.rs` file with this content:

```rust
// lib.rs
pub mod error;
pub mod files;

// re-export lib from crate root
pub use self::error::{Error, Result};
```

* Since I want to call `list_files()` from `main()` I "put" the `files` module in the `lib`
* `main()` returns a `Result<()>` so I "put" the error module in the `lib` as well
* So far there is no need to copy/paste the code from `files/listings.rs` into `lib.rs`. Indeed if tomorrow the app grows, I will write more code in more modules and I will simply list the modules in `lib.rs`.

* At this point, if I compare V2 on the left versus V1 of the file `main.rs` here is what I can see:

<div align="center">
<img src="./assets/img35.webp" alt="step_02 main.rs using the lib.rs re-exports, next to step_01 main.rs which declares mod error and mod files" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

* The lines `mod error;` and `mode files;` have been moved to `lib.rs`. The modules `error` and `files` are now in the lib namespace.
* One **point of attention:** In previous versions, the code was monolithic, all the modules were children of the same root, all symbols were accessible within the same namespace. This is why, in `main.rs`, a line like `use crate::files::listing;` allowed us to call `listing::list_files()`. `crate` was pointing to the crate being built, the binary crate.
* But this is no longer the case. Indeed `list_files()` is now in the library namespace.
* This is why, since the library is linked to the binary I need to write `use step_02::files::listing;` where `step_02` is the name of the library (which is the same as the name of the binary. I know, this does'nt help much...)

And that's it. It builds and run like a charm...


**Bob:** This is cool but I have 2 questions for you. First question: are you sure when you say that in `use step_02::files::listing;`, `step_02` is the name of the library. I believe you, but how can we remove any doubt?

**Alice:** We can modify `Cargo.toml` as shown below:

```toml
[package]
name = "step_02"
version = "0.1.0"

edition = "2024"

[dependencies]


[[bin]]
name = "my_app"      # name of the executable (my_app.exe under WIN11)
path = "src/main.rs"

[lib]
name = "my_super_lib" # name of the lib (libmy_super_lib.rlib under WIN11)
path = "src/lib.rs"
```

Then we can modify `main.rs`:

```rust
// main.rs
use my_super_lib::Result;
use my_super_lib::files::listing;

fn main() -> Result<()> {
    let files = listing::list_files(".")?;
    println!("{files:#?}");

    let files = listing::list_files("./02_production/01_project/empty")?;
    println!("{files:#?}");

    Ok(())
}
```

Here is the output in the console

<div align="center">
<img src="./assets/img36.webp" alt="cargo run -p step_02 lists the current folder files, then fails with Cannot list empty folder, exit code 1" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

The runtime mention **my_app.exe** when it says something like: `process didn't exit successfully: target\debug\my_app.exe` while in `main.rs` we write `use my_super_lib::files::listing;`.

One last **point of attention** if I can... The command to build and run the application remains: `cargo run -p step_02`. This is because `step_02` is the name of the package in `Cargo.toml`. Review the content of `Cargo.toml` if this is not crystal clear.

What is your second question?


**Bob:** Easy, Padawan, I think the Force is making your head a little bigger... My second question is about the last line of the `lib.rs`:

```rust
pub use self::error::{Error, Result};
```

You did'nt say a word about it while in the last screenshot above I see the following comment:

```rust
use step_02::Result; // uses the re-export from the lib.rs
```

Would you be so kind as to explain to an 800-year-old Jedi why you wrote these lines of code and these comments?



**Alice:** You're right it took me a while so they deserve some explanations.

* In `lib.rs`
    * I load the modules `error` and `files` in the module tree
    * If the line `pub use self::error::{Error, Result};` is commented I can't build the package. I get an error from `listing.rs` saying:

    ```
    use crate::Result;
        ^^^^^^^^^^^^^ no `Result` in the root
    ```
    * I'm not impressed. I know the module tree of the library crate, I can fix the problem and build the library. In `listing.rs` I write `use crate::error::Result;` rather than `use crate::Result;`
    * However, if building the library seems OK, I can't build the binary crate. I see an error in `main.rs`:

    ```
    use step_02::Result;
        ^^^^^^^^^^^^^^^ no `Result` in the root
    ```
    * Again, I know the module tree of the binary crate. In `main.rs` I write `use step_02::error::Result;` rather than `use step_02::Result;`
    * Then I can build the package (the library crate and the binary crate)
    * However...
        * This work here because I have few modules. What if I have hundreds?
        * On the other hand, I don't like the idea of not being able to reuse most of the source code from the previous version without modifying it.
    * This is where the **re-export** "trick" enters the game.
        * In `lib.rs` I load the modules I need (`errors`, `files`)
        * Then I create, at the top of the module tree of the library crate, the shortcuts I need:
        ```rust
        pub use self::error::{Error, Result};
        ```
        * With this, 2 things happens
            1. With `use self::error::{Error, Result};` all child modules of the library crate can use `Result` as if it was declared at the top of the module tree (I can write `crate::Result` instead of `crate::error::Result`). This is what is done in `listing.rs`
            1. With the `pub` access specifier, `Result` and `Error` are accessible from code linked with the library. The binary crate of the package for example. This is why in `main.rs` I first create a shorcut to Result in the library (see `use step_02::Result;`)  and then use it locally (see `write fn main() -> Result<()> {...}`).

**Bob:** Not to split hairs here, but if the shortcut lives in `lib.rs`, why duplicate it in `main.rs`?

**Alice:** This is exactly what I did but it does'nt work. Indeed without the shortcut `use step_02::Result;` in `main.rs`, this is the `Result<T,E>` from the std lib which is used and the compiler is not happy. See by yourself:

```
fn main() -> Result<()> {
             ^^^^^^ -- supplied 1 generic argument
             |
             expected 2 generic arguments
```

So in `main.rs` the shortcut "overwrite" the `default Result<T, E>`


**Bob:** One last question. In `lib.rs` you write `pub use self::error::{Error, Result};` while until now you have been using `use crate` quite a lot. Is there any specific reason.

**Alice:** Absolutely none.
* In a path like `self::error::Error`, `self` refers to the current module. This allows to use paths relative to the current module. Since we are in `lib.rs`, `self` refers to the crate root.
* In a path like `crate::error::Error`, `crate` refers to the crate root. This allow to use absolute path, always starting from the root.
* So here both paths are equivalent. I'll keep the absolute version.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->



## Path to Production - Step_03



**Bob:** Splendid! Did you notice we did'nt yet talk about error handling? First, let's set the problem then we will work on one possible option.

* I let you copy/paste/rename of the previous directory (`03_project`)
* Think to update the package name in `Cargo.toml` (`name = "step_03"`)

Once this is done, to "feel" the problem, please modify the `main()` function as below then run the code and tell me what you think.

```rust
fn main() -> Result<()> {
    let files = listing::list_files(".")?;
    println!("{files:#?}");

    // let files = listing::list_files("./02_production/03_project/empty")?;
    // println!("{files:#?}");

    let files = listing::list_files("./non_existent_folder")?;
    println!("{files:#?}");

    Ok(())
}
```

**Alice:** Here is what I see

<div align="center">
<img src="./assets/img37.webp" alt="cargo run -p step_03 on a non-existent folder: Error Os code 3, NotFound, path not found, exit code 1" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

* We use to read `Error: "Cannot list empty folder."`. This message was coming from `listing.rs` when the code detects that there is no file to list. See below:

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


* `list_files()` is not ready to handle cases were the directory does not exists. In such case, when `read_dir()` returns, the `?` operator bubbles up the error to `main()`
* Back in `main()`, the error is returned as `Box<dyn std::error::Error>`
* Finally, the Rust runtime prints the last 2 messages.




**Bob:** Any comment?

**Alice:** The app is not ready to handle all possible kinds of errors it may encounter. In the experimentation phase it was acceptable but, in production phase it is no longer the case. We need to put in place a scalable errors management but I have no idea how to do that...




**Bob:** You're right. The app is not yet ready but don't worry, solutions based on custom errors exist (do you remember the `enum` etc.?).

We will keep our methodology and make one step at a time. Based on our experience in `list_files()`, in a first step we will make sure the app can report all kind of I/O errors as well as custom error messages based on strings of chars (String or string [literal]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#literals)). Let me show you how...

So far `errors.rs` look like this:

```rust
// error.rs
pub type Result<T> = std::result::Result<T, Error>;
pub type Error = Box<dyn std::error::Error>;
```

Modify it so that it looks like that:

```rust
// error.rs
use thiserror::Error;

pub type Result<T> = std::result::Result<T, Error>;

#[derive(Debug, Error)]
pub enum Error {
    #[error("custom error: {0}")]
    Custom(String),

    #[error(transparent)]
    Io(#[from] std::io::Error),
}

impl Error {
    pub fn custom(val: impl std::fmt::Display) -> Self {
        Self::Custom(val.to_string())
    }
}

impl From<&str> for Error {
    fn from(val: &str) -> Self {
        Self::Custom(val.to_string())
    }
}
```



Do not look at the code yet but realize that since:
1. the `error.rs` file is standalone
2. `pub type Error = Box<dyn std::error::Error>;` is on its own line

We can now change the implementation of `Error` **without impacting the rest of the project** thanks to the [level of indirection]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#indirection).


Now, in the code above, only pay **attention** to `Error`.
* So far its datatype was `Box<dyn std::error::Error>`
* **Important:** Now it is an `enum`. This means that the lib restrict itself to only 2 flavors: `Error:Custom` or `Error::Io`
* It is a totally different story
* We used to be more lax, free, and flexible (`Box<dyn std::error::Error>`), but now we're becoming stricter, more specific, and more professional in the way we handle errors (`pub enum Error{...}`).


If needed, open a console and add `thiserror` crate to `Cargo.toml` with the command below:

```
cargo add thiserror --package step_03
```

Cargo.toml should look like:

```toml
[package]
name = "step_03"
version = "0.1.0"
edition = "2024"

[dependencies]
thiserror = "2.0.17"
```


Now, run the application (`cargo run -p step_03`) and "tell me why" you get this output.

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/H3LbzjFJdSA?si=swM00wplNuHeLbL9" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/H3LbzjFJdSA"
    title="Bronski Beat - Why? (Official Video)"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">Bronski Beat - Why? (Official Video)</figcaption>
</figure>

**Alice:** Good news, it works. Bad news, I don't see big difference in the output. With `step_02` I had:

```
[
    ".gitignore",
    "Cargo.lock",
    "Cargo.toml",
    "README.md",
]
Error: Os { code: 3, kind: NotFound, message: "Le chemin d’accès spécifié est introuvable." }
error: process didn't exit successfully: `target\debug\step_02.exe` (exit code: 1)
```

Now with `step_03` I see:

```
[
    ".gitignore",
    "Cargo.lock",
    "Cargo.toml",
    "README.md",
]
Error: Io(Os { code: 3, kind: NotFound, message: "Le chemin d’accès spécifié est introuvable." })
error: process didn't exit successfully: `target\debug\step_03.exe` (exit code: 1)
```

The difference is... Now it prints `Error: Io(Os...` instead of `Error: Os...`. Not sure it makes the app more production ready.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

Alice's new `Error` enum works, but the output barely changed. In [Episode 12]({%link docs/06_programmation/rust/016_errors/errors_12.md%}) she makes the most of it, with strict error codes and tests.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 10: Modules and error.rs]({%link docs/06_programmation/rust/016_errors/errors_10.md%}) | [Episode 12: Error codes and tests →]({%link docs/06_programmation/rust/016_errors/errors_12.md%}) |
