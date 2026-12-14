---
published: true
lang: en-US
layout: default
title: Rust Error Handling, Demystified - 02
description: "Rust error handling, episode 02: the Result type for recoverable errors, match, unwrap vs expect, and fallback values."
image: docs/06_programmation/rust/016_errors/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 322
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




## This is Episode 02
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **3 parts** and **13 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: The Fundamentals.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/016_errors/errors_00.md%}): Why Rust cares about errors, Bob and Alice, and setting up VS Code to debug.
> * [Episode 01]({%link docs/06_programmation/rust/016_errors/errors_01.md%}): First tests with `File::open()`: `match` is an expression, and how to read the docs.
> * [Episode 02]({%link docs/06_programmation/rust/016_errors/errors_02.md%}) **(you are here)**: The `Result<T, E>` type: `match`, `.unwrap()` vs `.expect()`, and fallback values.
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

* `Result<T, E>` is an enum: `Ok(T)` or `Err(E)`
* `match` forces us to handle both cases
* `.unwrap()` = the value or a panic. Prefer `.expect("meaningful message")`
* No panic: `.unwrap_or_default()`, `.unwrap_or_else(|| ...)`
* Inspect the error with `error.kind()` (e.g. `ErrorKind::NotFound`) to recover differently

<div align="center">
<img src="./assets/img00.webp" alt="Three people looking at a huge dark wall on which You Are Errors is written in white pixel letters" width="450"/><br/>
<span>Let's have a beginner-friendly conversation on Errors, Results, Options, and beyond.</span>
</div>




## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




In the [previous episode]({%link docs/06_programmation/rust/016_errors/errors_01.md%}) we opened a file, saw that `File::open()` returns a `Result<T, E>`, and wrote a first `match`. Now Alice wants to know what a `Result<T, E>` really is and how to use it.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## The `Result<T, E>` Type: Handling Recoverable Errors



**Alice:** So, `Result<T, E>`... What exactly is it?

**Bob:**  [`Result<T, E>`](https://doc.rust-lang.org/std/result/enum.Result.html){:target="_blank"} is an `enum` (like a tagged union) defined roughly like this:

```rust
enum Result<T, E> {
    Ok(T),  // success, holding a value of type `T`
    Err(E), // failure, holding an error value of type `E`
}
```

It’s a generic `enum` with two variants:
* `Ok(T)` means the operation succeeded and yielded a value of type `T`
* `Err(E)` means it failed, yielding an error of type `E` describing what went wrong

For example, when we try to open a file, the success type `T` is a file handle ( `std::fs::File` ), and the error type `E` is `std::io::Error`.

<div align="center">
<img src="./assets/img23.webp" alt="The Rust logo next to Result with a green check mark and a red cross as its two type parameters" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>



**Alice:** How do I use it? Let’s say I [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) a [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) that returns a `Result`. What do I do with that?

**Bob:** We have to check which variant it is. Typically, we use a `match` [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions) or one of many helper [methods]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure). Let’s do a simple example. Suppose we try to parse an integer from a string – this can fail if the string isn’t a number. Copy/paste/try this code in [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024){:target="_blank"}:


```rust
fn main() {
    let text = "42";
    let number_result = text.parse::<i32>();  // parse() returns Result<i32, ParseIntError>

    match number_result {
        Ok(n) => println!("The number is {n}"),              // If parsing succeeds, use the number.
        Err(e) => println!("Could not parse number: {e}"),   // If it fails, handle the error.
    }
}
```

In this code, `text.parse::<i32>()` will return an `Ok(42)` if the string is a valid integer, or an `Err(e)` if it isn’t (for example, if `text = "hello"` ). We then `match` (destructure) on the `number_result`:
* in the `Ok` arm, we get the parsed `i32` number `n` and print it
* in the `Err` arm, we get an error `e` (of type `std::num::ParseIntError` in this case) and print an error message.

This way we’ve handled both outcomes explicitly. Using `match` is the standard way to handle a `Result<T, E>` because it forces us to consider both success and error cases.






**Alice:** Cool, but matching on every `Result<T, E>` is verbose. No?

**Bob:** True and this is why Rust provides utility methods on `Result<T, E>` to make life easier. For example, if we just want to crash on error (perhaps in an experimentation), we can use `.unwrap()` or `.expect(...)`. These will check the `Result<T, E>` for us:

* [`.unwrap()`](https://doc.rust-lang.org/std/result/enum.Result.html#method.unwrap){:target="_blank"} returns the success value if it’s `Ok`, but if it’s an `Err`, it will `panic!()` right there.
* [`.expect(msg)`](https://doc.rust-lang.org/std/result/enum.Result.html#method.expect){:target="_blank"} does the same but lets us provide a custom panic error message.




**Alice:** So `.unwrap()` is basically a shortcut for "give me the value or panic"?

**Bob:** Exactly. For example copy/paste/try this code in [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024){:target="_blank"}:

```rust
fn main() {
    let text = "not a number";
    // This will panic because the string can't be parsed as i32
    let number = text.parse::<i32>().unwrap();
}
```

If we run this, it will panic with a message like: `thread 'main' panicked at src/main.rs:4:38: called 'Result::unwrap()' on an 'Err' value: ParseIntError { kind: InvalidDigit }`

Because "not a number" can’t be parsed, parse returns an `Err`, and `.unwrap()` triggers a `panic!()`.

By contrast, `if text = "42"`, `.unwrap()` would succeed and give us the `i32` value 42 without any panic.



**Alice:** Got it. And `.expect()` is similar but with my own message?

**Bob:** Right. We might do:

```rust
let number = text.parse::<i32>().expect("Expected a number in the string");
```

If it fails, we would get a `panic!()` with our message: `'Expected a number in the string: ParseIntError { ... }'`. Using `.expect()` with a clear message is considered better style code compared to `.unwrap()`, because if a panic happens, the message helps us track down the source and reason.

In fact, developers should prefer `.expect()` over `.unwrap()` so that there's more context in case of a crash.




**Alice:** So I should avoid `.unwrap()` and use `expect()` with a good message if I must panic on an error?

**Bob:** Yes, that’s a good rule of thumb. Even better, where possible, handle the error gracefully instead of panicking. `.unwrap()`/`.expect()` should be used sparingly – basically in scenarios where we are very sure `Err` won’t happen or in code snippet, sample code for brevity.

One more thing: `Result<T, E>` has other handy methods:
* [`.unwrap_or_default()`](https://doc.rust-lang.org/std/result/enum.Result.html#method.unwrap_or_default){:target="_blank"} will `.unwrap()` the value or give a default if it's an error (no panic).
* [`.unwrap_or_else(f)`](https://doc.rust-lang.org/std/result/enum.Result.html#method.unwrap_or_else){:target="_blank"} where we can run a [closure](https://doc.rust-lang.org/book/ch13-01-closures.html){:target="_blank"} to generate a fallback value or do some other handling for the error.


To show how to use `.unwrap_or_default()`, here below is a code you can copy/paste in [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024){:target="_blank"}. Note that the default is the default of the current data type (0 for `i32`, "" for a `String`...)

```rust
fn main() {
    // Option<i32>
    let some_number: Option<i32> = Some(42);
    let none_number: Option<i32> = None;

    // unwrap_or_default() gives the value if Some, or the default (0 for i32) if None
    println!("Some(42).unwrap_or_default() = {}", some_number.unwrap_or_default());
    println!("None::<i32>.unwrap_or_default() = {}", none_number.unwrap_or_default());

    // Option<String>
    let some_text: Option<String> = Some("Hello".to_string());
    let none_text: Option<String> = None;

    // Default for String is empty string ""
    println!("Some(\"Hello\").unwrap_or_default() = '{}'", some_text.unwrap_or_default());
    println!("None::<String>.unwrap_or_default() = '{}'", none_text.unwrap_or_default());
}

```

The code below shows how to use `.unwrap_or_else(f)`. The tricky part might be the source code layout

```rust
// ex06.rs
fn main() {
    let some_number: Option<i32> = Some(42);
    let none_number: Option<i32> = None;

    // unwrap_or_else takes a closure that computes a fallback value
    println!(
        "Some(42).unwrap_or_else(...) = {}",
        some_number.unwrap_or_else(|| {
            println!("Closure not called, since we had Some");
            0
        })
    );

    println!(
        "None::<i32>.unwrap_or_else(...) = {}",
        none_number.unwrap_or_else(|| {
            println!("Closure called, computing fallback value...");
            100
        })
    );
}
```

With this code it might be a good idea to open `ex06.rs` in the editor, set a breakpoint on line 5, press F5, click on the `DEBUG CONSOLE` tab when the execution is paused and then to press F10 to step over line by line.

<div align="center">
<img src="./assets/img18.webp" alt="ex06.rs comparing unwrap_or_else on Some(42) and None, the debugger stopped on line 18, console shows Some(42) gives 42" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>






**Alice:** Earlier, we mentioned opening files... Is that similar with `Result<T, E>` ?

**Bob:** Yes. Opening a file is a classic example of a function returning `Result`. Let’s look the code below in [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024){:target="_blank"}:

```rust
use std::fs::File;
use std::io::ErrorKind;

fn main() {
    let file_path = "hello.txt";
    let result = File::open(file_path);  // Result<File, std::io::Error>

    let file = match result{
        Ok(file_handle) => file_handle,
        Err(error) => {
            if error.kind() == ErrorKind::NotFound {
                // If file not found, try to create it
                File::create(file_path).expect("Failed to create file")
            } else {
                // For other errors (e.g., permission denied), panic
                panic!("Problem opening the file: {:?}", error);
            }
        }
    };
    println!("File opened: {:?}", file);
}
```

Here, `File::open` returns a `Result<File, Error>` – it could be `Ok(file_handle)` if the file exists and was opened, or `Err(error)` if something went wrong (file missing, no permission, etc.).

We then `match` on it:
* If the error kind is `NotFound` , we attempt to create the file (which itself could error, so we use `.expect()` to crash if even creation fails).
* For any other kind of error, we just panic immediately.

This way, we handle the "file not found" case by recovering (creating a new file) and let other errors bubble up as a `panic!()`. This example shows how we might handle different error scenarios differently by inspecting the error (here using `error.kind()`).





**Alice:** I see. We could also handle it differently, like notify the user or retry, depending on the context.

**Bob:** Exactly. The point is that with `Result<T, E>`, we **decide** how to handle it. We could propagate it up, log it, ignore it (not recommended without justification), or crash. But **we have to choose**. That’s the strength of the design: we won’t accidentally ignore an error.




### Summary – The `Result<T, E>` Type Basics
{: .no_toc }

{: .new-title }
> Summary – The `Result<T, E>` Type Basics
>
* **`Result<T, E>` is an enum:** with variants `Ok(T)` (success) and `Err(E)` (error).
* **Handle with `match` or methods:**
    * `match`
        * Using `match` on a `Result<T, E>` forces explicit handling of success and error.
        * `match` **[destructures](https://doc.rust-lang.org/book/ch19-03-pattern-syntax.html?highlight=destructure#destructuring-to-break-apart-values){:target="_blank"}** the `Result<T, E>`
        * Inside an `Ok(file)` match arm, the name `file` is a **pattern variable** that temporarily binds the `File` object contained in the `Ok()` variant of the enum `Result<T, E>`.
    * Methods
        * Use `.unwrap()`/`.expect()` to get the value or `panic!()` on error.
        * Use `.unwrap_or_default()`/`.unwrap_or_else(func)` to provide fallbacks instead of panicking.
* **Prefer `.expect()`:** If we choose to `panic!()` on an error, prefer `.expect("custom message")` over plain `.unwrap()`. It gives a clearer error message for debugging when the unexpected happens.






### Exercises – `Result<T, E>` Basics
{: .no_toc }

1. Can you find `Result<T, E>` in std documentation?

   <details markdown="1">
   <summary>Solution</summary>

   `Result<T, E>` is an enum of the `std::result` module: [std::result::Result](https://doc.rust-lang.org/std/result/enum.Result.html){:target="_blank"}. It has two variants, `Ok(T)` and `Err(E)`. The page also lists the methods we meet in this series: `is_ok()`, `unwrap()`, `expect()`, `map_err()`, `ok()`...

   </details>

1. **Match Practice:** Write a function `parse_number(text: &str) -> i32` that tries to convert a string to an integer. Use `match` on `text.parse::<i32>()` (which gives a `Result<i32,std::num::ParseIntError>`) and return the number if successful, or print an error and return `0` if not. Test it with both a numeric string and a non-numeric string.

   <details markdown="1">
   <summary>Solution</summary>

   ```rust
   // ep02_ex02_parse_number.rs
   // cargo run -p u_are_errors --example ep02_ex02_parse_number

   fn parse_number(text: &str) -> i32 {
       match text.parse::<i32>() {
           Ok(n) => n,
           Err(e) => {
               println!("Could not parse '{text}': {e}");
               0
           }
       }
   }

   fn main() {
       println!("{}", parse_number("42")); // 42
       println!("{}", parse_number("forty-two")); // message, then 0
   }
   ```

   With `forty-two`, `parse()` returns an `Err(ParseIntError)`: we print the error and return `0`. The code is in [ep02_ex02_parse_number.rs](https://github.com/40tude/err_for_blog_post/blob/main/00_u_are_errors/examples/ep02_ex02_parse_number.rs){:target="_blank"}.

   </details>

1. **.unwrap() vs .expect():** Using the same `parse_number` logic, create another function `parse_number_expect(text: &str) -> i32` that does the parsing but uses `.expect()` instead of `match` to crash on error (with a custom message like `Failed to parse number`). Call this function with a bad input to see the panic message. Then replace `.expect()` with `.unwrap()` to see the default panic message. Note the difference in the panic outputs.

   <details markdown="1">
   <summary>Solution</summary>

   ```rust
   // ep02_ex03_parse_number_expect.rs
   // cargo run -p u_are_errors --example ep02_ex03_parse_number_expect

   fn parse_number_expect(text: &str) -> i32 {
       text.parse::<i32>().expect("Failed to parse number")
       // text.parse::<i32>().unwrap() // try this line instead and compare the messages
   }

   fn main() {
       println!("{}", parse_number_expect("42")); // 42
       println!("{}", parse_number_expect("forty-two")); // panics
   }
   ```

   With `.expect()`, the panic message starts with our text:

   ```text
   Failed to parse number: ParseIntError { kind: InvalidDigit }
   ```

   With `.unwrap()`, we get the default message:

   ```text
   called `Result::unwrap()` on an `Err` value: ParseIntError { kind: InvalidDigit }
   ```

   Same crash, but `.expect()` tells *why* we thought the call could not fail. The code is in [ep02_ex03_parse_number_expect.rs](https://github.com/40tude/err_for_blog_post/blob/main/00_u_are_errors/examples/ep02_ex03_parse_number_expect.rs){:target="_blank"}.

   </details>

1. **File Open Challenge:** Write a small program that attempts to open a file (e.g., `config.txt` ). If it fails because the file is missing, have the program create the file and write a default configuration to it (we can just write a simple string). If it fails for any other reason, have it print a graceful error message (instead of panicking). Use pattern matching on the `Err(e)` and `e.kind()` as shown above to distinguish the cases.

   <details markdown="1">
   <summary>Solution</summary>

   ```rust
   // ep02_ex04_config_file.rs
   // cargo run -p u_are_errors --example ep02_ex04_config_file
   // Run it twice: the first run creates the file, the second one opens it.

   use std::fs::File;
   use std::io::{ErrorKind, Write};

   fn main() {
       let path = "00_u_are_errors/config.txt";

       match File::open(path) {
           Ok(file) => println!("Config file opened: {file:?}"),
           Err(error) => {
               if error.kind() == ErrorKind::NotFound {
                   // Missing file: we recover by creating it with a default configuration
                   println!("{path} not found, creating it with a default configuration");
                   match File::create(path) {
                       Ok(mut file) => {
                           if let Err(e) = file.write_all(b"port = 8080\n") {
                               println!("Could not write the default configuration: {e}");
                           }
                       }
                       Err(e) => println!("Could not create {path}: {e}"),
                   }
               } else {
                   // Any other reason (permission denied...): a graceful message, no panic
                   println!("Could not open {path}: {error}");
               }
           }
       }
   }
   ```

   The path is relative to the root of the workspace. The first run creates the file, the second one opens it. The code is in [ep02_ex04_config_file.rs](https://github.com/40tude/err_for_blog_post/blob/main/00_u_are_errors/examples/ep02_ex04_config_file.rs){:target="_blank"}.

   </details>






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

Handling every `Result<T, E>` with a `match` gets verbose. In [Episode 03]({%link docs/06_programmation/rust/016_errors/errors_03.md%}) we meet the `?` operator and let the errors bubble up.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 01: Opening a file]({%link docs/06_programmation/rust/016_errors/errors_01.md%}) | [Episode 03: The ? operator →]({%link docs/06_programmation/rust/016_errors/errors_03.md%}) |
