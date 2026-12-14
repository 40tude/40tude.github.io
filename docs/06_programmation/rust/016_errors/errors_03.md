---
published: true
lang: en-US
layout: default
title: Rust Error Handling, Demystified - 03
description: "Rust error handling, episode 03: propagating errors with the ? operator, and letting main() return a Result."
image: docs/06_programmation/rust/016_errors/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 323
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




## This is Episode 03
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **3 parts** and **13 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: The Fundamentals.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/016_errors/errors_00.md%}): Why Rust cares about errors, Bob and Alice, and setting up VS Code to debug.
> * [Episode 01]({%link docs/06_programmation/rust/016_errors/errors_01.md%}): First tests with `File::open()`: `match` is an expression, and how to read the docs.
> * [Episode 02]({%link docs/06_programmation/rust/016_errors/errors_02.md%}): The `Result<T, E>` type: `match`, `.unwrap()` vs `.expect()`, and fallback values.
> * [Episode 03]({%link docs/06_programmation/rust/016_errors/errors_03.md%}) **(you are here)**: Propagating errors with `?`, and `main()` returning a `Result<T, E>`.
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

* `?` = unwrap on `Ok`, early return on `Err`
* `?` only in a function returning a compatible `Result<T, E>` (or `Option<T>`). No mixing without conversion (`.ok()`, `.ok_or()`)
* `?` converts the error with the `From` trait
* `main()` can return `Result<(), Box<dyn Error>>`, so `?` works in `main()` too
* Keep in mind: `type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;`

<div align="center">
<img src="./assets/img00.webp" alt="Three people looking at a huge dark wall on which You Are Errors is written in white pixel letters" width="450"/><br/>
<span>Let's have a beginner-friendly conversation on Errors, Results, Options, and beyond.</span>
</div>




## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




In the [previous episode]({%link docs/06_programmation/rust/016_errors/errors_02.md%}) we discovered `Result<T, E>`, `match`, `.unwrap()`, `.expect()` and the fallback methods. Writing a `match` in every function quickly gets tiresome: let's meet the `?` operator.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->




## Propagating Errors with `?` Operator

**Alice:** This `match` stuff is okay, but if I have to bubble up errors from multiple functions, writing a `match` expression in each function sounds painful.

**Bob:** You’re in luck – Rust has a convenience for that: the `?` operator. It’s a little piece of [syntax]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic) that makes propagating errors much nicer.




**Alice:** I think I already saw `?` here and there in some Rust code. How does it work?

**Bob:** The `?` operator is essentially a shortcut for the kind of match-and-return-on-Err logic we’ve been writing. When we append `?` to a `Result<T, E>` (or an `Option<T>`), it will check the result:
* If it’s Ok , it *unwraps* the value inside and lets our code continue
* If it’s an Err, it **returns that error from the current function** immediately, *bubbling* it up to the caller. This means we don’t have to write the `match` ourselves, `?` does it for us.





**Alice:** So it returns early on error? Nice, that’s like exceptions but checked at compile time.

**Bob:** Right, it’s analogous to exception propagation but explicitly done via return values. Let’s refactor a source code that use `match` expressions into one using `?` operator. First copy/paste and execute (CTRL+ENTER) the code below in [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024){:target="_blank"}. It works but... Too much `match` everywhere...

```rust
use std::fs::File;
use std::io::{self, Read};

fn read_username_from_file() -> Result<String, io::Error> {
    let mut file = match File::open("username.txt") {
        Ok(file) => file,           // success, variable shadowing on file, continue
        Err(e) => return Err(e),    // early return
    };

    let mut username = String::new();

    match file.read_to_string(&mut username) {
        Ok(_) => Ok(username),      // success, returns
        Err(e) => Err(e),           // returns the error e
    }                               // no ; here
}

fn main() {
    match read_username_from_file() {
        Ok(name) => println!("Username: {name}"),
        Err(e) => eprintln!("Error reading username: {e}"),
    }
}
```
Now, modify the code above in [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024){:target="_blank"} and when it is working paste it, locally in `ex07.rs`.

```rust
// ex07.rs
use std::fs::File;
use std::io::{self, Read};

fn read_username_from_file() -> Result<String, io::Error> {
    let mut file = File::open("username.txt")?; // if Err, returns Err up
    let mut username = String::new();
    file.read_to_string(&mut username)?; // if Err, returns Err up
    Ok(username) // if we got here, all good
}

fn main() {
    // Use the function and handle any error here
    match read_username_from_file() {
        Ok(name) => println!("Username: {name}"),
        Err(e) => eprintln!("Error reading username: {e}"),
    }
}
```

While `ex07.rs` is open in VSCode:

* Set breakpoints on lines 7 and 15
* Run the code (F5)
* When the application is done, there is a file named `username.txt.bak` at the root of the directory (`00_u_are_errors/`), rename it `username.txt`.
* Restart the code (F5)
* When the application is done, open and delete the content of `username.txt`
* Run the code (F5)


<div align="center">
<img src="./assets/img19.webp" alt="DEBUG CONSOLE of ex07.exe printing Username: Zorg, then exit code 0" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


**Bob:** First thing first. Do you see the return type in the signature of `read_username_from_file()`. This confirms, and this  is a very good thing, that we can return `Result<T, E>` from our functions:
* At the end of the function, if everything went well we return `OK(username)`
* Otherwise we bubble up the errors with the help of the `?` operator. Do you see those `?` after `File::open` and `read_to_string`? If either operation fails, the function returns a `Err(io::Error)` back to the caller.


This pattern is so common that using `?` is idiomatic. It makes the code much cleaner by avoiding all the boilerplate of matching and returning errors manually.








**Alice:** That’s much shorter! And in `main()` we decided to handle the error with a `match` . Could I propagate the error from `main()` as well?

**Bob:** This is a very good point. In fact, yes we can! In "modern" Rust, the `main()` function itself can return a `Result<T, E>` (or any type that implements the [`Termination` trait](https://doc.rust-lang.org/std/process/trait.Termination.html){:target="_blank"}, like `Result<T, E>` does).

This is a feature that let us use `?` even in `main()` . For example:

```rust
// ex08.rs
use std::error::Error;
use std::fs::File;

fn main() -> Result<(), Box<dyn Error>> {
    let file = File::open("username.txt")?; // if this errors, `main()` will return Err
    println!("File opened successfully: {:?}", file);
    Ok(())
}
```

<div align="center">
<img src="./assets/img20.webp" alt="DEBUG CONSOLE of ex08.exe printing File opened successfully with the file handle, then exit code 0" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

By writing `fn main() -> Result<(), Box<dyn Error>>`, we indicate that `main()` might return an error. The `Box<dyn Error>` is a convenient way to say that the returned error could be of any type that implements the `std::error::Error` trait.

Now, using `?` in `main()` is allowed because the error can be returned from `main()`. If an error occurs, the runtime will print the error and exit with a non-zero status code. If `main()` returns `Ok(())` , the program exits normally with code `0`.

This is really nice for quick scripts – we can just propagate errors out of `main()` and let the program crash gracefully with an error message, rather than writing a lot of error handling in `main()`.





We can go one step further with the code below:

```rust
// ex09.rs
use std::fs::File;

type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>; // Type Alias

fn main() -> Result<()> {
    let file = File::open("username.txt")?;
    println!("File opened successfully: {:?}", file);
    Ok(())
}
```

It does exactly the same thing but thanks to type aliases, we lighten the signature of `main()`. Note that the line `use std::error::Error;` is no longer necessary.






**Alice:** So `?` can be used in any function that returns a `Result<T, E>` or `Option<T>` right?

**Bob:** Correct. The rule is: we can use `?` in a function if the return type of that function can absorb the error. Typically, that means if our function returns a `Result<T, E>`. We can use `?` on another `Result<T, E2>` as long as `E2` can convert into `E`. Usually they’re the same `E` or there’s an implementation of the `From` trait to convert one error into the other. Rust does this conversion automatically in many cases.

For example, below, the `main()` returns a `Result<T, Box<dyn Error>>`, but calls `parse::<i32>()`, which returns a `ParseIntError`. Rust performs the conversion automatically using `From<ParseIntError>` for `Box<dyn Error>`.

```rust
// ex10.rs
type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;

fn parse_number(s: &str) -> Result<i32> {
    // `parse::<i32>()` returns Result<i32, ParseIntError>
    // The `?` operator works here because ParseIntError implements
    // the `Error` trait, and Rust knows how to convert it into Box<dyn Error>.
    let n: i32 = s.parse()?;
    Ok(n)
}

fn main() -> Result<()> {
    let value = parse_number("123sdfsdf")?;
    println!("Parsed value: {value}");
    Ok(())
}

```

If our function returns `Option<T>` , we can use `?` on another `Option<T>`. If it’s `None`, our function returns `None` early. Play with the code below:

```rust
// ex11.rs

fn first_char_upper(s: &str) -> Option<char> {
    // `first_char_upper()` returns Option<char>
    // `chars().next()` returns Option<char>
    // => we can use `?` at the end of s.chars().next()
    // If it's None, the function returns None early
    let c = s.chars().next()?;
    Some(c.to_ascii_uppercase())
}

fn main() {
    println!("{:?}", first_char_upper("hello")); // Some('H')
    println!("{:?}", first_char_upper("")); // None
}
```

Please note that the code below would work as well.

```rust
fn first_char_upper(s: &str) -> Option<f64> {
    let c = s.chars().next()?; // c: char
    Some(42.0)
}
```

It compiles without any problems because the `?` always outputs a char but the compiler doesn't care that our function returns an `Option<f64>`. It just checks that the `?` “absorbs” the `Option<char>` by returning `None` when necessary. Then it's up to us to transform the char into whatever we want (in this case, an `f64`).


One thing to remember: **we can’t mix** return types with `?`. For example, if our function returns a `Result`, we can’t directly use `?` on an `Option<T>` without converting it (and vice versa). For example the code below does not compile:

```rust
// ex12.rs
// ! DOES NOT COMPILE

use std::fs::File;

fn bad_example() -> Option<File> {
    // `File::open` returns Result<File, io::Error>
    // But our function returns Option<File>.
    // The compiler rejects this because it cannot convert Result into Option automatically.
    let file = File::open("username.txt")?;
    Some(file)
}

fn main() {
    let f = bad_example();
    println!("{:?}", f);
}
```

See part of the message from the compiler on build:

```
error[E0277]: the `?` operator can only be used on `Option`s, not `Result`s, in a function that returns `Option`
   |
 8 | fn bad_example() -> Option<File> {
   | -------------------------------- this function returns an `Option`
...
12 |     let file = File::open("username.txt")?;
   |                                          ^ use `.ok()?` if you want to discard the `Result<Infallible, std::io::Error>` error information
```




There are helper methods like [`.ok_or()`](https://doc.rust-lang.org/std/option/enum.Option.html#method.ok_or){:target="_blank"} to turn an `Option<T>` into a `Result<T, E>` if needed. See below:

```rust
// ex13.rs
type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;

fn get_first_char(s: &str) -> Result<char> {
    // Convert Option<char> into Result<char, String>
    s.chars().next().ok_or("String was empty".into())
}

fn main() -> Result<()> {
    let c1 = get_first_char("hello")?;
    println!("First char: {c1}");

    let c2 = get_first_char("")?; // This will return Err
    println!("First char: {c2}");

    Ok(())
}
```









**Alice:** Understood. I really like how `?` reduces the clutter. It reads almost like normal linear code, but errors just get propagated automatically.

**Bob:** Exactly. It’s one of the features that make Rust’s error handling ergonomic. Just be sure that when we use `?`, we know what error type our function is returning and that it’s appropriate to let it bubble up to the caller.



### Summary – Propagating Errors with `?`
{: .no_toc }

{: .new-title }
> Summary – Propagating Errors with `?`
>
* **`?` operator:** A shorthand for propagating errors. It unwraps the `Ok()` value or returns the error to the caller if it’s an `Err()`, effectively doing the `match` + `return Err(...)` for us. This simplifies error handling in functions that just want to pass errors up the chain.
* **Usage requirements:** We can only use `?` in a function that returns a compatible type (e.g., if the function returns `Result<T, E>` or `Option<T>`). Using `?` on a `Result<T, E>` in a function returning `Result<T, E>` will propagate the error; using it in `main()` requires `main()` to return a `Result<T, E>` as well. If we try to use `?` in a function that returns `()` (unit type) or another type that can’t represent an error, the code won’t compile – the compiler will remind we to change the return type or handle the error another way.
* **Converting error types:** When using `?`, if the error type of the `Result<T, E>` you’re handling doesn’t exactly `match` our function’s error type, it will attempt to convert it via the `From` trait. This allows different error types to be mapped into one error type for our function (for example, converting a `std::io::Error` into our custom error type). If no conversion is possible, you’ll get a type mismatch compile error, which we can resolve by using methods like `.map_err()` or implementing `From` for our error.
* **`main()` can return `Result<T, E>`:** To use `?` at the top level, we can have `main()` return `Result<(), E>`. This way, any `Err` that propagates to `main()` will cause the program to exit with a non-zero status and print the error. For example, `main() -> Result<(), Box<dyn std::error::Error>>` is a common choice to allow using `?` in `main()`
* Let's keep this snippet in mind
    ```rust
    type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;
    fn main() -> Result<()> {
        // ...
        Ok(())
    }
    ```









### Exercises – Propagating Errors
{: .no_toc }

1. **Refactor with `?`:**
   * Take one of our functions from the previous exercises (for instance, a file-reading function or the number-parsing function) that handled errors with `match`.
   * Change it to return a `Result<T, E>` instead of, say, defaulting to a value, and use the `?` operator to propagate errors to the caller. For example, change a `parse_number` that returned 0 on error to instead return `Result<i32, std::num::ParseIntError>` and use `?` inside.
   * Then handle the error at the top level (maybe in `main()`) by printing an error.

   <details markdown="1">
   <summary>Solution</summary>

   We take `parse_number()` from [Episode 02]({%link docs/06_programmation/rust/016_errors/errors_02.md%}). It no longer decides what to do with a bad input (print and return `0`): it returns the error, and `main()` decides.

   ```rust
   // ep03_ex01_refactor_with_question_mark.rs
   // cargo run -p u_are_errors --example ep03_ex01_refactor_with_question_mark

   use std::num::ParseIntError;

   // Before: fn parse_number(text: &str) -> i32, which printed an error and returned 0
   fn parse_number(text: &str) -> Result<i32, ParseIntError> {
       let n = text.parse::<i32>()?; // on error, return it to the caller
       Ok(n)
   }

   fn main() {
       for text in ["42", "forty-two"] {
           // The caller decides what to do with the error
           match parse_number(text) {
               Ok(n) => println!("'{text}' -> {n}"),
               Err(e) => println!("'{text}' -> error: {e}"),
           }
       }
   }
   ```

   Here the `?` is a bit artificial (`text.parse::<i32>()` alone would do), but it shows the mechanics. The code is in [ep03_ex01_refactor_with_question_mark.rs](https://github.com/40tude/err_for_blog_post/blob/main/00_u_are_errors/examples/ep03_ex01_refactor_with_question_mark.rs){:target="_blank"}.

   </details>


2. **Chain calls with `?`:**
   * Write two short functions: `fn get_file_contents(path: &str) -> Result<String, std::io::Error>` that opens and reads a file (using `?`), and `fn count_lines(path: &str) -> Result<usize, std::io::Error>` that calls `get_file_contents` (using `?`) and then returns the number of lines in the file.
   * In `main()`, call `count_lines(somefile.txt)` and handle the error with a `match` or by returning a `Result<T, E>` from `main()` using `?`.
   * This will give us practice in propagating errors through multiple levels.

   <details markdown="1">
   <summary>Solution</summary>

   ```rust
   // ep03_ex02_count_lines.rs
   // cargo run -p u_are_errors --example ep03_ex02_count_lines

   use std::fs::File;
   use std::io::{self, Read};

   fn get_file_contents(path: &str) -> Result<String, io::Error> {
       let mut file = File::open(path)?;
       let mut contents = String::new();
       file.read_to_string(&mut contents)?;
       Ok(contents)
   }

   fn count_lines(path: &str) -> Result<usize, io::Error> {
       let contents = get_file_contents(path)?; // level 2: the error bubbles up from get_file_contents()
       Ok(contents.lines().count())
   }

   fn main() -> Result<(), io::Error> {
       let n = count_lines("Cargo.toml")?;
       println!("Cargo.toml has {n} lines");

       let n = count_lines("somefile.txt")?; // level 3: main() returns the error
       println!("somefile.txt has {n} lines"); // never printed
       Ok(())
   }
   ```

   The first call succeeds. The second one fails: the `io::Error` goes up from `File::open()` to `get_file_contents()`, then to `count_lines()`, then to `main()`, and the runtime prints it with `Debug`:

   ```text
   Error: Os { code: 2, kind: NotFound, message: "The system cannot find the file specified." }
   ```

   The code is in [ep03_ex02_count_lines.rs](https://github.com/40tude/err_for_blog_post/blob/main/00_u_are_errors/examples/ep03_ex02_count_lines.rs){:target="_blank"}.

   </details>

3. **Using ? with Option:**
   * Write a function `last_char_of_first_line(text: &str) -> Option<char>` that returns the last character of the first line of a string, or `None` if the string is empty or has no lines.
   * Hint: We can use `text.lines().next()?` to get the first line, and then `chars().last()` on that line.
   * The `?` will return early with `None` if there is no first line
   * Test it with an empty string, a single-line string, and a multi-line string.

   <details markdown="1">
   <summary>Solution</summary>

   ```rust
   // ep03_ex03_last_char.rs
   // cargo run -p u_are_errors --example ep03_ex03_last_char

   fn last_char_of_first_line(text: &str) -> Option<char> {
       let first_line = text.lines().next()?; // no first line: return None now
       first_line.chars().last() // already an Option<char>
   }

   fn main() {
       println!("{:?}", last_char_of_first_line("")); // None
       println!("{:?}", last_char_of_first_line("hello")); // Some('o')
       println!("{:?}", last_char_of_first_line("first\nsecond")); // Some('t')
   }
   ```

   On an empty string, `lines().next()` returns `None` and `?` returns `None` at once. The code is in [ep03_ex03_last_char.rs](https://github.com/40tude/err_for_blog_post/blob/main/00_u_are_errors/examples/ep03_ex03_last_char.rs){:target="_blank"}.

   </details>






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

`?` works with `Option<T>` too. In [Episode 04]({%link docs/06_programmation/rust/016_errors/errors_04.md%}) we see when an `Option<T>` is a better choice than a `Result<T, E>`.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 02: The Result type]({%link docs/06_programmation/rust/016_errors/errors_02.md%}) | [Episode 04: Option vs Result →]({%link docs/06_programmation/rust/016_errors/errors_04.md%}) |
