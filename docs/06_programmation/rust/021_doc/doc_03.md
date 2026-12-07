---
published: true
lang: en-US
layout: default
title: "How to Read the Rust std Documentation - 03"
description: "How to read the Rust std documentation, episode 03: fixing a compilation error with the docs, then generic signatures, where clauses and Fn traits."
image: docs/06_programmation/rust/021_doc/assets/img00.webp
parent: "Rust"
nav_order: 113
date:               2025-11-05 17:00:00
last_modified_date: 2026-12-07 18:59:10
---


# How to Actually Read Rust's Standard Library Documentation
{: .no_toc }

How to read the Rust std documentation, episode 03: fixing a compilation error with the docs, then generic signatures, where clauses and Fn traits.
{: .lead }



## This is Episode 03
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **5 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/021_doc/doc_00.md%}): Introduction, setup, and first steps in Part 1: hovering in VS Code, searching the docs, the sections of a documentation page.
> * [Episode 01]({%link docs/06_programmation/rust/021_doc/doc_01.md%}): Part 1, continued. The anatomy of a documentation page in detail, the Methods from Deref section, and deref coercion in action.
> * [Episode 02]({%link docs/06_programmation/rust/021_doc/doc_02.md%}): Part 1, continued. What does `.iter()` return? How the compiler reads our code, and the Part 1 exercises.
> * [Episode 03]({%link docs/06_programmation/rust/021_doc/doc_03.md%}) **(you are here)**: Part 1.5 and Part 2. Fixing a compilation error with the docs, then generics, `where` clauses and the `Fn` traits.
> * [Episode 04]({%link docs/06_programmation/rust/021_doc/doc_04.md%}): Part 3 and wrap-up. Associated types, lifetimes, `?Sized`, marker traits, a complete analysis of our code, and a cheat sheet.


<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

- In [Episode 02]({%link docs/06_programmation/rust/021_doc/doc_02.md%}) we investigated `.iter()`, saw how the compiler reads our code, and practiced navigation
- Now we fix a compilation error using the docs, then we read generic signatures: `<T, F, B>`, `where` clauses, `Fn` / `FnMut` / `FnOnce`

<div align="center">
<img src="./assets/img00.webp" alt="Back to the Future style poster Rust to the Future: a puzzled young developer at a laptop and an older man holding a glowing Rust book" width="600"/><br/>
<span>Great Scott!</span>
</div>


<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 🟢 Part 1.5 : Fixing a Compilation Error Using the Documentation

**Marty:** Hey Doc, I was following a tutrial last day, I wrote this code and it doesn't compile. I'm trying to convert a list of words to uppercase and then print the original list. Sounds simple enough, right?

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

```
error[E0382]: use of moved value: `words`
  --> src/main.rs:12:17
   |
2  |     let words = vec!["hello", "world", "rust"];
   |         ----- move occurs because `words` has type `Vec<&str>`,
   |               which does not implement the `Copy` trait
...
4  |     let result: Vec<String> = words
   |                               ----- value moved here
...
12 |     for word in words {
   |                 ^^^^^ value used here after move
```

I don't get it. Why is `words` "moved"? I just wanted to iterate over it!

**Emmett:** This a perfect opportunity to use the Standard Library documentation to understand what's happening. Let's be methodical. The compiler says "value moved here" and points to line 4 where you call `.into_iter()`. Let's investigate that method.

**Marty:** Okay, I'll hover over `.into_iter()` in VS Code...

<div align="center">
<img src="./assets/img47.webp" alt="VS Code hover on .into_iter() of a Vec of String: impl IntoIterator for Vec, creates a consuming iterator" width="600" loading="lazy"/><br/>
<span>Hovering over <code>.into_iter()</code></span>
</div>

I **read**

```rust
alloc::vec::Vec
impl<T, A> IntoIterator for Vec<T, A>
fn into_iter(self) -> Self::IntoIter
where
    // Bounds from impl:
    A: Allocator,
T = &str, A = Global
```



**Emmett:** Stop right there! What do you see in the signature? Look at the parameter.

**Marty:** It says `fn into_iter(self)`. Oh! It takes `self`, not `&self`. That means...

**Emmett:** Exactly! It takes **ownership** of `self`. When you call `words.into_iter()`, you're giving away ownership of `words`. After that line, `words` no longer exists — it has been consumed to create the iterator.

**Marty:** So that's why I can't use `words` in the `for` loop later. It's gone!

**Emmett:** Precisely. By the way you didn't **read** all the tooltip. You forgot the example and the line of text right before it. Can you read it now?

**Marty:** You are right. The line says... "Creates a consuming iterator, that is, one that moves each value out of the vector (from start to end). The vector cannot be used after calling this." Oops, they could not be more specific. I must slow down and take the time to **read** what is written. It reminds me of math exams where I used to skim the instructions, rush into solving the equations, and then realize ten minutes later that I was completely off track because I had missed a key detail that was right there in the text.

**Emmett:** Can you show me how you would find out the method`.into_iter()` in the Standard Library documentation?

**Marty:** In the browser, on any tab where a page of the Standard Library is display, I press `/`, enter `into_iter`. Wow! It’s packed tonight at the club entrance.

<div align="center">
<img src="./assets/img48.webp" alt="Rust documentation search for into_iter: many IntoIter structs and into_iter methods, std::vec::Vec::into_iter highlighted" width="600" loading="lazy"/><br/>
<span>Searching for <code>into_iter</code></span>
</div>

I use the down arrow ⬇️, highlight the line `method std::vec::Vec::into_iter`, press ENTER, land on the page

<div align="center">
<img src="./assets/img49.webp" alt="Documentation of impl IntoIterator for Vec: fn into_iter, its example, type Item = T and type IntoIter" width="600" loading="lazy"/><br/>
<!-- <span>Searching for <code>into_iter</code></span> -->
</div>


{: .warning-title }
> `alloc::` vs `std::` — Don't Panic!
>
> When hovering over types like `Vec` or `String` in VS Code, you might see paths starting with `alloc::` (e.g., `alloc::vec::Vec`), while the online documentation shows `std::vec::Vec`. Don't worry — they're the same type!
>
> Rust's standard library is organized in layers:
> - **`core`** — Minimal, no memory allocation (primitives, `Option`, `Result`, `Iterator`...)
> - **`alloc`** — Adds heap allocation (`Vec`, `String`, `Box`...)
> - **`std`** — Full standard library, re-exports everything from `core` and `alloc`
>
> VS Code shows the *source location* (`alloc::`), while the docs show the *public API path* (`std::`). When searching the documentation, always use `std::`. Both refer to exactly the same code.







**Emmett:** Now, let's find an alternative. You want to iterate over the vector **without** consuming it. What method did we use earlier in this guide?

**Marty:** We used `.iter()`! Let me check its signature in the documentation. I'll go to [doc.rust-lang.org/std](https://doc.rust-lang.org/std/), search for `Vec`, and look for the `iter` method.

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

Let me run it... It compiles! Output:

```
Uppercase: ["HELLO", "WORLD", "RUST"]
Original: hello
Original: world
Original: rust
```

**Emmett:** Perfect. Let's recap what we just learned:

| Method | Signature | What it does |
|--------|-----------|--------------|
| `.into_iter()` | `fn into_iter(self)` | **Consumes** the collection, yields owned items |
| `.iter()` | `fn iter(&self)` | **Borrows** the collection, yields references |
| `.iter_mut()` | `fn iter_mut(&mut self)` | **Mutably borrows**, yields mutable references |

The key insight is that **the signature tells you everything**. When you see `self` — ownership is transferred. When you see `&self` — it's just a borrow. When you see `&mut self` — it's a mutable borrow.

**Marty:** So every time I get a "use of moved value" error, I should check whether the method I'm calling takes `self` or `&self`?

**Emmett:** Exactly! And now you know how to find that information in the documentation. This pattern will save you countless hours of confusion. The compiler error told you **what** happened ("value moved here"), and the documentation told you **why** (`.into_iter()` takes `self`).

**Marty:** This is actually really helpful. The error message suddenly makes much more sense when I understand the method signatures.

**Emmett:** That's the power of **reading** the Standard Library documentation. The compiler and the docs work together — the compiler tells you something's wrong, and the docs explain the underlying design that caused it. Once you connect those dots, Rust becomes much less mysterious.
















<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 🔵 Part 2: Intermediate — Generics and Trait Bounds




<!-- ###################################################################### -->
### The Map Method: Our First Generic Signature
{: .no_toc }

**Marty:** Okay, next up is `.map()`.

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



Let me hover over it...

<div align="center">
<img src="./assets/img43.webp" alt="VS Code hover on map(): pub trait Iterator, pub fn map, Self = Iter of Option of i32, takes a closure and creates an iterator" width="600" loading="lazy"/><br/>
<!-- <span>Click the link <code>Iter</code> at the bottom of the tooltip</span> -->
</div>


```rust
core::iter::traits::iterator::Iterator
pub trait Iterator
pub fn map<B, F>(self, f: F) -> Map<Self, F>
where
    Self: Sized,
    F: FnMut(Self::Item) -> B,
Self = Iter<'_, Option<i32>>, B = Option<i32>, F = impl FnMut(&Option<i32>) -> ...
```


Hmm, Emmett... What is all this?


**Emmett:** Now we're getting somewhere! You already commented the first 2 lines. I will not repeat what you said. Let's break down the signature piece by piece.

```rust
pub fn map<B, F>(self, f: F) -> Map<Self, F>
```

This declares a method called `map` with:
- **Two type parameters**: `B` and `F` (in the angle brackets)
- **Takes ownership of self**: that's the `self` (not `&self`)
- **Takes a parameter `f`** of type `F`
- **Returns** `Map<Self, F>` — a new iterator type




**Marty:** What are `B` and `F`? Like, what do those letters mean?

**Emmett:** They're **generic type parameters** — placeholders for actual types. The letters are conventional:
- `T` = "Type" (the main/default generic)
- `B` = often "B" as in "the type we're mapping *to*" (think: A → B)
- `F` = "Function" (for closures/function parameters)
- `E` = "Error"
- `K`, `V` = "Key", "Value" (for maps)


**Marty:** And why `B` and `F` are between brakets? What do they do there?

**Emmett:** In your own code, when you use a variable you need to declare it, you need to introduce it. Here, this is the same thing but at a higher level. Before to use a type parameter we need to declare it before we can use it.

This is important but you know what? What really matters is the **constraints** that the `where` clause put on the type parameters.








<!-- ###################################################################### -->
### Understanding `where` Clauses
{: .no_toc }

**Emmett:** Now look at the `where` clause:

```rust
where
    F: FnMut(Self::Item) -> B,
```

This says: "`F` must implement `FnMut(Self::Item) -> B`."

In plain English: "The function `f` must be something callable that:
- Takes one argument of type `Self::Item` (whatever the iterator yields)
- Returns something of type `B`
- Can be called multiple times (and might mutate its environment — that's what `Mut` means)"




**Marty:** What's `Self::Item`?

**Emmett:** `Self` refers to the type implementing this trait (in our case, `Iter<'_, Option<i32>>`). And `Item` is an **associated type** of the `Iterator` trait — it's the type of elements the iterator produces.

For our `Iter<'_, Option<i32>>`, the `Item` type is `&Option<i32>` — a reference to each element.




**Marty:** Wait, a **reference**? Not the actual `Option<i32>`?

**Emmett:** Right! Because `.iter()` **borrows** the collection. It gives you references (`&Option<i32>`) not owned values (`Option<i32>`). Now, let's look at that line:

```rust
.map(|&opt| opt.filter(|&n| n > 10))
```

The `|&opt|` uses **pattern matching** in the closure parameter. It says "take the reference, dereference it, and bind the result to `opt`." So `opt` is `Option<i32>`, not `&Option<i32>`.

**Marty:** Could I also write `|opt| (*opt).filter(...)`?

**Emmett:** Absolutely! Or even `|opt| opt.filter(...)` because of auto-deref. But for `Copy` types like `Option<i32>`, the `|&opt|` pattern is common and clean.








<!-- ###################################################################### -->
### The Three Fn Traits: `Fn`, `FnMut`, `FnOnce`
{: .no_toc }

**Marty:** You mentioned `FnMut`. On the other hand I also **read** about `Fn` and `FnMut`. What's the difference between `Fn`, `FnMut`, and `FnOnce`?

**Emmett:** Great question. These are the three closure traits:

| Trait | Can call... | Can mutate captured vars? | Can consume captured vars? |
|-------|-------------|---------------------------|----------------------------|
| [`Fn`](https://doc.rust-lang.org/std/ops/trait.Fn.html) | Multiple times | No | No |
| [`FnMut`](https://doc.rust-lang.org/std/ops/trait.FnMut.html) | Multiple times | Yes | No |
| [`FnOnce`](https://doc.rust-lang.org/std/ops/trait.FnOnce.html) | Once | Yes | Yes |

There's a hierarchy: `Fn` implies `FnMut`, which implies `FnOnce`. So if something requires `FnOnce`, you can pass any closure. If it requires `Fn`, you need a closure that doesn't mutate anything.

**Marty:** So `.map()` uses `FnMut` because it calls the closure multiple times (once per element I suspect), and the closure *might* need to mutate some state?

**Emmett:** Exactly! Even if your specific closure doesn't mutate anything, `.map()` is *designed* to accept closures that could. It's being flexible.









<!-- ###################################################################### -->
### Reading the `Option::filter` Signature
{: .no_toc }

**Marty:** Now let's tackle the scary one. The `filter` method on `Option`.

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

Here's what the docs show:

<div align="center">
<img src="./assets/img42.webp" alt="VS Code hover on filter(): core::option::Option, pub const fn filter, returns None if the option is None" width="600" loading="lazy"/><br/>
<!-- <span>Click the link <code>Iter</code> at the bottom of the tooltip</span> -->
</div>


```rust
core::option::Option
impl<T> Option<T>

pub const fn filter<P>(self, predicate: P) -> Self
where
    P: FnOnce(&T) -> bool + Destruct,
    T: Destruct,
```

Using the Standard Library documentation web page I make sure to filter the results and to restrict them to the crate `core`

<div align="center">
<img src="./assets/img44.webp" alt="Rust core library search for filter, search scope set to core and framed in green, Option::filter highlighted" width="600" loading="lazy"/><br/>
<!-- <span>Click the link <code>Iter</code> at the bottom of the tooltip</span> -->
</div>

If I click, I realize that the documentation slightly differs from what I can see int the code. For example `const` had been lost.

<div align="center">
<img src="./assets/img45.webp" alt="Documentation of Option::filter: returns None if None, otherwise calls predicate and keeps Some(t) if it returns true" width="600" loading="lazy"/><br/>
<!-- <span>Click the link <code>Iter</code> at the bottom of the tooltip</span> -->
</div>

Hey doc, do you know why?

**Emmett:** You are right and this is OK. In fact, Rust’s standard documentation often displays simplified function signatures, which is why `Option::filter` in the docs appears as a regular `fn` even though the source code defines it as a `const fn`. When browsing Rust’s source code (for example through an IDE with “Go to Definition”), you see the full internal version, including `pub const fn`, compiler attributes like `rustc_const_unstable`, and `[const]` trait bounds such as `[const] FnOnce`. These details are intentionally hidden in the public documentation because they are implementation-specific, may still be unstable, and would make the API harder to read. In short: the web documentation shows the stable, user-facing API, while the source reveals the full compiler-level definition.

Now, let's go line by line.

```rust
core::option::Option
impl<T> Option<T>

pub const fn filter<P>(self, predicate: P) -> Self
where
    P: FnOnce(&T) -> bool + Destruct,
    T: Destruct,
```

**Line 0: `core::option::Option`**
Easy. You already know. This is **where** the item lives, in the crate `core` in the module `option::Option`.


**Line 1: `impl<T> Option<T>`**

This tells you **where** this method is **defined**. It's in an `impl` block for `Option<T>`. As you know, now, the `<T>` means this works for any type `T` inside the `Option`.

**Line 2: `pub const fn filter<P>(self, predicate: P) -> Self`**

- `pub`: This method is public
- `const fn`: Can be called in **const contexts** (compile-time evaluation) — you can usually ignore this
- `filter<P>`: Method named `filter` with one type parameter `P`
- `(self, predicate: P)`: Takes ownership of `self` and a  [`predicate`]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#predicates) of type `P`
- `-> Self`: Returns the same type (`Option<T>`)

**Marty:** Wait, it takes `self` not `&self`? So it **consumes** the `Option`?

**Emmett:** Yes! Check the signature. When a method takes `self`, it takes ownership. That's why this works:

```rust
opt.filter(|&n| n > 10)  // opt is moved into filter
```

If `opt` were `&Option<i32>`, you couldn't call `filter` directly. You would need to clone or copy first. But since `Option<i32>` is `Copy` (because `i32` is `Copy`), the compiler handles this automatically for you.

**Lines 3-4: The `where` clause**

```rust
where
    P: FnOnce(&T) -> bool + Destruct,
    T: Destruct,
```

Let's parse `P: FnOnce(&T) -> bool + Destruct`:

- `P` must implement `FnOnce(&T) -> bool` — a function taking `&T` and returning `bool`
- `+ Destruct` — AND it must implement `Destruct`

**Marty:** What the heck is `Destruct`? I've never seen that.

**Emmett:** `Destruct` is a trait used for **const evaluation**. It basically means "this type can be dropped in a const context." For normal runtime code, **you can completely ignore it**. It's automatically implemented for pretty much everything.

When you see bounds like `Destruct`, `Sized`, or `Unpin`, and you're not doing advanced stuff (`const generics`, `custom DSTs`, `async`...), you can usually skip over them.

**Marty:** So practically speaking, the signature just tells "give me a function that takes a reference to the inner value and returns bool"?

**Emmett:** Exactly and this is one way to describe a predicate. Now, the `filter` method:
1. If `self` is `None`, returns `None`
2. If `self` is `Some(v)`, calls `predicate(&v)`
   - If true, returns `Some(v)`
   - If false, returns `None`

**Marty:** Oh! So in our code, `Some(1).filter(|&n| n > 10)` returns `None` because 1 is not greater than 10. And `Some(15).filter(|&n| n > 10)` returns `Some(15)`.

**Emmett:** You've got it!





<!-- ###################################################################### -->
### The Three Versions Explained
{: .no_toc }

**Marty:** The original code has three "same thing" versions:

```rust
// V1
.map(|&opt| opt.filter(|&n| n > 10))

// V2
.map(|opt| opt.filter(|&n| n > 10))

// V3
.map(|opt| opt.filter(|n| *n > 10))
```

What's the difference?

**Emmett:** They're all equivalent! Let me explain:

**V1:** `|&opt|`. We already talked about it. Destructure the reference immediately. `opt` is `Option<i32>`.

**V2:** `|opt|` — `opt` is `&Option<i32>`, but thanks to `Deref` coercion and the fact that `Option<i32>` is `Copy`, calling `.filter()` works seamlessly. Rust is smart enough to copy the value when needed.

Actually, wait, let me be more precise. In V2, `opt` is `&Option<i32>`. When you call `opt.filter(...)`, Rust sees that `filter` takes `self` (ownership), but you have a reference. Since `Option<i32>` is `Copy`, Rust automatically copies it. This is called **auto-deref** combined with **implicit copying**.

**V3:** `|opt|` same as V2, but inside the inner closure: `|n|` where `n` is `&i32`, and you manually dereference with `*n > 10`.

The Rust compiler is incredibly helpful here. All three work because of:
- Auto-deref: automatically dereferencing when needed
- Copy semantics: `i32` and `Option<i32>` are `Copy`, so they get copied instead of moved
- Pattern matching: `|&x|` destructures references in closures















<!-- ###################################################################### -->
### Exercise 00 - Reading and Understanding a Generic Function Signature
{: .no_toc }

Consider the code below:

```rust
fn apply_twice<T, F>(value: T, func: F) -> T
where
    F: Fn(T) -> T,
{
    // Apply the function twice
    func(func(value))
}

fn main() {
    // Example 1: Double a number twice (x4)
    let result = apply_twice(5, |x| x * 2);
    println!("5 doubled twice: {}", result); // 20

    // Example 2: Add 10 twice
    let result = apply_twice(100, |x| x + 10);
    println!("100 + 10 + 10: {}", result); // 120

    // Example 3: With a String
    let result = apply_twice(String::from("Hello"), |s| s + "!");
    println!("String result: {}", result); // Hello!!
}
```

1. **Read the signature** (use hover in VS Code or the std docs) and explain:
   * The role of `T`
   * The role of `F`
   * Why the constraint `F: Fn(T) -> T` is required
2. Why is the function `func` allowed to be called twice?
3. Write two example calls:
   * one with an `i32`
   * one with a `String` (note: `String` does not implement `Copy`)




<!-- ###################################################################### -->
### Exercise 01 - Understanding the Predicate in `Option::filter`
{: .no_toc }


```rust
fn keep_even(opt: Option<i32>) -> Option<i32> {
    opt.filter(|n| n % 2 == 0)
}

fn main() {
    // Test with an even number
    let even = Some(42);
    println!("keep_even(Some(42)): {:?}", keep_even(even)); // Some(42)

    // Test with an odd number
    let odd = Some(7);
    println!("keep_even(Some(7)): {:?}", keep_even(odd)); // None

    // Test with None
    let none: Option<i32> = None;
    println!("keep_even(None): {:?}", keep_even(none)); // None

    // Test with zero (even)
    let zero = Some(0);
    println!("keep_even(Some(0)): {:?}", keep_even(zero)); // Some(0)

    // Test with negative even
    let neg_even = Some(-4);
    println!("keep_even(Some(-4)): {:?}", keep_even(neg_even)); // Some(-4)
}
```

1. **Read and explain the `Option::filter` signature**:
   * Why does it take **self** (not `&self`)?
   * What does `P: FnOnce(&T) -> bool` mean?
2. Why does the closure `|n| n % 2 == 0` match the required type (`&i32 → bool`)?
3. Predict the result of each call:
   * `keep_even(Some(4))`
   * `keep_even(Some(5))`
   * `keep_even(None)`



<!-- ###################################################################### -->
### Exercise 02 - Tracking Type Transformations in an Iterator Chain
{: .no_toc }


```rust
fn main() {
    let data = vec!["rust", "rocks", "hard"];
    let result = data
        .iter()
        .map(|w| w.len())
        .filter(|l| *l > 3)
        .collect::<Vec<_>>();

    println!("{:?}", result);
}
```

1. For each step (`iter` → `map` → `filter` → `collect`), write down the **exact type** produced:
   * Type returned by `.iter()`
   * Type of `Self::Item`
   * Type returned by `.map()`
   * Type expected by `.filter()`
   * Final type after `.collect()`
2. Why does `.map()` require an `FnMut` while `.filter()` also takes an `FnMut`, but acting on a reference?
3. Explain whether this version compiles, and why:

```rust
.map(|mut w| { w = "test"; w.len() })
```







<!-- ###################################################################### -->
### Exercise 03
{: .no_toc }

1. Copy, paste and run the code below in Rust Playground
1. Review what we said about the 3 different ways to filter a vector of `Option<i32>`

```rust

#[derive(Debug, Clone)]
struct HeavyData {
    name: String,
    value: i32,
}

fn main() {
    let heavy_data = [
        Some(HeavyData {
            name: "Alice".to_string(),
            value: 10,
        }),
        Some(HeavyData {
            name: "Bob".to_string(),
            value: 50,
        }),
        None,
        Some(HeavyData {
            name: "Charlie".to_string(),
            value: 100,
        }),
        Some(HeavyData {
            name: "Diana".to_string(),
            value: 30,
        }),
    ];

    // INEFFICIENT: clones all structures just to filter
    // .iter(): yields &Option<HeavyData>
    // .map():  opt.clone() creates Option<HeavyData> (clones EVERY structure!)
    // .filter: checks data.value > 42, but already cloned everything
    let filtered_cloned: Vec<Option<HeavyData>> = heavy_data
        .iter()
        .map(|opt| opt.clone().filter(|data| data.value > 42))
        .collect();
    println!();
    println!("Inefficient (clone all): {:?}", filtered_cloned);

    // EFFICIENT: filter first with references, clone only what passes
    // .iter():    yields &Option<HeavyData>
    // .filter():  checks condition on reference, no cloning yet
    // .map():     only clones items that passed the filter
    let filtered_smart: Vec<Option<HeavyData>> = heavy_data
        .iter()
        .filter(|opt| opt.as_ref().map_or(false, |data| data.value > 42))
        .map(|opt| opt.clone())
        .collect();
    println!("Efficient (filter first): {:?}", filtered_smart);

    // ALTERNATIVE: work with references only (no cloning at all)
    // Returns Vec<Option<&HeavyData>> instead of owned data
    let filtered_refs: Vec<Option<&HeavyData>> = heavy_data
        .iter()
        .map(|opt| opt.as_ref().filter(|data| data.value > 42))
        .collect();
    println!("Zero-clone (references): {:?}", filtered_refs);
}
```
1. **Read** the Standard Library documentation for `.as_ref()` and `.map_or()`
1. For the 3 different ways above, are you able to name the type of data along the pipeline?
1. Do you understand why the first is less efficient than the last 2?













<!-- ###################################################################### -->
<!-- ###################################################################### -->
## To Be Continued

Generic signatures no longer scare us. In [Episode 04]({%link docs/06_programmation/rust/021_doc/doc_04.md%}), the last one, we tackle advanced patterns: associated types, lifetimes, `?Sized` and marker traits, then we put it all together.
