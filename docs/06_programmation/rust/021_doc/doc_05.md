---
published: true
lang: en-US
layout: default
title: "How to Read the Rust std Documentation - 05"
description: "How to read the Rust std documentation, episode 05: associated types, lifetimes, the ?Sized bound, deref coercion and marker traits."
image: docs/06_programmation/rust/021_doc/assets/img00.webp
parent: "Rust"
nav_order: 115
date:               2025-11-05 17:05:00
last_modified_date: 2026-12-14 16:39:14
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }



## This is Episode 05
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
> * [Episode 04]({%link docs/06_programmation/rust/021_doc/doc_04.md%}): Generic signatures, `where` clauses, the `Fn` traits, and the Part 2 exercises.
>
> **🔴 Part 3: Advanced Patterns**
> * [Episode 05]({%link docs/06_programmation/rust/021_doc/doc_05.md%}) **(you are here)**: Associated types, lifetimes, `?Sized`, deref coercion, multiple trait bounds and marker traits.
> * [Episode 06]({%link docs/06_programmation/rust/021_doc/doc_06.md%}): The Part 3 exercises, a complete analysis of our code, a cheat sheet, and the conclusion.


<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

- **Associated types** (`type Item`) vs **generics** (`<T>`):
  - associated = one impl per type
  - generics = multiple impls possible
- **Lifetimes** (`'a`, `'_`): "references have scopes".
  - `'_` = "compiler tracks it"
  - `'static` = "lives forever"
- **`?Sized`**: removes the default `Sized` bound, allows DSTs like `str` or `[T]`
- **Deref coercion** in depth: the `Deref` trait and its `type Target`
- **Multiple trait bounds**: the `+` means "and" (`Iterator + Clone + Send`)
- **Marker traits** (`Send`, `Sync`, `Copy`, `Unpin`): no methods, just compile-time guarantees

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




In the [previous episode]({%link docs/06_programmation/rust/021_doc/doc_04.md%}), we learned to read generic signatures, `where` clauses and the `Fn` traits. We now start 🔴 Part 3, the advanced patterns.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 🔴 Part 3: Advanced Patterns



<!-- ###################################################################### -->
## Associated Types vs. Generic Type Parameters

**Marty:** You mentioned `Self::Item` earlier (see "Understanding `where` Clauses" in [Episode 04]({%link docs/06_programmation/rust/021_doc/doc_04.md%}#understanding-where-clauses)). How is that different from just using a generic [parameter]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) `<T>`?

**Emmett:** Great question. Compare these two approaches:

**Generic type parameter:**
```rust
trait Container<T> {
    fn get(&self) -> T;
}
```

**Associated type:**
```rust
trait Container {
    type Item;
    fn get(&self) -> Self::Item;
}
```

The key difference: with generics, you can implement the same trait multiple times for different `T`:

```rust
impl Container<i32> for MyStruct { ... }
impl Container<String> for MyStruct { ... }  // Both valid!
```

With associated types, there's exactly ONE implementation per type:

```rust
impl Container for MyStruct {
    type Item = i32;
    fn get(&self) -> i32 { ... }
}
// Can't also impl Container for MyStruct with Item = String
```

**Marty:** So `Iterator` uses an associated type because each iterator type yields exactly one kind of item?

**Emmett:** Precisely. A `std::slice::Iter<'_, i32>` (what `.iter()` returns on a `Vec<i32>`) always yields `&i32`. It wouldn't make sense to have it also yield `&String`. The associated type locks it in.

There is a practical benefit for us, readers and users. Since there is only one possible `Item`, the compiler always knows it: we never have to say which one we want. With a generic trait implemented several times, we would have to write a type annotation to pick the right implementation. Exercise 00 shows both cases.








<!-- ###################################################################### -->
## Reading Associated Types in Docs

**Marty:** How do I find out what the associated types are for a given type?

**Emmett:** In the docs, when you look at a type's "Trait implementations", you'll see lines like:

```text
impl<T, A> IntoIterator for Vec<T, A>
where
    A: Allocator,
    type Item = T
    type IntoIter = IntoIter<T, A>
```

We met this `impl` block in [Episode 03]({%link docs/06_programmation/rust/021_doc/doc_03.md%}#step-1-hover-over-into_iter), when Marty looked for `.into_iter()`.

See those `type Item = T` and `type IntoIter = ...` lines? Those are the associated types being specified.

You can also find them in VS Code. Hover over or go to definition of the trait, and you'll see the associated types declared.

<div align="center">
<img src="./assets/img10.webp" alt="VS Code hover on iter() with the Go to links at the bottom, Iterator framed in yellow" width="600" loading="lazy"/><br/>
<span>Click on the <code>Iterator</code> link</span>
</div>


Let's look at the [`Iterator` trait](https://doc.rust-lang.org/std/iter/trait.Iterator.html){:target="_blank"}:

<div align="center">
<img src="./assets/img11.webp" alt="Rust documentation search for Iterator: std::iter::Iterator, a trait for dealing with iterators, at the top" width="600" loading="lazy"/><br/>
<span>Search for "Iterator" in the Rust Standard Library documentation</span>
</div>

Then

<div align="center">
<img src="./assets/img12.webp" alt="Documentation page of the trait std::iter::Iterator: pub trait Iterator with type Item and the required method next" width="600" loading="lazy"/><br/>
<span>The page of the <code>Iterator</code> trait</span>
</div>

We see

```rust
pub trait Iterator {
    type Item;

    fn next(&mut self) -> Option<Self::Item>;

    // ... many other methods
}
```

That `type Item;` line declares the associated type. Every iterator **must** specify what `Item` is. Note the only required [method]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure), `next()`: it returns an `Option<Self::Item>`, `Some(item)` as long as there are items, then `None`. All the other methods of the trait (`map`, `filter`, `sum`, `collect`...) are built on top of `next()`.









<!-- ###################################################################### -->
## Lifetimes in Signatures

**Marty:** I've been avoiding this, but... what about those `'a` things I see everywhere?

**Emmett:** Lifetimes! They're not as scary as they look. Let's see them in context:

```rust
pub fn iter(&self) -> Iter<'_, T>
```

The `'_` is a **lifetime**. It says "the returned `Iter` cannot outlive `self`." It's the compiler ensuring you don't have **dangling references**: references to data that no longer exists.

Why `'_` and not a name? Because there is only one reference among the inputs (`&self`), so there is no ambiguity: the output borrows from it. The compiler fills in the lifetime itself. This is called **lifetime elision**, and `'_` means "the lifetime the compiler figured out".

Here's a more explicit version:

```rust
pub fn iter<'a>(&'a self) -> Iter<'a, T>
```

This says:
- `'a`: a lifetime parameter
- `&'a self`: we borrow self for lifetime `'a`
- `Iter<'a, T>`: the iterator is valid for lifetime `'a`

In other words: "the iterator lives as long as the borrow of self."

**Marty:** What about when I see multiple lifetimes?

**Emmett:** Then you're dealing with relationships between them:

```rust
fn longest<'a>(x: &'a str, y: &'a str) -> &'a str
```

This says "both inputs and the output all share the same lifetime `'a`." The [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) may return `x` or `y`, so the returned reference is only valid as long as **BOTH** inputs are valid. In practice, `'a` becomes the shorter of the two lifetimes. Here, elision is impossible: with two references in input, the compiler cannot guess which one the output borrows from, so we must write `'a` ourselves.

You'll also see lifetime bounds:

```rust
fn foo<'a, 'b: 'a>(x: &'a str, y: &'b str) -> &'a str
```

The `'b: 'a` means "`'b` outlives `'a`": `y`'s data lives at least as long as `x`'s. Thanks to this bound, the function is allowed to return `y` as a `&'a str`. Without it, returning `y` would not compile (Exercise 02).




**Marty:** Honestly, this is where my eyes start to glaze over.

**Emmett:** Here's my practical advice: when you're **reading** docs, you can often simplify mentally:

1. If you see `'_`, think "this borrows from something, and the compiler tracks it"
2. If you see `'static`, think "this data lives forever (like string [literals]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#literals))"
3. If you see multiple lifetimes, think "these references have a relationship the compiler enforces"

You need to really understand lifetimes when **writing** complex data structures. For **reading** docs? The key insight is just "references have scopes, and lifetimes express that."








<!-- ###################################################################### -->
## The Mysterious `?Sized` Bound

**Marty:** I sometimes see `T: ?Sized`. What's that question mark about?

**Emmett:** Great catch! This is one of those "bounds that relax restrictions."

By default, all generic type parameters have an implicit `T: Sized` bound, meaning `T` must have a known size at compile time. But sometimes you want to accept **dynamically sized types** (DSTs) like `str` or `[u8]`.

Why is `str` not `Sized`? Because a `str` is "some UTF-8 bytes", and how many is not part of the type: `"hi"` and `"hello"` are both `str`. The compiler cannot reserve a fixed amount of memory for a `str`. That's why we always handle it behind a reference: a `&str` is a pointer **plus a length**, and that pair has a known size.

The `?Sized` says "T might not be `Sized`." It **removes** the default `Sized` requirement.

Look at [`From` for `PathBuf`](https://doc.rust-lang.org/std/path/struct.PathBuf.html#impl-From%3C%26T%3E-for-PathBuf){:target="_blank"}. To find it by yourself:

Go back to [doc.rust-lang.org/std](https://doc.rust-lang.org/std/){:target="_blank"}, press `/`, search for `pathbuf` and click on the first item in the list: `struct std::path::PathBuf`

<div align="center">
<img src="./assets/img13.webp" alt="Rust documentation search for pathbuf: std::path::PathBuf, to_path_buf and into_path_buf" width="600" loading="lazy"/><br/>
<span>Search for "pathbuf" in the Rust Standard Library documentation</span>
</div>


Then, on the left hand side of the page, scroll down, find the "Trait Implementations" section and click on `From<&T>`

<div align="center">
<img src="./assets/img14.webp" alt="Trait Implementations of PathBuf: several From implementations converting from an OsStr reference, Box of Path or Cow of Path" width="600" loading="lazy"/><br/>
<span>Trait Implementations</span>
</div>

Finally you **read**

```text
impl<T> From<&T> for PathBuf
where
    T: ?Sized + AsRef<OsStr>,
```

The `T: ?Sized` allows `T` to be `str` (unsized). So you can do:

```rust
use std::path::PathBuf;

let path = PathBuf::from("hello");  // "hello" is a &str, so T = str (unsized!)
```

Without `?Sized`, you couldn't pass `&str` because `str` doesn't have a known size.

**Marty:** So `?Sized` makes functions more flexible?

**Emmett:** Exactly. It's the trait bound that says "I don't need to know the size." Notice the price to pay: since the size of `T` may be unknown, the function can only handle `T` **behind a reference**. Here it is `From<&T>`, not `From<T>`. When you see `T: ?Sized`, look for the `&T` (or `Box<T>`) nearby.















<!-- ###################################################################### -->
## Deref Coercion Deep Dive

**Marty:** Earlier you mentioned `Deref` lets `Vec` use slice methods (see [Episode 01]({%link docs/06_programmation/rust/021_doc/doc_01.md%}{:target="_blank"})). Can you explain more?

**Emmett:** Sure! [`Deref`](https://doc.rust-lang.org/std/ops/trait.Deref.html){:target="_blank"} is a trait that enables *implicit [dereferencing]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#pointer-dereferencing)*. Here's how `Vec` implements it:

```text
impl<T, A: Allocator> Deref for Vec<T, A> {
    type Target = [T];

    fn deref(&self) -> &[T] { ... }
}
```

This says "a `&Vec<T>` can be turned into a `&[T]` automatically." `Target` is an associated type, like `Item` in `Iterator`: a `Vec<T>` derefs to exactly one type.

When you write `vec.iter()`, here's what Rust does:
1. Look for `iter()` on `Vec<T>` — not found
2. Check if `Vec<T>` implements `Deref` — yes, to `[T]`
3. Look for `iter()` on `[T]` — found!
4. Automatically [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) it as `(*vec).iter()` (conceptually)

This cascades! `String` derefs to `str`, `Box<T>` derefs to `T`, `Rc<T>` derefs to `T`, etc. Remember the `Box<String>` → `String` → `str` chain of [Episode 01]({%link docs/06_programmation/rust/021_doc/doc_01.md%}): the recipe given there works for any type.

**Marty:** How do I see what a type derefs to?

**Emmett:** In the docs, look for the "Methods from `Deref<Target = X>`" section. Or look for `impl Deref for ...` in the "Trait Implementations".

In VS Code, if you can't find a method, try going to definition on the type and looking for `Deref`.








<!-- ###################################################################### -->
## Reading Complex Trait Hierarchies

**Marty:** Sometimes I see things like `Iterator + Clone + Send`. What's going on there?

**Emmett:** Those are *multiple trait bounds*. The `+` means "and":

```rust
fn process<I>(iter: I)
where
    I: Iterator<Item = u32> + Clone + Send,
```

This says `I` must:
1. Be an `Iterator` yielding `u32`. The [syntax]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic) `Iterator<Item = u32>` fixes the associated type we met at the beginning of this episode
2. Be `Clone`able
3. Be `Send` (safe to send across [threads]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#threads))

You'll also see trait *[inheritance]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#composition-vs-inheritance)* (called "supertraits"):

```rust
pub trait Copy: Clone { }
```

This means "anything implementing `Copy` must also implement `Clone`." You can't have `Copy` without `Clone`. In the docs, you see it right at the top of the page of the [`Copy`](https://doc.rust-lang.org/std/marker/trait.Copy.html){:target="_blank"} trait: `pub trait Copy: Clone { }`. That's also why we write `#[derive(Clone, Copy)]`, never `#[derive(Copy)]` alone.

**Marty:** So if something requires `Copy`, I know it's automatically `Clone` too?

**Emmett:** Exactly!








<!-- ###################################################################### -->
## Marker Traits and Auto Traits

**Marty:** What about `Send`, `Sync`, `Sized`, `Unpin`? I see these but they seem... empty?

**Emmett:** These are *marker traits* — they have no methods! They just "mark" types with certain properties:

| Trait | Meaning |
|-------|---------|
| [`Send`](https://doc.rust-lang.org/std/marker/trait.Send.html){:target="_blank"} | Safe to transfer to another thread |
| [`Sync`](https://doc.rust-lang.org/std/marker/trait.Sync.html){:target="_blank"} | Safe to share between threads (`&T` is `Send`) |
| [`Sized`](https://doc.rust-lang.org/std/marker/trait.Sized.html){:target="_blank"} | Has a known size at compile time |
| [`Unpin`](https://doc.rust-lang.org/std/marker/trait.Unpin.html){:target="_blank"} | Can be moved after being pinned (for async) |
| [`Copy`](https://doc.rust-lang.org/std/marker/trait.Copy.html){:target="_blank"} | Can be duplicated via simple bit-copy |

`Send`, `Sync` and `Unpin` are *auto traits*: the compiler implements them automatically for a type when all its fields implement them. `Sized` is also handled by the compiler. `Copy` is different: it is never automatic, we opt in with `#[derive(Clone, Copy)]`. In any case, you rarely implement them manually.

When you see them in bounds, they're usually ensuring thread safety or other guarantees. For example, [`std::thread::spawn`](https://doc.rust-lang.org/std/thread/fn.spawn.html){:target="_blank"} requires `F: Send + 'static` because the closure must be safe to send to another thread, and must not borrow anything that could disappear while the thread runs.

**Marty:** So when I'm **reading** docs and I see these, I can often think "this is for thread safety or compiler guarantees" and move on?

**Emmett:** Exactly! Unless you're doing unsafe code, advanced async, or FFI, you can usually trust that if your code compiles, these bounds are satisfied.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
## To Be Continued

Associated types, lifetimes, `?Sized` and marker traits no longer scare us. In [Episode 06]({%link docs/06_programmation/rust/021_doc/doc_06.md%}), the last one, we practice with the Part 3 exercises, then we put it all together: a complete analysis of our code and a doc-reading cheat sheet.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 04: Generics and trait bounds]({%link docs/06_programmation/rust/021_doc/doc_04.md%}) | [Episode 06: Exercises and wrap-up →]({%link docs/06_programmation/rust/021_doc/doc_06.md%}) |
