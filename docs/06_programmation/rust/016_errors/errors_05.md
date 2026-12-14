---
published: true
lang: en-US
layout: default
title: Rust Error Handling, Demystified - 05
description: "Rust error handling, episode 05: when to panic!() and when to return a Result instead. End of Part 1."
image: docs/06_programmation/rust/016_errors/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 325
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




## This is Episode 05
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
> * [Episode 05]({%link docs/06_programmation/rust/016_errors/errors_05.md%}) **(you are here)**: When to `panic!()` and when not to, and the end of Part 1.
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

* `panic!()` for bugs and broken invariants in **our code**, `Result<T, E>` for expected failures
* Libraries return errors and (almost) never panic: the caller decides
* Panics are fine in tests: a failed `assert!()` or `.unwrap()` fails the test
* Many `.unwrap()` = code smell. If we panic, we panic with a helpful message
* 🟢 Part 1 ends here, with its exercises

<div align="center">
<img src="./assets/img00.webp" alt="Three people looking at a huge dark wall on which You Are Errors is written in white pixel letters" width="450"/><br/>
<span>Let's have a beginner-friendly conversation on Errors, Results, Options, and beyond.</span>
</div>




## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




In the [previous episode]({%link docs/06_programmation/rust/016_errors/errors_04.md%}) we learned to choose between `Option<T>` and `Result<T, E>`. Both are for situations we can recover from. What about the others? Time to talk about `panic!()`.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->


## To `panic!()` or Not to `panic!()`

**Alice:** Alright... Now I understand recoverable errors. But what about unrecoverable ones? When should I actually use [`panic!()`](https://doc.rust-lang.org/std/macro.panic.html){:target="_blank"} intentionally?

**Bob:** Panicking is basically saying *this is a fatal problem, abort the mission!* We should use `panic!()` for situations where continuing the program could lead to incorrect results, security vulnerabilities, or when the error is totally unexpected and we don’t have a meaningful way to handle it.

Think of it this way:
* If failure is something we *expect might happen* occasionally (like a file might not be found, user input might be bad, etc.), we should **not** panic — use `Result<T, E>` and handle it.
* If something happening indicates a bug in **our code** or an impossible situation (like *this array index should never be out of bounds, something is really wrong*), then jumping thru the window (panicking IOW) is acceptable.






**Alice:** So this happen mostly in cases of logic errors or impossible states. Right?

**Bob:** Exactly. For instance, the standard library panics if we attempt out-of-bounds array access, because that’s a bug in **our code** (we miscalculated an index) and there’s no way to recover or proceed sensibly. The program is in a bad state, so it stops. Another example: if we have a function that absolutely requires a valid, non-null pointer (say, something we built using unsafe code), we might panic if it receives a null pointer. Indeed, that situation should never occur if **our code** is correct.


Panic is also often used to indicate *programmer errors* (violating function contracts). If we document that a function must be called with, say, a positive number, we might choose to panic if someone passes a negative, because the caller violated the API contract. This is not something we want to handle at runtime; it should be fixed in the code. [The Rust Book](https://doc.rust-lang.org/book/ch09-03-to-panic-or-not-to-panic.html#guidelines-for-error-handling){:target="_blank"} discusses that: when a function’s contract is violated, a panic(with a clear message) is appropriate since it’s the **caller’s bug**, and we want them to notice and fix it.





**Alice:** And in testing, panics are fine because a failed `assert!()` or `.unwrap()` will just fail the test, right?

**Bob:** Yes, exactly. In tests, we often use panics (e.g., `assert!()` macros or `.unwrap()`) to immediately fail a test when an [invariant]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#invariant) isn’t met. That’s a valid use of panic. We *want* to stop if something unexpected happens in a test.

Also, small quick-and-dirty code snippets might sprinkle `.unwrap()` for brevity if you’re OK with them crashing on error. But in a robust application or library, you’d use panic very sparingly.

There’s also the consideration of library vs binary (application) code.
* If you’re writing a library, we should almost never panic on a recoverable error. Indeed, that takes the decision away from the library user (the programmer using our library, the consumer). Instead, return a `Result<T, E>` and let them decide. We only panic in a library if it’s a severe **internal** invariant violation or we literally can’t do anything (and ideally, document that it might panic in that case).
* In application (binary) code, we control the whole program. We might choose to `panic!()` on certain errors if it simplifies things. Even then we should `panic!()` only when it’s truly unrecoverable or we are OK with the program terminating.




**Alice:** What about using a lot of `.unwrap()` in my code? Is that considered bad?

**Bob:** Frequent use of `.unwrap()` is usually a code smell (except in code examples or tests). Each `.unwrap()` is a potential `panic!()` point. It’s fine if we are 100% sure it can’t fail (like we just checked a condition that guarantees it, or it’s in a context where a crash is acceptable). But if an error is possible and we `.unwrap()`, we are basically ignoring the error and we crash instead of handling it. Often it’s better to handle the error or to propagate it. If we find ourselves writing many `.unwrap()`s, we should think about using `?` to propagate or handle errors more gracefully.






To sum up:
* Use `panic!()` (or `.unwrap()`, etc.) for **bugs** and **unexpected** **conditions**. Things that should never happen if **our code** is correct.
* Use `Result<T, E>` for errors that we *expect could happen* in normal usage (and thus might want to recover from).








**Alice:** That’s clear. The Rust Book even has a section title "To panic! or Not to panic!" I think.

**Bob:** Yes, and the summary is pretty much what we discussed. One line [from it](https://doc.rust-lang.org/book/ch09-03-to-panic-or-not-to-panic.html){:target="_blank"}: *"when failure is expected, it’s more appropriate to return a `Result<T, E>` than to make a `panic!()` call"*. Only `panic!()` when failure indicates a bug or something so bad that there’s no point in continuing.


One more tip: if we do `panic!()`, let's do it with a helpful message. For example, if a function shouldn’t get a negative number, let's code:

```rust
panic!("Negative value provided: {}", value);
```

This beats a cryptic panic or (worse) a silent misbehavior. It makes debugging easier by clearly pointing out what went wrong.

And of course, remember that panicking will [unwind the stack](https://doc.rust-lang.org/nomicon/unwinding.html){:target="_blank"} by default, which cleans up but takes some overhead. In performance-critical or embedded scenarios, sometimes Rust programs are configured to abort immediately on panic!() (no unwind). Remember what we said [earlier]({%link docs/06_programmation/rust/016_errors/errors_00.md%}#introduction-why-rust-cares-about-errors). If needed, in `Cargo.toml` add the following section:

```toml
[profile.release]
panic = "abort"
```

But that’s an advanced detail. The key point is: `panic!()` = crash. Use with care.





### Summary – Using (or Avoiding) `panic!()`
{: .no_toc }

{: .new-title }
> Summary – Using (or Avoiding) `panic!()`
>
* **Expected errors -> `Result<T, E>`, Unexpected errors -> `panic!()`:** If an error condition is something we can anticipate and might want to handle (file not found, invalid input, network timeout), **do not panic**. Use `Result<T, E>` and propagate or handle it. If something is truly unexpected or a bug in **our code** (index out of bounds, violated invariant), a `panic!("msg")` is appropriate to immediately stop the program.
* **Library vs Application code:**
    * **Libraries** should prefer `Result<T, E>` for errors and avoid panicking, except for internal bugs, because panics in a library will crash the user’s application.
    * **Applications** (especially very small ones) might use `panic!()`, `.unwrap()`, `.expect()` in places where it’s acceptable for the program to crash (or during development to catch bugs). But even here I'm so no convinced. Indeed we should investigate bugs with a Debugger. For the rest, you will understand my point of view reading the section "Errors from Experimentation to Production" in [Episode 08]({%link docs/06_programmation/rust/016_errors/errors_08.md%}).
* **Use meaningful panic messages:** If we use `panic!()` or `.expect() `, provide context. E.g., `panic!("Negative value provided: {}", value)` is better than a blank panic. This helps debugging by indicating why the panic happened.
* **Minimize `.unwrap()` in code:** Every `.unwrap()` is a potential crash. We use it only when we're sure there's no error (or in test code). Prefer to handle or propagate errors instead. Replacing `.unwrap()` with `?` or proper error handling will make our code more robust.
* **Examples of when to panic:**
    * Out-of-range indexing (bug in **our code**) -> standard library panics (cannot recover safely).
    * Asserting a condition in code (`assert!()` macro) -> panics if the condition is false, useful in tests or to validate internal invariants.
    * Contract violations -> e.g., our function got an invalid [argument]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) that should have been prevented by earlier checks. We panic to signal programmer error, after possibly using Rust’s type system to avoid such cases where possible.









### Exercises – Panic vs Result
{: .no_toc }

1. **Spot the Panic:** Take a piece of code (perhaps one of our previous exercise solutions) where we used `.unwrap()` or `.expect()`. What would happen if that line did encounter an error? Is it truly a scenario that should crash the program? Modify the code to handle the error with a `Result<T, E>` if appropriate. If you decide to keep the `.unwrap()`, justify why it is OK (for example, if it’s in a test or if logic guarantees the `Result<T, E>` is `Ok()`).

   <details markdown="1">
   <summary>Solution</summary>

   We take `parse_number_expect()` from [Episode 02]({%link docs/06_programmation/rust/016_errors/errors_02.md%}). If the user types `forty-two`, the program crashes. A bad input is not a bug: the program should not crash, so we return the `Result`.

   On the other hand, `"42".parse().unwrap()` on a literal is OK: the logic guarantees `Ok()`.

   ```rust
   // ep05_ex01_spot_the_panic.rs
   // cargo run -p u_are_errors --example ep05_ex01_spot_the_panic

   use std::num::ParseIntError;

   // Before (Episode 02): text.parse::<i32>().expect("Failed to parse number")
   // A bad input typed by a user is not a bug: it should not crash the program
   fn parse_number(text: &str) -> Result<i32, ParseIntError> {
       text.parse::<i32>()
   }

   fn main() {
       for text in ["42", "forty-two"] {
           match parse_number(text) {
               Ok(n) => println!("'{text}' -> {n}"),
               Err(e) => println!("'{text}' -> error: {e}"),
           }
       }

       // Here .unwrap() is OK: the literal is valid, the logic guarantees Ok()
       let answer: i32 = "42".parse().unwrap();
       println!("answer = {answer}");
   }
   ```

   The code is in [ep05_ex01_spot_the_panic.rs](https://github.com/40tude/err_for_blog_post/blob/main/00_u_are_errors/examples/ep05_ex01_spot_the_panic.rs){:target="_blank"}.

   </details>

2. **Design a Robust Function:** Imagine you’re writing a library function `fn send_email(address: &str, body: &str) -> Result<(), SendError>`.
   * Come up with two or three different reasons it might fail (e.g., invalid address format, network outage).
   * For each, decide if it should return an error (`Result::Err`) or panic. Explain your reasoning. Hint: as a library function, it should likely return errors for anything that can go wrong due to external factors or bad input, rather than panicking. Panics should be reserved for something like an invariant violation **inside** the library.

   <details markdown="1">
   <summary>Solution</summary>

   * **Invalid address format:** bad input, the caller can fix it. `Err(SendError::InvalidAddress)`.
   * **Network outage:** the outside world, the caller can retry later. `Err(SendError::NetworkUnavailable)`.
   * **Message too large:** bad input again. `Err(SendError::MessageTooLarge { size, max })`.
   * **Broken internal invariant** (the library reaches a state its own code should make impossible): this is a bug in the library, a `panic!()` is acceptable.

   ```rust
   // ep05_ex02_send_email.rs
   // cargo run -p u_are_errors --example ep05_ex02_send_email

   use std::fmt;

   // Every failure caused by the input or by the outside world is a variant
   #[derive(Debug)]
   enum SendError {
       InvalidAddress(String), // bad input: the caller can fix it
       NetworkUnavailable,     // outside world: the caller can retry later
       MessageTooLarge { size: usize, max: usize }, // bad input again
   }

   impl fmt::Display for SendError {
       fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
           match self {
               SendError::InvalidAddress(a) => write!(f, "invalid address: {a}"),
               SendError::NetworkUnavailable => write!(f, "network unavailable"),
               SendError::MessageTooLarge { size, max } => write!(f, "message too large: {size} bytes (max {max})"),
           }
       }
   }

   const MAX_BODY_SIZE: usize = 64;

   fn send_email(address: &str, body: &str) -> Result<(), SendError> {
       if !address.contains('@') {
           return Err(SendError::InvalidAddress(address.to_string()));
       }
       if body.len() > MAX_BODY_SIZE {
           return Err(SendError::MessageTooLarge { size: body.len(), max: MAX_BODY_SIZE });
       }
       if address.ends_with("@offline.com") {
           return Err(SendError::NetworkUnavailable); // simulated network outage
       }
       // An invariant violation inside the library would be a bug: a panic is fine there
       // For example: assert!(!address.is_empty()); after a check that already rejected empty addresses
       println!("Email sent to {address}");
       Ok(())
   }

   fn main() {
       let long_body = "x".repeat(100);
       let cases = [
           ("bob@example.com", "Hello"),
           ("bob.example.com", "Hello"),
           ("bob@example.com", long_body.as_str()),
           ("bob@offline.com", "Hello"),
       ];
       for (address, body) in cases {
           if let Err(e) = send_email(address, body) {
               println!("Could not send the email: {e}");
           }
       }
   }
   ```

   The code is in [ep05_ex02_send_email.rs](https://github.com/40tude/err_for_blog_post/blob/main/00_u_are_errors/examples/ep05_ex02_send_email.rs){:target="_blank"}.

   </details>

3. **Deliberate Panic:** Write a small program that deliberately panics (for example, by indexing an array out of bounds or using `panic!()` directly with a message). Run it to see what the panic message and backtrace look like. Enable backtrace by running the program with `RUST_BACKTRACE=1` environment variable (under WIN11 you can use `$env:RUST_BACKTRACE=1; cargo run -p u_are_errors --example my_panic_code` in a terminal).

   <details markdown="1">
   <summary>Solution</summary>

   ```rust
   // ep05_ex03_deliberate_panic.rs
   // $env:RUST_BACKTRACE=1; cargo run -p u_are_errors --example ep05_ex03_deliberate_panic

   fn main() {
       let v = vec![1, 2, 3];
       let i = v.len(); // one past the end: a bug in our code
       println!("{}", v[i]); // panics: index out of bounds
   }
   ```

   ```powershell
   $env:RUST_BACKTRACE=1; cargo run -p u_are_errors --example ep05_ex03_deliberate_panic
   ```

   The message gives the file, the line and the reason (`index out of bounds: the len is 3 but the index is 3`). With `RUST_BACKTRACE=1`, it is followed by the list of the function calls that led to the panic. We look for the first lines that mention our own files. To come back to the default behavior: `Remove-Item Env:RUST_BACKTRACE`. The code is in [ep05_ex03_deliberate_panic.rs](https://github.com/40tude/err_for_blog_post/blob/main/00_u_are_errors/examples/ep05_ex03_deliberate_panic.rs){:target="_blank"}.

   </details>






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

{: .important }
> This is the end of 🟢 Part 1. We now know how to handle, propagate and choose our errors in everyday Rust. Just starting with Rust? Stop here, practice, and come back later for Parts 2 and 3. Or jump to [Episode 08]({%link docs/06_programmation/rust/016_errors/errors_08.md%}): its experiments only need Part 1.

In [Episode 06]({%link docs/06_programmation/rust/016_errors/errors_06.md%}) we start 🔵 Part 2 and Alice designs her own error types.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 04: Option vs Result]({%link docs/06_programmation/rust/016_errors/errors_04.md%}) | [Episode 06: Custom error types →]({%link docs/06_programmation/rust/016_errors/errors_06.md%}) |
