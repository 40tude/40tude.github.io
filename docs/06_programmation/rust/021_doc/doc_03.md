---
published: true
lang: en-US
layout: default
title: "How to Read the Rust std Documentation - 03"
description: "How to read the Rust std documentation, episode 03: fixing a compilation error with the docs (self or &self?), then the Part 1 exercises."
image: docs/06_programmation/rust/021_doc/assets/img00.webp
parent: "Rust"
nav_order: 113
date:               2025-11-05 17:00:00
last_modified_date: 2026-12-14 16:39:14
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }



## This is Episode 03
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **3 parts** and **7 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: Navigation Basics.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/021_doc/doc_00.md%}): Introduction, setup, hovering in VS Code, searching the docs, the sections of a documentation page.
> * [Episode 01]({%link docs/06_programmation/rust/021_doc/doc_01.md%}): The anatomy of a documentation page in detail, the Methods from Deref section, and deref coercion in action.
> * [Episode 02]({%link docs/06_programmation/rust/021_doc/doc_02.md%}): What does `.iter()` return? How the compiler reads our code.
> * [Episode 03]({%link docs/06_programmation/rust/021_doc/doc_03.md%}) **(you are here)**: Fixing a compilation error with the docs, a quick reference, and the Part 1 exercises.
>
> **🔵 Part 2: Generics and Trait Bounds**
> * [Episode 04]({%link docs/06_programmation/rust/021_doc/doc_04.md%}): Generic signatures, `where` clauses, the `Fn` traits, and the Part 2 exercises.
>
> **🔴 Part 3: Advanced Patterns**
> * [Episode 05]({%link docs/06_programmation/rust/021_doc/doc_05.md%}): Associated types, lifetimes, `?Sized`, deref coercion, multiple trait bounds and marker traits.
> * [Episode 06]({%link docs/06_programmation/rust/021_doc/doc_06.md%}): The Part 3 exercises, a complete analysis of our code, a cheat sheet, and the conclusion.


<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

- "Use of moved value": read the error from the top, then the signature. `self` consumes, `&self` borrows, `&mut self` mutably borrows
- `.into_iter()` takes `self`: the vector is consumed. `.iter()` takes `&self`: the vector is only borrowed
- A `for` loop calls `.into_iter()`: write `for x in &v` to keep `v`
- A quick reference of our toolbox, then the exercises that close 🟢 Part 1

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




In the [previous episode]({%link docs/06_programmation/rust/021_doc/doc_02.md%}), we found what `.iter()` returns and saw how the compiler reads our code in both directions. Now Marty brings a piece of code that doesn't compile, and we use the docs to understand why. Then we close 🟢 Part 1 with exercises.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 🟢 Part 1 (continued): Fixing a Compilation Error Using the Documentation

<!-- ###################################################################### -->
### The Error
{: .no_toc }

**Marty:** Hey Doc, I was following a tutorial the other day, I wrote this code and it doesn't compile. I'm trying to convert a list of words to uppercase and then print the original list. Sounds simple enough, right?

```rust
fn main() {
    let words = vec!["hello", "world", "rust"];

    let result: Vec<String> = words
        .into_iter()
        .map(|word| word.to_uppercase())
        .collect();

    println!("Uppercase: {:?}", result);

    // Now let's try to use the original vector
    for word in words {
        println!("Original: {}", word);
    }
}
```

The compiler is yelling at me:

```text
error[E0382]: use of moved value: `words`
   --> src/main.rs:12:17
    |
  2 |     let words = vec!["hello", "world", "rust"];
    |         ----- move occurs because `words` has type `Vec<&str>`, which does not implement the `Copy` trait
...
  5 |         .into_iter()
    |          ----------- `words` moved due to this method call
...
 12 |     for word in words {
    |                 ^^^^^ value used here after move
    |
note: `std::iter::IntoIterator::into_iter` takes ownership of the receiver `self`, which moves `words`
```

I don't get it. Why is `words` "moved"? I just wanted to iterate over it!

**Emmett:** This is a perfect opportunity to use the [Standard Library documentation](https://doc.rust-lang.org/std/){:target="_blank"} to understand what's happening. Let's be methodical and **read** the error from the top, like a tooltip:
* Line 2: `words` is a `Vec<&str>`, and a `Vec` is not `Copy`. Keep this in mind: a value that is not `Copy` is **moved**, not copied, when we give it away.
* Line 5: `words` is "moved due to this [method]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke)". The culprit is `.into_iter()`.
* Line 12: we try to use `words` after the move.
* The `note` even tells us **why**: `into_iter` "takes ownership of the receiver `self`".

The compiler gives the answer, but we want to understand it, and to know where to find this information by ourselves. Let's investigate `.into_iter()`.

<!-- ###################################################################### -->
### Step 1: Hover Over `.into_iter()`
{: .no_toc }

**Marty:** Okay, I'll hover over `.into_iter()` in VS Code...

<div align="center">
<img src="./assets/img47.webp" alt="VS Code hover on .into_iter() of a Vec of str slices: impl IntoIterator for Vec, creates a consuming iterator" width="600" loading="lazy"/><br/>
<span>Hovering over <code>.into_iter()</code></span>
</div>

I **read**

```text
alloc::vec::Vec
impl<T, A> IntoIterator for Vec<T, A>
fn into_iter(self) -> Self::IntoIter
where
    // Bounds from impl:
    A: Allocator,
T = &str, A = Global
```



**Emmett:** Stop right there! What do you see in the signature? Look at the [parameter]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters).

**Marty:** It says `fn into_iter(self)`. Oh! It takes `self`, not `&self`. That means...

**Emmett:** Exactly! It takes **ownership** of `self`. When you call `words.into_iter()`, you're giving away ownership of `words`. After that line, `words` no longer exists. It has been consumed to create the iterator.

**Marty:** So that's why I can't use `words` in the `for` loop later. It's gone!

**Emmett:** Precisely. By the way you didn't **read** all the tooltip. You forgot the example and the line of text right before it. Can you read it now?

**Marty:** You are right. The line says... "Creates a consuming iterator, that is, one that moves each value out of the vector (from start to end). The vector cannot be used after calling this." Oops, they could not be more specific. I must slow down and take the time to **read** what is written. It reminds me of math exams where I used to skim the instructions, rush into solving the equations, and then realize ten minutes later that I was completely off track because I had missed a key detail that was right there in the text.

<!-- ###################################################################### -->
### Step 2: Find `.into_iter()` in the Documentation
{: .no_toc }

**Emmett:** Can you show me how you would find the method `.into_iter()` in the Standard Library documentation?

**Marty:** In the browser, on any tab where a page of the [Standard Library](https://doc.rust-lang.org/std/){:target="_blank"} is displayed, I press `/`, enter `into_iter`. Wow! It’s packed tonight at the club entrance.

<div align="center">
<img src="./assets/img48.webp" alt="Rust documentation search for into_iter: many IntoIter structs and into_iter methods, std::vec::Vec::into_iter highlighted" width="600" loading="lazy"/><br/>
<span>Searching for <code>into_iter</code></span>
</div>

There are many `into_iter` because many types can be turned into an iterator. Which one is mine? `words` is a `Vec`, and the tooltip started with `alloc::vec::Vec`. So I use the down arrow ⬇️, highlight the line `method std::vec::Vec::into_iter`, press `ENTER` and land on the page:

<div align="center">
<img src="./assets/img49.webp" alt="Documentation of impl IntoIterator for Vec: fn into_iter, its example, type Item = T and type IntoIter" width="600" loading="lazy"/><br/>
<span><code>into_iter()</code> in the <code>IntoIterator</code> implementation of <code>Vec</code></span>
</div>

Same story as in the tooltip: `fn into_iter(self)` and "The vector cannot be used after calling this." The method lives in the "Trait Implementations" section, inside `impl IntoIterator for Vec<T, A>`: `into_iter()` is not a method of `Vec` itself, it comes from the `IntoIterator` trait.


{: .fortytude-title }
> `alloc::` vs `std::` — Don't Panic!
>
> When hovering over types like `Vec` or `String` in VS Code, you might see paths starting with `alloc::` (e.g., `alloc::vec::Vec`), while the online documentation shows `std::vec::Vec`. Don't worry, they're the same type!
>
> Rust's standard library is organized in layers:
> - **`core`**: Minimal, no memory allocation (primitives, `Option`, `Result`, `Iterator`...)
> - **`alloc`**: Adds heap allocation (`Vec`, `String`, `Box`...)
> - **`std`**: Full standard library, re-exports everything from `core` and `alloc`
>
> VS Code shows the *source location* (`alloc::`), while the docs show the *public API path* (`std::`). When searching the documentation, always use `std::`. Both refer to exactly the same code.







<!-- ###################################################################### -->
### Step 3: The Fix
{: .no_toc }

**Emmett:** Now, let's find an alternative. You want to iterate over the vector **without** consuming it. What method did we use earlier in this guide?

**Marty:** We used `.iter()`! Let me check its signature in the documentation. I'll go to [doc.rust-lang.org/std](https://doc.rust-lang.org/std/){:target="_blank"}, search for `Vec`, and look for the `iter` method.

<div align="center">
<img src="./assets/img50.webp" alt="iter found in the Vec sidebar: pub fn iter(&self), returns an iterator over the slice, with an example" width="600" loading="lazy"/><br/>
<span>Finding <code>.iter()</code> in the Vec documentation</span>
</div>

I find it in the "Methods from `Deref<Target = [T]>`" section. The signature is:

```rust
pub fn iter(&self) -> Iter<'_, T>
```

It takes `&self`! A **reference**. So it just borrows the vector instead of consuming it.

**Emmett:** Now you're reading the docs like a pro! So what's the fix?

**Marty:** I replace `.into_iter()` with `.iter()`:

```rust
fn main() {
    let words = vec!["hello", "world", "rust"];

    let result: Vec<String> = words
        .iter()
        .map(|word| word.to_uppercase())
        .collect();

    println!("Uppercase: {:?}", result);

    // Now this works!
    for word in words {
        println!("Original: {}", word);
    }
}
```

One detail. In the closure, `word` was a `&str` with `.into_iter()`. With `.iter()` it becomes a `&&str`, a reference to each `&str` of the vector. `.to_uppercase()` still works because a method call [dereferences]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#pointer-dereferencing) its receiver automatically, as many times as needed.

Let me run it... It compiles! Output:

```text
Uppercase: ["HELLO", "WORLD", "RUST"]
Original: hello
Original: world
Original: rust
```

<!-- ###################################################################### -->
### Recap
{: .no_toc }

**Emmett:** Perfect. Let's recap what we just learned:

| Method | Signature | What it does |
|--------|-----------|--------------|
| `.into_iter()` | `fn into_iter(self)` | **Consumes** the collection, yields owned items |
| `.iter()` | `fn iter(&self)` | **Borrows** the collection, yields references |
| `.iter_mut()` | `fn iter_mut(&mut self)` | **Mutably borrows**, yields mutable references |

The key insight is that **the signature tells you everything**. When you see `self`, ownership is transferred. When you see `&self` it's just a borrow. When you see `&mut self` it's a mutable borrow.

**Marty:** So every time I get a "use of moved value" error, I should check whether the method I'm calling takes `self` or `&self`?

**Emmett:** Exactly! And now you know how to find that information in the documentation. This pattern will save you countless hours of confusion. The compiler error told you **what** happened ("`words` moved due to this method call"), and the documentation told you **why** (`.into_iter()` takes `self`).

One last thing. Look at the `for` loop of your fixed code: `for word in words`. Under the hood, a `for` loop calls `.into_iter()` on what we give it. So the loop **also** consumes `words`! Here it's fine because we don't use `words` after the loop. If we needed `words` afterward, we would write `for word in &words`: the loop then borrows the vector instead of consuming it.

**Marty:** This is actually really helpful. The error message suddenly makes much more sense when I understand the method signatures.

**Emmett:** That's the power of **reading** the [Standard Library documentation](https://doc.rust-lang.org/std/){:target="_blank"}. The compiler and the docs work together: the compiler tells you something's wrong, and the docs explain the underlying design that caused it. Once you connect those dots, Rust becomes much less mysterious.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Quick Reference: Your Toolbox So Far

| Tool | What It Does | Shortcut |
|------|--------------|----------|
| Hover | Shows type info and brief docs | Mouse hover |
| Go to Definition | Jumps to source/declaration | `F12` or `CTRL+Click` |
| Search on docs.rust-lang.org | Find any std item | `/` or `S` |
| Filter the search by kind | Shorter list of results | `struct: vec`, `fn: iter`... |
| Help window | Keyboard shortcuts and search tricks | `?` |
| Summary mode | Collapse all the descriptions of the page | `_` |
| "Methods from Deref" section | Find inherited methods | Scroll down the sidebar |
| "Trait Implementations" section | Check that a type implements a trait (`Deref`, `Iterator`...) and read its associated types (`Target`, `Item`) | Scroll down the sidebar |
| Hover over the next method | Learn what the next call in the chain expects (the trick of the day) | Mouse hover |
| Receiver of a method (`self`, `&self`, `&mut self`) | Tells whether the method consumes, borrows or mutably borrows its value | Read the signature |

* Keep in mind the "left to right" and "right to left" way of reading code.













<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Exercises

For each exercise, use only VS Code and the Standard Library documentation, the way Marty did. The Rust Playground is there to check your answers, not to find them.

The solutions are below each exercise, and also in the `ep03_ex*.rs` files of the [Cargo project](https://github.com/40tude/40tude.github.io/tree/master/docs/06_programmation/rust/021_doc/assets/code){:target="_blank"} of the series.




<!-- ###################################################################### -->
### Exercise 00: Basic Navigation
{: .no_toc }

<!-- **Objective:** Get comfortable with basic documentation navigation -->

Given the following code:
```rust
fn main() {
    let text = String::from("Hello Rust");
    let uppercase = text.to_uppercase();
    println!("{}", uppercase);
}
```

**Tasks:**
1. Use the std documentation to find the `.to_uppercase()` method. On which type is it actually defined? (Hint: check which section it appears in for `String`)
2. **Read** its complete signature. What type does it return?
3. Does this method take `self`, `&self`, or `&mut self`? What does this mean for `text` after the call?

<!-- **What you'll learn:** Basic navigation, understanding "Methods from Deref" sections, reading simple signatures -->

<details markdown="1">
<summary>Solution</summary>

1. `.to_uppercase()` is not in the "Methods" section of `String`. It appears in `Methods from Deref<Target = str>`: it is defined on `str`. Deref coercion turns our `&String` into a `&str`.
2. `pub fn to_uppercase(&self) -> String`. It returns a brand new `String`.
3. It takes `&self`: it only borrows `text`. We can still use `text` after the call.

</details>














<!-- ###################################################################### -->
### Exercise 01: Following Deref Chains and Traits
{: .no_toc }

<!-- **Objective:** Follow Deref chains and understand traits -->

Given the following code:
```rust
fn main() {
    let numbers = vec![1, 2, 3, 4, 5];
    let sum: i32 = numbers.iter().sum();
    println!("Sum: {}", sum);
}
```

**Tasks:**
1. Use VS Code (hover + F12) and the documentation to trace the complete path:
   - What exactly does `.iter()` return? (full type with lifetime)
   - On which trait is the `.sum()` method defined?
   - Verify that the type returned by `.iter()` actually implements that trait
2. In the `.sum()` signature, what does `Self::Item` mean?
3. Bonus: Why can we call `.iter()` on a `Vec` when it's actually a slice method?
4. Bonus: `.iter()` yields `&i32`, yet `.sum()` gives an `i32`. How is that possible? (Hint: check the "Trait Implementations" section of `i32`)

<!-- **What you'll learn:** Following Deref coercions, understanding traits, reading associated types -->

<details markdown="1">
<summary>Solution</summary>

1. The path:
   - `.iter()` is a slice method, reached through deref coercion. It returns `std::slice::Iter<'_, i32>`.
   - `.sum()` is defined on the `Iterator` trait (the tooltip starts with `core::iter::traits::iterator::Iterator`).
   - On the `std::slice::Iter` page, the "Trait Implementations" section shows `impl<'a, T> Iterator for Iter<'a, T>` with `type Item = &'a T`. So our iterator yields `&i32`.
2. The signature of `.sum()` is `fn sum<S>(self) -> S where Self: Sized, S: Sum<Self::Item>`. `Self::Item` is the type of the items the iterator yields. Here it is `&i32`.
3. `Vec<T>` implements `Deref<Target = [T]>`. This is why `.iter()` appears in the section `Methods from Deref<Target = [T]>` of the `Vec` page.
4. `S` is `i32`, because we wrote `let sum: i32`. The constraint `S: Sum<Self::Item>` becomes `i32: Sum<&i32>`. On the `i32` page, the "Trait Implementations" section lists `impl<'a> Sum<&'a i32> for i32`: an `i32` knows how to sum references to `i32`. Without the annotation `: i32`, the compiler could not choose `S`, exactly like `.collect()`.

</details>







<!-- ###################################################################### -->
### Exercise 02: Complex Signatures with Where Clauses
{: .no_toc }

<!-- **Objective:** Dissect complex signatures with where clauses and closures -->

Given the following code:
```rust
fn main() {
    let words = vec!["rust", "is", "awesome"];
    let lengths: Vec<usize> = words
        .iter()
        .map(|w| w.len())
        .collect();
    println!("{:?}", lengths);
}
```

**Tasks:**
1. **Read** the complete signature of `.map()` in the documentation (including the where clause)
   - How many generic parameters does it have?
   - What does `FnMut(Self::Item) -> B` mean?
   - Why does it take `self` and not `&self`?
2. Trace the types through the chain:
   - Exact type returned by `.iter()`: ______
   - Type of `Self::Item` for this iterator: ______
   - Type `B` in our case (what the closure returns): ______
   - Type returned by `.map()`: ______
3. **Read** the signature of `.collect()`. Why do we sometimes need to explicitly annotate the type `Vec<usize>`?

<!-- **What you'll learn:** Reading complex signatures, understanding closure traits (FnMut), following type transformations -->

<details markdown="1">
<summary>Solution</summary>

1. The signature is `fn map<B, F>(self, f: F) -> Map<Self, F> where Self: Sized, F: FnMut(Self::Item) -> B`.
   - 2 generic parameters: `B` and `F`.
   - `FnMut(Self::Item) -> B`: `F` is something we can call (a closure), which may modify what it captures, takes one item of the iterator and returns a `B`.
   - `self` by value: `.map()` consumes the original iterator and stores it inside the `Map` it returns.
2. The types:
   - `.iter()` returns `std::slice::Iter<'_, &str>` (`words` is a `Vec<&str>`)
   - `Self::Item` is `&&str`: a reference to each `&str` of the vector
   - `B` is `usize`, the return type of `str::len()`. Method calls [dereference]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#pointer-dereferencing) `w` automatically
   - `.map()` returns `Map<Iter<'_, &str>, {closure}>`
3. `.collect()` returns a `B` where `B: FromIterator<Self::Item>`. `B` is chosen by the caller: `Vec<usize>`, `HashSet<usize>`, `VecDeque<usize>`... Nothing in the chain says which one we want, so the annotation `Vec<usize>` on `lengths` gives the answer.

</details>







<!-- ###################################################################### -->
### Exercise 03: Who Takes What?
{: .no_toc }

<!-- **Objective:** Read the receiver of a method (self, &self, &mut self) and find where the method is defined -->

Given the following code:
```rust
fn main() {
    let mut names = vec![String::from("Marty"), String::from("Emmett")];
    names.push(String::from("Jennifer"));
    let count = names.len();
    let first = names.first();
    let joined = names.join(", ");
    println!("{count} {first:?} {joined}");

    for name in names {
        println!("{name}");
    }
    println!("{}", names.len());
}
```

**Tasks:**
1. For each method (`.push()`, `.len()`, `.first()`, `.join()`), find in the docs whether it takes `self`, `&self` or `&mut self`, and on which page it is defined: `Vec` itself, or the slice `[T]` through "Methods from Deref"
2. Without compiling, explain why the last line doesn't compile
3. Give two fixes

<!-- **What you'll learn:** Reading the receiver of a method, connecting ownership errors to signatures -->

<details markdown="1">
<summary>Solution</summary>

1. The receivers:
   - `.push()`: `fn push(&mut self, value: T)`, defined on `Vec`. A mutable borrow, that's why `names` is declared with `let mut`
   - `.len()`: `fn len(&self) -> usize`, defined on `Vec`. A simple borrow
   - `.first()`: `fn first(&self) -> Option<&T>`, defined on `[T]`, listed in "Methods from `Deref<Target = [T]>`" on the `Vec` page (see [Episode 01]({%link docs/06_programmation/rust/021_doc/doc_01.md%})). A simple borrow
   - `.join()`: `fn join<Separator>(&self, sep: Separator) -> ...`, also defined on `[T]` and reached through `Deref`. A simple borrow
2. The `for` loop calls `.into_iter()` on `names`, and `IntoIterator::into_iter` takes `self`: the loop consumes the vector. After the loop, `names` no longer exists, so `names.len()` fails. The compiler says it in its own words: `error[E0382]: borrow of moved value: names`, with the note "`names` moved due to this implicit call to `.into_iter()`"
3. Two fixes:
   - Borrow the vector in the loop: `for name in &names`. The loop then iterates over `&String` and `names` is still usable afterward
   - Read what we need before the loop: `let total = names.len();`, then let the loop consume `names` and print `total`

</details>







<!-- ###################################################################### -->
### Exercise 04: Autonomous Investigation (Bonus)
{: .no_toc }

<!-- **Objective:** Put everything together with autonomous investigation -->

Here's some code that doesn't compile:
```rust
fn main() {
    let data = vec![Some(1), None, Some(3)];
    let filtered: Vec<i32> = data
        .iter()
        .filter(|x| x.is_some())
        .collect();
}
```

**Tasks:**
1. Without compiling, use **only the documentation** to explain why this code doesn't compile
2. Find at least 2 different solutions by navigating the docs (hints: look at `.flatten()`, `.filter_map()`, or pattern matching in the closure). Watch out: with some of them, the items are still references (`&i32`) and you will also need `.copied()`. The documentation tells you which ones.
3. For each solution, explain the type transformations at each step

<!-- **What you'll learn:** Autonomous investigation, solving real problems, mastering documentation navigation -->

<details markdown="1">
<summary>Solution</summary>

1. `data` is a `Vec<Option<i32>>`, so `.iter()` yields `&Option<i32>`. The signature of `.filter()` is `fn filter<P>(self, predicate: P) -> Filter<Self, P> where P: FnMut(&Self::Item) -> bool`: it keeps or drops items but never changes their type. The chain still yields `&Option<i32>`. `.collect()` needs `Vec<i32>: FromIterator<&Option<i32>>`, but on the `Vec` page, "Trait Implementations" only lists `impl<T> FromIterator<T> for Vec<T>`: a `Vec<i32>` is built from `i32` items, nothing else.
2. Some solutions:
   - `data.iter().filter_map(|x| *x).collect()`
   - `data.iter().filter_map(|&x| x).collect()` (the same, with pattern matching in the closure)
   - `data.iter().flatten().copied().collect()`
   - `data.into_iter().flatten().collect()` (but `data` can no longer be used afterward)
3. The transformations:
   - `.filter_map()` expects `F: FnMut(Self::Item) -> Option<B>`. The closure receives a `&Option<i32>` and returns an `Option<i32>` (`*x` works because `Option<i32>` is `Copy`). `filter_map` keeps the `Some` values and unwraps them: `B` is `i32`.
   - `.flatten()` requires `Self::Item: IntoIterator`. On the `Option` page, "Trait Implementations" lists `impl<'a, T> IntoIterator for &'a Option<T>` with `type Item = &'a T`. After `.flatten()` we get `&i32`, and `.copied()` turns each `&i32` into an `i32`.
   - `.into_iter()` on a `Vec<Option<i32>>` yields `Option<i32>`. `impl<T> IntoIterator for Option<T>` has `type Item = T`, so `.flatten()` directly yields `i32`.

</details>





<!-- ###################################################################### -->
<!-- ###################################################################### -->
## To Be Continued

In this episode we built one more reflex:
* **Read** a compiler error from the top, then check in the documentation whether a method takes `self`, `&self` or `&mut self`.

{: .important }
> This is the end of 🟢 Part 1. We now have everything we need to read the documentation in our everyday Rust code. Just starting with Rust? Stop here, practice, and come back later for Parts 2 and 3.

In [Episode 04]({%link docs/06_programmation/rust/021_doc/doc_04.md%}) we start 🔵 Part 2 and tackle generics, `where` clauses and the `Fn` traits.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 02: What does iter() return?]({%link docs/06_programmation/rust/021_doc/doc_02.md%}) | [Episode 04: Generics and trait bounds →]({%link docs/06_programmation/rust/021_doc/doc_04.md%}) |
