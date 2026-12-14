---
published: true
lang: en-US
layout: default
title: "Rust Traits: Defining Character - 03"
description: "Rust traits, episode 03: the orphan rules forbid a foreign trait on a foreign type, and the newtype pattern gets us around them."
image: docs/06_programmation/rust/015_traits/assets/img00.webp
parent: "Rust"
#math: mathjax
nav_order: 353
date               : 2025-09-03 14:00:00
last_modified_date : 2026-12-14 19:52:53
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


<!-- <h2 align="center">
<span style="color:orange"><b>This post is under construction.</b></span>
</h2> -->

## This is Episode 03
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **3 parts** and **10 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: The Basics.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/015_traits/traits_00.md%}): Introduction, how the series is organized, a first trait and static dispatch with `impl Trait` and generics.
> * [Episode 01]({%link docs/06_programmation/rust/015_traits/traits_01.md%}): Dynamic dispatch with `Box<dyn Trait>`, default implementations, multiple traits and `where` clauses.
>
> **🔵 Part 2: Trait Patterns**
> * [Episode 02]({%link docs/06_programmation/rust/015_traits/traits_02.md%}): Implementing `Display` on our own types, then blanket implementations.
> * [Episode 03]({%link docs/06_programmation/rust/015_traits/traits_03.md%}) **(you are here)**: The orphan rules, and the newtype pattern to get around them.
> * [Episode 04]({%link docs/06_programmation/rust/015_traits/traits_04.md%}): Trait bounds inheritance, extension traits, and `Display` for trait objects.
> * [Episode 05]({%link docs/06_programmation/rust/015_traits/traits_05.md%}): Associated types.
> * [Episode 06]({%link docs/06_programmation/rust/015_traits/traits_06.md%}): Associated constants and associated functions.
>
> **🔴 Part 3: From Traits to Plugins**
> * [Episode 07]({%link docs/06_programmation/rust/015_traits/traits_07.md%}): Modules and crates, creating sensors dynamically.
> * [Episode 08]({%link docs/06_programmation/rust/015_traits/traits_08.md%}): Self-registering sensors with `once_cell`.
> * [Episode 09]({%link docs/06_programmation/rust/015_traits/traits_09.md%}): One registry per sensor family, sensors and actuators, and the conclusion.



## TL;DR
{: .no_toc }

* Rust’s **orphan/coherence rules**: you cannot implement a foreign trait for a foreign type
* `impl<T> Display for T` does not compile: `T` is not a local type
* **Newtype pattern**: wrap a type in a local tuple struct to regain ownership and implement foreign traits safely
* A struct holding a reference must name its lifetime: `struct AsDisplay<'a, T>(&'a T)`
* Helper functions (`as_display`) can hide boilerplate when using newtypes

<div align="center">
<img src="./assets/img00.webp" alt="Star Wars style poster May the Trait Be With You, Episode 1 and a half, The Trait Awakens, with a Death Star and a star destroyer" width="450"/><br/>
<!-- <span>In space, no one can hear you scream.</span> -->
</div>


## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}


In the [previous episode]({%link docs/06_programmation/rust/015_traits/traits_02.md%}), we implemented `Display` on our own type and let blanket implementations write the code of `.print()` and `.pretty()` for every sensor. Now we try to mix both... and the compiler says no.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 🔵 Part 2 (continued): Trait Patterns









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Orphan/coherence rules
Where the compiler warns us before we shoot ourselves in the foot.



### Running the demo code
{: .no_toc }

* Right click on `assets/04_blanket_implementation`
* Select the option "Open in Integrated Terminal"
* `cargo run --example ex03`

Remember the Alamo

<div align="center">
<img src="./assets/img25.webp" alt="Still from the western film The Alamo, a group of frontiersmen in buckskin and hats looking ahead, a nod to Remember the Alamo" width="450" loading="lazy"/><br/>
<!-- <span>Running code in Rust Playground</span> -->
</div>

But remember, this code **does not compile**.

<div align="center">
<img src="./assets/img12.webp" alt="cargo run --example ex03 fails with error E0210, type parameter T must be used for some local type, and E0609 no field id on &T" width="900" loading="lazy"/><br/>
<!-- <span>Running code in Rust Playground</span> -->
</div>






### Explanations 1/2
{: .no_toc }

Earlier we learnt how to implement the `Display` trait for `TempSensor01`. It worked like a charm. We just learnt about the generalized trait implementation. Let's mix both and get the best of both worlds!


### Show me the code!
{: .no_toc }

```rust
pub trait Measurable {
    fn get_temp(&self) -> f64;
}

pub trait Identifiable {
    fn get_id(&self) -> String;
}

struct TempSensor01 {
    temp: f64,
    id: String,
}

impl Measurable for TempSensor01 {
    fn get_temp(&self) -> f64 {
        self.temp
    }
}

impl Identifiable for TempSensor01 {
    fn get_id(&self) -> String {
        self.id.clone()
    }
}

impl<T> std::fmt::Display for T
where
    T: Measurable + Identifiable,
{
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "id={}, temp={}", self.id, self.temp)
    }
}

fn main() {
    let sensor1 = TempSensor01 { temp: 100.0, id: "Zoubida".into() };
    println!("{}", sensor1);
}
```





### Explanations 2/2
{: .no_toc }

We have 2 traits (`Measurable` and `Identifiable`). Then we define a `TempSensor01` data type which implements both traits.

In the `main()` function we write `println!("{}", sensor1);` hoping that it will work because we have been brave and smart.

Indeed we use the generic syntax to define the implementation of the trait `std::fmt::Display`. Since we are very smart we do not forget to add some trait bounds because we want to make sure that only the data types having the `Measurable` and `Identifiable` traits will be allowed to use it.

So beautiful, so well written, so smart... Look below:

```rust
impl<T> std::fmt::Display for T
where
    T: Measurable + Identifiable,
{
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "id={}, temp={}", self.id, self.temp)
    }
}
```


Nice try but **NO**. This does not work. To make a long story short
* This does not compile because of Rust's **orphan/coherence rules**
* Indeed, ``Display`` is a foreign trait (defined in `std::fmt`).
* We are not allowed to implement a **foreign trait** for a **foreign type**.
* Indeed in the code above `impl<T> Display for T where T: ...`, the target type `T` is a generic 'any' type (not a local type that we own) → prohibited.

The idiomatic solution is the **newtype pattern** where we wrap our `T` in a local type (that we own), then we implement `std::fmt::Display` for that wrapper. Additionally we can offer a helper to make it easier to use.

In the next section we will see how the newtype pattern can be used in our case.



### Exercise
{: .no_toc }

1. Compile the code once again
1. Read the compiler messages. Did you? Really? Line by line from the beginning to the end? Read it again... Just to make sure...
1. Does it make more sense?
1. Will you be able to interpret it the next time you read it?


### Summary
{: .no_toc }

* Rust's coherence rules do not allow us to implement foreign trait for foreign type
* This is a good thing because multiple implementations could exist in a large app with multiple crates etc. and calling the expected implementation would be impossible.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Newtype pattern I
<!-- {: .no_toc } -->

Where the compiler writes implementation code for an *intermediate* data type.

### Running the demo code
{: .no_toc }

* Right click on `assets/04_blanket_implementation`
* Select the option "Open in Integrated Terminal"
* `cargo run --example ex04`

<div align="center">
<img src="./assets/img13.webp" alt="cargo run --example ex04 prints id=Zoubida, temp=100" width="450" loading="lazy"/><br/>
<!-- <span>Running code in Rust Playground</span> -->
</div>



### Explanations 1/2
{: .no_toc }

In the previous sample code we learnt that we cannot write `impl<T> std::fmt::Display for T...`. This is because we do not own the trait `std::fmt::Display` nor the generic type `T`. As often, the trick is to add a [level of indirection]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#indirection) by defining an intermediate data type that we own and on which we can implement `std::fmt::Display`. Let's see how.





### Show me the code!
{: .no_toc }

```rust
use std::fmt::{Display, Formatter, Result as FmtResult};

pub trait Measurable {
    fn get_temp(&self) -> f64;
}

pub trait Identifiable {
    fn get_id(&self) -> String;
}

struct TempSensor01 {
    temp: f64,
    id: String,
}

impl Measurable for TempSensor01 {
    fn get_temp(&self) -> f64 {
        self.temp
    }
}

impl Identifiable for TempSensor01 {
    fn get_id(&self) -> String {
        self.id.clone()
    }
}

struct AsDisplay<'a, T: Measurable + Identifiable>(&'a T);

impl<T> Display for AsDisplay<'_, T>
where
    T: Measurable + Identifiable,
{
    fn fmt(&self, f: &mut Formatter<'_>) -> FmtResult {
        write!(f, "id={}, temp={}", self.0.get_id(), self.0.get_temp())
    }
}

fn main() {
    let sensor1 = TempSensor01 { temp: 100.0, id: "Zoubida".into() };
    println!("{}", AsDisplay(&sensor1));
}
```


### Explanations 2/2
{: .no_toc }

You know the song... Two traits (`Measurable` and `Identifiable`). Then we define a `TempSensor01` data type which implements both traits.

We also define an intermediate data type named `AsDisplay`. The line below doesn't compile but this is good enough for now because I want to underline that this defines a **tuple struct** with a single field.

```rust
struct AsDisplay<T: Measurable + Identifiable>(&T)
```

**Note:** Just to make sure, don't take it personally if you already know all this:
* A tuple struct looks like: `struct Point(i32, i32);`
* It has unnamed fields, accessed by index (`p.0`, `p.1`)
* It’s syntactically close to a tuple but defines a new distinct type (this is the key of the trick)
* It can be used to define our new type adding a thin wrapper around an existing type: `struct Temperature(f64); // is a different type from plain f64`

In addition, the tuple struct, the wrapper, stores a reference (&T). Any struct that contains a reference **must** name the lifetime of that reference. [Lifetime elision](https://doc.rust-lang.org/reference/lifetime-elision.html){:target="_blank"} works in function signatures but **not** in struct definitions, so the compiler forces us to add one. Finally the working line of code is:

```rust
struct AsDisplay<'a, T: Measurable + Identifiable>(&'a T);
```

Now we have our intermediate data type and we can implement `Display` on it. It looks like this:

```rust
impl<T> Display for AsDisplay<'_, T>
where
    T: Measurable + Identifiable,
{
    fn fmt(&self, f: &mut Formatter<'_>) -> FmtResult {
        write!(f, "id={}, temp={}", self.0.get_id(), self.0.get_temp())
    }
}
```

The only point of attention is the weird syntax `self.0.get_id()`. However if we remember that `AsDisplay` is a `tuple struct` with a single, unnamed field then this way of writing should be clearer. `self.0` points to the first and unique field. `.get_id()` or `.get_temp()` call the method.

With this way of expressing things, in the `main()` function we can write:

```rust
println!("{}", AsDisplay(&sensor1));
```

Here is what happens: we temporarily wrap a borrow of `sensor1` into `AsDisplay`. `println!` detects that `AsDisplay` data type implements `Display`. It calls our custom `fmt`, which in turn delegates to the `Measurable` and `Identifiable` methods of the underlying sensor, and the resulting string is printed.

**Long version:**
1. **Borrowing the sensor**
   * `&sensor1` creates a shared reference to `sensor1`.
   * The type of that [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions) is `&TempSensor01`.

2. **Constructing the wrapper**
   * `AsDisplay(&sensor1)` calls the tuple struct constructor for `AsDisplay`.
   * This produces a temporary value of type `AsDisplay<'_, TempSensor01>`.
   * The lifetime `'_` is inferred to be “the lifetime of `&sensor1`,” i.e. the borrow is tied to the scope of the `println!` call.

3. **Macro expansion**
   * The `println!` macro expands roughly into a call to `std::fmt::Arguments::new_v1()` and eventually a call to `std::io::stdout().write_fmt(...)`.
   * Inside this machinery, Rust sees the `{}` placeholder and asks: *Does the type `AsDisplay<'_, TempSensor01>` implement `Display`?*

4. **Trait resolution**
   * The compiler finds our `impl<'a, T> Display for AsDisplay<'a, T>` where `T: Measurable + Identifiable`.
   * Since `TempSensor01` implements both `Measurable` and `Identifiable`, the blanket implementation applies.

5. **Calling `fmt`**
   * The formatting machinery calls `AsDisplay::fmt(&wrapper, f)`.
   * Inside our `fmt` implementation, `self.0` gives access to the inner `&TempSensor01`.
   * Then `get_id()` and `get_temp()` are called on the inner sensor to build the string.

6. **Printing to stdout**
   * The result of `write!(...)` inside `fmt` is passed back up through the formatting machinery.
   * `println!` finally writes the formatted string (`id=Zoubida, temp=100`) followed by a newline to standard output.









### Exercise
{: .no_toc }

1. Why, in the newtype pattern, we use a tuple struct and not a simple tuple?
1. When you write `let bob = (18, &sensor1);`. What is love? Oops, what is `bob`? Is it a value, a data type, something else?

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/HEXWRTEbj1I?si=BNdfSwzvtKeduEur" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/HEXWRTEbj1I"
    title="Haddaway - What Is Love (Official 4K Video)"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">Haddaway - What Is Love (Official 4K Video)</figcaption>
</figure>





### Summary
{: .no_toc }

* The newtype pattern involve an intermediate data type that we own
* This type is a tuple struct with a single field
    * `struct AsDisplay<'a, T: Measurable + Identifiable>(&'a T);`
* We create a newtype by passing a reference to a variable of the initial data type
    * `println!("{}", AsDisplay(&sensor1));`








**However, this is not yet perfect because we create a temporary variable in the `println!` macro. No?** Let's see if we can improve things.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Newtype pattern II
Where we use a convenient function call to hide the use of the ad hoc data type.



### Running the demo code
{: .no_toc }

* Right click on `assets/04_blanket_implementation`
* Select the option "Open in Integrated Terminal"
* `cargo run --example ex05`

<div align="center">
<img src="./assets/img14.webp" alt="cargo run --example ex05 prints id=Zoubida, temp=100 and id=TempSensor02 - Roberta, temp=200" width="450" loading="lazy"/><br/>
<!-- <span>Running code in Rust Playground</span> -->
</div>



### Explanations 1/2
{: .no_toc }

This section will be short and easy because we will apply the trick we used earlier in the [`Blanket Implementation II`]({%link docs/06_programmation/rust/015_traits/traits_02.md%}#blanket-implementation-ii).



### Show me the code!
{: .no_toc }

```rust
use std::fmt::{Display, Formatter, Result as FmtResult};

pub trait Measurable {
    fn get_temp(&self) -> f64;
}

pub trait Identifiable {
    fn get_id(&self) -> String;
}

struct TempSensor01 {
    temp: f64,
    id: String,
}

impl Measurable for TempSensor01 {
    fn get_temp(&self) -> f64 {
        self.temp
    }
}

impl Identifiable for TempSensor01 {
    fn get_id(&self) -> String {
        self.id.clone()
    }
}

struct TempSensor02 {
    temp: f64,
    id: String,
}

impl Measurable for TempSensor02 {
    fn get_temp(&self) -> f64 {
        self.temp
    }
}

impl Identifiable for TempSensor02 {
    fn get_id(&self) -> String {
        "TempSensor02 - ".to_owned() + &self.id
    }
}

struct AsDisplay<'a, T: Measurable + Identifiable>(&'a T);

impl<'a, T> Display for AsDisplay<'a, T>
where
    T: Measurable + Identifiable,
{
    fn fmt(&self, f: &mut Formatter<'_>) -> FmtResult {
        write!(f, "id={}, temp={}", self.0.get_id(), self.0.get_temp())
    }
}

fn as_display<T: Measurable + Identifiable>(t: &T) -> AsDisplay<'_, T> {
    AsDisplay(t)
}

fn main() {
    let sensor1 = TempSensor01 { temp: 100.0, id: "Zoubida".into() };
    let sensor2 = TempSensor02 { temp: 200.0, id: "Roberta".into() };

    println!("{}", as_display(&sensor1));
    println!("{}", as_display(&sensor2));
}
```


### Explanations
{: .no_toc }

Not much to say. The code is mostly the same. Two traits (`Identifiable` and `Measurable`), two data type (`TempSensor01` and `TempSensor02`). The same newtype pattern.

We only add a convenient `as_display()` function to build the wrapper without naming the type (`AsDisplay`) at call site.

```rust
fn as_display<T: Measurable + Identifiable>(t: &T) -> AsDisplay<'_, T> {
    AsDisplay(t)
}
```

One thing to keep in mind. In the `main()` function, `as_display()` looks polymorphic but no, no, no. There are 2 monomorphized implementations created at compile time. One per data type.

```rust
fn main() {
    ...
    println!("{}", as_display(&sensor1));
    println!("{}", as_display(&sensor2));
}
```






### Exercise
{: .no_toc }

1. Compare source code of the sections `Newtype pattern I` and `Newtype pattern II`
1. Which one do *you* prefer?
1. Why?
1. Double check the pros and cons with your preferred LLM




### Summary
{: .no_toc }

* This is a matter of taste and how you want express things in your code.
* `println!("{}", AsDisplay(&sensor1));` VS `println!("{}", as_display(&sensor1));`









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

We know the orphan rules and how to get around them with a newtype. In [Episode 04]({%link docs/06_programmation/rust/015_traits/traits_04.md%}) a trait requires another one, extension traits add methods for free, and `Display` lands on trait objects.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 02: Display and blanket implementations]({%link docs/06_programmation/rust/015_traits/traits_02.md%}) | [Episode 04: Inheritance and extension traits →]({%link docs/06_programmation/rust/015_traits/traits_04.md%}) |
