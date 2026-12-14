---
published: true
lang: en-US
layout: default
title: Rust Error Handling, Demystified - 12
description: "Rust error handling, episode 12: strict error codes, tests on error variants, the Part 3 exercises, and the conclusion."
image: docs/06_programmation/rust/016_errors/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 332
date               : 2025-09-20 18:12:00
last_modified_date : 2026-12-14 18:55:11
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span>
</h2> -->




## This is Episode 12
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
> * [Episode 11]({%link docs/06_programmation/rust/016_errors/errors_11.md%}): Steps 02 and 03: `lib.rs`, re-exports, and a `thiserror` error enum.
> * [Episode 12]({%link docs/06_programmation/rust/016_errors/errors_12.md%}) **(you are here)**: Steps 04 to 06: strict error codes and tests, the Part 3 exercises, and the conclusion.




## TL;DR
{: .no_toc }

* `#[error("...")]` decides what the user reads, `#[error(transparent)]` forwards the inner message
* A constructor `Error::custom()` and `impl From<&str> for Error` keep `.into()` working
* Strict error codes (`CantListEmptyFolder`) rather than free-form messages
* `{e:?}` shows the name of the variant
* Tests check the error variants with `matches!()`
* 🔴 Part 3 ends here, with its exercises

<div align="center">
<img src="./assets/img00.webp" alt="Three people looking at a huge dark wall on which You Are Errors is written in white pixel letters" width="450"/><br/>
<span>Let's have a beginner-friendly conversation on Errors, Results, Options, and beyond.</span>
</div>




## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




In the [previous episode]({%link docs/06_programmation/rust/016_errors/errors_11.md%}) Alice created a library, re-exported `Result` and `Error`, and turned `Error` into a `thiserror` enum. The output barely changed. Let's see what this new `Error` really brings.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->



## Path to Production - Step_04

**Bob:** This is OK. It is part of our journey... Copy/paste/rename the directory as `04_project` and rename the package in `Cargo.toml` as `step_04`.

Now, modify `main.rs` as below:

```rust
// main.rs
use step_04::Result;
use step_04::files::listing;

fn main() -> Result<()> {
    match listing::list_files(".") {
        Ok(files) => println!("Files found   : {files:#?}"),
        Err(e) => println!("Error: {e}"),
    }

    match listing::list_files("./02_production/04_project/empty") {
        Ok(files) => println!("Files found   : {files:#?}"),
        Err(e) => println!("Error detected: {e}"),
    }

    match listing::list_files("./non_existent_folder") {
        Ok(files) => println!("Files found   : {files:#?}"),
        Err(e) => println!("Error detected: {e}"),
    }

    Ok(())
}
```

The `non_existent_folder` is "back in town"

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/hQo1HIcSVtg?si=tSkFmxpGfVozzhFQ" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/hQo1HIcSVtg"
    title="Boys Are Back In Town Thin Lizzy"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">Boys Are Back In Town Thin Lizzy</figcaption>
</figure>

In addition, the `?` operator has disappeared. We use `match` after each call instead. Don't, but if you run the code at this point you should not see big changes.

Open `error.rs` and replace the line `#[error(transparent)]` with `#[error("**** I/O error: {0}")]`. See below the code fragment:

```rust
pub enum Error {
    #[error("Custom error - {0}")]
    Custom(String),

    // #[error(transparent)]
    #[error("**** I/O error: {0}")]
    Io(#[from] std::io::Error),
}
```

Now run the code (`cargo run -p step_04`). What do you see. What is you understanding?


**Alice:** Here is what I get in the terminal:

```
Files found   : [
    ".gitignore",
    "Cargo.lock",
    "Cargo.toml",
    "README.md",
]
Error detected: Custom error - ⛔ Cannot list empty folder.
Error detected: **** I/O error: Le chemin d’accès spécifié est introuvable. (os error 3)
```

And now I understand what happens!

1. First call: No problemo! Files are listed as before.

    <div align="center">
    <img src="./assets/img39.webp" alt="The Terminator in sunglasses aiming a shotgun next to young John Connor on a motorbike, from Terminator 2" width="450" loading="lazy"/><br/>
    <!-- <span>Optional comment</span> -->
    </div>

2. Second call: The code reports a custom error with a message because the directory is empty. This is business as usual.
3. Third call: This is an unhandled I/O error. The directory does not exists. After `read_dir()`, the `?` operator bubbles the error as an `Error`. The code must convert the I/O error into an `Error`. I don't know yet all the details but I remember `thiserror` generates the code for that and it seems it is using templated message `"**** I/O error: {0}"` because I can see the 4 stars in the console.

To make a long story short: Now, when the app encounter an unknown I/O error it reports it as an `Error::Io`.

Cool, it works. Now I can uncomment the line with `transparent` and run the application again. Here is what I see:

<div align="center">
<img src="./assets/img38.webp" alt="cargo run -p step_04 prints the files found, then Custom error Cannot list empty folder and os error 3" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>



**Bob:** One question however. Could you read `error.rs` and tell me exactly what is going on here?



**Alice:** We already used `thiserror`, but, Ok, let me start from the beginning... Until `Step_03` we had:

```rust
// error.rs
pub type Result<T> = std::result::Result<T, Error>;
pub type Error = Box<dyn std::error::Error>;
```



Now we want our `Error` being able to cover system-level I/O errors or send back custom error messages. We would like to write something like:

```rust
// error.rs
pub type Result<T> = std::result::Result<T, Error>;

pub enum Error {
    Custom(String),
    Io(std::io::Error),
}
```

This cannot work but `thiserror` can help. And below is equivalent to what we had within `ex24.rs`

```rust
// error.rs
use thiserror::Error;

pub type Result<T> = std::result::Result<T, Error>;

#[derive(Debug, Error)]
pub enum Error {
    #[error("Custom error - {0}")]
    Custom(String),

    #[error(transparent)]
    Io(#[from] std::io::Error),
}
```
However, here few lines of code have been added:

```rust
// error.rs
use thiserror::Error;

pub type Result<T> = std::result::Result<T, Error>;

#[derive(Debug, Error)]
pub enum Error {
    #[error("Custom error - {0}")]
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


In the implementation section of `Error` we define a "convenience" constructor (see `custom(param)`). This constructor accepts anything implementing `Display` (string literals, numbers...) and converts the [parameter]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) into a `Error::Custom` variant. This provides more flexibility because we can write `Error::custom("foo")` instead of manually allocating a `String`.

The last implementation is here to help us to write `return Err("something went wrong".into())`. Indeed, since we remember that in Rust if the trait `From<A> for B` exists, then we get the trait `Into<B> for A` for free,  we define `From<&str> for Error` so that we get `Into<Error> for &str`.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->




## Path to Production - Step_05

**Bob:** You know... We could go one step further... Indeed if we want to be more strict we should remove the `Custom` variant of the `Error` enum and only list the errors we deal with.

I let you copy/paste/rename the directory as `05_project` and rename the package in `Cargo.toml` as `step_05`.

Now I propose to use this version of the `error.rs` file

```rust
// error.rs
use thiserror::Error;

pub type Result<T> = std::result::Result<T, Error>;

#[derive(Debug, Error)]
pub enum Error {
    #[error("⛔ Cannot list an empty folder")]
    CantListEmptyFolder,

    #[error(transparent)]
    Io(#[from] std::io::Error),
}
```

For comparison, find below the previous version:


```rust
// error.rs
use thiserror::Error;

pub type Result<T> = std::result::Result<T, Error>;

#[derive(Debug, Error)]
pub enum Error {
    #[error("Custom error - {0}")]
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

1. The `Custom` variant has been removed. This allow us to remove the constructor `custom()` and the `From` trait implementation for `Error`.
1. More **important**. We now have `CantListEmptyFolder` which is a variant without associated data, unlike the `Io(std::io::Error)` variant, which contains a `std::io::Error` object. So `CantListEmptyFolder` acts as a constant of type `Error`.


With this in place we can now modify `listing.rs` so that it no longer returns a custom message when the directory is empty but the `Error::CantListEmptyFolder` custom error code instead. See below:

```rust
// listing.rs

use crate::{Error, Result};

pub fn list_files(path: &str) -> Result<Vec<String>> {
    let files: Vec<String> = std::fs::read_dir(path)?
        .filter_map(|re| re.ok())
        .filter(|e| e.file_type().map(|ft| ft.is_file()).unwrap_or(false))
        .filter_map(|e| e.file_name().into_string().ok())
        .collect();
    if files.is_empty() {
        // return Err("⛔ Cannot list empty folder.".into());
        return Err(Error::CantListEmptyFolder);
    }
    Ok(files)
}
```
In the code above, if we want to return `Err(Error::CantListEmptyFolder)` we need to bring `crate::Error` into the local scope. This is why we now have `use crate::{Error, Result};` (vs `use crate::Result;`) at the beginning of the source code.

If you run the app (`cargo run -p step_05`), here is what you should see:

<div align="center">
<img src="./assets/img41.webp" alt="cargo run -p step_05 after the change: Error detected: Cannot list an empty folder, then os error 3" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>



Now, if in `main()` you modify the `match` in charge of the empty folder as below :

```rust
match listing::list_files("./02_production/05_project/empty") {
    Ok(files) => println!("Files found   : {files:#?}"),
    // Err(e) => println!("Error detected: {e}"),
    Err(e) => println!("Error detected: {e:?}"),
}
```

You should get the following output in the console. The `:?` format specifier helps to see the `CantListEmptyFolder` error code in plain English.

```
Files found   : [
    ".gitignore",
    "Cargo.lock",
    "Cargo.toml",
    "README.md",
]
Error detected: CantListEmptyFolder
Error detected: Le chemin d’accès spécifié est introuvable. (os error 3)
```






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->


## Path to Production - Step_06

**Alice:** Could you show me how to add testing to my "production" code ?

**Bob:** Yes I can but I will only show you the code. To tell the truth I'm getting tired, testing is an subject on itself and I believe it is time to end this conversation.

The code below is in `02_production/06_project/src/files/listing.rs`.

```rust
// listing.rs
use crate::{Error, Result};

pub fn list_files(path: &str) -> Result<Vec<String>> {
    let files: Vec<String> = std::fs::read_dir(path)?
        .filter_map(|re| re.ok())
        .filter(|e| e.file_type().map(|ft| ft.is_file()).unwrap_or(false))
        .filter_map(|e| e.file_name().into_string().ok())
        .collect();
    if files.is_empty() {
        return Err(Error::CantListEmptyFolder);
    }
    Ok(files)
}

#[cfg(test)]
mod test {

    use super::*;

    // ! cwd is 06_project/ NOT 018_err_for_blog_post/ (workspace)
    #[test]
    fn test_empty_folder() {
        // Git does not track empty folders: after a clone, ./empty does not exist
        std::fs::create_dir_all("./empty").expect("Should create ./empty");
        let result = list_files("./empty");
        assert!(matches!(result, Err(Error::CantListEmptyFolder)));
    }

    #[test]
    fn test_non_existing_folder() {
        let result = list_files("./non_existent_folder");
        match result {
            Err(Error::Io(_)) => {} // ok, this is an I/O error
            other => panic!("Expected Error::Io, got {:?}", other),
        }
    }

    #[test]
    fn test_current_folder_contains_expected_files_v1() {
        let result = list_files(".").expect("Should list current directory");
        assert_eq!(result, vec!["Cargo.lock", "Cargo.toml"]);
    }

    // Cannot be sure of the order => sort
    #[test]
    fn test_current_folder_contains_expected_files_v2() {
        let mut files = list_files(".").expect("Should list current directory");
        files.sort();
        let mut expected = vec!["Cargo.lock".to_string(), "Cargo.toml".to_string()];
        expected.sort();
        assert_eq!(files, expected);
    }

    // Cannot be sure of the order
    // Cannot be sure other files are not added
    // Just checks both files are present
    #[test]
    fn test_current_folder_contains_expected_files_v3() {
        let files = list_files(".").expect("Should list current directory");
        assert!(files.contains(&"Cargo.toml".to_string()));
        assert!(files.contains(&"Cargo.lock".to_string()));
    }
}
```

* In `test_empty_folder()`, `create_dir_all()` creates the `empty` folder if it is missing (Git does not track empty folders, so it does not exist after a clone) and does nothing if it is already there. Without this line, `list_files()` would return an `Error::Io` and the test would fail.


Here is what you should see after: `cargo test -p step_06`


<div align="center">
<img src="./assets/img42.webp" alt="cargo test -p step_06: the five listing tests pass, including test_empty_folder and test_non_existing_folder" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>























### Summary – Experimentation to Production
{: .no_toc }

{: .new-title }
> Summary – Experimentation to Production
>
* We now have a good code template for our experimentation
    * See the summary of [Experimentation]({%link docs/06_programmation/rust/016_errors/errors_09.md%}#summary--experimentation)
* We learn how to split monolithic experimentation code into one or more files, including a `lib.rs` and a `main.rs`
* We know much more about the module tree
    * "Hub files" which help to build the module tree and avoid `mod.rs` files
    * `mod files;`: declares the existence and loads a module named `files` in the crate under construction
    * Shortcuts like: `use crate::files::listing;`
    * The visibility rule (if in parent then visible in child)
    * `crate` vs `self` in the `use` statements
* Create an independent `error.rs`
* The re-export "trick" in `lib.rs` to share `Result` and `Error` from the lib crate to the binary crate
* `thiserror` and the re-write of `error.rs` to provide a custom error type to the lib.
* Move from custom error messages to strict custom error codes
* Testing with our library error codes



### Exercises – Experimentation to Production
{: .no_toc }

1. You have this code
   ```rust
   fn main() -> Result<(), Box<dyn std::error::Error>> {
       let mut input = String::new();
       std::io::stdin().read_line(&mut input)?;
       let n: u32 = input.trim().parse()?;
       println!("Factorial : {}", factorial(n));
       Ok(())
   }

   fn factorial(n: u32) -> u32 {
       match n {
           0 | 1 => 1,
           _ => n * factorial(n - 1),
       }
   }
   ```
   * Structure this package by creating:
   * `lib.rs` file with a math module.
   * A `math.rs` file containing the `factorial()` function.
   * An `error.rs` file with a custom `Result` type.
   * Ensure that `main.rs` uses the library and handles errors via the custom `Result` type.

   <details markdown="1">
   <summary>Solution</summary>

   `Cargo.toml` has no dependency. `lib.rs`:

   ```rust
   // lib.rs
   pub mod error;
   pub mod math;

   // re-export lib from crate root
   pub use self::error::{Error, Result};
   ```

   `error.rs`:

   ```rust
   // error.rs
   pub type Error = Box<dyn std::error::Error>;
   pub type Result<T> = std::result::Result<T, Error>;
   ```

   `math.rs`:

   ```rust
   // math.rs

   pub fn factorial(n: u32) -> u32 {
       match n {
           0 | 1 => 1,
           _ => n * factorial(n - 1),
       }
   }

   #[cfg(test)]
   mod test {
       use super::*;

       #[test]
       fn test_factorial() {
           assert_eq!(factorial(0), 1);
           assert_eq!(factorial(1), 1);
           assert_eq!(factorial(5), 120);
       }
   }
   ```

   `main.rs`:

   ```rust
   // main.rs
   // cargo run -p ep12_ex01_factorial

   use ep12_ex01_factorial::Result;
   use ep12_ex01_factorial::math::factorial;

   fn main() -> Result<()> {
       let mut input = String::new();
       std::io::stdin().read_line(&mut input)?;
       let n: u32 = input.trim().parse()?;
       println!("Factorial : {}", factorial(n));
       Ok(())
   }
   ```

   ```powershell
   echo 5 | cargo run -p ep12_ex01_factorial
   ```

   The package is in [ep12_ex01_factorial](https://github.com/40tude/err_for_blog_post/tree/main/02_production/ep12_ex01_factorial){:target="_blank"}.

   </details>

1. **A new error code:** Start from `06_project`.
   * Add a variant `TooManyFiles { count: usize, max: usize }` to the `Error` enum in `error.rs`, with an `#[error(...)]` message that shows both values.
   * Give `list_files()` a second parameter `max: usize` and return this variant when the folder holds more files than `max`.
   * Write a test that checks this variant with `matches!()`, as in `test_empty_folder()`.

   <details markdown="1">
   <summary>Solution</summary>

   `error.rs`:

   ```rust
   // error.rs
   use thiserror::Error;

   pub type Result<T> = std::result::Result<T, Error>;

   // Custom error type for the project
   // This design allows us to handle both custom business logic errors and system-level I/O errors through the same error type
   // With `thiserror`, we can attach per-variant messages and automatic conversions (`#[from]`) without writing the boilerplate manually
   #[derive(Debug, Error)]
   pub enum Error {
       // The folder exists but is empty
       // `Display` comes from the `#[error]` attribute.
       #[error("⛔ Cannot list an empty folder")]
       CantListEmptyFolder,

       // The folder holds more files than the caller accepts
       // The fields of the variant can be used in the message
       #[error("⛔ Too many files: {count} (max {max})")]
       TooManyFiles { count: usize, max: usize },

       // Wraps I/O errors (e.g. file not found, permission denied, etc.)
       // `#[from]` gives us `From<std::io::Error> for Error` automatically.
       #[error(transparent)]
       // #[error("⛔ I/O error: {0}")]
       Io(#[from] std::io::Error),
   }
   ```

   `listing.rs`:

   ```rust
   // listing.rs

   use crate::{Error, Result};

   pub fn list_files(path: &str, max: usize) -> Result<Vec<String>> {
       let files: Vec<String> = std::fs::read_dir(path)?
           .filter_map(|re| re.ok())
           .filter(|e| e.file_type().map(|ft| ft.is_file()).unwrap_or(false))
           .filter_map(|e| e.file_name().into_string().ok())
           .collect();
       if files.is_empty() {
           return Err(Error::CantListEmptyFolder);
       }
       if files.len() > max {
           return Err(Error::TooManyFiles { count: files.len(), max });
       }
       Ok(files)
   }

   #[cfg(test)]
   mod test {

       use super::*;

       // ! cwd is ep12_ex02_too_many_files/ NOT 018_err_for_blog_post/ (workspace)
       #[test]
       fn test_empty_folder() {
           // Git does not track empty folders: after a clone, ./empty does not exist
           std::fs::create_dir_all("./empty").expect("Should create ./empty");
           let result = list_files("./empty", 10);
           assert!(matches!(result, Err(Error::CantListEmptyFolder)));
       }

       // The current folder holds 2 files (Cargo.lock, Cargo.toml)
       #[test]
       fn test_too_many_files() {
           let result = list_files(".", 1);
           assert!(matches!(result, Err(Error::TooManyFiles { count: 2, max: 1 })));
       }

       #[test]
       fn test_non_existing_folder() {
           let result = list_files("./non_existent_folder", 10);
           match result {
               Err(Error::Io(_)) => {} // ok, this is an I/O error
               other => panic!("Expected Error::Io, got {:?}", other),
           }
       }

       // Cannot be sure of the order
       // Cannot be sure other files are not added
       // Just checks both files are present
       #[test]
       fn test_current_folder_contains_expected_files() {
           let files = list_files(".", 10).expect("Should list current directory");
           assert!(files.contains(&"Cargo.toml".to_string()));
           assert!(files.contains(&"Cargo.lock".to_string()));
       }
   }
   ```

   ```powershell
   cargo test -p ep12_ex02_too_many_files
   ```

   In `matches!()`, `TooManyFiles { count: 2, max: 1 }` checks the variant *and* the values of its fields. The package, with its `main.rs`, is in [ep12_ex02_too_many_files](https://github.com/40tude/err_for_blog_post/tree/main/02_production/ep12_ex02_too_many_files){:target="_blank"}.

   </details>






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Conclusion

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/v22YbORzDD0?si=coC-2aQAbL0PTIwa&amp;start=18" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/v22YbORzDD0"
    title="Donna Summer - Last Dance (from VH1 Presents Live &amp; More Encore!)"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">Donna Summer - Last Dance (from VH1 Presents Live &amp; More Encore!)</figcaption>
</figure>

It's 6AM. Your sister is coming back home. You are "dead" but happy because you learnt a lot even if you are not sure you will keep everything in your mind. It is also time for you to go to bed...

You know what? Don't touch your PC for, at least, one day. And if you want to watch kitten's videos use your phone.

<div align="center">
<img src="./assets/img44.webp" alt="A fluffy gray and white kitten asleep on a red mouse pad next to a Lenovo laptop" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

Then come back to these posts, one at a time and try to make the exercises. You can also take one of your previous code, copy/paste/rename the directory and add some error management. If the code is a "toy" stick to what we saw in Experimentation section. Once this is done, play the game and use what we learnt about errors management in the Production section, split one of your package in multiple files and add your own custom error type to it.

Enjoy!






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Webliography

* [THE book](https://doc.rust-lang.org/book/ch09-00-error-handling.html){:target="_blank"}
* You’re welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions){:target="_blank"} on GitHub to help improve this article.

* You're probably misusing unwrap in Rust

    <figure style="max-width: 560px; margin: auto;">
    <div style="position: relative; padding-bottom: 56.25%; height: 0;">
        <iframe loading="lazy"
        src="https://www.youtube.com/embed/k10xtq02nqY"
        title="You&#x27;re probably misusing unwrap in Rust...let&#x27;s fix that"
        style="position: absolute; inset: 0; width: 100%; height: 100%;"
        allowfullscreen>
        </iframe>
    </div>
    <figcaption style="text-align: center;">You&#x27;re probably misusing unwrap in Rust...let&#x27;s fix that</figcaption>
    </figure>



* Custom Errors

    <figure style="max-width: 560px; margin: auto;">
    <div style="position: relative; padding-bottom: 56.25%; height: 0;">
        <iframe loading="lazy"
        src="https://www.youtube.com/embed/KrZ0nmpNVOw"
        title="Make your custom errors fly! | Advanced Rust Part 6"
        style="position: absolute; inset: 0; width: 100%; height: 100%;"
        allowfullscreen>
        </iframe>
    </div>
    <figcaption style="text-align: center;">Make your custom errors fly! | Advanced Rust Part 6</figcaption>
    </figure>


* Error Best Practices

    <figure style="max-width: 560px; margin: auto;">
    <div style="position: relative; padding-bottom: 56.25%; height: 0;">
        <iframe loading="lazy"
        src="https://www.youtube.com/embed/j-VQCYP7wyw"
        title="Rust Error Handling - Best Practices"
        style="position: absolute; inset: 0; width: 100%; height: 100%;"
        allowfullscreen>
        </iframe>
    </div>
    <figcaption style="text-align: center;">Rust Error Handling - Best Practices</figcaption>
    </figure>






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 11: A library and thiserror]({%link docs/06_programmation/rust/016_errors/errors_11.md%}) | [Back to episode 00: Why errors, and setup ↺]({%link docs/06_programmation/rust/016_errors/errors_00.md%}) |
