---
published: true
lang: en-US
layout: default
title: "How to Read the Rust std Documentation - 04"
description: "How to read the Rust std documentation, episode 04: generic signatures, where clauses and the Fn, FnMut and FnOnce traits, with exercises."
image: docs/06_programmation/rust/021_doc/assets/img00.webp
parent: "Rust"
nav_order: 114
date:               2025-11-05 17:00:00
last_modified_date: 2026-12-14 16:39:14
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }



## This is Episode 04
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **3 parts** and **7 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: Navigation Basics.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/021_doc/doc_00.md%}): Introduction, setup, hovering in VS Code, searching the docs, the sections of a documentation page.
> * [Episode 01]({%link docs/06_programmation/rust/021_doc/doc_01.md%}): The anatomy of a documentation page in detail, the Methods from Deref section, and deref coercion in action.
> * [Episode 02]({%link docs/06_programmation/rust/021_doc/doc_02.md%}): What does `.iter()` return? How the compiler reads our code.
> * [Episode 03]({%link docs/06_programmation/rust/021_doc/doc_03.md%}): Fixing a compilation error with the docs, a quick reference, and the Part 1 exercises.
>
> **🔵 Part 2: Generics and Trait Bounds**
> * [Episode 04]({%link docs/06_programmation/rust/021_doc/doc_04.md%}) **(you are here)**: Generic signatures, `where` clauses, the `Fn` traits, and the Part 2 exercises.
>
> **🔴 Part 3: Advanced Patterns**
> * [Episode 05]({%link docs/06_programmation/rust/021_doc/doc_05.md%}): Associated types, lifetimes, `?Sized`, deref coercion, multiple trait bounds and marker traits.
> * [Episode 06]({%link docs/06_programmation/rust/021_doc/doc_06.md%}): The Part 3 exercises, a complete analysis of our code, a cheat sheet, and the conclusion.


<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

- `<B, F>` between angle brackets declare type parameters (placeholders). Usual letters: `T` type, `F` function, `B` the type we map to, `E` error, `K`/`V` key/value
- `fn map<B, F>(self, f: F) -> Map<Self, F>`: `self` means `.map()` consumes the iterator and returns a new one
- The `where` clause is the contract: what the type parameters must be able to do (`F: FnMut(Self::Item) -> B`)
- `Self::Item` is the type the iterator yields (`&Option<i32>` for our `Iter`)
- `Fn` / `FnMut` / `FnOnce`, closure traits (can [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) multiple times? can mutate? can consume?)
- `Option::filter` asks for `P: FnOnce(&T) -> bool`. Bounds like `Destruct` and `Sized` can often be ignored for everyday code
- `|&n| n > 10` and `|n| *n > 10`: same closure, pattern matching vs manual dereference
- The signature tells you everything

<div align="center">
<img src="./assets/img00.webp" alt="Back to the Future style poster Rust to the Future: a puzzled young developer at a laptop and an older man holding a glowing Rust book" width="600"/><br/>
<span>Great Scott!</span>
</div>

{: .fortytude-title }
> A word for true beginners
>
> Part 1 was a green run 🟢. Part 2 is a blue run 🔵. Generics, `where` clauses and the `Fn` traits really make sense once you meet them every day: when you write your own [functions]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) that take closures, when you chain iterators without thinking about it, when you read the documentation of crates like `serde` or `tokio`. If you are just starting with Rust, it is perfectly OK to stop at the end of Part 1, in [Episode 03]({%link docs/06_programmation/rust/021_doc/doc_03.md%}).
>
> And if you read Part 2 and get lost along the way, don't panic. This is normal: Rust is a big language, and nobody learns it in one go. Close the tab, have fun, write programs, hit your first walls, then come back. The same lines will make much more sense.


<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




In the [previous episode]({%link docs/06_programmation/rust/021_doc/doc_03.md%}), we fixed a compilation error with the docs and closed 🟢 Part 1 with exercises. We now start 🔵 Part 2: generic signatures.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 🔵 Part 2: Generics and Trait Bounds




<!-- ###################################################################### -->
## The Map Method: Our First Generic Signature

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


```text
core::iter::traits::iterator::Iterator
pub trait Iterator
pub fn map<B, F>(self, f: F) -> Map<Self, F>
where
    Self: Sized,
    F: FnMut(Self::Item) -> B,
Self = Iter<'_, Option<i32>>, B = Option<i32>, F = impl FnMut(&Option<i32>) -> ...
```


Hmm, Emmett... What is all this?


**Emmett:** Now we're getting somewhere! You already commented the first 2 lines in [Episode 02]({%link docs/06_programmation/rust/021_doc/doc_02.md%}). I will not repeat what you said. Let's break down the signature piece by piece.

```rust
pub fn map<B, F>(self, f: F) -> Map<Self, F>
```

This declares a method called `map` with:
- **Two type parameters**: `B` and `F` (in the angle brackets)
- **Takes ownership of self**: that's the `self` (not `&self`). Here `self` is the iterator returned by `.iter()`: `.map()` consumes it
- **Takes a parameter `f`** of type `F`: our closure
- **Returns** `Map<Self, F>` — a new iterator type that stores the old iterator and the closure

Note that `.map()` computes nothing yet. It only builds a new iterator. The closure runs later, one item at a time, when someone asks for the items. Here, that someone is `.collect()`. Iterators are **lazy**.




**Marty:** What are `B` and `F`? Like, what do those letters mean?

**Emmett:** They're **generic type parameters**, placeholders for actual types. The letters are conventional:
- `T` = "Type" (the main/default generic)
- `B` = often "B" as in "the type we're mapping *to*" (think: A → B)
- `F` = "Function" (for closures/function parameters)
- `E` = "Error"
- `K`, `V` = "Key", "Value" (for maps)


**Marty:** And why are `B` and `F` between angle brackets? What do they do there?

**Emmett:** In your own code, before using a variable you need to declare it with `let`. Type parameters are the same: before using them, we need to declare them. The angle brackets right after the name of the method are the place where we do it:

```text
pub fn map<B, F>(self, f: F) -> Map<Self, F>
          ------  ----------   -----------
          declare    use F       use F
          B and F
```

The parentheses `(self, f: F)` declare the **values** the method receives. The angle brackets `<B, F>` declare the **types** it works with. Without `<B, F>`, the compiler would look for real types named `B` and `F`, and complain that they don't exist.

This is important but you know what? What really matters is the **constraints** that the `where` clause puts on the type parameters.








<!-- ###################################################################### -->
## Understanding `where` Clauses

**Emmett:** Now look at the `where` clause:

```rust
where
    F: FnMut(Self::Item) -> B,
```

We skip `Self: Sized` for now. It says that the iterator must have a size known at compile time, which is the case of every iterator we will meet. We will come back to `Sized` in [Episode 05]({%link docs/06_programmation/rust/021_doc/doc_05.md%}).

This says: "`F` must implement `FnMut(Self::Item) -> B`."

In plain English: "The function `f` must be something callable that:
- Takes one [argument]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) of type `Self::Item` (whatever the iterator yields)
- Returns something of type `B`
- Can be called multiple times (and might mutate its environment — that's what `Mut` means)"




**Marty:** What's `Self::Item`?

**Emmett:** `Self` refers to the type implementing this trait (in our case, `Iter<'_, Option<i32>>`). And `Item` is an **associated type** of the `Iterator` trait — it's the type of elements the iterator produces.

For our `Iter<'_, Option<i32>>`, the `Item` type is `&Option<i32>` — a reference to each element. You found it yourself in [Episode 02]({%link docs/06_programmation/rust/021_doc/doc_02.md%}): in the "Trait Implementations" section of `Iter`, we read `type Item = &'a T`.




**Marty:** Wait, a **reference**? Not the actual `Option<i32>`?

**Emmett:** Right! Because `.iter()` **borrows** the collection. It gives you references (`&Option<i32>`) not owned values (`Option<i32>`). Now, let's look at that line:

```rust
.map(|&opt| opt.filter(|&n| n > 10))
```

The `|&opt|` uses **pattern matching** in the closure parameter. It says "take the reference, dereference it, and bind the result to `opt`." So `opt` is `Option<i32>`, not `&Option<i32>`.

This only works because `Option<i32>` is `Copy`: the value is copied out of the vector. With a `Vec<Option<String>>`, `|&opt|` would not compile ("cannot move out of a shared reference"): a `String` is not `Copy`, and we cannot take ownership of a value that only has been lent to us.

**Marty:** Could I also write `|opt| (*opt).filter(...)`?

**Emmett:** Absolutely! Or even `|opt| opt.filter(...)` because of auto-deref. But for `Copy` types like `Option<i32>`, the `|&opt|` pattern is common and clean.








<!-- ###################################################################### -->
## The Three Fn Traits: `Fn`, `FnMut`, `FnOnce`

**Marty:** You mentioned `FnMut`. On the other hand I also **read** about `Fn` and `FnOnce`. What's the difference between `Fn`, `FnMut`, and `FnOnce`?

**Emmett:** Great question. First, a word about **captured variables**. A closure can use variables from the code around it, without receiving them as parameters. We say the closure **captures** them. What the closure does with what it captures decides which trait it implements:

```rust
fn main() {
    let name = String::from("Marty");

    // Fn: only reads what it captures. Can be called many times
    let greet = || println!("Hello {name}");
    greet();
    greet();

    // FnMut: modifies what it captures. Can be called many times
    let mut count = 0;
    let mut increment = || count += 1;
    increment();
    increment();
    println!("count = {count}");

    // FnOnce: gives away what it captures. Can be called only once
    let consume = move || name; // returns name, so name leaves the closure
    let owned = consume();
    // consume(); // error: the closure has already given name away
    println!("{owned}");
}
```

These are the three closure traits:

| Trait | Can call... | Can mutate captured vars? | Can consume captured vars? |
|-------|-------------|---------------------------|----------------------------|
| [`Fn`](https://doc.rust-lang.org/std/ops/trait.Fn.html) | Multiple times | No | No |
| [`FnMut`](https://doc.rust-lang.org/std/ops/trait.FnMut.html) | Multiple times | Yes | No |
| [`FnOnce`](https://doc.rust-lang.org/std/ops/trait.FnOnce.html) | Once | Yes | Yes |

There's a hierarchy: `Fn` implies `FnMut`, which implies `FnOnce`. So if something requires `FnOnce`, you can pass any closure. If it requires `Fn`, you need a closure that doesn't mutate nor give away anything.

Read the hierarchy from the point of view of the method that receives the closure. `FnOnce` is the least demanding: "I will call you at most once", so any closure fits. `Fn` is the most demanding: "I may call you many times, maybe at the same time from several places", so only closures that just read fit.

**Marty:** So `.map()` uses `FnMut` because it calls the closure multiple times (once per element I suspect), and the closure *might* need to mutate some state?

**Emmett:** Exactly! Even if your specific closure doesn't mutate anything, `.map()` is *designed* to accept closures that could. It's being flexible.









<!-- ###################################################################### -->
## Reading the `Option::filter` Signature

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

Here's what the tooltip shows:

<div align="center">
<img src="./assets/img42.webp" alt="VS Code hover on filter(): core::option::Option, pub const fn filter, returns None if the option is None" width="600" loading="lazy"/><br/>
<!-- <span>Click the link <code>Iter</code> at the bottom of the tooltip</span> -->
</div>


```text
core::option::Option
impl<T> Option<T>

pub const fn filter<P>(self, predicate: P) -> Self
where
    P: FnOnce(&T) -> bool + Destruct,
    T: Destruct,
```

<!-- ###################################################################### -->
### Docs vs Source Code
{: .no_toc }

On the [Standard Library documentation](https://doc.rust-lang.org/std/){:target="_blank"} web page I search for `filter`. There are many of them, so I restrict the results to the crate `core`, since the tooltip starts with `core::option::Option`. (`std` re-exports `Option`, so `std::option::Option::filter` would land on the same page.)

<div align="center">
<img src="./assets/img44.webp" alt="Rust core library search for filter, search scope set to core and framed in green, Option::filter highlighted" width="600" loading="lazy"/><br/>
<!-- <span>Click the link <code>Iter</code> at the bottom of the tooltip</span> -->
</div>

If I click, I realize that the documentation slightly differs from what I can see in the tooltip. For example `const` has disappeared, and so has `Destruct`.

<div align="center">
<img src="./assets/img45.webp" alt="Documentation of Option::filter: returns None if None, otherwise calls predicate and keeps Some(t) if it returns true" width="600" loading="lazy"/><br/>
<!-- <span>Click the link <code>Iter</code> at the bottom of the tooltip</span> -->
</div>

Hey doc, do you know why?

**Emmett:** You are right and this is OK. In fact, Rust’s standard documentation often displays simplified function signatures, which is why `Option::filter` in the docs appears as a regular `fn` even though the source code defines it as a `const fn`.

When browsing Rust’s source code (for example through an IDE with “Go to Definition”), you see the full internal version, including `pub const fn`, compiler attributes like `rustc_const_unstable`, and `[const]` trait bounds such as `[const] FnOnce`. These details are intentionally hidden in the public documentation because they are implementation-specific, may still be unstable, and would make the API harder to read. In short: the web documentation shows the stable, user-facing API, while the source reveals the full compiler-level definition.

<!-- ###################################################################### -->
### Line by Line
{: .no_toc }

Now, let's go line by line.

```text
core::option::Option
impl<T> Option<T>

pub const fn filter<P>(self, predicate: P) -> Self
where
    P: FnOnce(&T) -> bool + Destruct,
    T: Destruct,
```

**Line 0: `core::option::Option`**
Easy. You already know. This is **where** the item lives: the crate `core`, the module `option`, the type `Option`.


**Line 1: `impl<T> Option<T>`**

This tells you **where** this method is **defined**. It's in an `impl` block for `Option<T>`. As you know, now, the `<T>` means this works for any type `T` inside the `Option`.

**Line 2: `pub const fn filter<P>(self, predicate: P) -> Self`**

- `pub`: This method is public
- `const fn`: Can be called in **const contexts** (compile-time evaluation) — you can usually ignore this
- `filter<P>`: Method named `filter` with one type parameter `P`
- `(self, predicate: P)`: Takes ownership of `self` and a  [`predicate`]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#predicates) of type `P`
- `-> Self`: Returns the same type (`Option<T>`)

**Marty:** Wait, it takes `self` not `&self`? So it **consumes** the `Option`?

**Emmett:** Yes! Check the signature. When a method takes `self`, it takes ownership. In our code:

```rust
opt.filter(|&n| n > 10)  // opt is moved into filter
```

Thanks to `|&opt|`, `opt` is an `Option<i32>` that belongs to the closure, so it can be given to `filter`. Now, imagine `opt` were a `&Option<String>`. Calling `filter` directly would not compile: `filter` wants ownership, and we cannot move a value out of a reference. We would need a `.clone()` first (that's exactly what Exercise 03 does). With a `&Option<i32>`, it works, because `Option<i32>` is `Copy` (since `i32` is `Copy`): the compiler silently copies the value.

<!-- ###################################################################### -->
### The `where` Clause and `Destruct`
{: .no_toc }

**Lines 3-4: The `where` clause**

```text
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

**Marty:** So practically speaking, the signature just says "give me a function that takes a reference to the inner value and returns bool"?

<!-- ###################################################################### -->
### What `filter` Does
{: .no_toc }

**Emmett:** Exactly and this is one way to describe a predicate. Now, the `filter` method:
1. If `self` is `None`, returns `None`
2. If `self` is `Some(v)`, calls `predicate(&v)`
   - If true, returns `Some(v)`
   - If false, returns `None`

**Marty:** Oh! So in our code, `Some(1).filter(|&n| n > 10)` returns `None` because 1 is not greater than 10. And `Some(15).filter(|&n| n > 10)` returns `Some(15)`.

**Emmett:** You've got it! Now look again at the bound `P: FnOnce(&T) -> bool`. It also explains the `|&n|` of our code. `T` is `i32`, so the predicate receives a `&i32`. The pattern `|&n|` dereferences it, and `n` is an `i32` we can compare with `10`. The signature told us how to write the closure.

**Marty:** One more thing. `.map()` wanted an `FnMut`, but `filter` only asks for an `FnOnce`. Why?

**Emmett:** Look at what `filter` does: it calls the predicate **at most once** (never if `self` is `None`). So it asks for the least demanding trait. `.map()`, on the other hand, calls its closure once per item: it needs a closure it can call again and again. Again, the signature tells the story.





<!-- ###################################################################### -->
## The Three Versions Explained

**Marty:** I played with the original code and found three versions that all compile and give the same result:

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

**V2:** `|opt|`. Here `opt` is `&Option<i32>`. When you call `opt.filter(...)`, Rust sees that `filter` takes `self` (ownership), but you have a reference. So it dereferences the receiver automatically (`*opt`), and since `Option<i32>` is `Copy`, it copies the value. This is called **auto-deref** combined with **implicit copying**. Note: this is not deref coercion, which uses the `Deref` trait to turn a `&String` into a `&str`. Here a plain reference is followed by the method call.

**V3:** `|opt|` same as V2, but inside the inner closure: `|n|` where `n` is `&i32` (remember `P: FnOnce(&T) -> bool`), and you manually dereference with `*n > 10`.

The Rust compiler is incredibly helpful here. All three work because of:
- Auto-deref: automatically dereferencing when needed
- Copy [semantics]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#semantic): `i32` and `Option<i32>` are `Copy`, so they get copied instead of moved
- Pattern matching: `|&x|` destructures references in closures

These three versions, and more, are in `ep04_three_versions.rs` in the [Cargo project](https://github.com/40tude/40tude.github.io/tree/master/docs/06_programmation/rust/021_doc/assets/code){:target="_blank"} of the series.















<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Exercises

For each exercise, use only VS Code and the [Standard Library documentation](https://doc.rust-lang.org/std/){:target="_blank"}, the way Marty did. The Rust Playground is there to check your answers, not to find them.

The solutions are below each exercise, and also in the `ep04_ex*.rs` files of the [Cargo project](https://github.com/40tude/40tude.github.io/tree/master/docs/06_programmation/rust/021_doc/assets/code){:target="_blank"} of the series.

<!-- ###################################################################### -->
### Exercise 00: Reading and Understanding a Generic Function Signature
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
3. The code already calls `apply_twice` with an `i32` and a `String` (note: `String` does not implement `Copy`). Add a third call with a `Vec<i32>`: the closure pushes a `0` at the end of the vector.

<details markdown="1">
<summary>Solution</summary>

1. The signature `fn apply_twice<T, F>(value: T, func: F) -> T where F: Fn(T) -> T`:
   * `T` is the type of the value. It is declared in `<T, F>` and can be any type: `i32`, `String`...
   * `F` is the type of the function (in practice, a closure).
   * `F: Fn(T) -> T` is required because the body calls `func(value)` with a `T` and gives the result back to `func`: `func(func(value))`. So `func` must accept a `T` and return a `T`. Without this bound, the compiler would not know that `func` can be called at all.
2. `Fn` means the closure can be called many times. Note that `func` takes `T` by value: the first call consumes `value` and returns a new `T`, which the second call consumes. That's why it also works with a `String`, which is not `Copy`: nothing is used twice, each value is moved from one call to the next.
3. `let v = apply_twice(vec![1, 2], |mut v| { v.push(0); v });` gives `[1, 2, 0, 0]`. The closure receives the vector by value, so it can declare its parameter `mut` and modify it before returning it.

</details>




<!-- ###################################################################### -->
### Exercise 01: Understanding the Predicate in `Option::filter`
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

<details markdown="1">
<summary>Solution</summary>

1. The signature:
   * `filter` takes `self`: it consumes the `Option` and returns either the same `Option` or `None`. Here it costs nothing: `Option<i32>` is `Copy`, and `opt` belongs to `keep_even` anyway.
   * `P: FnOnce(&T) -> bool`: the predicate receives a **reference** to the inner value and returns a `bool`. `FnOnce` because `filter` calls it at most once.
2. `T` is `i32`, so `n` is a `&i32`. `n % 2` compiles because the arithmetic operators are also implemented for references: in the "Trait Implementations" section of `i32` we find `impl Rem<i32> for &i32` (`Rem` is the trait behind `%`). The result is an `i32`, and `== 0` turns it into a `bool`. We could also write `|&n| n % 2 == 0` or `|n| *n % 2 == 0`.
3. `Some(4)`, `None` (5 is odd), `None` (nothing to test).

</details>



<!-- ###################################################################### -->
### Exercise 02: Tracking Type Transformations in an Iterator Chain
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
2. Both `.map()` and `.filter()` take an `FnMut`. But `.map()` gives the closure a `Self::Item`, while `.filter()` gives it a `&Self::Item`. Why does `.filter()` only lend the item?
3. Explain whether this version compiles, and why:

```rust
.map(|mut w| { w = "test"; w.len() })
```

<details markdown="1">
<summary>Solution</summary>

1. The types:
   * `.iter()` returns `std::slice::Iter<'_, &str>` (`data` is a `Vec<&str>`)
   * `Self::Item` is `&&str`
   * `.map()` returns `Map<Iter<'_, &str>, {closure}>`, which yields `usize` (the return type of `str::len()`)
   * `.filter()` expects `P: FnMut(&Self::Item) -> bool`, so its closure receives a `&usize`: that's why we write `*l > 3`. It returns `Filter<Map<...>, {closure}>`, which still yields `usize`
   * `.collect::<Vec<_>>()` gives a `Vec<usize>`: `[4, 5, 4]`
2. `.filter()` only looks at the item to decide whether to keep it. If it kept it, it must hand it over, intact, to the next step. If the closure took ownership of the item, there would be nothing left to hand over. `.map()`, on the contrary, transforms the item into something else: it gives it to the closure for good.
3. It does not compile: "mismatched types, expected `&&str`, found `&str`". `w` is a `&&str` and `"test"` is a `&str`. The `mut` in `|mut w|` only makes the local variable `w` mutable. It has nothing to do with `FnMut`, which is about what the closure does with the variables it **captures**. `w = &"test"` would compile.

</details>







<!-- ###################################################################### -->
### Exercise 03: Clone or Borrow? Filtering Heavy Data
{: .no_toc }

`Option<i32>` is `Copy`, so copying it costs nothing. What if the items are big structures that are not `Copy`? Here are three ways to filter them:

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
**Tasks:**
1. Copy, paste and run the code in Rust Playground.
2. **Read** the [Standard Library documentation](https://doc.rust-lang.org/std/){:target="_blank"} of `Option::as_ref()` and `Option::map_or()`.
3. For each of the 3 ways, name the type of the data at each step of the pipeline.
4. Why is the first one less efficient than the other two?
5. Look carefully at the output. Do the 3 ways really give the same result?

<details markdown="1">
<summary>Solution</summary>

1. Nothing to explain here, but keep the output in mind for question 5.
2. The two methods:
   * `pub fn as_ref(&self) -> Option<&T>`: turns a `&Option<T>` into an `Option<&T>`. We get access to the inner value without taking ownership of it.
   * `pub fn map_or<U, F>(self, default: U, f: F) -> U where F: FnOnce(T) -> U`: returns `default` if `None`, otherwise applies `f` to the inner value. Here: `false` for `None`, `data.value > 42` for `Some(data)`. Recent versions of Rust offer the more readable `opt.as_ref().is_some_and(|data| data.value > 42)`.
3. The types:
   * Inefficient: `.iter()` yields `&Option<HeavyData>`, `opt.clone()` gives an `Option<HeavyData>`, `.filter()` returns an `Option<HeavyData>`. Result: `Vec<Option<HeavyData>>`.
   * Efficient: `.iter()` yields `&Option<HeavyData>`. The closure of `.filter()` receives a `&&Option<HeavyData>` and `.as_ref()` gives an `Option<&HeavyData>`. `.filter()` still yields `&Option<HeavyData>`, then `.map(|opt| opt.clone())` gives an `Option<HeavyData>`. Result: `Vec<Option<HeavyData>>`.
   * Zero-clone: `.iter()` yields `&Option<HeavyData>`, `.as_ref()` gives an `Option<&HeavyData>`, `Option::filter()` returns an `Option<&HeavyData>`. Result: `Vec<Option<&HeavyData>>`.
4. The first one clones every structure (including its `String`, which means a heap allocation), then throws most of the clones away. The second one only clones the structures that pass the test. The third one clones nothing: it only stores references into `heavy_data`.
5. No! The first and the third ones keep 5 items, with `None` where the test fails. The second one uses the **iterator** `.filter()`, which removes the items: we get only 2 items. Same name, two different methods: `Option::filter()` replaces by `None`, `Iterator::filter()` removes. Always check **which** `filter` you are reading in the documentation.

</details>





<!-- ###################################################################### -->
<!-- ###################################################################### -->
## To Be Continued

In this episode we learned to:
* Spot the type parameters declared between angle brackets, then **read** the `where` clause to learn what they must do.
* Tell `Fn`, `FnMut` and `FnOnce` apart, and understand why a method asks for one rather than another.

Generic signatures no longer scare us. In [Episode 05]({%link docs/06_programmation/rust/021_doc/doc_05.md%}) we start 🔴 Part 3 and tackle advanced patterns: associated types, lifetimes, `?Sized` and marker traits.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 03: Fixing a compilation error]({%link docs/06_programmation/rust/021_doc/doc_03.md%}) | [Episode 05: Advanced patterns →]({%link docs/06_programmation/rust/021_doc/doc_05.md%}) |
