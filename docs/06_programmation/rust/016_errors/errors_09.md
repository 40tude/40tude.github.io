---
published: true
lang: en-US
layout: default
title: Rust Error Handling, Demystified - 09
description: "Rust error handling, episode 09: experiments with custom error messages, map_err and into, and how a string becomes an error."
image: docs/06_programmation/rust/016_errors/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 329
date               : 2025-09-20 18:09:00
last_modified_date : 2026-12-14 18:55:11
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span>
</h2> -->




## This is Episode 09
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
> * [Episode 09]({%link docs/06_programmation/rust/016_errors/errors_09.md%}) **(you are here)**: Listing files with custom error messages, and the Experimentation exercises.
> * [Episode 10]({%link docs/06_programmation/rust/016_errors/errors_10.md%}): Path to production, steps 00 and 01: modules and a standalone `error.rs`.
> * [Episode 11]({%link docs/06_programmation/rust/016_errors/errors_11.md%}): Steps 02 and 03: `lib.rs`, re-exports, and a `thiserror` error enum.
> * [Episode 12]({%link docs/06_programmation/rust/016_errors/errors_12.md%}): Steps 04 to 06: strict error codes and tests, the Part 3 exercises, and the conclusion.




## TL;DR
{: .no_toc }

* Iterator adapters (`.filter_map()`, `.filter()`) don't return a `Result`: no `?` after them
* `.map_err(|_| "...")?` replaces the error with a custom message
* `.map_err(|why| format!("... {why}"))?` keeps the reason in the message
* `&str` and `String` become `Box<dyn Error>` thanks to `From`
* `From<A> for B` gives `Into<B> for A` for free

<div align="center">
<img src="./assets/img00.webp" alt="Three people looking at a huge dark wall on which You Are Errors is written in white pixel letters" width="450"/><br/>
<span>Let's have a beginner-friendly conversation on Errors, Results, Options, and beyond.</span>
</div>




## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




In the [previous episode]({%link docs/06_programmation/rust/016_errors/errors_08.md%}) Alice adopted a code template (two type aliases and a `main()` returning `Result<()>`) and used it in her first experiments. Now she lists the files of a directory, and Bob asks for better error messages.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Experimentation 03 - Test when returning `Result<Vec<String>>`


**Bob:** This is pretty cool for a young Padawan. Last but not least I would like you to use your template and write an application that print the names of the files in a directory. Easy? No?

**Alice:** Same test. Just to make sure... From the point of view of `main()` is it what you expect?

```rust
// ex300.rs
pub type Error = Box<dyn std::error::Error>;
pub type Result<T> = std::result::Result<T, Error>;

fn main() -> Result<()> {
    let files = list_files(".")?;
    println!("{files:#?}");
    Ok(())
}
```

**Bob:** Yes. Now, show me the `list_files()` function please.

**Alice:** Here is what I have so far (no raw loop):

```rust
fn list_files(path: &str) -> Result<Vec<String>> {
    let files: Vec<String> = std::fs::read_dir(path)?
        .filter_map(|re| re.ok())
        .filter(|e| e.file_type().map(|ft| ft.is_file()).unwrap_or(false))
        .filter_map(|e| e.file_name().into_string().ok())
        .collect();
    Ok(files)
}
```
* I looked around in the documentation and on the web how to list files in a directory with Rust.
* Then I met [`read_dir()`](https://doc.rust-lang.org/std/fs/fn.read_dir.html){:target="_blank"} which returns an `io::Result<ReadDir>`
* When OK it can be used as an iterator over the entries within the directory (there is an `impl Iterator for ReadDir`)
* If it is an iterator I can daisy chain multiple filters and keep the files of interest
* `.filter_map()`, `.filter()` and `.collect()` operate on an `Iterator<Item = DirEntry>` once the `Result` has been unwrapped by `?` right after `read_dir()`
* These iterator [methods]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) do not return a `Result`. They cannot fail in a way that would require error propagation.
* They simply transform the data from one form to another
* This is why there is no `?` at the end of the steps
    * the first `.filter_map()` silently drops entries that errored
    * the second `.filter()` ask the filesystem whether the entry is a file. If that check errors because it is a directory, it is treated as false and not kept in the list of files.
    * the last `filter_map()` only keeps filenames that are valid UTF-8 while the others are dropped
* The last step is `.collect()` which creates a vector with the filtered filenames
* Finally the function returns the vector to `main()` with `Ok(files)`






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Experimentation 04 - Return a custom error message

**Bob:** Did you notice how your template worked fine in 3 different experiments? I guess we can **keep it in our toolbox**.

Now in the last sample code, rather than panicking on error after the call to `read_dir()`, could you avoid the `?` and return a custom message to `main()` explaining what's happen?

**Alice:** Ok... I start by removing the `?` then... I don't know!

**Bob:** Do you remember the section "`Option<T>` vs. `Result<T, E>`: Choosing the Right Type" in [Episode 04]({%link docs/06_programmation/rust/016_errors/errors_04.md%})? We were discussing about the `Option<T>` and the fact we were loosing the reason why the failure happened. I told you we can return an `Option<T>` but log the reason of failure. To do so I used `.map_err()`. Do you remember? Review `ex16.rs` then come back here.

**Alice:** I get it. Here is my new version of the code

```rust
// ex301.rs
pub type Error = Box<dyn std::error::Error>;
pub type Result<T> = std::result::Result<T, Error>;

fn main() -> Result<()> {
    let files = list_files("")?;
    println!("{files:#?}");
    Ok(())
}

fn list_files(path: &str) -> Result<Vec<String>> {
    let files: Vec<String> = std::fs::read_dir(path) // no `?` here
        .map_err(|_| "❗Error while reading dir.")? // but `?` is here. On error, return a static string
        .filter_map(|re| re.ok())
        .filter(|e| e.file_type().map(|ft| ft.is_file()).unwrap_or(false))
        .filter_map(|e| e.file_name().into_string().ok())
        .collect();
    Ok(files)
}
```

* You are right. The key is to remember `.map_err()` and how it works. Let me rephrase my understanding... At the exit of `read_dir()`
    * If the `Result` is an `Ok(value)`, `.map_err()` does nothing. The `?` operator evaluates to `value` and the execution continues
    * If the `Result` is `Err(e)`, `.map_err()` applies the closure to `e` and returns `Err(closure(e))`
        * Here the closure ignores the actual `io::Error` (`|_|` discards it) and replaces it with a static string slice `"Error while reading dir."`
        * The `?` operator immediately returns that error from the current function.




Now, let me repeat the details of the operations. Just to make sure...

* The return type of the `list_files()` function is `Result<Vec<String>, Box<dyn std::error::Error>>`
* So when the `Err(&str)` need to be bubbled up, Rust needs to find a way to transform the `&str` into a `Box<dyn std::error::Error>`
* The promotion from `&str` to `Box<dyn std::error::Error>` is possible because std lib includes `impl<'a> From<&str> for Box<dyn Error + 'a>`. I took the time to [read this page](https://doc.rust-lang.org/stable/std/boxed/struct.Box.html#impl-From%3C%26str%3E-for-Box%3Cdyn+Error%3E){:target="_blank"}.
* This explains why we can return a bare "`Error while reading dir.`" and how it gets "promoted" into a proper `Box<dyn Error>`.

{: .warning-title}
> This is key
>
The promotion from `&str` to `Box<dyn std::error::Error>` works because std lib includes an implementation of the `From` trait which does exactly that. See `impl<'a> From<&str> for Box<dyn Error + 'a>`.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Experimentation 05 - Return the reason of the error

**Bob:** I'm truly impressed. Now, even if it is a little bit overkill because we are supposed to be in an experiment, if I ask you to return *also* the reason *why* the error occurs I guess it is a matter of seconds. No?

**Alice:** You're right. Now it is much easier. Here is the new version of the code

```rust
// ex302.rs
pub type Error = Box<dyn std::error::Error>;
pub type Result<T> = std::result::Result<T, Error>;

fn main() -> Result<()> {
    let files = list_files("")?;
    println!("{files:#?}");
    Ok(())
}

fn list_files(path: &str) -> Result<Vec<String>> {
    let files: Vec<String> = std::fs::read_dir(path)
        .map_err(|why| format!("❗Error while reading dir. Reason = {why}"))?
        .filter_map(|re| re.ok())
        .filter(|e| e.file_type().map(|ft| ft.is_file()).unwrap_or(false))
        .filter_map(|e| e.file_name().into_string().ok())
        .collect();
    Ok(files)
}
```
* Above, `.map_err()` now returns a custom error as formatted `String`.
* The promotion from `String` to `Box<dyn std::error::Error>` works because std lib includes [`impl<'a> From<String> for Box<dyn Error + 'a>`](https://doc.rust-lang.org/stable/std/boxed/struct.Box.html#impl-From%3CString%3E-for-Box%3Cdyn+Error%3E){:target="_blank"}.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Experimentation 06 - Return different error messages

**Bob:** *A Padawan no more, you are. Prove a Jedi Knight you have become...* Let's go back to Experiment 03 and show me how you would return an meaningful error message if the directory is empty.

**Alice:** Here is my code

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
* This time it's easier because I remember about `.into()`
* I keep the initial code but once the `files` vector is collected, I check if it is empty.
* If it is I return an ad hoc message.
* Otherwise, as before, we reach the end of the body of `list_files()`, the `files` vector is Ok and I return `Ok(files)`

{: .warning }
> Git does not track empty folders. If you cloned the [GitHub repo](https://github.com/40tude/err_for_blog_post){:target="_blank"}, the `empty` folders used from now on (`01_experimentation/empty`, `02_production/00_project/empty`...) do not exist. Create them by hand before running the code, for example with `New-Item -ItemType Directory ./01_experimentation/empty`. Otherwise `read_dir()` fails and we get an I/O error (`The system cannot find the path specified`) instead of our message.


**Bob:** We are still in the experimentation phase where we can take the time to learn, discover, crash and repair things. Can you tell me, *in detail*, why and how the `.into()` works? Take your time, read the documentation before you answer.

**Alice:** It turned out to be a real caving expedition, and it took me more time than I had anticipated. Sorry about that.

<div align="center">
<img src="./assets/img30.webp" alt="A caver with a helmet lamp standing in a cave full of white stalactites and stalagmites" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

I focus on the lines below:

```rust
    if files.is_empty() {
        return Err("Cannot list empty folder.".into());
    }
```
The `.into()` works because std lib includes [`impl<'a> From<&str> for Box<dyn Error + 'a>`](https://doc.rust-lang.org/stable/std/boxed/struct.Box.html#impl-From%3C%26str%3E-for-Box%3Cdyn+Error%3E){:target="_blank"} and here is why:
* When I write `"Cannot list empty folder.".into();`
* It starts as a `&'static str`
* The compiler knows that the expected type is `Box<dyn Error>`
* It founds `impl<'a> From<&str> for Box<dyn Error + 'a>` in the std lib
* But in Rust if we have `From<A> to B` then we get `Into<B> for A` for free
* Here this means `Into<Box<dyn Error> for &str` exists
* Then the `static &str` is automatically converted to `Box<dyn Error>`

The story has a happy ending: they got married and lived happily ever after.


{: .warning-title}
> This is key
>
In Rust if the trait `From<A> for B` exists, then we get the trait `Into<B> for A` for free.


<div align="center">
<img src="./assets/img28.webp" alt="The prince kissing the sleeping Snow White, from Disney's Snow White and the Seven Dwarfs" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
### Summary – Experimentation
{: .no_toc }

{: .new-title }
> Summary – Experimentation
>
* `main()` return any kind of error that implements the `Error` trait
* `?` can be used in `main()`
* In our functions we return custom messages (`.into()`, `.map_err()`...)
* Let's keep this code fragment in mind:
    ```rust
    pub type Error = Box<dyn std::error::Error>;
    pub type Result<T> = std::result::Result<T, Error>;
    fn main() -> Result<()> {
        let files = list_files("")?;
        println!("{files:#?}");
        Ok(())
    }
    fn list_files(path: &str) -> Result<Vec<String>> {
        let files: Vec<String> = std::fs::read_dir(path)
            .map_err(|why| format!("❗Error while reading dir. Reason = {why}"))?
            // REST OF THE CODE ;
        if files.is_empty() {
            return Err("Cannot list empty folder.".into());
        }
        Ok(files)
    }
    ```




### Exercises – Experimentation
{: .no_toc }

1. You have this code
   ```rust
   use std::fs;

   fn main()  {
       let content = fs::read_to_string("config.txt");
       println!("{:?}", content);
   }
   ```
   Apply what we discussed in the section Experimentation and use the "template" of our toolbox.

   <details markdown="1">
   <summary>Solution</summary>

   ```rust
   // ep09_ex01_config_txt.rs
   // cargo run -p experimentation --example ep09_ex01_config_txt

   pub type Error = Box<dyn std::error::Error>;
   pub type Result<T> = std::result::Result<T, Error>;

   fn main() -> Result<()> {
       let content = std::fs::read_to_string("config.txt")?;
       println!("{content}");
       Ok(())
   }
   ```

   The two type aliases, `main()` returns `Result<()>`, and `?` replaces the `println!("{:?}", content)` of a `Result`. With a missing file:

   ```text
   Error: Os { code: 2, kind: NotFound, message: "The system cannot find the file specified." }
   ```

   The code is in [ep09_ex01_config_txt.rs](https://github.com/40tude/err_for_blog_post/blob/main/01_experimentation/examples/ep09_ex01_config_txt.rs){:target="_blank"}.

   </details>

1. **Custom messages:** Start from `ex303.rs`.
   * In `list_files()`, return an error with a custom message when the path is an empty string (`""`). Use `.into()`.
   * Then, on the `read_dir()` line, replace the bare `?` with `.map_err()` so that the message also tells which path failed (use `format!()`).
   * Run it with an empty path, an empty folder and a non-existent folder. Compare the 3 messages.

   <details markdown="1">
   <summary>Solution</summary>

   ```rust
   // ep09_ex02_custom_messages.rs
   // cargo run -p experimentation --example ep09_ex02_custom_messages

   pub type Error = Box<dyn std::error::Error>;
   pub type Result<T> = std::result::Result<T, Error>;

   fn main() -> Result<()> {
       for path in ["", "./01_experimentation/empty", "./non_existent_folder"] {
           match list_files(path) {
               Ok(files) => println!("{files:#?}"),
               Err(e) => println!("Error: {e}"),
           }
       }
       Ok(())
   }

   fn list_files(path: &str) -> Result<Vec<String>> {
       if path.is_empty() {
           return Err("The path is empty.".into());
       }

       let files: Vec<String> = std::fs::read_dir(path)
           .map_err(|e| format!("Cannot read '{path}': {e}"))? // String -> Box<dyn Error> thanks to `?`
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

   ```text
   Error: The path is empty.
   Error: Cannot list empty folder.
   Error: Cannot read './non_existent_folder': The system cannot find the path specified. (os error 3)
   ```

   `.map_err()` returns a `String`, and `?` turns it into a `Box<dyn Error>`. The code is in [ep09_ex02_custom_messages.rs](https://github.com/40tude/err_for_blog_post/blob/main/01_experimentation/examples/ep09_ex02_custom_messages.rs){:target="_blank"}.

   </details>






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

**Bob:** It's showtime! Let's transition to production.

In [Episode 10]({%link docs/06_programmation/rust/016_errors/errors_10.md%}) Alice takes her last experiment and, one step at a time, turns it into production code.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 08: An experiment template]({%link docs/06_programmation/rust/016_errors/errors_08.md%}) | [Episode 10: Modules and error.rs →]({%link docs/06_programmation/rust/016_errors/errors_10.md%}) |
