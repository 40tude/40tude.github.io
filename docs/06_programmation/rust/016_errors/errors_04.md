---
published: true
lang: en-US
layout: default
title: Rust Error Handling, Demystified - 04
description: "Rust error handling, episode 04: Option vs Result, how to choose the right type, and how to convert one into the other."
image: docs/06_programmation/rust/016_errors/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 324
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




## This is Episode 04
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **3 parts** and **13 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: The Fundamentals.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/016_errors/errors_00.md%}): Why Rust cares about errors, Bob and Alice, and setting up VS Code to debug.
> * [Episode 01]({%link docs/06_programmation/rust/016_errors/errors_01.md%}): First tests with `File::open()`: `match` is an expression, and how to read the docs.
> * [Episode 02]({%link docs/06_programmation/rust/016_errors/errors_02.md%}): The `Result<T, E>` type: `match`, `.unwrap()` vs `.expect()`, and fallback values.
> * [Episode 03]({%link docs/06_programmation/rust/016_errors/errors_03.md%}): Propagating errors with `?`, and `main()` returning a `Result<T, E>`.
> * [Episode 04]({%link docs/06_programmation/rust/016_errors/errors_04.md%}) **(you are here)**: `Option<T>` vs `Result<T, E>`: choosing the right type.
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

* `Option<T>`: absence of a value, a normal case, no reason given
* `Result<T, E>`: a failure, with its reason in `E`
* Key question: is the absence of a value an error or an expected case?
* The return type is a message to the other developers
* `.ok()` turns a `Result<T, E>` into an `Option<T>` and drops the error. `.map_err()` lets us log it first

<div align="center">
<img src="./assets/img00.webp" alt="Three people looking at a huge dark wall on which You Are Errors is written in white pixel letters" width="450"/><br/>
<span>Let's have a beginner-friendly conversation on Errors, Results, Options, and beyond.</span>
</div>




## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




In the [previous episode]({%link docs/06_programmation/rust/016_errors/errors_03.md%}) we propagated errors with `?`, even from `main()`. We also saw that `?` works with `Option<T>`. So when should a function return an `Option<T>` rather than a `Result<T, E>`?






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## `Option<T>` vs. `Result<T, E>`: Choosing the Right Type



**Alice:** OK... I think I get `Result<T, E>`. But what about [`Option<T>`](https://doc.rust-lang.org/std/option/enum.Option.html){:target="_blank"}? I’ve seen that too. Is `Option<T>` also for error handling?

**Bob:** [`Option<T>`](https://doc.rust-lang.org/std/option/enum.Option.html){:target="_blank"} is a sibling to `Result<T, E>` in a way. It’s an `enum` that can be `Some(T)` or `None`. It doesn’t carry an error value like `Result<T, E>` does. `None` just means **absence of a value**. We usually use `Option<T>` when an outcome isn’t an error, but just "no value found" or "not applicable". For example, a [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) that searches for a substring in a string might return an `Option<usize>` – `Some(index)` if found, or `None` if not found. Not finding the substring isn’t really an "error", it’s an expected possibility.



**Alice:** So the difference is that
* `Result<T, E>` provides the reason for the error (`E`)
* `Option<T>` gives us nothing on failure

**Bob:** In the case on `Option<T>` I would not say "on failure" because "we don't know". Again, if we need to know **why** something went wrong, we must use `Result<T, E>` because `Option::None` carries no data. If we [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) a function and get a `None`, we only know that there was no result, not why. With `Result::Err`, we usually get an error type or message explaining the issue.


Also, there’s a **[semantic]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#semantic) difference**. Other developers reading our code will usually interpret a return type of `Option<T>` as "`None` means not found or not present, which might be normal", whereas `Result<T, E>` means "`Err` means an error occurred during the operation". It’s about expectation. So, using the right return type is a form of communication.


Sometimes we even see combinations, like `Result<Option<T>, E>`. This means the operation itself can fail with an error `E`, or it can succeed and return either `Some(T)` (a value was found) or `None` (no value was found). But that’s an advanced usage.






**Alice:** Can you show me a simple comparison?

**Bob:** Sure. Let’s take a trivial scenario: safe division. Suppose we want to divide two numbers, but if the divisor is zero, that’s not a valid operation. We have two design choices: return an `Option<f64>` (where `None` means division by zero was not possible), or return a `Result<f64, String>` to explicitly signify an error. Here’s what both might look like:




```rust
// ex14.rs

// Using Option: No error message, just None if invalid
fn safe_divide_option(a: f64, b: f64) -> Option<f64> {
    if b == 0.0 {
        None // indicate failure without detail
    } else {
        Some(a / b)
    }
}

// Using Result: Provide an error message on failure
fn safe_divide_result(a: f64, b: f64) -> Result<f64, &'static str> {
    if b == 0.0 {
        Err("Division by zero") // error string explaining the issue
    } else {
        Ok(a / b)
    }
}

fn main() {
    let x = safe_divide_option(10.0, 0.0);
    let y = safe_divide_result(10.0, 0.0);
    println!("Option version: {:?}", x); // None
    println!("Result version: {:?}", y); // Err("Division by zero")
}
```


* In `safe_divide_option`, if `b` is zero we return `None`. The caller must check for `None` but doesn’t get an automatic reason. They just know it didn’t produce a result.
* In `safe_divide_result`, if `b` is zero we return an `Err` with a message (here a static `&str` slice, but it could be a more complex error type). The caller on receiving an `Err` knows it was an exceptional case and has a message to work with.

Neither approach is wrong here. It depends on how we view division by zero. If we consider it an error (I would vote for), `Result<T, E>` is suitable. If we treat it like "just no valid answer" and move on without an error context, `Option<T>` could suffice.

The key question to ask: **Is the absence of a value an error condition, or is it an expected case?** If it’s normal/expected (like searching in a map for a key that might not be there), use `Option<T>`. If it’s an error (like couldn’t parse config file), use `Result<T, E>` so we can report what went wrong.



**Alice:** Crystal clear, thanks. And I assume we can use the `?` operator with `Option<T>` similarly, as long as our function returns an `Option<T>`?

**Bob:** Yes, and we already touched on that (see `ex11.rs`). If we use `?` on an `Option<T>` and it’s `None`, it will return `None` from our function early. It’s handy when chaining multiple things that might produce no value.

But remember, we can’t mix `Result<T, E>` and `Option<T>` with `?` without converting. For example, if we have a `Result<T, E>` and we want to use `?` in a function returning `Option<T>`, we would need to convert that `Result<T, E>` into an `Option<T>` (perhaps by ignoring the error or converting error to `None`). Usually, though, we keep to one or the other in a given function.


You can review `ex13.rs` in [Episode 03]({%link docs/06_programmation/rust/016_errors/errors_03.md%}) where we converted `Option<char>` into `Result<char, String>` but here is an additional sample code where the function returns an `Option<T>` to `main()`:

```rust
// ex15.rs

use std::fs::File;
use std::io::Read;

fn read_file_to_string_as_option(path: &str) -> Option<String> {
    let mut file = File::open(path).ok()?;
    let mut buf = String::new();
    file.read_to_string(&mut buf).ok()?;
    Some(buf)
}

fn main() {
    let existing = "Cargo.toml";
    let missing = "_definitely_missing_.txt";

    println!("--- read_file_to_string_as_option ---");
    match read_file_to_string_as_option(existing) {
        Some(s) => println!("OK: read {} bytes from {existing}", s.len()),
        None => println!("None: could not read {existing}"),
    }
    match read_file_to_string_as_option(missing) {
        Some(s) => println!("OK: read {} bytes from {missing}", s.len()),
        None => println!("None: could not read {missing}"),
    }
}
```


Here is what you should see in the terminal

```
OK: read 167 bytes from Cargo.toml
None: could not read _definitely_missing_.txt
```

* `read_file_to_string_as_option()` read the whole file if possible, otherwise it returns `None`.
* We decided (don't ask me why) to "intentionally" ignore the error details by converting `Result<T, E>` to `Option<T>` with `.ok()`, so that the `?` operator can be used in the function. Double check:
    * `open()` returns `Result<File, io::Error>`. We convert it to `Option<File>` with `.ok()`, then `?` works with `Option`
    * Same strategy with `read_to_string()` which returns `Result<usize, io::Error>`



**Alice:** I don't get the point, we're losing sight of why the failure is happening!

**Bob:** You are right. We may be asked to design an API acting that way (drop the error and return `None` on failure). It is a choice. Now, if it is really a concern we can add some **observability**. We keep the `Option<T>` API for the caller (so failures collapse to `None`), but we emit/log diagnostics so that the failures are not invisible. See below an example:

```rust
// ex16.rs
use std::fs::File;
use std::io::Read;

fn read_with_logging(path: &str) -> Option<String> {
    let mut file = File::open(path)
        .map_err(|e| {
            eprintln!("[read_with_logging] open error: {e}");
            e
        })
        .ok()?; // Result<File, io::Error> -> Option<File>

    let mut buf = String::new();
    file.read_to_string(&mut buf)
        .map_err(|e| {
            eprintln!("[read_with_logging] read error: {e}");
            e
        })
        .ok()?; // Result<usize, io::Error> -> Option<usize>

    Some(buf)
}

fn main() {
    let existing = "Cargo.toml";
    let missing = "_definitely_missing_.txt";

    match read_with_logging(existing) {
        Some(s) => println!("OK: read {} bytes from {existing}", s.len()),
        None => println!("None: could not read {existing}"),
    }
    match read_with_logging(missing) {
        Some(s) => println!("OK: read {} bytes from {missing}", s.len()),
        None => println!("None: could not read {missing}"),
    }
}
```

You should read the following in the terminal:

```
OK: read 167 bytes from Cargo.toml
[read_with_logging] open error: Le fichier spécifié est introuvable. (os error 2)
None: could not read _definitely_missing_.txt
```

* With `existing` file, everything works smoothly. At the end, in `main()` we print the number of bytes in the file. Nothing is logged because there is no error.
* With `missing`, `read_with_logging()` log a message then returns immediately. Note how [`.map_err()`](https://doc.rust-lang.org/std/result/enum.Result.html#method.map_err){:target="_blank"} is used on a `Result<T, E>` and how the calls `read_to_string().map_err().ok()` are daisy chained.

{: .note-title }
> Side Note
>
> Do not start grumbling... We will discuss `.map_err()` in detail in the Custom Error Types section, in [Episode 06]({%link docs/06_programmation/rust/016_errors/errors_06.md%}). For now keep in mind that on error, `.map_err()` we log an explanation and propagate (not early return) the error (`e`) to `.ok()?`.



### Summary – `Option<T>` vs `Result<T, E>`
{: .no_toc }

{: .new-title }
> Summary – `Option<T>` vs `Result<T, E>`
>
* **Use `Option<T>` for expected no value scenarios:** If not finding or not having a value is a normal possibility (not an error), `Option<T>` **communicates** that clearly. `None` carries no error info – it just means no result.
* **Use `Result<T, E>` for error scenarios:** If an operation can fail in a way that is considered an error (and especially if we need to know *why* it failed), use `Result<T, E>` so we can provide an error message or error type. `Err(E)` can hold information about what went wrong.
* **Semantic clarity:** Other developers will interpret `Option<T>` and `Result<T, E>` in our APIs as triggers.
    * `Option<T>` implies the caller should expect the nothing case and it’s not an exceptional error
    * `Result<T, E>` implies the caller should expect the possibility of an error condition that should be handled or propagated.
Examples:
* A lookup in a map (key might be missing) -> return `Option<T>` (absence is normal if key not present)
* Parsing input (could fail due to external conditions or bad format) -> return `Result<T, E>` with an error explaining the failure
* **Failure is not an option:** It's must be clear in your mind when choosing between `Option<T>` vs `Result<T, E>`




<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/Tid44iy6Rjs?si=eJfnsc8fjGXTqwhq" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/Tid44iy6Rjs"
    title="Apollo 13 (1995) - Failure Is Not an Option Scene (6/11) | Movieclips"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">Apollo 13 (1995) - Failure Is Not an Option Scene (6/11) | Movieclips</figcaption>
</figure>

* **`?` works with both:** We can propagate `None` early from a function returning `Option<T>` using `?` just like we can propagate errors from `Result<T, E>` with `?`. Just ensure the function’s return type matches (`Option<T>` with `Option<T>`, `Result<T, E>` with `Result<T, E>`).




### Exercises – Option<T> vs `Result<T, E>`
{: .no_toc }

1. Can you find `Option<T>` in the std lib documentation?

   <details markdown="1">
   <summary>Solution</summary>

   `Option<T>` is an enum of the `std::option` module: [std::option::Option](https://doc.rust-lang.org/std/option/enum.Option.html){:target="_blank"}. It has two variants, `None` and `Some(T)`. Among its methods we find `ok_or()`, which turns an `Option<T>` into a `Result<T, E>`.

   </details>

1. **Design Decisions:** For each of the following scenarios, decide whether `Option<T>` or `Result<T, E>` is more appropriate as a return type and briefly explain why:
   * A function `find_user(username: &str) -> ???` that searches a database for a user and either returns a User object or indicates the user was not found.
   * A function `read_config(path: &str) -> ???` that reads a configuration file and returns a configuration object. (What if the file is missing or has invalid contents?)
   * A function `index_of(text: &str, ch: char) -> ???` that returns the index of a character in a string, or something if the char isn’t present.

   <details markdown="1">
   <summary>Solution</summary>

   * `find_user(username: &str) -> Option<User>`: not finding a user is a normal answer, not a failure. If the database itself can fail (connection lost...), we combine both: `Result<Option<User>, DbError>`.
   * `read_config(path: &str) -> Result<Config, ConfigError>`: a missing file or an invalid content is a failure, and the caller wants to know which one.
   * `index_of(text: &str, ch: char) -> Option<usize>`: the character is there or not, there is nothing more to say. By the way, this is what `str::find()` returns.

   </details>

1. **Converting `Option<T>` to `Result<T,E>`:** Write a function `get_env_var(name: &str) -> Result<String, String>` that tries to read an environment variable and returns an error message if it’s not set.
   * `std::env::var(name)` actually returns a `Result`, but pretend it gave us an `Option<String>`
   * How would we convert that `Option<T>` to a `Result<T, E>`?
   * We can use `.ok_or(error message)` on the `Option<T>` to turn a `None` into an `Err`

   <details markdown="1">
   <summary>Solution</summary>

   ```rust
   // ep04_ex03_get_env_var.rs
   // cargo run -p u_are_errors --example ep04_ex03_get_env_var

   fn get_env_var(name: &str) -> Result<String, String> {
       let value: Option<String> = std::env::var(name).ok(); // pretend std::env::var() gives an Option
       value.ok_or(format!("Environment variable {name} is not set")) // None becomes Err(message)
   }

   fn main() {
       match get_env_var("PATH") {
           Ok(value) => println!("PATH is set ({} characters)", value.len()),
           Err(e) => println!("{e}"),
       }
       match get_env_var("SURELY_NOT_SET_42") {
           Ok(value) => println!("SURELY_NOT_SET_42 = {value}"),
           Err(e) => println!("{e}"),
       }
   }
   ```

   Note that `.ok_or()` builds its argument even when the `Option` is `Some`. With an expensive argument such as `format!()`, `.ok_or_else(|| format!(...))` builds it only when needed. The code is in [ep04_ex03_get_env_var.rs](https://github.com/40tude/err_for_blog_post/blob/main/00_u_are_errors/examples/ep04_ex03_get_env_var.rs){:target="_blank"}.

   </details>

1. **Mixing `Option<T>` and `Result<T,E>`:** Sometimes we have to deal with both. Imagine a function that tries to get a configuration value from either an environment variable or a config file: `fn get_config_value(key: &str) -> Result<Option<String>, ConfigError>`. This returns `Ok(Some(val))` if found, `Ok(None)` if not found in either place, or `Err(e)` if an error occurred (like file read error).
   * Outline how we would implement this: we might first try env var (which gives `Option`), then file (`Result`), and combine them
   * Don’t worry about full code. Focus on how you’d handle the types
   * This is to think about how to combine `Option<T>` and `Result` logically

   <details markdown="1">
   <summary>Solution</summary>

   The outline:

   * First, the environment variable. Its absence is normal: an `Option`. If it is `Some`, we return `Ok(Some(value))`.
   * Then, the file. Reading it can fail: a `Result`. A missing file only means "not found here" (`Ok(None)`), any other I/O error goes back to the caller (`Err`).
   * Finally, the key in the file: an `Option` again, wrapped in `Ok()`.

   Even if full code is not required, here is one:

   ```rust
   // ep04_ex04_config_value.rs
   // cargo run -p u_are_errors --example ep04_ex04_config_value

   use std::fs;
   use std::io::{self, ErrorKind};

   #[derive(Debug)]
   enum ConfigError {
       Io(io::Error),
   }

   impl std::fmt::Display for ConfigError {
       fn fmt(&self, f: &mut std::fmt::Formatter) -> std::fmt::Result {
           match self {
               ConfigError::Io(e) => write!(f, "cannot read the config file: {e}"),
           }
       }
   }

   impl std::error::Error for ConfigError {}

   fn get_config_value(key: &str) -> Result<Option<String>, ConfigError> {
       // 1. Environment variable: absence is normal, so an Option is enough
       if let Some(value) = std::env::var(key).ok() {
           return Ok(Some(value));
       }

       // 2. Config file: reading it can fail, so a Result
       //    A missing file only means "not found here", a real I/O error is an Err
       let content = match fs::read_to_string("00_u_are_errors/app.conf") {
           Ok(content) => content,
           Err(e) if e.kind() == ErrorKind::NotFound => return Ok(None),
           Err(e) => return Err(ConfigError::Io(e)),
       };

       // 3. Look for a "key = value" line: an Option again, wrapped in Ok
       let value = content
           .lines()
           .filter_map(|line| line.split_once('='))
           .find(|(k, _)| k.trim() == key)
           .map(|(_, v)| v.trim().to_string());
       Ok(value)
   }

   fn main() {
       println!("{:?}", get_config_value("PATH").map(|v| v.is_some())); // Ok(true): from the environment
       println!("{:?}", get_config_value("port")); // Ok(None) as long as app.conf does not exist
   }
   ```

   The code is in [ep04_ex04_config_value.rs](https://github.com/40tude/err_for_blog_post/blob/main/00_u_are_errors/examples/ep04_ex04_config_value.rs){:target="_blank"}.

   </details>






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

So far we talked about situations we can recover from. In [Episode 05]({%link docs/06_programmation/rust/016_errors/errors_05.md%}) we talk about the others, and about `panic!()`.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 03: The ? operator]({%link docs/06_programmation/rust/016_errors/errors_03.md%}) | [Episode 05: To panic or not →]({%link docs/06_programmation/rust/016_errors/errors_05.md%}) |
