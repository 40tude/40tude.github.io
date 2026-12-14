---
published: true
lang: en-US
layout: default
title: "How to Read the Rust std Documentation - 02"
description: "How to read the Rust std documentation, episode 02: what does iter() return, how the compiler reads our code, fixing a compilation error, the Part 1 exercises."
image: docs/06_programmation/rust/021_doc/assets/img00.webp
parent: "Rust"
nav_order: 112
date:               2025-11-05 17:00:00
last_modified_date: 2026-12-14 16:35:25
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }



## This is Episode 02
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **3 parts** and **5 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: Navigation Basics.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/021_doc/doc_00.md%}): Introduction, setup, hovering in VS Code, searching the docs, the sections of a documentation page.
> * [Episode 01]({%link docs/06_programmation/rust/021_doc/doc_01.md%}): The anatomy of a documentation page in detail, the Methods from Deref section, and deref coercion in action.
> * [Episode 02]({%link docs/06_programmation/rust/021_doc/doc_02.md%}) **(you are here)**: What does `.iter()` return? How the compiler reads our code, fixing a compilation error with the docs, and the Part 1 exercises.
>
> **🔵 Part 2: Generics and Trait Bounds**
> * [Episode 03]({%link docs/06_programmation/rust/021_doc/doc_03.md%}): Generic signatures, `where` clauses and the `Fn` traits.
>
> **🔴 Part 3: Advanced Patterns**
> * [Episode 04]({%link docs/06_programmation/rust/021_doc/doc_04.md%}): Associated types, lifetimes, `?Sized`, marker traits, a complete analysis of our code, and a cheat sheet.


<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

- `Vec` has no `.iter()`: deref coercion finds the one of the slice `[T]`, which returns `std::slice::Iter<'_, T>`
- **The trick:** hover over the **next** method in the chain to understand what the **previous** one must return
- "Trait Implementations" confirms that `Iter` implements `Iterator` and gives its `Item` type
- The compiler reads our code in both directions: from the left (what we start with) and from the right (what we want: `let result: Vec<i32>` or the turbofish `::<>`)
- "Use of moved value": read the error from the top, then the signature. `self` consumes, `&self` borrows, `&mut self` mutably borrows
- A `for` loop calls `.into_iter()`: write `for x in &v` to keep `v`
- Exercises close 🟢 Part 1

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
## 🟢 Part 1 (continued): Our First Investigation














<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## What Does `.iter()` Return?

<!-- ###################################################################### -->
### The Question
{: .no_toc }

**Marty:** Alright, in the code we have `numbers.iter()`. What does that return? How do I find out?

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

<!-- ###################################################################### -->
### Step 1: Hover Over `.iter()`
{: .no_toc }

**Emmett:** Let's use VS Code first. Put your cursor on `.iter()` and hover over it. Alternatively you can right click on `.iter()` then select **F12** (Go to Definition), or click on `.iter()` and press **F12** directly.

<div align="center">
<img src="./assets/img07.webp" alt="Right-click on .iter() in VS Code with Go to Definition highlighted" width="600" loading="lazy"/><br/>
<span>Right click on <code>.iter()</code></span>
</div>

**Marty:** If I hover over `.iter()` and **read** the content of the IntelliTooltip

<div align="center">
<img src="./assets/img21.webp" alt="VS Code hover on iter(): core::slice, pub const fn iter(&self), returns an iterator over the slice, T = Option of i32" width="600" loading="lazy"/><br/>
<span>IntelliTooltip, Intellisense or Hover Information</span>
</div>


It says... `pub const fn iter(&self) -> Iter<'_, T>`. It is always the same thing. It doesn't help at all. What is the `Iter<'_, T>`?


<!-- ###################################################################### -->
### Step 2: Read the Tooltip, Line by Line
{: .no_toc }

**Emmett:** No! Again, **read** the content! Do **NOT** look at it. Say it aloud from the very beginning, trust me this helps.

**Marty:** Ok... I **read** `core::slice` then `impl<T> [T]` then `pub const fn iter(&self) -> Iter<'_, T>` and finally `T = Option<i32>`. I guess there is a bug somewhere: we lost the vector and we get a slice instead...



<!-- this is again a consequenceYou heard about it when you read TRPL book in Chapters 4, 8 and 15.  -->
<!-- Do you remember what you learn in TRPL book about `&String` and `&str`? No? I guess you know what to read tonight in your bed... -->

**Emmett:** Ah! That's much better. No, this is not a bug, this is the expression of a feature and a great feature of the language, if you ask me. We already talked about it. Yes, I talk again about our friend deref coercion. Anyway, let me explain what you just **read**:
* Line 1: `core::slice`
    * Module location: The [method]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) `.iter()` which will be [invoked]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) is defined in the module `core::slice`. The Rust Standard Library's slice implementation.
* Line 2: `impl<T> [T]`
    * Implementation block. This is an implementation of methods for the slice `[]` containing things of type `T`, aka `[T]`.
    * **Read** it as: "implementation of generic type [parameter]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) `T` for slice of `T`". This means the `.iter()` method is defined on the slice type itself, not on `Vec`.
* Line 3: `pub const fn iter(&self) -> Iter<'_, T>`
    * This is the method signature
    * `pub`: publicly accessible
    * `const fn`: can be [called]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) in constant contexts (more on this later)
    * `&self`: takes a **reference** to the slice
    * `-> Iter<'_, T>`: returns an iterator over type `T` with an elided lifetime (`'_`)
* Line 4: `T = Option<i32>`
    * Type substitution. In our specific case, the generic `T` has been substituted with `Option<i32>`
    * This shows what concrete type is being used in our particular call

The story told in these four lines is as follows: "This is the `iter()` method from the `core::slice` module, implemented on the slice type [T]. In your code, `T` is `Option<i32>`, so you're calling `.iter()` on a slice of `Option<i32>` (i.e., `[Option<i32>]`), which returns an `Iter<'_, Option<i32>>`."



**Marty:** And this is exactly what usually happens. It doesn't help at all because at the end of the day the question remains: What is `Iter<'_, T>`?

**Emmett:** I disagree, you've made progress since now you know that the `.iter()` is **NOT** applied over a vector but over a slice and you understand that you will get `Iter<'_, Option<i32>>`. Not that bad if you realize that, so far, you just moved the mouse over `.iter()`.


<!-- ###################################################################### -->
### Step 3: The Trick of the Day, Read the Next Method
{: .no_toc }

**Marty:** Ok... But, sorry to insist, what is `Iter<'_, T>` and what am I supposed to do now?

**Emmett:** Here is <span style="color:orange"><b>THE trick of the day</b></span>. Move the cursor over `.map()` and **read** the tooltip.

<div align="center">
<img src="./assets/img37.webp" alt="VS Code hover on map(): core::iter::traits::iterator::Iterator, pub fn map with its signature and description" width="600" loading="lazy"/><br/>
<!-- <span>Click the link <code>Iter</code> at the bottom of the tooltip</span> -->
</div>


**Marty:** Your wish is my command. I **read**

* **Line 1:** `core::iter::traits::iterator::Iterator`. This tells us we're looking at documentation for the `map` method from the `Iterator`. At this point, I'm not sure I know what an `Iterator` is. However I know it is one of the core elements of the Rust language since it is available "before" (or outside) the `std` crate... Anyway, the full path shows it's in the core library, under iter, then traits, then iterator. On the Standard Library documentation home page, `core` is at the same level as `std`. These are 2 different beasts.

<div align="center">
<img src="./assets/img40.webp" alt="Home page of the Rust core library documentation, Crate core 1.91.1" width="600" loading="lazy"/><br/>
<!-- <span>Click the link <code>Iter</code> at the bottom of the tooltip</span> -->
</div>

* **Line 2:** `pub trait Iterator`. Now I know. `Iterator` is a trait, not a struct or a concrete type. This is the actual trait declaration. It's public, meaning I can use it in my code. All types that implement this trait get access to its methods, including `map`.
* **Line 3:** `pub fn map<B, F>(self, f: F) -> Map<Self, F>`. This is the method signature. Breaking it down it comes:
    - `pub fn map` means it's a public [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) called `map`

At this point, the rest looks to me like Klingon.



<!--

**Line 3:** `pub fn map<B, F>(self, f: F) -> Map<Self, F>`. This is the method signature. Breaking it down it comes:
    - `pub fn map` means it's a public function called `map`
    - `<B, F>` introduces two generic type parameters:
        - `B` is the type that our closure will return
        - `F` is the type of the closure itself
    - `(self, f: F)` shows it takes two parameters:
    - `self` - the iterator itself, taken by value (so we consume the iterator when we call `map`)
    - `f` - a closure of type `F`
    - `-> Map<Self, F>` shows it returns a `Map` struct that wraps our original iterator and the closure. This `Map` is itself an iterator that produces transformed values."

**Line 4: `where`**
> "The `where` clause is about to list the constraints or requirements for our generic types."

**Line 5: `Self: Sized,`**
> "This requires that the implementing type has a known size at compile time. Most iterators are sized, so this is usually automatically satisfied."

**Line 6: `F: FnMut(Self::Item) -> B,`**
> "This is the crucial constraint! It says:
> - `F` must implement `FnMut` - meaning it's a closure that can be called mutably (it might need to mutate its captured environment)
> - It takes `Self::Item` as input - that's the type of item our iterator produces
> - And returns `B` - our output type
> In plain English: the closure must accept one item from the iterator and return something of type `B`."


-->


<!-- ###################################################################### -->
### Step 4: Check What `Iter` Yields
{: .no_toc }

**Emmett:** That's OK. What do you keep in mind? What `.map()` expects to act on?

**Marty:** I understand `.map()` acts on an iterator. According to the text it even transforms one iterator into another one. Ah OK, I get it. Since `.map()` expects an `Iterator` I need to check that the `Iter<'_, Option<i32>>` implements the `Iterator` trait and if so, **read** what it yields.

So I go on the page with the Standard Library documentation, press `/`, type `Iter`, select the `std::slice::Iter`, press `ENTER`

<div align="center">
<img src="./assets/img38.webp" alt="Rust documentation search for Iter listing many Iter structs, std::slice::Iter, immutable slice iterator, highlighted" width="600" loading="lazy"/><br/>
<!-- <span>Click the link <code>Iter</code> at the bottom of the tooltip</span> -->
</div>


In the side bar of the `std::slice::Iter`, I find the `Trait Implementations` section. Tadaa! The struct implements the `Iterator` trait and the type of the item it iterates over is `&'a T`. So in my case it will return `&Option<i32>`.

<div align="center">
<img src="./assets/img39.webp" alt="Trait Implementations of slice Iter: impl Iterator for Iter with type Item = &'a T framed in green" width="600" loading="lazy"/><br/>
<!-- <span>Click the link <code>Iter</code> at the bottom of the tooltip</span> -->
</div>




**Emmett:** Well done Sherlock! This concludes our first investigation. Yes, in our code the iterator returned by `.iter()` yields `&Option<i32>`.


{: .fortytude-title }
> Remember the trick
>
> When the return type of a method is obscure, hover over the **next** method in the chain and **read** what it expects.
>
> Here `.map()` told us to look for an `Iterator`, and the `Trait Implementations` section of `Iter` gave us the answer.



Before we move on I would like to emphasize how important the "trick of the day" is, and help you start thinking like a compiler...















<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## How the Rust Compiler Reads Our Code: A Dance Between Both Directions

When we look at a chain of method calls like:
```rust
numbers.iter().map(|&opt| ...)
```

We might wonder: does the compiler read left-to-right or right-to-left? The answer is **it performs a sophisticated dance between both directions**, and understanding this can help us debug type errors.

This is a simplified picture. Under the hood, the compiler collects constraints on every type and solves them together. But the picture of two directions is accurate enough to read code and error messages, so let's use it.








<!-- ###################################################################### -->
### The Two-Phase Analysis
{: .no_toc }

**Phase 1: Left-to-right type propagation (the "what do we have?")**

```text
numbers.iter() -> returns Iter<'_, Option<i32>>
```

At this point, the compiler knows:
- `numbers` is a `Vec<Option<i32>>`
- `.iter()` is not defined on `Vec<T>`, but deref coercion gives access to the one defined on the slice `[T]`, which returns `std::slice::Iter<'_, T>`
- So we have an `Iter<'_, Option<i32>>`

**Phase 2: Right-to-left constraint checking (the "what do we need?")**
```text
.map(|&opt| ...) <- needs an Iterator
```
Now the compiler checks:
- `.map()` is a method of the `Iterator` trait
- Does `Iter<'_, Option<i32>>` implement `Iterator`?
- Yes! Because `Iter` has `impl<'a, T> Iterator for Iter<'a, T>`








<!-- ###################################################################### -->
### A Mental Model for Compiler Thinking
{: .no_toc }

I like to imagine the compiler having an internal conversation: "I see `.map()` being called. `.map()` requires an `Iterator`. Let me check what's to the left... Ah, it's `numbers.iter()` which returns `Iter`. Does `Iter` implement `Iterator`? *Checks trait implementations* Yes! Perfect match."

Or in flowchart form:

```text
[.map() needs Iterator] ← checks → [numbers.iter() returns Iter]
              ↑                                    ↑
         "I need this"                      "I provide this"
              ↓                                    ↓
         [Trait constraint] ← matches → [Trait implementation]
```






<!-- ###################################################################### -->
### A Concrete Example of This Dance
{: .no_toc }

Consider this slightly problematic code:

```rust
let numbers = vec![1, 2, 3];
let result = numbers.iter().map(|x| x * 2).collect();
// Error: type annotations needed
```

Here's what happens:

1. **Left-to-right**: `numbers.iter()` → `Iter<'_, i32>`
2. **Left-to-right**: `.map(|x| x * 2)` → `Map<Iter<'_, i32>, {closure}>`, an iterator that yields `i32` values
3. **Right-to-left**: `.collect()` ← needs to know what to collect into. Simplified, its signature is `fn collect<B>(self) -> B where B: FromIterator<Self::Item>`: the return type `B` is chosen by the caller. It could be a `Vec<i32>`, a `HashSet<i32>`, a `VecDeque<i32>`...
4. **Stalemate!** Nothing on the right side says which one we want, since `result` has no type. The compiler refuses to guess.

The fix is to give the compiler the missing information, in one of two places:
- On the variable: `let result: Vec<i32> = numbers.iter().map(|x| x * 2).collect();`
- On the method, with the **turbofish** [syntax]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic) `::<>`: `let result = numbers.iter().map(|x| x * 2).collect::<Vec<i32>>();`

In both cases `Vec<_>` works too: the compiler already knows the items are `i32`, it only needs to know the collection.





<!-- ###################################################################### -->
### Why This Matters for Learning
{: .no_toc }

Understanding this bidirectional analysis helps you:

1. **Decode error messages better**: When Rust says "expected X, found Y", it's often because the left-to-right and right-to-left analyses didn't match up.
2. **Write clearer code**: Sometimes adding a type annotation at the right place gives the compiler the missing piece, and both directions meet:
   ```rust
   let filtered: Vec<_> = numbers.iter().map(...).collect();
   // The annotation helps `.collect()` know what to produce
   ```
3. **Appreciate Rust's type inference**: It's not just "guess what I mean". It's a systematic process of matching constraints.












<!-- ###################################################################### -->
### Visual Metaphor
{: .no_toc }

Think of it like two people building a bridge from opposite sides of a river:
- **Left side builder** (your code's beginning): "I'm starting with `numbers.iter()`"
- **Right side builder** (your code's end): "I need to end with something collectible into `Vec<Option<i32>>`"
- **Middle pieces** (method chains): Must connect both sides properly
- **Compiler**: The engineer checking that all pieces align perfectly


<div align="center">
<img src="./assets/img46.webp" alt="Aerial view of a cable-stayed bridge under construction over a river, its deck not yet joined" width="600" loading="lazy"/><br/>
<span>Both halves must meet in the middle. So must the types.</span>
</div>



<!-- ###################################################################### -->
### Do you remember the time (MJ, 1992)
{: .no_toc }

Remember math tests in school? In the problem set there were always one or two questions easier than the others. Typically: "Show that $$x = 42$$." That was cool because we already knew the answer. We could get there however we wanted, but we knew where we had to land, and as soon as we got there we could move on to the next question.

Here, checking what `.map()` expects plays the same role: we know the destination is an `Iterator`. All we have to do is find a path from `numbers` to it: deref coercion from `Vec` to slice, `.iter()` on the slice, then the `Iterator` implementation of `Iter`. Anyway, you get the idea...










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

The solutions are below each exercise, and also in the `ep02_ex*.rs` files of the [Cargo project](https://github.com/40tude/40tude.github.io/tree/master/docs/06_programmation/rust/021_doc/assets/code){:target="_blank"} of the series.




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

In this episode we built four reflexes:
* **Read** the tooltip line by line, from the very beginning: module, `impl` block, signature, type substitution.
* When the return type of a method is obscure, hover over the **next** method in the chain and **read** what it expects.
* Check the "Trait Implementations" section of a type to confirm it implements a trait and to read its associated types (`Target`, `Item`).
* **Read** a compiler error from the top, then check in the documentation whether a method takes `self`, `&self` or `&mut self`.

{: .important }
> This is the end of 🟢 Part 1. We now have everything we need to read the documentation in our everyday Rust code. Just starting with Rust? Stop here, practice, and come back later for Parts 2 and 3.

We can navigate the docs and follow a chain of method calls. In [Episode 03]({%link docs/06_programmation/rust/021_doc/doc_03.md%}) we start 🔵 Part 2 and tackle generics, `where` clauses and the `Fn` traits.
