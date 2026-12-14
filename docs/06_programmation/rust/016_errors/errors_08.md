---
published: true
lang: en-US
layout: default
title: Rust Error Handling, Demystified - 08
description: "Rust error handling, episode 08: what we want from error management, and a code template for quick experiments."
image: docs/06_programmation/rust/016_errors/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 328
date               : 2025-09-20 18:08:00
last_modified_date : 2026-12-14 18:31:10
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span>
</h2> -->




## This is Episode 08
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
> * [Episode 08]({%link docs/06_programmation/rust/016_errors/errors_08.md%}) **(you are here)**: Our wish list, a code template for experiments, and the first experiments.
> * [Episode 09]({%link docs/06_programmation/rust/016_errors/errors_09.md%}): Listing files with custom error messages, and the Experimentation exercises.
> * [Episode 10]({%link docs/06_programmation/rust/016_errors/errors_10.md%}): Path to production, steps 00 and 01: modules and a standalone `error.rs`.
> * [Episode 11]({%link docs/06_programmation/rust/016_errors/errors_11.md%}): Steps 02 and 03: `lib.rs`, re-exports, and a `thiserror` error enum.
> * [Episode 12]({%link docs/06_programmation/rust/016_errors/errors_12.md%}): Steps 04 to 06: strict error codes and tests, the Part 3 exercises, and the conclusion.




## TL;DR
{: .no_toc }

* Gall's law: a complex system that works evolved from a simple system that worked
* Wish list: errors caught at compile time, `?` everywhere, quick prototypes, no rewrite on the way to production
* Experiment template: `pub type Error = Box<dyn std::error::Error>;` then `pub type Result<T> = std::result::Result<T, Error>;`
* Two aliases = one level of indirection: `Error` can change later without touching `Result<T>`
* `main()` returns `Result<()>`: `?` everywhere
* `Err("message".into())`: a `&str` must be converted before it can become the error

<div align="center">
<img src="./assets/img00.webp" alt="Three people looking at a huge dark wall on which You Are Errors is written in white pixel letters" width="450"/><br/>
<span>Let's have a beginner-friendly conversation on Errors, Results, Options, and beyond.</span>
</div>




## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




In the [previous episode]({%link docs/06_programmation/rust/016_errors/errors_07.md%}) we closed 🔵 Part 2 with `anyhow` and `thiserror`. 🔴 Part 3 starts here. Alice tinkers on weekends and wonders how errors are handled in "serious" code, and how to get there from her experiments without rewriting everything.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Errors from Experimentation to Production

**Alice:** It was a lot... Again, many, many thanks because it really helps to organized my thoughts about errors management.

There is, may be, one last thing I would like to discuss with you. I know, I'm still a young Padawan, and most of my projects are just experiments I tinker with on weekends. Ok, ok, ok... But I'm wondering how errors are managed in more "serious" code. I mean, I would like to learn more so that I will not be "lost" while reading code from others on GitHub. More importantly, I would like to put in place the good practices, up front, so that I can transition happily to production.

<div align="center">
<img src="./assets/img24.webp" alt="Yoda and Luke Skywalker sitting on the forest floor of Dagobah in The Empire Strikes Back" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

**Bob:** *Help you in this quest, I can.* And since you already know almost everything you need to know, I propose we follow this path:

1. First, we’ll recap what we’d like to see — and actually live with — when it comes to error management. Kind of like a wish list, if you will. I don’t have much to add here, since you already have the answers.
2. Then we will put ourselves in a situation where you start a few experimental projects. It will be a good opportunity to write some code, check our knowledge and put in place good practices.
3. Finally you will transition your projects in production ready state. At least we will put in place what we need from the error management point of view.

Do you agree?

**Alice:** This would be perfect. Let's go.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Key Concepts

**Bob:** Have you ever heard about the [Gall’s law]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#galls-law)? No? It translates in words your intuition. Indeed you feel the Force but you also feel that, ideally, your sample code will evolve. The law says (read it with a strong voice like in the film The Ten Commandments): "A complex system that works is invariably found to have evolved from a simple system that worked..."

<div align="center">
<img src="./assets/img29.webp" alt="Moses holding his staff with arms spread under a stormy sky, from the film The Ten Commandments" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

So, good news, you are right. You must start with an experimental code that works and which will evolve (may be) in a million dollar class of application.

I can also confirm you are right when you say that you want to put it in place, up front, an error management system that scales with your app.

Now, I have a question for you. Without entering in the technical details, what do *you* want from the error management standpoint?

**Alice:** Um... I would say...
* The sooner the better. I mean, get help from the rust type and build systems to detect most of errors at compile time. You know what I mean.
* The fewer the better. This is obvious. Ideally I don't want error in my code.
* I told you, I really like the `?` operator. It makes the code easy to read. It is my friend. I would like to keep it in the transition from prototype to production.
* I want to be able to prototype experimentation code quickly, while still applying the lessons we learned with the custom error type in production. `enum` and related features are powerful, but I’m not sure I want to bother with them in my experimental code.
* I also remember what we said. If I write a library it should return the errors to the consumer and let him decide. It should almost never `panic!()`.
* Library should expose one error data type in their API even if internally it use `anyhow` and different options. I'm not sure I'm very clear on this point...
* What else? An espresso? More seriously, I don’t have much to add, except that I’d like to avoid rewriting my code when transitioning to production.

<div align="center">
<img src="./assets/img25.webp" alt="A Krups Nespresso coffee machine with a full glass cup of espresso" width="225" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

**Bob:** It's really good. You are definitively on the right track. Let's keep all this in mind and let's move to the experimentation phase.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Experimentation 00 - Hello World with generic error management

{: .note-title }
> Side Note
>
> In the [workspace](https://github.com/40tude/err_for_blog_post){:target="_blank"}, the source code discussed below are in the `01_experimentation/examples/` directory.


**Bob:** It is Saturday night. The house is silent, your young sister is out (you don't want to know where nor with who). This is the best time to play with Rust. No?

<div align="center">
<img src="./assets/img26.webp" alt="A couple dancing under a disco ball, the man in a white suit, from the film Saturday Night Fever" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

Based on what you just learnt, can you write your version of "Hello, World!"?

**Alice:** "Hello, World!"... It is a very simple code. I would start with:

```rust
fn main() {
    println!("Hello, world!");
}
```

Then... Yes, I know what you want. Let's make sure I can use my friend `?` in `main()`. Since I don't know yet what kind of std lib and crate [functions]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) I will [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke), I make sure `main()` can handle and returns all of them. I don't really remember, but it was based on `Box`, `dyn`, blah blah blah...

**Bob:** It is not a problem. Go back and review `00_u_are_errors\examples\ex08.rs` in [Episode 03]({%link docs/06_programmation/rust/016_errors/errors_03.md%}) for example.

**Alice:** Thanks for the nudge. So I would write the code like this:

```rust
use std::error::Error;

fn main() -> Result<(), Box<dyn Error>> {
    println!("Hello, world!");
    Ok(()) // we must return a Result whose value here is Ok(())
}
```

But then I can imagine that other functions in `main.rs` will need to return the same `Result`. So in order to simplify the writing of the functions signature I write:

```rust
// ex000.rs
type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;

fn main() -> Result<()> {
    println!("Hello, world!");
    Ok(())
}
```

**Bob:** Pretty cool. Now, I want you to *trust in me, just in me...*.

<div align="center">
<img src="./assets/img27.webp" alt="Mowgli walking along Kaa the python coiled around a tree branch, from Disney's The Jungle Book" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

Let me rewrite your code like this:

```rust
// ex001.rs
pub type Error = Box<dyn std::error::Error>;
pub type Result<T> = std::result::Result<T, Error>;

fn main() -> Result<()> {
    println!("Hello, world!");
    Ok(())
}
```

No big change.
1. Since we want to use the same code from experimentation to production it is smarter to keep `Error` and `Result<T>` type aliases on 2 type alias declarations. Doing so, even if in production, the `Error` type evolve to something different (e.g. a custom error type) the `Result` type will not be impacted (it will always refers to `Error`) and this is exactly what we want.
1. Do you see the `pub` word? Here it does not really matter because the code is monolithic. Tomorrow, if you want to make sure `Result<T>` (and `Error`) can be used elsewhere it is better to anticipate and to give them a public access modifier upfront.

By the way do you have any idea of what I did?

**Alice:** No. You split my line in two and you explained that later if the `Error` type becomes very complicated, this will have no impact on `Result<T>`



**Bob:** I just add what we call a level of [indirection]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#indirection) which, according to [David Wheeler](https://en.wikipedia.org/wiki/David_Wheeler_(computer_scientist)){:target="_blank"}, is THE way to solve most of problems in computer science.

So, at this point, we agree to say that `ex001.rs` is by now your official code template. Ok? Ok, let's move on.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Experimentation 01 - Test when returning `Result<f64>`


Do you know what BMI is?

**Alice:** Yes I do. My young sister is always talking about it. I read this a statistical value which is more valuable for population than for individuals. It indicates if the group is overweight or not. Basically you take a weight (in kg) and divide it by the square of the height (in meters). This give a result in number of kilograms per square meter. If the group is between 18.5 and 24.9 it is OK.

**Bob:** Using your code template write a prototype to calculate the BMI.

**Alice:** Here is what I have so far.

```rust
// ex100.rs
pub type Error = Box<dyn std::error::Error>;
pub type Result<T> = std::result::Result<T, Error>;

fn main() -> Result<()> {
    let my_bmi = bmi(70.0, 1.7)?;
    println!("BMI: {my_bmi:.2}");
    Ok(())
}

fn bmi(w: f64, h: f64) -> Result<f64> {
    if h.abs() < f64::EPSILON {
        return Err("Height cannot be 0.0".into());
    }
    Ok(w / (h * h))
}
```

While writing the code, the most difficult part was the line
```rust
return Err("Height cannot be 0.0".into());
```

I lost some time because initially I wanted to write

```rust
return Err("Height cannot be 0.0");
```

But this doesn't work. Indeed `bmi()` returns a `Result<f64>`, this means a `Result<f64, Box<dyn Error>>`. So I have to convert the `&'static str` into a `Box<dyn std::error::Error>` first. I hope that now on, I will remember the `.into()`.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Experimentation 02 - Test when returning `Result<i32>`


**Bob:** Don't worry this will come with practice. Now, for a new experiment, I want you to write a function that receives a vector of integers written as strings and returns their sum as an `i32`.

**Alice:** If we look at it from the perspective of the `main()` function, is the code below  what you have in mind?

```rust
// ex200.rs
pub type Error = Box<dyn std::error::Error>;
pub type Result<T> = std::result::Result<T, Error>;

fn main() -> Result<()> {
    let numbers = vec!["10", "20", "89", "30"];

    let total = sum_strings(&numbers)?;
    println!("The total is: {total}");
    Ok(())
}
```
**Bob:** Yes, keep going.

**Alice:** My first idea for `sum_strings()` is the code below

```rust
fn sum_strings(values: &[&str]) -> Result<i32> {
    let mut sum = 0;
    for s in values {
        let current_val = s.parse::<i32>();
        sum += current_val.unwrap();
    }
    Ok(sum)
}
```






* It returns a `Result<32>` so that I can use `?` in `main()`
* `values: &[&str]` may look weird but no, it is not. In `main()` I pass the vector `numbers` by reference because I borrow it (I don't want to give it) to `sum_strings()`. Now in `main()`, if I press`CTRL+ALT`, I see the exact type of `numbers` (`Vec<&'static str>`). So `sum_strings()`'s [parameter]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) is a reference to an array (`&[...]`) of static strings (`&str`).
* Then, there is a `for` loop which traverses the vector `values`
* I remembered we used `.parse()` at the beginning of the section ["The `Result<T, E>` Type: Handling Recoverable Errors"]({%link docs/06_programmation/rust/016_errors/errors_02.md%}#the-resultt-e-type-handling-recoverable-errors)
* Pressing `CTRL+ALT`, I see `.parse::<i32>()` returns a `Result<i32, ParseIntError>`
* If `current_val` is Ok I add its value to the running `sum`, otherwise... With the help of `.unwrap()` the code `panic!()`
* At the end of the loop, `sum` is a valid number and I return it with `Ok(sum)`

The code work, but to tell the truth, I'm not really proud of the `.unwrap()` and I know I should avoid the raw loop.

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/W2tWOdzgXHA?si=eg4uz51KzDt47q2o&amp;start=41" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/W2tWOdzgXHA"
    title="GoingNative 2013 C++ Seasoning"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">GoingNative 2013 C++ Seasoning</figcaption>
</figure>



**Bob:** Then?

**Alice:** Now, I have this version of `sum_strings()` without any raw loop

```rust
fn sum_strings(values: &[&str]) -> Result<i32> {
    let sum: i32 = values
        .iter()
        .map(|s| s.parse::<i32>().unwrap())
        .sum();
    Ok(sum)
}
```

But I remember what we said about `.unwrap()`, and `.expect()`. Finally I have this version which prints a custom message on error. See below:

```rust
// ex200.rs
pub type Error = Box<dyn std::error::Error>;
pub type Result<T> = std::result::Result<T, Error>;

fn main() -> Result<()> {
    let numbers = vec!["10", "20", "oops", "30"];

    let total = sum_strings(&numbers)?;
    println!("The total is: {total}");
    Ok(())
}

fn sum_strings(values: &[&str]) -> Result<i32> {
    let sum: i32 = values
        .iter()
        .map(|s| s.parse::<i32>().expect(&format!("Failed to parse '{}' as integer", s)))
        .sum();
    Ok(sum)
}
```

Here is what I can see in the terminal when "oops" is in the initial vector.

```
thread 'main' panicked at 01_experimentation\examples\ex200.rs:19:59:
Failed to parse 'oops' as integer: ParseIntError { kind: InvalidDigit }
note: run with `RUST_BACKTRACE=1` environment variable to display a backtrace
error: process didn't exit successfully: `target\debug\examples\ex200.exe` (exit code: 101)
```






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

Alice's template works for her first experiments. In [Episode 09]({%link docs/06_programmation/rust/016_errors/errors_09.md%}) she lists the files of a directory and learns to return custom error messages.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 07: anyhow and thiserror]({%link docs/06_programmation/rust/016_errors/errors_07.md%}) | [Episode 09: Custom error messages →]({%link docs/06_programmation/rust/016_errors/errors_09.md%}) |
