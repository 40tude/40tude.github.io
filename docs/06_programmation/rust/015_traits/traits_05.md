---
published: true
lang: en-US
layout: default
title: "Rust Traits: Defining Character - 05"
description: "Rust traits, episode 05: associated types let each sensor choose the type it returns, without generic noise in every signature."
image: docs/06_programmation/rust/015_traits/assets/img00.webp
parent: "Rust"
#math: mathjax
nav_order: 355
date               : 2025-09-14 14:01:00
last_modified_date : 2026-12-14 19:52:53
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


<!-- <h2 align="center">
<span style="color:orange"><b>This post is under construction.</b></span>
</h2> -->

## This is Episode 05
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
> * [Episode 05]({%link docs/06_programmation/rust/015_traits/traits_05.md%}) **(you are here)**: Associated types.
> * [Episode 06]({%link docs/06_programmation/rust/015_traits/traits_06.md%}): Associated constants and associated functions.
>
> **🔴 Part 3: From Traits to Plugins**
> * [Episode 07]({%link docs/06_programmation/rust/015_traits/traits_07.md%}): Modules and crates, creating sensors dynamically.
> * [Episode 08]({%link docs/06_programmation/rust/015_traits/traits_08.md%}): Self-registering sensors with `once_cell`.
> * [Episode 09]({%link docs/06_programmation/rust/015_traits/traits_09.md%}): One registry per sensor family, sensors and actuators, and the conclusion.



## TL;DR
{: .no_toc }

* A generic trait (`trait TempSensor<T>`) lets sensors return different types, but every function using it needs extra type parameters
* **Associated types** (`type Output;`): each implementation picks its type once
* Simpler signatures: `fn log_temperature<S: TempSensor>(sensor: &S)`, the type is read as `S::Output`
* One output type per trait impl → no confusing multiple implementations
* A bound on the associated type (`type Output: std::fmt::Display`) guarantees what we can do with it

<div align="center">
<img src="./assets/img00.webp" alt="Star Wars style poster May the Trait Be With You, Episode 1 and a half, The Trait Awakens, with a Death Star and a star destroyer" width="450"/><br/>
<!-- <span>In space, no one can hear you scream.</span> -->
</div>


## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}


In the [previous episode]({%link docs/06_programmation/rust/015_traits/traits_04.md%}), a trait required `Display`, an extension trait gave every sensor a `.pretty()` method, and we implemented `Display` for `Box<dyn TempSensor>`. Now some sensors return `f64` and others `i16`.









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

## Associated types

Where the type subsystem allow us to have type placeholder associated with a trait to simplify how code is written.

### Running the demo code
{: .no_toc }

* Right click on `assets/07_associated_type`
* Select the option "Open in Integrated Terminal"
* `cargo add rand`
* `cargo run --example ex00`
* `cargo run --example ex01`

<div align="center">
<img src="./assets/img21.webp" alt="Terminal in 07_associated_type: examples ex00 and ex01 print random temperature readings" width="450" loading="lazy"/><br/>
<!-- <span>Comment about the picture above</span> -->
</div>



### Explanations 1/3
{: .no_toc }

I just got a call from Switzerland. In the next factory some of the sensors returns values as float (`f64`) while others returns value as integer (`i16`). We need to take it into account and one way of doing could based on a generic trait with type [parameters]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters). Let's how it works.


### Show me the code!
{: .no_toc }

The code below correspond to `ex00`.

```rust
trait TempSensor<T> {
    fn get_temp(&self) -> T;
}

struct TempSensor01 {}
impl TempSensor<f64> for TempSensor01 {
    fn get_temp(&self) -> f64 {
        let temp: f64 = rand::random_range(10.0..35.0);
        temp
    }
}

struct TempSensor02 {}
impl TempSensor<i16> for TempSensor02 {
    fn get_temp(&self) -> i16 {
        let temp: i16 = rand::random_range(500..950);
        temp
    }
}

fn log_temperature<T, S>(sensor: &S)
where
    S: TempSensor<T>,
    T: std::fmt::Display,
{
    let reading: T = sensor.get_temp();
    println!("Temperature reading: {}", reading);
}

fn main() {
    let sensor1 = TempSensor01 {};
    let sensor2 = TempSensor02 {};

    log_temperature(&sensor1);
    log_temperature(&sensor2);
}
```


### Explanations 2/3
{: .no_toc }

First we define a generic trait over the return type. As usual now, it has a `get_temp()` method that returns a value of type... `T` (and not `f64` as before).

```rust
trait TempSensor<T> {
    fn get_temp(&self) -> T;
}
```
This is cool because now we can implement various sensors returning different data type: `f64`, `i8`... The type is now a "parameter" of the trait.

Then we define `TempSensor01`. Unlike what we did in the previous examples, the struct is empty (no `temp` field). Indeed in this sample code we simulate temperature readings.

```rust
struct TempSensor01 {}
```

And then we implement `TempSensor` for `TempSensor01`. But wait, we must pass the data type of the returned temperature reading as a parameter. To do so we write:

```rust
impl TempSensor<f64> for TempSensor01 {
    fn get_temp(&self) -> f64 {
        let temp: f64 = rand::random_range(10.0..35.0);
        temp
    }
}
```

Do you see the `<f64>` in `impl TempSensor<f64> for TempSensor01 {...` ? In the body of the function this is business as usual. We just need to make sure we return an `f64`.

We do the same thing for `TempSensor02` which return `°F` encoded as `i16`. Here the temperature in returned as tenth of degree and 752 means 75.2°F.

It is important to see the parameter type (the `<i16>`) in the line `impl TempSensor<i16> for TempSensor02 {...`. This is what makes `TempSensor02` a sensor returning `i16` values.

The `main()` function looks like this:

```rust
fn main() {
    let sensor1 = TempSensor01 {};
    let sensor2 = TempSensor02 {};

    log_temperature(&sensor1);
    log_temperature(&sensor2);
}
```

We create 2 sensors: `sensor1` returns °C as `f64` while sensor2 return tenth of °F as `i16`. Then, using the same function, we log temperatures measurements we get from `sensor1` and `sensor2`. It looks great so far. Let see how `log_temperature()` is written:

```rust
fn log_temperature<T, S>(sensor: &S)
where
    S: TempSensor<T>,
    T: std::fmt::Display,
{
    let reading: T = sensor.get_temp();
    println!("Temperature reading: {}", reading);
}
```
It's not the Addams Family house, but it sure looks like it.

<div align="center">
<img src="./assets/img22.webp" alt="Drawing of the gloomy Addams family mansion behind a wrought iron gate marked Addams" width="450" loading="lazy"/><br/>
<!-- <span>Comment about the picture above</span> -->
</div>

The issue is that whenever we use `TempSensor` in a function or struct, we must specify the type parameter and add trait bounds for it. This is what happens above where the `log_temperature()` function need to be generic over both the sensor type and the return type.

The function signature becomes verbose – we had to introduce a placeholder type `T` and a trait bound `S: TemperatureSensor<T>` to use the sensor. If the trait had multiple type parameters, the complexity would grow even more.

Worst... One could define multiple implementation of the same temperature sensor overs multiples returned type: `impl TempSensor<f64> for TempSensor01 {...` and `impl TempSensor<i32> for TempSensor01 {...`. This could be misleading, confusing... Read this [page](https://doc.rust-lang.org/book/ch20-02-advanced-traits.html#:~:text=The%20difference%20is%20that%20when,we%20want%20to%20use){:target="_blank"}.

Yes it works but there is a better way. Let's see how associated types can make our life easier.



### Show me the code!
{: .no_toc }

The code below correspond to `ex01`.

```rust
trait TempSensor {
    type Output: std::fmt::Display;
    fn get_temp(&self) -> Self::Output;
}

struct TempSensor01 {}
impl TempSensor for TempSensor01 {
    type Output = f64; // returns f64
    fn get_temp(&self) -> Self::Output {
        let temp: Self::Output = rand::random_range(10.0..35.0);
        temp
    }
}

struct TempSensor02 {}
impl TempSensor for TempSensor02 {
    type Output = i16; // returns i16

    fn get_temp(&self) -> Self::Output {
        let temp: Self::Output = rand::random_range(500..950);
        temp
    }
}

fn log_temperature<S: TempSensor>(sensor: &S) {
    let reading: S::Output = sensor.get_temp();
    println!("Temperature reading: {}", reading);
}

fn main() {
    let sensor1 = TempSensor01 {};
    let sensor2 = TempSensor02 {};

    log_temperature(&sensor1);
    log_temperature(&sensor2);
}
```


### Explanations 3/3
{: .no_toc }

Most important point. The main function is the same. Nothing change here and this is a good thing.

```rust
fn main() {
    let sensor1 = TempSensor01 {};
    let sensor2 = TempSensor02 {};

    log_temperature(&sensor1);
    log_temperature(&sensor2);
}
```

Second point, the `log_temperature()` function becomes much simpler to write. This is again a very good thing because, me, you and all the team members will be able to leave at 5PM on Friday.

```rust
fn log_temperature<S: TempSensor>(sensor: &S) {
    let reading: S::Output = sensor.get_temp();
    println!("Temperature reading: {}", reading);
}
```

Let's read the function signature. It uses a generic [syntax]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic) and it says: the parameter `sensor` is a reference on a data type `S`. `S` has been introduced before the list of parameters. `S` is a `TempSensor` (see the `<S: TempSensor>`)

***OK, I got it but how the function can log indifferently `f64` and `i16`?*** It doesn't. Don't forget monomorphization will happen at compile time. However you ask a very good question. How do we explain to the monomorphization system that, in this version of the function, the returned value is a float while in this version, it is an integer. One way or another, we need an additional parameter to specify the type of the output.

And this is where the parameter `Output` help us. For now, just replace `Output` by `f64` or `i16` and read the line below:

```rust
let reading: S::Output = sensor.get_temp();
```

With this in mind the monomorphization will expand/generalize a version of the function that reads an `int16` and a `f64` in another.

***OK... But where the Output parameter comes from?***

Let's look the trait `TempSensor` at the beginning of the code. It looks like:

```rust
trait TempSensor {
    type Output;
    fn get_temp(&self) -> Self::Output;
}
```

It says something which goes like this: My name is TempSensor, I'm a trait and the syntax of my definition is generic. In this definition, `Output` is an associated type (a `String`, an `i16`...). Any type that implements me must choose what `Output` is and implement `get_temp()` so it returns that `Output`.

However, the code in the example is slightly different:

```rust
trait TempSensor {
    type Output: std::fmt::Display;
    fn get_temp(&self) -> Self::Output;
}
```
I just add a bound to the associated type so that I'm sure I can print the `Output`. In the same way I could indicate a default value (`type Output = f64;`) but I believe it is unstable. Give it a try in Rust Playground.

Now we can read the `TempSensor` implementation for `TempSensor01` (°C as float):


```rust
struct TempSensor01 {}
impl TempSensor for TempSensor01 {
    type Output = f64;
    fn get_temp(&self) -> Self::Output {
        let temp: Self::Output = rand::random_range(10.0..35.0);
        temp
    }
}
```
I first indicate the data type of the returned value (see `type Output = f64;`). Then I write the rest of the function as usual and add `Self::Output` to please the compiler.






### Exercise
{: .no_toc }

1. Add `TempSensor03` working with Kelvin and f32
1. Create `sensor3` in `main()` and log it.





### Summary
{: .no_toc }

* Using generic traits with type parameters (`trait TempSensor<T>`) allows sensors to return different types (e.g., `f64`, `i16`), but it makes function signatures verbose and can lead to confusing multiple implementations.
* Associated types simplify this by letting a trait declare a type placeholder inside its definition:

  ```rust
  trait TempSensor {
      type Output;
      fn get_temp(&self) -> Self::Output;
  }
  ```
* Each implementation specifies what `Output` is (e.g., `f64`, `i16`), making the trait cleaner and avoiding repeated type parameters in every function.
* Functions like `log_temperature<S: TempSensor>` become much simpler, since `S::Output` is tied directly to the sensor type.
* Associated types improve readability, reduce boilerplate, and prevent inconsistent implementations compared to generic type parameters.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

Associated types keep our signatures readable. In [Episode 06]({%link docs/06_programmation/rust/015_traits/traits_06.md%}) the technical support team has a °F nightmare: associated constants fix the unit once and for all, and associated functions become factories.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 04: Inheritance and extension traits]({%link docs/06_programmation/rust/015_traits/traits_04.md%}) | [Episode 06: Associated constants and functions →]({%link docs/06_programmation/rust/015_traits/traits_06.md%}) |
