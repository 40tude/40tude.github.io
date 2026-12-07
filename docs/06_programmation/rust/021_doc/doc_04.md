---
published: true
lang: en-US
layout: default
title: "How to Read the Rust std Documentation - 04"
description: "How to read the Rust std documentation, episode 04: associated types, lifetimes, the ?Sized bound, marker traits, and a doc-reading cheat sheet."
image: docs/06_programmation/rust/021_doc/assets/img00.webp
parent: "Rust"
nav_order: 114
date:               2025-11-05 17:00:00
last_modified_date: 2026-12-07 18:59:10
---


# How to Actually Read Rust's Standard Library Documentation
{: .no_toc }

How to read the Rust std documentation, episode 04: associated types, lifetimes, the ?Sized bound, marker traits, and a doc-reading cheat sheet.
{: .lead }



## This is Episode 04
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **5 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/021_doc/doc_00.md%}): Introduction, setup, and first steps in Part 1: hovering in VS Code, searching the docs, the sections of a documentation page.
> * [Episode 01]({%link docs/06_programmation/rust/021_doc/doc_01.md%}): Part 1, continued. The anatomy of a documentation page in detail, the Methods from Deref section, and deref coercion in action.
> * [Episode 02]({%link docs/06_programmation/rust/021_doc/doc_02.md%}): Part 1, continued. What does `.iter()` return? How the compiler reads our code, and the Part 1 exercises.
> * [Episode 03]({%link docs/06_programmation/rust/021_doc/doc_03.md%}): Part 1.5 and Part 2. Fixing a compilation error with the docs, then generics, `where` clauses and the `Fn` traits.
> * [Episode 04]({%link docs/06_programmation/rust/021_doc/doc_04.md%}) **(you are here)**: Part 3 and wrap-up. Associated types, lifetimes, `?Sized`, marker traits, a complete analysis of our code, and a cheat sheet.


<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

- In [Episode 03]({%link docs/06_programmation/rust/021_doc/doc_03.md%}) we fixed a compilation error with the docs and learned to read generic signatures
- Now we tackle advanced patterns (associated types, lifetimes, `?Sized`, marker traits), then we analyze our code and wrap up with a cheat sheet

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
## 🔴 Part 3: Difficult — Advanced Patterns



<!-- ###################################################################### -->
### Associated Types vs. Generic Type Parameters
{: .no_toc }

**Marty:** You mentioned `Self::Item` earlier (see "Understanding `where` Clauses"). How is that different from just using a generic parameter `<T>`?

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

**Emmett:** Precisely. A `Vec<i32>::Iter` always yields `&i32`. It wouldn't make sense to have it also yield `&String`. The associated type locks it in.








<!-- ###################################################################### -->
### Reading Associated Types in Docs
{: .no_toc }

**Marty:** How do I find out what the associated types are for a given type?

**Emmett:** In the docs, when you look at a type's "Trait implementations", you'll see lines like:

```rust
impl<T, A: Allocator> IntoIterator for Vec<T, A>
    type Item = T
    type IntoIter = IntoIter<T, A>
```

See those `type Item = T` and `type IntoIter = ...` lines? Those are the associated types being specified.

You can also find them in VS Code. Hover over or go to definition of the trait, and you'll see the associated types declared.

<div align="center">
<img src="./assets/img10.webp" alt="VS Code hover on iter() with the Go to links at the bottom, Iterator framed in yellow" width="600" loading="lazy"/><br/>
<span>Click on the <code>Iterator</code> link</span>
</div>


Let's look at the [`Iterator` trait](https://doc.rust-lang.org/std/iter/trait.Iterator.html):

<div align="center">
<img src="./assets/img11.webp" alt="Rust documentation search for Iterator: std::iter::Iterator, a trait for dealing with iterators, at the top" width="600" loading="lazy"/><br/>
<span>Search for "Iterator" in the Rust Standard Library documentation</span>
</div>

Then

<div align="center">
<img src="./assets/img11.webp" alt="Rust documentation search for Iterator: std::iter::Iterator, a trait for dealing with iterators, at the top" width="600" loading="lazy"/><br/>
<span>Click on <code>std::iter::Iterator</code></span>
</div>

We see

```rust
pub trait Iterator {
    type Item;

    fn next(&mut self) -> Option<Self::Item>;

    // ... many other methods
}
```

That `type Item;` line declares the associated type. Every iterator **must** specify what `Item` is.









<!-- ###################################################################### -->
### Lifetimes in Signatures
{: .no_toc }

**Marty:** I've been avoiding this, but... what about those `'a` things I see everywhere?

**Emmett:** Lifetimes! They're not as scary as they look. Let's see them in context:

```rust
pub fn iter(&self) -> Iter<'_, T>
```

The `'_` is a **lifetime**. It says "the returned `Iter` cannot outlive `self`." It's the compiler ensuring you don't have dangling references.

Here's a more explicit version:

```rust
pub fn iter<'a>(&'a self) -> Iter<'a, T>
```

This says:
- `'a` is a lifetime parameter
- `&'a self` — we borrow self for lifetime `'a`
- `Iter<'a, T>` — the iterator is valid for lifetime `'a`

In other words: "the iterator lives as long as the borrow of self."

**Marty:** What about when I see multiple lifetimes?

**Emmett:** Then you're dealing with relationships between them:

```rust
fn longest<'a>(x: &'a str, y: &'a str) -> &'a str
```

This says "both inputs and the output all share the same lifetime `'a`." The returned reference is valid as long as BOTH inputs are valid.

You'll also see lifetime bounds:

```rust
fn foo<'a, 'b: 'a>(x: &'a str, y: &'b str) -> &'a str
```

The `'b: 'a` means "'b outlives 'a" so that `y`'s data lives at least as long as `x`'s.




**Marty:** Honestly, this is where my eyes start to glaze over.

**Emmett:** Here's my practical advice: when you're **reading** docs, you can often simplify mentally:

1. If you see `'_`, think "this borrows from something, and the compiler tracks it"
2. If you see `'static`, think "this data lives forever (like string literals)"
3. If you see multiple lifetimes, think "these references have a relationship the compiler enforces"

You need to really understand lifetimes when **writing** complex data structures. For **reading** docs? The key insight is just "references have scopes, and lifetimes express that."








<!-- ###################################################################### -->
### The Mysterious `?Sized` Bound
{: .no_toc }

**Marty:** I sometimes see `T: ?Sized`. What's that question mark about?

**Emmett:** Great catch! This is one of those "bounds that relax restrictions."

By default, all generic types have an implicit `T: Sized` bound, meaning `T` must have a known size at compile time. But sometimes you want to accept **dynamically sized types** (DSTs) like `str` or `[u8]`.

The `?Sized` says "T might not be `Sized`." It **removes** the default `Sized` requirement.

Look at [`From` for `PathBuf`](https://doc.rust-lang.org/std/path/struct.PathBuf.html#impl-From%3C%26T%3E-for-PathBuf):


{: .important-title }
> Side Note:
>
1. Go back to [doc.rust-lang.org/std](https://doc.rust-lang.org/std/), press `/`, search for `pathbuf` and click on the first item in the list : `struct std::path::PathBuf`
2. On the left hand side of the page, scroll down, find the "Trait Implementations" section and click on `From<&T>`


Welcome home!

<div align="center">
<img src="./assets/img13.webp" alt="Rust documentation search for pathbuf: std::path::PathBuf, to_path_buf and into_path_buf" width="600" loading="lazy"/><br/>
<span>Search for "pathbuf" in the Rust Standard Library documentation</span>
</div>


Scroll down on the left

<div align="center">
<img src="./assets/img14.webp" alt="Trait Implementations of PathBuf: several From implementations converting from an OsStr reference, Box of Path or Cow of Path" width="600" loading="lazy"/><br/>
<span>Trait Implementations</span>
</div>

Finally you **read**

```rust
impl<T> From<&T> for PathBuf
where
    T: ?Sized + AsRef<OsStr>,
```

The `T: ?Sized` allows `T` to be `str` (unsized). So you can do:

```rust
let path = PathBuf::from("hello");  // T = str (unsized!)
```

Without `?Sized`, you couldn't pass `&str` because `str` doesn't have a known size.

**Marty:** So `?Sized` makes functions more flexible?

**Emmett:** Exactly. It's the trait bound that says "I don't need to know the size."















<!-- ###################################################################### -->
### Deref Coercion Deep Dive
{: .no_toc }

**Marty:** Earlier you mentioned `Deref` lets `Vec` use slice methods. Can you explain more?

**Emmett:** Sure! [`Deref`](https://doc.rust-lang.org/std/ops/trait.Deref.html) is a trait that enables *implicit dereferencing*. Here's how `Vec` implements it:

```rust
impl<T, A: Allocator> Deref for Vec<T, A> {
    type Target = [T];

    fn deref(&self) -> &[T] { ... }
}
```

This says "a `Vec<T>` can be treated as `&[T]` automatically."

When you write `vec.iter()`, here's what Rust does:
1. Look for `iter()` on `Vec<T>` — not found
2. Check if `Vec<T>` implements `Deref` — yes, to `[T]`
3. Look for `iter()` on `[T]` — found!
4. Automatically call it as `(*vec).iter()` (conceptually)

This cascades! `String` derefs to `str`, `Box<T>` derefs to `T`, `Rc<T>` derefs to `T`, etc.

**Marty:** How do I see what a type derefs to?

**Emmett:** In the docs, look for the "Methods from `Deref<Target = X>`" section. Or look for `impl Deref for ...` in the "Trait Implementations".

In VS Code, if you can't find a method, try going to definition on the type and looking for `Deref`.








<!-- ###################################################################### -->
### Reading Complex Trait Hierarchies
{: .no_toc }

**Marty:** Sometimes I see things like `Iterator + Clone + Send`. What's going on there?

**Emmett:** Those are *multiple trait bounds*. The `+` means "and":

```rust
fn process<I>(iter: I)
where
    I: Iterator<Item = u32> + Clone + Send,
```

This says `I` must:
1. Be an `Iterator` yielding `u32`
2. Be `Clone`able
3. Be `Send` (safe to send across threads)

You'll also see trait *inheritance* (called "supertraits"):

```rust
pub trait Copy: Clone { }
```

This means "anything implementing `Copy` must also implement `Clone`." You can't have `Copy` without `Clone`.

**Marty:** So if something requires `Copy`, I know it's automatically `Clone` too?

**Emmett:** Exactly!








<!-- ###################################################################### -->
### Marker Traits and Auto Traits
{: .no_toc }

**Marty:** What about `Send`, `Sync`, `Sized`, `Unpin`? I see these but they seem... empty?

**Emmett:** These are *marker traits* — they have no methods! They just "mark" types with certain properties:

| Trait | Meaning |
|-------|---------|
| [`Send`](https://doc.rust-lang.org/std/marker/trait.Send.html) | Safe to transfer to another thread |
| [`Sync`](https://doc.rust-lang.org/std/marker/trait.Sync.html) | Safe to share between threads (`&T` is `Send`) |
| [`Sized`](https://doc.rust-lang.org/std/marker/trait.Sized.html) | Has a known size at compile time |
| [`Unpin`](https://doc.rust-lang.org/std/marker/trait.Unpin.html) | Can be moved after being pinned (for async) |
| [`Copy`](https://doc.rust-lang.org/std/marker/trait.Copy.html) | Can be duplicated via simple bit-copy |

Most of these are *auto traits* — the compiler implements them automatically when safe. You rarely implement them manually.

When you see them in bounds, they're usually ensuring thread safety or other guarantees. For example, `spawn` requires `F: Send` because the closure must be safe to send to another thread.

**Marty:** So when I'm **reading** docs and I see these, I can often think "this is for thread safety or compiler guarantees" and move on?

**Emmett:** Exactly! Unless you're doing unsafe code, advanced async, or FFI, you can usually trust that if your code compiles, these bounds are satisfied.













<!-- ###################################################################### -->
### Exercise 00 - Associated Types vs Generic Parameters
{: .no_toc }


```rust
trait WithGeneric<T> {
    fn get(&self) -> T;
}

trait WithAssoc {
    type Item;

    fn get(&self) -> Self::Item;
}

// Implementation using generic trait
struct ContainerGeneric<T> {
    value: T,
}

impl<T: Clone> WithGeneric<T> for ContainerGeneric<T> {
    fn get(&self) -> T {
        self.value.clone()
    }
}

// Implementation using associated type
struct ContainerAssoc {
    value: i32,
}

impl WithAssoc for ContainerAssoc {
    type Item = i32;

    fn get(&self) -> Self::Item {
        self.value
    }
}

fn main() {
    // Using the generic trait
    let gen_container = ContainerGeneric { value: 42 };
    let val: i32 = WithGeneric::get(&gen_container);
    println!("WithGeneric: {}", val);

    // Same struct can implement WithGeneric for multiple types
    let str_container = ContainerGeneric { value: String::from("Hello") };
    let val: String = WithGeneric::get(&str_container);
    println!("WithGeneric (String): {}", val);

    // Using the associated type trait
    let assoc_container = ContainerAssoc { value: 100 };
    let val = assoc_container.get(); // Type is inferred from associated type
    println!("WithAssoc: {}", val);
}
```


1. Why can a type implement `WithGeneric<T>` multiple times, but only implement `WithAssoc` once?
2. Which model does the `Iterator` trait use? Why is it the best choice here?
3. Implement `WithAssoc` for the following type:

```rust
struct Boxed<T>(T);
```

Specify the associated type, and write a function that uses `Boxed` and retrieves the item using `get`.







<!-- ###################################################################### -->
### Exercise 01 - Analyzing a Deref Implementation
{: .no_toc }


```rust
use std::ops::Deref;

struct Wrapper<T>(T);

impl<T> Deref for Wrapper<T> {
    type Target = T;

    fn deref(&self) -> &Self::Target {
        &self.0
    }
}

fn main() {
    // Wrapper around an i32
    let wrapped_int = Wrapper(42);
    println!("Wrapped int: {}", *wrapped_int); // Explicit deref

    // Deref coercion in action: calling a method on the inner type
    let wrapped_string = Wrapper(String::from("Hello, Rust!"));
    println!("Length: {}", wrapped_string.len()); // Deref coercion to &String

    // Deref coercion: &Wrapper<String> -> &String -> &str
    fn print_str(s: &str) {
        println!("print_str: {}", s);
    }
    print_str(&wrapped_string); // Automatic coercion chain

    // Wrapper around a Vec
    let wrapped_vec = Wrapper(vec![1, 2, 3, 4, 5]);
    println!("First element: {:?}", wrapped_vec.first()); // Deref to &Vec<i32>
    println!("Vec length: {}", wrapped_vec.len());

    // Nested wrapper (double deref)
    let nested = Wrapper(Wrapper(100));
    println!("Nested value: {}", **nested);
}
```


1. What does `Deref` allow in this implementation?
2. Explain why this code works:

```rust
let w = Wrapper(String::from("Hello"));
println!("{}", w.len()); // uses Deref
```

3. Identify **which method** is actually being called (`String::len`) and why Rust is able to resolve it.
4. Give an example where `Deref` alone is **not enough**, and `DerefMut` would be required.







<!-- ###################################################################### -->
### Exercise 02 - Understanding a Function with Multiple Lifetimes
{: .no_toc }


Given the following code:

```rust
fn longest<'a>(x: &'a str, y: &'a str) -> &'a str {
    if x.len() > y.len() {
        x
    } else {
        y
    }
}

fn main() {
    // Basic usage with string literals (static lifetime)
    let result = longest("short", "much longer string");
    println!("Longest: {}", result);

    // With String references of same scope
    let s1 = String::from("hello");
    let s2 = String::from("hi");
    let result = longest(&s1, &s2);
    println!("Longest: {}", result);

    // Demonstrating lifetime constraint
    let s3 = String::from("long string");
    {
        let s4 = String::from("tiny");
        let result = longest(&s3, &s4);
        println!("Longest (nested scope): {}", result);
        // result is valid here because both s3 and s4 are still alive
    }

    // Equal length case (returns second one)
    let equal1 = "abc";
    let equal2 = "xyz";
    let result = longest(equal1, equal2);
    println!("Longest (equal length): {}", result);

    // Empty string comparison
    let empty = "";
    let non_empty = "something";
    let result = longest(empty, non_empty);
    println!("Longest (with empty): {}", result);
}
```

1. Why must both parameters and the return type use the **same lifetime** `'a`?
2. Provide:
   * one example that compiles,
   * one example that does not compile, and explain why.
3. Rewrite a more restrictive version:
   * where each parameter has its own lifetime,
   * but Rust prevents returning an invalid borrow.
4. Explain how Rust prevents **dangling references** in this situation.




<!-- ###################################################################### -->
### Exercise 03 - Reading a Signature Using `?Sized`
{: .no_toc }

Consider:

```rust
fn print_any<T: ?Sized + ToString>(val: &T) {
    println!("{}", val.to_string());
}

fn main() {
    // With a sized type: i32
    let num = 42;
    print_any(&num);

    // With a sized type: String
    let s = String::from("Hello, world!");
    print_any(&s);

    // With an unsized type: str (thanks to ?Sized)
    let slice: &str = "I'm a string slice!";
    print_any(slice);

    // With a sized type: f64
    let pi = 3.14159;
    print_any(&pi);

    // With a sized type: bool
    let flag = true;
    print_any(&flag);

    // Demonstrating why ?Sized matters:
    // Without ?Sized, this wouldn't compile because str is unsized
    fn print_str(s: &str) {
        print_any(s); // Works because of ?Sized bound
    }
    print_str("Direct str slice");

    // With a custom type implementing ToString (via Display)
    use std::fmt;

    struct Point {
        x: i32,
        y: i32,
    }

    impl fmt::Display for Point {
        fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
            write!(f, "({}, {})", self.x, self.y)
        }
    }

    let point = Point { x: 10, y: 20 };
    print_any(&point);
}
```

1. Why is `?Sized` necessary to support types like `str`?
2. Why must `val` be passed by reference?
3. Provide three valid calls (e.g., `&str`, `&String`, `&[u8]`).
4. Find another example in the Standard Library that uses `?Sized`
   (hint: `From<&T>` for `PathBuf`).







<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Putting It All Together: Complete Analysis of Our Code

Let's trace through our code one more time, now with full understanding:

```rust
fn main() {
    let numbers = vec![Some(1), Some(15), Some(25), None, Some(5)];
    //  ^^^^^^^ Vec<Option<i32>> — inferred from the elements

    let filtered: Vec<Option<i32>> = numbers
        .iter()
        //^^^^ Returns std::slice::Iter<'_, Option<i32>>
        //     Item = &Option<i32>

        .map(|&opt| opt.filter(|&n| n > 10))
        //    ^^^^^ Pattern matches &Option<i32>, giving us Option<i32>
        //          opt: Option<i32>
        //                       ^^^ Pattern matches &i32, giving us i32
        //                           n: i32
        //          Returns Option<i32> (Some if n > 10, else None)
        //
        // map's F is FnMut(&Option<i32>) -> Option<i32>
        // Returns std::iter::Map<Iter<'_, Option<i32>>, ...>

        .collect();
        // Collects into Vec<Option<i32>> (type annotation guides this)
        // Uses FromIterator<Option<i32>> for Vec

    println!("Raw numbers: {:?}", numbers);
    //                      ^^^ Uses Debug trait, requires {:?} format
    println!("Filtered   : {:?}", filtered);
}
```

Every type, every trait, every method — we can trace it all through the documentation!

















<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Quick Reference: Doc-Reading Cheat Sheet





<!-- ###################################################################### -->
### Navigation Shortcuts (VS Code + rust-analyzer)
{: .no_toc }

| Action | Shortcut |
|--------|----------|
| Hover for type info | Mouse hover |
| Go to definition | F12 or Ctrl+Click |
| Peek definition | Alt+F12 |
| Find all references | Shift+F12 |
| Show hover permanently | Ctrl+K, Ctrl+I |



<!-- ###################################################################### -->
### Common Generic Names
{: .no_toc }

| Letter | Usually Means |
|--------|---------------|
| `T`, `U` | Any type |
| `E` | Error type |
| `F` | Function/closure |
| `I` | Iterator |
| `K`, `V` | Key, Value |
| `R` | Return type / Reader |
| `W` | Writer |
| `S` | State / String-like |
| `A` | Allocator |



<!-- ###################################################################### -->
### Trait Bound Patterns
{: .no_toc }

| Pattern | Meaning |
|---------|---------|
| `T: Clone` | T must implement Clone |
| `T: Clone + Send` | T must implement both |
| `T: Iterator<Item = u32>` | Iterator yielding u32s |
| `T: ?Sized` | T doesn't need to be Sized |
| `T: 'static` | T contains no non-static refs |
| `T: 'a` | T is valid for lifetime 'a |
| `'b: 'a` | Lifetime 'b outlives 'a |



<!-- ###################################################################### -->
### Bounds You Can Often Ignore
{: .no_toc }

- `Destruct` — const evaluation detail
- `Allocator` parameters — use default
- Complex lifetime bounds — trust the compiler
- `Unpin` — unless doing advanced async









<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

**Marty:** I feel like I can actually **read** these docs now. The signatures that terrified me before are just... information.

**Emmett:** That's the key insight. Every piece of a type signature is telling you something useful:
- **Type parameters** tell you what's generic
- **Trait bounds** tell you what capabilities are required
- **Lifetimes** tell you how long references are valid
- **`self`, `&self`, `&mut self`** tell you how the method accesses the value

**Marty:** And when in doubt?

**Emmett:** Use the tools:
1. Hover in VS Code for quick info
2. F12 to dive deeper
3. Search docs.rust-lang.org for the full story
4. Look at the examples in the docs — every page has them
5. When you see scary bounds like `Destruct`, check if you can ignore them for your use case

The Standard Library docs are incredibly thorough. Once you know how to **read** them, they become your most valuable resource. And the best part? Every crate follows the same patterns. Learn to **read** `std`, and you can **read** `tokio`, `axum`, `serde`, or anything else.




<!-- *Found this helpful? Have questions? The Rust community is famously welcoming — don't hesitate to ask on [users.rust-lang.org](https://users.rust-lang.org/) or the [Rust Discord](https://discord.gg/rust-lang).* -->







<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliography

- [Standard Library documentation home](https://doc.rust-lang.org/std/)
- [The Rust Reference](https://doc.rust-lang.org/stable/reference/)
- [The Rust Book — Chapter 10: Generic Types, Traits, and Lifetimes](https://doc.rust-lang.org/book/ch10-00-generics.html)
- [The Rustonomicon — Advanced Topics](https://doc.rust-lang.org/nomicon/) (when you're ready for deep dives)
- [Rust by Example](https://doc.rust-lang.org/rust-by-example/) — Learn through code
- [Rust on Windows 11, My Complete Setup Guide]({%link docs/06_programmation/rust/005_my_rust_setup_win11/my_rust_setup_win11.md%})
- (beginners) Would you like to check your knowledge with some [flashcards](https://rust-deck-befcc06ba7fa.herokuapp.com/practice)? Works fine on cell phones. It is hosted for free on Heroku and may be slow to startup.
- Read [Pragmatic programmer](https://amzn.eu/d/05VM572a). It cannot hurt.
- You’re welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions) on GitHub to help improve this article.

Watch this video:

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/ODk38qJ1A3U?si=SAss1APdTHPIcvNK" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
    <div style="position: relative; padding-bottom: 56.25%; height: 0;">
        <iframe loading="lazy"
        src="https://www.youtube.com/embed/ODk38qJ1A3U"
        title=""
        style="position: absolute; inset: 0; width: 100%; height: 100%;"
        allowfullscreen>
        </iframe>
    </div>
    <figcaption style="text-align: center;"></figcaption>
</figure>
