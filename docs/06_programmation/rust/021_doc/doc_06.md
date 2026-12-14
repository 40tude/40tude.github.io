---
published: true
lang: en-US
layout: default
title: "How to Read the Rust std Documentation - 06"
description: "How to read the Rust std documentation, episode 06: the Part 3 exercises, a complete analysis of our code, and a doc-reading cheat sheet."
image: docs/06_programmation/rust/021_doc/assets/img00.webp
parent: "Rust"
nav_order: 116
date:               2025-11-05 17:06:00
last_modified_date: 2026-12-14 16:39:14
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }



## This is Episode 06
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
> * [Episode 05]({%link docs/06_programmation/rust/021_doc/doc_05.md%}): Associated types, lifetimes, `?Sized`, deref coercion, multiple trait bounds and marker traits.
> * [Episode 06]({%link docs/06_programmation/rust/021_doc/doc_06.md%}) **(you are here)**: The Part 3 exercises, a complete analysis of our code, a cheat sheet, and the conclusion.


<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

- The exercises of 🔴 Part 3: associated types vs generics, deref through a wrapper, lifetimes, `?Sized`
- A complete analysis of our code, line by line
- A doc-reading cheat sheet
- Every piece of a signature tells something: type parameters, trait bounds, lifetimes, `self` / `&self` / `&mut self`
- Learn to read `std`, and we can read `tokio`, `axum`, `serde`... on docs.rs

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




In the [previous episode]({%link docs/06_programmation/rust/021_doc/doc_05.md%}), we met associated types, lifetimes, `?Sized` and marker traits. Time to practice, then to put it all together.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Exercises

For each exercise, use only VS Code and the Standard Library documentation, the way Marty did. The Rust Playground is there to check your answers, not to find them.

The solutions are below each exercise, and also in the `ep06_ex*.rs` files of the [Cargo project](https://github.com/40tude/40tude.github.io/tree/master/docs/06_programmation/rust/021_doc/assets/code){:target="_blank"} of the series.

<!-- ###################################################################### -->
### Exercise 00: Associated Types vs Generic Parameters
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

    // ContainerGeneric<String> is another type, with its own WithGeneric<String> implementation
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

<details markdown="1">
<summary>Solution</summary>

1. `WithGeneric<i32>` and `WithGeneric<String>` are two **different** traits for the compiler. A type can implement both: `impl WithGeneric<i32> for Both` and `impl WithGeneric<String> for Both`. `WithAssoc` is one single trait: one implementation per type, so one `Item` per type. The price of the generic version: `let x = Both.get();` does not compile, the compiler doesn't know which `get` we want. We must write `let x: i32 = Both.get();`. With `WithAssoc`, `assoc_container.get()` needs no annotation: there is only one possible `Item`.
2. `Iterator` uses an associated type (`type Item;`). A given iterator yields one kind of item, and thanks to that the compiler always knows what `.next()`, `.map()`, `.sum()`... receive, without any annotation from us.
3. One possible implementation:

   ```rust
   struct Boxed<T>(T);

   impl<T: Clone> WithAssoc for Boxed<T> {
       type Item = T;

       fn get(&self) -> Self::Item {
           self.0.clone()
       }
   }

   fn unbox<T: Clone>(b: &Boxed<T>) -> T {
       b.get()
   }
   ```

   `type Item = T`: the item is whatever the box contains. `T: Clone` because `get` takes `&self` and must return a `T` without taking it out of the box.

</details>







<!-- ###################################################################### -->
### Exercise 01: Analyzing a Deref Implementation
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
    println!("Length: {}", wrapped_string.len()); // Method call goes through Deref: String::len

    // Deref coercion: &Wrapper<String> -> &String -> &str
    fn print_str(s: &str) {
        println!("print_str: {}", s);
    }
    print_str(&wrapped_string); // Automatic coercion chain

    // Wrapper around a Vec
    let wrapped_vec = Wrapper(vec![1, 2, 3, 4, 5]);
    println!("First element: {:?}", wrapped_vec.first()); // Wrapper<Vec<i32>> -> Vec<i32> -> [i32]: first() is a slice method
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

<details markdown="1">
<summary>Solution</summary>

1. `Deref` with `type Target = T` lets a `Wrapper<T>` behave like a `T` when we read it: `*w` gives the inner value, method calls reach the methods of `T`, and a `&Wrapper<T>` can be passed where a `&T` is expected (deref coercion).
2. `Wrapper<String>` has no `len()` method. The compiler then follows `Deref`: `Target = String`, and `String` has a `len()`. The call becomes `String::len(&*w)`, or `String::len(w.deref())` written in full.
3. The recipe of [Episode 01]({%link docs/06_programmation/rust/021_doc/doc_01.md%}): look for `len` on `Wrapper` (not found), follow `Deref` to `String` (found: `String::len`, in the "Methods" section of `String`). Rust stops at the first type that has the method.
4. `Deref::deref` takes `&self` and returns a `&Target`: read-only access. Any method that takes `&mut self` fails. For example `let mut w = Wrapper(vec![1]); w.push(2);` gives "cannot borrow data in dereference of `Wrapper<Vec<i32>>` as mutable". We need to implement `DerefMut`, whose `deref_mut(&mut self) -> &mut Self::Target` gives write access. Note that `DerefMut` has `Deref` as a supertrait: `pub trait DerefMut: Deref`.

</details>







<!-- ###################################################################### -->
### Exercise 02: Understanding a Function with Multiple Lifetimes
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
3. Write a version where each parameter has its own lifetime: `fn longest<'a, 'b>(x: &'a str, y: &'b str) -> &'a str`. Does it compile? What must you add to make it compile?
4. Explain how Rust prevents **dangling references** in this situation.

<details markdown="1">
<summary>Solution</summary>

1. The function may return `x` or `y`, and the compiler cannot know which one at compile time. With the same `'a` everywhere, the signature promises: "the result is valid as long as both inputs are valid". The compiler can then check every call without looking inside the function: reading the signature is enough, for us and for it.
2. The first calls of `main` compile. This one does not:

   ```rust
   let s1 = String::from("long string");
   let result;
   {
       let s2 = String::from("xyz");
       result = longest(&s1, &s2);
   }
   println!("{result}"); // error[E0597]: `s2` does not live long enough
   ```

   `result` may be a reference to `s2`, and `s2` is dropped at the end of the inner block, before the `println!`.
3. It does not compile: "lifetime may not live long enough". The function returns a `&'a str`, and in one branch it returns `y`, which only lives for `'b`. Nothing says that `'b` lasts as long as `'a`. The fix is the bound we saw above: `fn longest<'a, 'b: 'a>(x: &'a str, y: &'b str) -> &'a str`. Now `'b` outlives `'a`, and `y` can be returned as a `&'a str`.
4. Thanks to the lifetimes in the signature, the compiler knows that `result` borrows from `s1` and `s2`. It then checks that neither `s1` nor `s2` is dropped while `result` is still used. If one is, it refuses to compile (question 2). The check is done at compile time: no dangling reference can exist at runtime.

</details>




<!-- ###################################################################### -->
### Exercise 03: Reading a Signature Using `?Sized`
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
3. Provide three valid calls (e.g., `&str`, `&String`, `&char`). Why does `print_any(&[1u8, 2, 3][..])`, with a `&[u8]`, not compile?
4. Find another example in the Standard Library that uses `?Sized`, other than `From<&T>` for `PathBuf` (hint: look at the declaration at the top of the page of `Box`).

<details markdown="1">
<summary>Solution</summary>

1. Without `?Sized`, `T` has the implicit bound `T: Sized`. In `print_any(slice)`, `slice` is a `&str`, so `T` is `str`, which is not `Sized`: the call would be refused. `?Sized` removes the implicit bound.
2. A value whose size is unknown at compile time cannot be passed by value: the compiler would not know how much memory to reserve for the parameter. Behind a reference, no problem: a `&str` is a pointer plus a length, its size is known.
3. `print_any("hello")` (`T = str`), `print_any(&String::from("hello"))` (`T = String`), `print_any(&'c')` (`T = char`). With a `&[u8]`, `T` is `[u8]`, and the compiler says "the trait bound `[u8]: ToString` is not satisfied". `ToString` is implemented for every type that implements `Display` (on the page of `ToString`: `impl<T> ToString for T where T: Display + ?Sized`), and a slice does not implement `Display`: there is no single obvious way to print it for a user. `{:?}` works because slices implement `Debug`.
4. `Box`: `pub struct Box<T, A = Global>(/* private fields */) where A: Allocator, T: ?Sized;`. That's why `Box<str>` or `Box<dyn Error>` exist. Other examples: `Rc<T>`, `Arc<T>`, the traits `AsRef<T>` and `Borrow<T>`... and `ToString` itself, as we just saw.

</details>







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
        //^^^^ Slice method, reached through Deref (Vec<T>: Deref<Target = [T]>)
        //     Returns std::slice::Iter<'_, Option<i32>>
        //     Item = &Option<i32>

        .map(|&opt| opt.filter(|&n| n > 10))
        //   ^^^^^^ Pattern matches &Option<i32>, giving us Option<i32>
        //          opt: Option<i32>, Copy, so it can be moved into filter(self, ...)
        //                     ^^^^ Option::filter's predicate receives &T = &i32
        //                          Pattern matches &i32, giving us n: i32
        //          Returns Option<i32> (Some if n > 10, else None)
        //
        // map's F is FnMut(&Option<i32>) -> Option<i32>
        // Returns std::iter::Map<Iter<'_, Option<i32>>, ...>

        .collect();
        // Collects into Vec<Option<i32>> (the type annotation on filtered chooses B)
        // Requires Vec<Option<i32>>: FromIterator<Option<i32>>

    println!("Raw numbers: {:?}", numbers);
    //                     ^^^^ Uses the Debug trait. Vec and Option implement it, i32 too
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
| Go to definition | `F12` or `CTRL+Click` |
| Peek definition | `ALT+F12` |
| Find all references | `SHIFT+F12` |
| Show hover from the keyboard | `CTRL+K`, `CTRL+I` |



<!-- ###################################################################### -->
### Common Generic Names
{: .no_toc }

| Letter | Usually Means |
|--------|---------------|
| `T`, `U` | Any type |
| `B` | The type we map *to* (`map`, `fold`...) |
| `P` | [Predicate]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#predicates) (`filter`, `find`...) |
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
| `F: FnMut(T) -> B` | Closure taking a `T`, returning a `B`, callable many times |
| `T: ?Sized` | T doesn't need to be Sized |
| `T: 'static` | T contains no non-static refs |
| `T: 'a` | T is valid for lifetime 'a |
| `'b: 'a` | Lifetime 'b outlives 'a |



<!-- ###################################################################### -->
### Bounds You Can Often Ignore
{: .no_toc }

- `Destruct` — const evaluation detail
- `Self: Sized` on iterator methods — every iterator we use is `Sized`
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
6. When a method seems missing, check "Methods from Deref" and "Trait Implementations"

All the code of the series, with the solutions of the exercises, is in the [Cargo project](https://github.com/40tude/40tude.github.io/tree/master/docs/06_programmation/rust/021_doc/assets/code){:target="_blank"}.

The Standard Library docs are incredibly thorough. Once you know how to **read** them, they become your most valuable resource. And the best part? Every crate follows the same patterns. Learn to **read** `std`, and you can **read** `tokio`, `axum`, `serde`, or anything else on [docs.rs](https://docs.rs){:target="_blank"}, which hosts the documentation of every published crate with the very same layout.




<!-- *Found this helpful? Have questions? The Rust community is famously welcoming — don't hesitate to ask on [users.rust-lang.org](https://users.rust-lang.org/) or the [Rust Discord](https://discord.gg/rust-lang).* -->







<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliography

- [Standard Library documentation home](https://doc.rust-lang.org/std/){:target="_blank"}
- [The Rust Reference](https://doc.rust-lang.org/stable/reference/){:target="_blank"}
- [The Rust Book — Chapter 10: Generic Types, Traits, and Lifetimes](https://doc.rust-lang.org/book/ch10-00-generics.html){:target="_blank"}
- [The Rustonomicon — Advanced Topics](https://doc.rust-lang.org/nomicon/){:target="_blank"} (when you're ready for deep dives)
- [Rust by Example](https://doc.rust-lang.org/rust-by-example/){:target="_blank"} — Learn through code
- [Rust on Windows 11, My Complete Setup Guide]({%link docs/06_programmation/rust/005_my_rust_setup_win11/my_rust_setup_win11.md%}){:target="_blank"}
<!-- - (beginners) Would you like to check your knowledge with some [flashcards](https://rust-deck-befcc06ba7fa.herokuapp.com/practice)? Works fine on cell phones. It is hosted for free on Heroku and may be slow to startup. -->
- Read [Pragmatic programmer](https://amzn.eu/d/05VM572a){:target="_blank"}. It cannot hurt.
- You’re welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions){:target="_blank"} on GitHub to help improve this article.

Watch "The Rust Standard Library is SO Confusing...Until Now!" by Travis Media, another take on the same topic:

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/ODk38qJ1A3U?si=SAss1APdTHPIcvNK" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
    <div style="position: relative; padding-bottom: 56.25%; height: 0;">
        <iframe loading="lazy"
        src="https://www.youtube.com/embed/ODk38qJ1A3U"
        title="The Rust Standard Library is SO Confusing...Until Now! (Travis Media)"
        style="position: absolute; inset: 0; width: 100%; height: 100%;"
        allowfullscreen>
        </iframe>
    </div>
    <figcaption style="text-align: center;">The Rust Standard Library is SO Confusing...Until Now! (Travis Media)</figcaption>
</figure>





----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 05: Advanced patterns]({%link docs/06_programmation/rust/021_doc/doc_05.md%}) | [Back to episode 00: Introduction and first steps ↺]({%link docs/06_programmation/rust/021_doc/doc_00.md%}) |
