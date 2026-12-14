---
published: true
lang: en-US
layout: default
title: "Rust Traits: Defining Character - 06"
description: "Rust traits, episode 06: associated constants for units that nobody can change, and associated functions used as factories."
image: docs/06_programmation/rust/015_traits/assets/img00.webp
parent: "Rust"
#math: mathjax
nav_order: 356
date               : 2025-09-14 14:02:00
last_modified_date : 2026-12-14 19:45:52
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


<!-- <h2 align="center">
<span style="color:orange"><b>This post is under construction.</b></span>
</h2> -->

## This is Episode 06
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
> * [Episode 03]({%link docs/06_programmation/rust/015_traits/traits_03.md%}): The orphan rules, and the newtype pattern to get around them.
> * [Episode 04]({%link docs/06_programmation/rust/015_traits/traits_04.md%}): Trait bounds inheritance, extension traits, and `Display` for trait objects.
> * [Episode 05]({%link docs/06_programmation/rust/015_traits/traits_05.md%}): Associated types.
> * [Episode 06]({%link docs/06_programmation/rust/015_traits/traits_06.md%}) **(you are here)**: Associated constants and associated functions.
>
> **🔴 Part 3: From Traits to Plugins**
> * [Episode 07]({%link docs/06_programmation/rust/015_traits/traits_07.md%}): Modules and crates, creating sensors dynamically.
> * [Episode 08]({%link docs/06_programmation/rust/015_traits/traits_08.md%}): Self-registering sensors with `once_cell`.
> * [Episode 09]({%link docs/06_programmation/rust/015_traits/traits_09.md%}): One registry per sensor family, sensors and actuators, and the conclusion.



## TL;DR
{: .no_toc }

* **Associated constants**: embed fixed data like units (`°C`, `°F`) directly in the trait, tied to the type not the instance
* `&'static str` constants point to literals stored in the read-only data of the binary
* **Associated [functions]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure)**: factory-like functions defined at the trait level (`fn new_set_to_zero() -> Self`)
* `Self: Sized` ensures these functions work only on concrete types, not on trait objects

<div align="center">
<img src="./assets/img00.webp" alt="Star Wars style poster May the Trait Be With You, Episode 1 and a half, The Trait Awakens, with a Death Star and a star destroyer" width="450"/><br/>
<!-- <span>In space, no one can hear you scream.</span> -->
</div>


## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}


In the [previous episode]({%link docs/06_programmation/rust/015_traits/traits_05.md%}), associated types let each sensor choose the type it returns. A trait can also hold constants and functions: let's see how.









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

## Associated Functions and Constants

Where we expand traits capabilities with inner constants and static functions defined at the trait level.

### Running the demo code
{: .no_toc }

* Right click on `assets/08_associated_functions_constants`
* Select the option "Open in Integrated Terminal"
* `cargo run --example ex00`
* `cargo run --example ex01`

<div align="center">
<img src="./assets/img23.webp" alt="Terminal in 08_associated_functions_constants: ex00 prints 25 °C and 77 °F, ex01 prints factory sensors at 0 °C and 32 °F" width="450" loading="lazy"/><br/>
<!-- <span>Comment about the picture above</span> -->
</div>



### Explanations 1/3
{: .no_toc }

I got a meeting with the guys from the technical support team. Because of °F (how could it be otherwise) it is a nightmare. One plant was about to explode last week in China while another one, in North Carolina, simply shutdown for 2H. We need to fix this problem, once and for all...

One idea could be to make sure the unit of the sensor (°C, °K and even °F) is part of the interface/trait. We don't really need a method like `.set_unit()`. Too dangerous because one could call it and change the unit... No, instead we need a constant, something that no one will be able to change.

And... And this is where **trait associated constants** come to the rescue. Let's see how.


### Show me the code!
{: .no_toc }

The code below correspond to `ex00`.


```rust

trait TempSensor {
    const UNIT: &'static str; // associated constant
    fn get_temp(&self) -> f64;
}

struct TempSensor01 {
    temp: f64,
}

impl TempSensor for TempSensor01 {
    const UNIT: &'static str = "°C";
    fn get_temp(&self) -> f64 {
        self.temp
    }
}

struct TempSensor02 {
    temp: f64,
}
impl TempSensor for TempSensor02 {
    const UNIT: &'static str = "°F";
    fn get_temp(&self) -> f64 {
        self.temp * 9.0 / 5.0 + 32.0
    }
}

fn main() {
    let s1 = TempSensor01 { temp: 25.0 };
    let s2 = TempSensor02 { temp: 25.0 }; // 77 °F

    println!("Temp 1: {} {}", s1.get_temp(), TempSensor01::UNIT);
    println!("Temp 2: {} {}", s2.get_temp(), TempSensor02::UNIT);
}
```


### Explanations 2/3
{: .no_toc }

First, in the trait definition of `TempSensor` we add an associated constant named `UNIT` (all in upper case to please Rustfmt and Clippy). It is important to realize that `UNIT` is not a good old `String`. No, it is a reference pointing to a `'static str`. It points to a string view which will be available as soon as the executable is loaded in memory and as long as the executable in still in memory. IOW : it is a reference to an immutable slice of UTF-8 bytes baked into the binary.


```rust
trait TempSensor {
    const UNIT: &'static str; // associated constant
    fn get_temp(&self) -> f64;
}
```

Think about it this way. After the compilation, the compiler knows the "blocks of of UTF-8 encoded bytes". I don't want to say strings here, but you can think about chars if this help. They are used in the code to describe this `UNIT` of temperatures or this other one. These blocks of chars will be embedded in the final executable. If you open the executable file with a text editor you can find them with others like : "This program cannot be run in DOS mode".

<div align="center">
<img src="./assets/img28.webp" alt="ex00.exe opened as text in VS Code: binary noise with a °F string framed in yellow next to a panic message" width="450" loading="lazy"/><br/>
<span>Open ex00.exe with VScode and search for "°F"</span>
</div>

To be precise, those string [literals]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#literals) are part of the read-only data section (`.rodata`) of the binary. When we run the application, it is loaded in memory and the different implementations of `UNIT` point to their respective memory cell, the first char of the block of chars. What I just say is a lie. Indeed, `&'static str` is a [fat pointer]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#fat-pointer-and-vtable) that stores a pointer to the first byte of the literal, and the length of the slice. But you can keep the first image if this helps.

Once these "requirements" are defined in the interface (trait) we can look at the implementation. Here it's easy, we just fill in the holes.

```rust
impl TempSensor for TempSensor01 {
    const UNIT: &'static str = "°C";
    fn get_temp(&self) -> f64 {
        self.temp
    }
}
```
You know the `get_temp()` method by heart. New and more interesting is the `UNIT` [initialization]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#assignment-vs-initialization) `const UNIT: &'static str = "°C";`. In plain Italian it says that UNIT of this implementation will reference the literal "°C". Easy.

Finally in the `main()` function I show how to use the UNIT of each sensor and make sure display the value and the units.

```rust
println!("Temp 1: {} {}", s1.get_temp(), TempSensor01::UNIT);
```
Please not that we do not write `s1::UNIT` but `TempSensor01::UNIT`. The constant is associated to the trait not the instance of the trait. This is a very good thing. Indeed, we can be sure that all sensors of type Sensor01 have the same unit.


What I say about the trait associated constants that are tied to the trait rather than to a specific instance is also true for the trait associated functions. Let's see how :





### Show me the code!
{: .no_toc }

The code below correspond to `ex01`.

```rust
trait TempSensor {
    const UNIT: &'static str;

    fn get_temp(&self) -> f64;

    // Associated function (no self)
    fn new_set_to_zero() -> Self
    where
        Self: Sized;
}

struct TempSensor01 {
    temp: f64,
}

impl TempSensor for TempSensor01 {
    const UNIT: &'static str = "°C";

    fn get_temp(&self) -> f64 {
        self.temp
    }

    fn new_set_to_zero() -> Self {
        TempSensor01 { temp: 0.0 }
    }
}

struct TempSensor02 {
    temp: f64,
}

impl TempSensor for TempSensor02 {
    const UNIT: &'static str = "°F";

    fn get_temp(&self) -> f64 {
        self.temp * 9.0 / 5.0 + 32.0
    }

    fn new_set_to_zero() -> Self {
        TempSensor02 { temp: 0.0 }
    }
}

fn main() {
    let s1 = TempSensor01::new_set_to_zero();
    let s2 = TempSensor02::new_set_to_zero();

    println!("Factory sensor 1: {} {}", s1.get_temp(), TempSensor01::UNIT);
    println!("Factory sensor 2: {} {}", s2.get_temp(), TempSensor02::UNIT);
}
```


### Explanations 3/3
{: .no_toc }

In the code above, we can now create sensor instances and whose value is reset to 0. Here is how this is expressed in the `main()` function :

```rust
fn main() {
    let s1 = TempSensor01::new_set_to_zero();
    let s2 = TempSensor02::new_set_to_zero();
    ...
}
```
The point is that `new_set_to_zero()` does not apply to an instance (how could it be?) but to the trait (`TempSensor01` or `TempSensor02`). `new_set_to_zero()` returns an instance (see `s1` or `s2`). It is a factory function that does not have a `&self` parameter like `fn get_temp(&self) -> f64 {...}` that we know by heart now.

That being said, if we look at the `TempSensor` trait we can see that it now proposes a new method `new_set_to_zero()` :

```rust
fn new_set_to_zero() -> Self
where
    Self: Sized;
```


What make this function a **trait associated function** is the fact that des not get `&self` as parameter. Instead it returns `Self`.

Again, the method `.new_set_to_zero()` is a factory. It returns a ready to use instance of "we don't know what yet", this is why it returns `Self` (with a capital `S`) the type that implements the trait.

Ok... Now it is time to study the `where` clause. To make a long story short, `Sized` a built-in marker trait automatically implemented by all types whose size is known at compile time. So `Self: Sized` is a trait bound saying something like : "this method is only available when the implementing type has a known size at compile time."

Known at compile time? Yes, you are right, this also means that this method can only be called on concrete types that implement the trait, not on trait objects.

***Um... Would you mind giving me a very simple example? Just to make sure.***

```rust
trait Factory {
    fn new() -> Self
    where
        Self: Sized;
}

struct Foo;

impl Factory for Foo {
    fn new() -> Self {
        Foo
    }
}

fn main() {
    let x = Foo::new(); // works, Foo is Sized
    // let y: Box<dyn Factory> = Box::new(Foo);
    // y.new(); // Does not compile, because Self: Sized
                // no method named `new` found for struct `Box<dyn Factory>` in the current scope
}
```
Again, associated function apply to concrete type that apply the trait (`Foo::new()`) NOT on traits objects (`y.new()`).

Now, regarding the implementation of `TempSensor` for `TempSensor01` let's focus on `new_set_to_zero()` method definition (`UNIT` and `get_temp()` are known). It comes :

```rust
impl TempSensor for TempSensor01 {

    fn new_set_to_zero() -> Self {
        TempSensor01 { temp: 0.0 }
    }
}
```

Simpler than expected. Is'nt it? The method create and return a `TempSensor01`. Period.
















### Exercise
{: .no_toc }

1. In `ex00.rs`. About trait associated constants. What if one developer writes `const UNIT: &'static str = "Fahrenheit";` and the other writes `const UNIT: &'static str = "°C";`. Modify the code so that the developers has no choice and must pick in a set of predefined unit strings. One possible solution is in `ex02.rs`.





### Summary
{: .no_toc }

* Traits can define **associated constants**, like `UNIT`, to enforce fixed, unchangeable values (e.g., °C, °F) tied to the type, not the instance.
* These constants are stored as `'static str` references in the binary’s read-only section, ensuring immutability and consistency.
* Traits can also define **associated functions** (no `&self`), which act as factory methods returning `Self`.
* The `where Self: Sized` bound ensures these functions only work on concrete types, not trait objects.
* Combined, associated constants and functions expand traits beyond methods, enabling safer, cleaner, and more expressive designs.


Good to keep in mind :
* Methods → depend on `&self` (behavior of the instance).
* **Associated constants** → fixed data that belongs to the type (like “this sensor speaks °C”).
* **Associated functions** → helper/static functions defined at the trait level (like factories, converters, validators).









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

In this episode traits went beyond methods:
* Associated constants are fixed data that belong to the type, not to the instance.
* Associated functions (no `self`) act as factories, and `Self: Sized` keeps them away from trait objects.

{: .important }
> This is the end of 🔵 Part 2. We now know the main trait patterns of Rust, enough to write our own traits and to read most trait-heavy signatures in `std`.

In [Episode 07]({%link docs/06_programmation/rust/015_traits/traits_07.md%}) we start 🔴 Part 3. The sales team wants a demo that scales: we reorganize the project with modules and crates, then create the sensors at runtime.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 05: Associated types]({%link docs/06_programmation/rust/015_traits/traits_05.md%}) | [Episode 07: Modules and crates →]({%link docs/06_programmation/rust/015_traits/traits_07.md%}) |
