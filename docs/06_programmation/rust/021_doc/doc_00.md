---
published: true
lang: en-US
layout: default
title: "Rust std Docs: How to Read the Standard Library - 00"
description: "Rust std docs feel cryptic? Learn to read doc.rust-lang.org/std: page anatomy, generic signatures, where clauses and Fn traits, with exercises."
image: docs/06_programmation/rust/021_doc/assets/img00.webp
parent: "Rust"
nav_order: 110
date:               2025-11-05 17:00:00
last_modified_date: 2026-12-14 16:50:00
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## This is Episode 00
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **3 parts** and **7 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: Navigation Basics.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/021_doc/doc_00.md%}) **(you are here)**: Introduction, setup, hovering in VS Code, searching the docs, the sections of a documentation page.
> * [Episode 01]({%link docs/06_programmation/rust/021_doc/doc_01.md%}): The anatomy of a documentation page in detail, the Methods from Deref section, and deref coercion in action.
> * [Episode 02]({%link docs/06_programmation/rust/021_doc/doc_02.md%}): What does `.iter()` return? How the compiler reads our code.
> * [Episode 03]({%link docs/06_programmation/rust/021_doc/doc_03.md%}): Fixing a compilation error with the docs, a quick reference, and the Part 1 exercises.
>
> **🔵 Part 2: Generics and Trait Bounds**
> * [Episode 04]({%link docs/06_programmation/rust/021_doc/doc_04.md%}): Generic signatures, `where` clauses, the `Fn` traits, and the Part 2 exercises.
>
> **🔴 Part 3: Advanced Patterns**
> * [Episode 05]({%link docs/06_programmation/rust/021_doc/doc_05.md%}): Associated types, lifetimes, `?Sized`, deref coercion, multiple trait bounds and marker traits.
> * [Episode 06]({%link docs/06_programmation/rust/021_doc/doc_06.md%}): The Part 3 exercises, a complete analysis of our code, a cheat sheet, and the conclusion.




<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span>
</h2> -->




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

- **read != look at**. Learn how to **read** documentation signatures, not just glance at them
- Once you learn how to "speak documentation," every crate (`std`, `tokio`, `axum`, `serde`...) follows the same patterns
- 3 parts, colored like ski slopes: 🟢 easy, 🔵 intermediate, 🔴 difficult. New to Rust? Part 1 (Episodes 00 to 03) is enough
- Naming conventions tell what we are looking at: `PascalCase` = types and traits, `snake_case` = functions, methods, modules
- `self` = the current instance, `Self` = the current type
- The `!` means macro: `vec!` is not a function
- VS Code: hover (mouse) for a quick look, F12 (Go to Definition) to dive in
- On docs.rust-lang.org/std, search for the item and pick the right kind: `macro std::vec` is not `struct std::vec::Vec`
- Every doc page has the same structure: path, declaration, description, implementations, Methods from Deref, trait impls


<div align="center">
<img src="./assets/img00.webp" alt="Back to the Future style poster Rust to the Future: a puzzled young developer at a laptop and an older man holding a glowing Rust book" width="600"/><br/>
<span>Great Scott!</span>
</div>


<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Introduction

You know that feeling when you're **reading** someone else's Rust code, you hit a [method]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure){:target="_blank"} you don't recognize, you open the docs, and... You're greeted by something that looks like it was written in Klingon?

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img00a.webp"
    alt="A message in Klingon"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>When the documentation doesn't really help.</figcaption>
</figure>

Yeah, we're going to fix that today.

This guide is a conversation between two developers: **Marty**, who's "speaking" Rust but is constantly frustrated by the documentation, and **Emmett** (aka Doc), a senior developer who's going to show him how to actually **read** those type, module, trait, or [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure){:target="_blank"} signatures.

The key word here is **read**. See, too often we (me first) just glance, we skim, we decode the words. More or less like when we were kids staring at a math formula in a textbook. We didn't really *get* what it meant. The formula didn't speak to us, didn't tell us a story. Well actually, it *did* tell its story, but we weren't ready to hear it or appreciate it. So we'd rush past it and cross our fingers that eventually, through sheer repetition, we would somehow survive.

The idea here is to fight that bad habit and invest the time needed to learn a new language: **the language of Rust's Standard Library documentation**. Why? Because there's a real disconnect between the code we write and how it's documented:

- **Method calls hide the receiver**: We write `my_string.is_ascii()`, but the docs show `pub fn is_ascii(&self) -> bool`. That `&self` parameter? It's the thing *before* the dot, but you'd never guess that from looking at the signature.
- **We think in concrete types; docs speak in generics**: Our code says `Vec<i32>` or `Option<String>`. The docs say `Vec<T, A>` or `Option<T>`. Mapping one to the other requires a mental translation step that takes practice, lot of practice.
- **Extra type parameters add noise**: That `A` in `Vec<T, A>`? It's the allocator, something that most of us never touch. But there it is, making the signature look more complex than it needs to be for everyday use.
- **Trait bounds can overwhelm**: Seeing `where P: FnOnce(&T) -> bool + Destruct` feels like reading a legal contract when all you wanted was "pass a closure that returns true or false."
- **Lifetimes appear out of nowhere**: The docs show `<'a>` annotations that our code often omits thanks to lifetime elision rules.

The good news? Once you learn to "speak documentation," these signatures become readable, even helpful. That's what this guide is about: bridging the gap between the Rust you write and the Rust you read in the docs.

And besides, "Great Scott!", the Rust documentation folks didn't spend all that time and energy writing this stuff just for us to ignore it. That'd be like wasting 1.21 gigawatts. **[1.21 gigawatts](https://www.syfy.com/syfy-wire/what-is-121-gigawatts-anyway-the-science-behind-back-to-the-future){:target="_blank"}!!!**

By the end of this article, we should be able to **read** something like this:

```rust
pub const fn filter<P>(self, predicate: P) -> Self
where
    P: FnOnce(&T) -> bool + Destruct,
    T: Destruct,
```
...and actually hear the story it tells us.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## How This Series Is Organized

Like on ski slopes, colors tell the difficulty. The series has **3 parts**, spread over **5 episodes**:

| Part | Level | Episodes | What we learn | For whom |
|------|-------|----------|---------------|----------|
| 🟢 Part 1: Navigation Basics | Easy | [00]({%link docs/06_programmation/rust/021_doc/doc_00.md%}), [01]({%link docs/06_programmation/rust/021_doc/doc_01.md%}), [02]({%link docs/06_programmation/rust/021_doc/doc_02.md%}), [03]({%link docs/06_programmation/rust/021_doc/doc_03.md%}) | Navigate the docs, read a documentation page, follow a chain of methods, fix a compilation error with the docs | Everyone |
| 🔵 Part 2: Generics and Trait Bounds | Intermediate | [04]({%link docs/06_programmation/rust/021_doc/doc_04.md%}) | Generic signatures, `where` clauses, the `Fn` traits | Those who write closures and chain iterators every day |
| 🔴 Part 3: Advanced Patterns | Difficult | [05]({%link docs/06_programmation/rust/021_doc/doc_05.md%}), [06]({%link docs/06_programmation/rust/021_doc/doc_06.md%}) | Associated types, lifetimes, `?Sized`, marker traits | Those who dig into the docs of crates like `serde` or `tokio` |

{: .important }
> Just starting with Rust? Read Part 1 (Episodes [00]({%link docs/06_programmation/rust/021_doc/doc_00.md%}) to [03]({%link docs/06_programmation/rust/021_doc/doc_03.md%})), then stop. Write code, hit your first walls, and come back for Parts 2 and 3 a few weeks later: the same lines will make much more sense. No shame in that, Rust is a big language and nobody learns it in one go.

Each part ends with **exercises**, in [Episode 03]({%link docs/06_programmation/rust/021_doc/doc_03.md%}), [Episode 04]({%link docs/06_programmation/rust/021_doc/doc_04.md%}) and [Episode 06]({%link docs/06_programmation/rust/021_doc/doc_06.md%}). Each exercise comes with its **solution**, folded below it so that we are not tempted to peek too early (you never saw my wife doing a crossword puzzle). Try first, then check. The solutions are also in the Cargo project of the series, presented in the setup below.


Ok, let's dive in.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The Setup

Before we start, let's make sure we're on the same page:
- You already wrote some code and tried to find your way in the [Standard Library documentation](https://doc.rust-lang.org/std/){:target="_blank"}. You are not an expert but you are not a beginner either.
- You have **read** at least half of **THE** book, [The Rust Programming Language](https://doc.rust-lang.org/book/title-page.html){:target="_blank"} (aka TRPL book).

<div align="center">
<img src="./assets/img15.webp" alt="Cover of The Rust Programming Language, second edition, by Steve Klabnik and Carol Nichols, with Ferris the crab" width="300" loading="lazy"/><br/>
<span>The Rust Programming Book</span>
</div>

- You are somewhat frustrated because you tried but, most of the time you don't understand what you see in the [Standard Library documentation](https://doc.rust-lang.org/std/){:target="_blank"}.
- You are motivated and ready to **read** a lot knowing that you are investing for the future (walk before run)
- **OS:** Windows 11 (but the episodes are OS-agnostic)
- **Editor:** VS Code with [rust-analyzer](https://marketplace.visualstudio.com/items?itemName=rust-lang.rust-analyzer){:target="_blank"} installed
- **Rust:** A working installation (run `rustc --version` to check)

    ```powershell
    rustc --version
    rustc 1.91.1 (ed61e7d7e 2025-11-07)
    ```
    If needed, check [my Rust setup under WIN11]({%link docs/06_programmation/rust/005_my_rust_setup_win11/my_rust_setup_win11.md%}){:target="_blank"}
- **Browser:** Any browser with [docs.rust-lang.org/std](https://doc.rust-lang.org/std/){:target="_blank"} open

<div align="center">
<img src="./assets/img02.webp" alt="Home page of the Rust standard library documentation, Crate std 1.91.1, with its sections sidebar" width="600" loading="lazy"/><br/>
<span>Click the images to zoom in. The Standard Library Documentation Home Page</span>
</div>




<!-- ###################################################################### -->
### About Naming Conventions

Before we dive in, let's talk about how Rust names things. This matters because when you're scanning documentation, the capitalization alone tells you what you're looking at:

| Pattern | What It Is | Example |
|---------|------------|---------|
| `PascalCase` | Types, traits, enums | `String`, `Vec`, `Option`, `Iterator` |
| `snake_case` | Functions, methods, variables, modules | `to_uppercase()`, `my_string`, `std::vec` |
| `SCREAMING_SNAKE_CASE` | Constants and statics | `MAX_VALUE`, `MAIN_SEPARATOR` |
| `self` | The current instance (like `this` in other languages) | `fn len(&self)` |
| `Self` | The current *type* (an alias for the implementing type) | `fn new() -> Self` |

The `self` versus `Self` (lines 4 and 5 hereabove) distinction trips up many newcomers.
- When you **read** `&self` in a method signature, it means “a **reference** to this instance”.
- When you **read** `-> Self`, it means “returns the **same type** as the one we're implementing this for”.

For example, in `impl Vec<T>`, a method returning `Self` returns a `Vec<T>`. In `impl String`, that same `Self` means `String`. The actual type depends on context.

Keep the previous table in mind as you read signatures, it will help you parse them faster.






Finally, here's the code we'll be dissecting throughout this guide. As part of your setup, copy it into the [Rust Playground](https://play.rust-lang.org/){:target="_blank"} or a local rust project:


```rust
fn main() {
    let numbers = vec![Some(1), Some(15), Some(25), None, Some(5)];

    // Filter keeps only Some(v) where the predicate is true
    let filtered: Vec<Option<i32>> = numbers
        .iter()
        .map(|&opt| opt.filter(|&n| n > 10))
        .collect();

    println!("Raw numbers: {:?}", numbers);
    println!("Filtered   : {:?}", filtered);
}
```

Output:
```text
Raw numbers: [Some(1), Some(15), Some(25), None, Some(5)]
Filtered   : [None, Some(15), Some(25), None, None]
```

<div align="center">
<img src="./assets/img01.webp" alt="Rust Playground filtering a vector of Option values with iter, map and filter, output Raw numbers then Filtered" width="600" loading="lazy"/><br/>
<span>Run the code in Rust Playground</span>
</div>

{: .note }
> All the code of the series, including the solutions of the exercises, is available as a Cargo project on [GitHub](https://github.com/40tude/40tude.github.io/tree/master/docs/06_programmation/rust/021_doc/assets/code){:target="_blank"}. Each file of the `examples/` folder runs with `cargo run --example <name>`, for example `cargo run --example ep00_main_example`.



Fewer than 10 LOC, but there's *so much* going on here. Let's unpack it all.















<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 🟢 Part 1: Navigation Basics





**Marty:** OK, I'm looking at this code and I already have questions. What even is `vec!`? Is it a function? Why the exclamation mark? Is it a `not` operator?

**Emmett:** Great first question! The `!` tells you it's a [macro](https://doc.rust-lang.org/book/ch20-05-macros.html){:target="_blank"}, not a function. In Rust, [macros](https://doc.rust-lang.org/stable/reference/macros.html){:target="_blank"} have that **trailing bang**. Let's find it in the documentation.

**Marty:** Hey Doc, how do I even search for that?

**Emmett:** Two ways. First, the easy way, directly in VS Code.

<div align="center">
<img src="./assets/img03.webp" alt="VS Code tooltip on vec! in 01ex.rs: the macro_rules definition and its documentation with examples" width="600" loading="lazy"/><br/>
<span>Getting help in VScode. Again click the images to zoom in and <b>read</b> the tooltip.</span>
</div>

Hover over `vec!` and you'll see a tooltip from rust-analyzer. It'll show you something like:

```
alloc::macros
macro_rules! vec // matched arm #2
Creates a [Vec] containing the arguments.
```

But let's learn how to use the official documents. Go to [doc.rust-lang.org/std/](https://doc.rust-lang.org/std/){:target="_blank"}, click the `Search` button and use the search bar at the top. Type in "vec" and you'll see results.

Look for `vec` in the `std` module (aka `std::vec`), select the line that says `macro std::vec`.

<div align="center">
<img src="./assets/img04.webp" alt="Rust documentation search for vec: module std::vec, struct std::vec::Vec and macro std::vec at the top" width="600" loading="lazy"/><br/>
<span>Searching in the Standard Library</span>
</div>


**Marty:** Found it! [macro std::vec](https://doc.rust-lang.org/std/macro.vec.html){:target="_blank"}. Okay, it says it "creates a `Vec` containing the [arguments]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters)." Simple enough.

<div align="center">
<img src="./assets/img05.webp" alt="Documentation page of Macro vec with its macro_rules definition, Creates a Vec containing the arguments" width="600" loading="lazy"/><br/>
<span>The Rust documentation page for <code>Macro vec</code></span>
</div>


**Emmett:** See? This is not so scary. Now, let's talk about **reading** the docs page structure, because every page follows the same pattern.







<!-- ###################################################################### -->
### Anatomy of a Documentation Page
{: .no_toc }

**Emmett:** Every item in the Standard Library has a documentation page with a consistent structure. Let's look at [`Vec<T>`](https://doc.rust-lang.org/std/vec/struct.Vec.html) as an example.

{: .important-title }
> Side Note:
>
>* On the previous page you can click on any of the links `Vec`.
>* Or better yet, go back to [doc.rust-lang.org/std](https://doc.rust-lang.org/std/){:target="_blank"}, search for `vec` and click on the second item in the list: `struct std::vec::Vec` (not the `macro std::vec` as before)


The top of the page looks like:

<div align="center">
<img src="./assets/img06.webp" alt="Documentation page of Struct Vec: pub struct Vec with an Allocator parameter, a contiguous growable array type" width="600" loading="lazy"/><br/>
<span>The Rust documentation page for <code>Struct Vec</code></span>
</div>

At a high level we can identify:

1. **The path** at the top: `std::vec`, this tells us **where** the item lives.
1. **The name**: `Struct Vec`. Below is a link to the source code and the version in which it was first available.
1. **The declaration**: `pub struct Vec<T, A = Global>`, the actual type definition
1. **Description**: A short description of what it does
1. **Implementations**: The `impl` blocks shows all the methods available.
1. **Methods from Deref`<Target = ???>`**: Types inherit behavior from their deref target. This block shows the methods provided by the [dereferenced]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#pointer-dereferencing) target types
1. **Trait Implementations**: What traits this type implements (`Clone`, `Debug`, etc.)
1. **Auto Trait Implementations**: Auto traits automatically derived by the compiler
1. **Blanket Implementations**: Traits implemented for all types meeting certain bounds


This said, since we will use the pages of the documentation extensively, it is **IMPORTANT** to feel "at home". So let's take some time to explain with much more details how a typical Rust Standard Library documentation page is designed, and how to navigate it effectively.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## To Be Continued

We know where to look and what the main sections of a documentation page are. In [Episode 01]({%link docs/06_programmation/rust/021_doc/doc_01.md%}) Emmett takes the time to walk Marty through each section in detail, so that we can feel "at home" on any doc page.




----

| Previous episode | Next episode |
|:---|---:|
|  | [Episode 01: Anatomy of a doc page →]({%link docs/06_programmation/rust/021_doc/doc_01.md%}) |
