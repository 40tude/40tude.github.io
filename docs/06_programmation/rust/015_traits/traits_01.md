---
published: true
lang: en-US
layout: default
title: "Rust Traits: Defining Character - 01"
description: "Rust traits, episode 01: dynamic dispatch with trait objects, default implementations, multiple trait bounds and where clauses."
image: docs/06_programmation/rust/015_traits/assets/img00.webp
parent: "Rust"
#math: mathjax
nav_order: 351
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

## This is Episode 01
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **3 parts** and **10 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: The Basics.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/015_traits/traits_00.md%}): Introduction, how the series is organized, a first trait and static dispatch with `impl Trait` and generics.
> * [Episode 01]({%link docs/06_programmation/rust/015_traits/traits_01.md%}) **(you are here)**: Dynamic dispatch with `Box<dyn Trait>`, default implementations, multiple traits and `where` clauses.
>
> **🔵 Part 2: Trait Patterns**
> * [Episode 02]({%link docs/06_programmation/rust/015_traits/traits_02.md%}): Implementing `Display` on our own types, then blanket implementations.
> * [Episode 03]({%link docs/06_programmation/rust/015_traits/traits_03.md%}): The orphan rules, and the newtype pattern to get around them.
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

* **Dynamic dispatch**: use `Box<dyn Trait>` to handle different concrete types at runtime
* Requires [indirection]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#indirection) via fat pointers + [vtable]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#fat-pointer-and-vtable) lookup (slower, but more flexible)
* Useful for collections of heterogeneous objects (`Vec<Box<dyn Trait>>`)
* **Default implementations**: traits can provide fallback behavior, a type overrides only what it needs
* **Multiple traits**: `T: Measurable + Identifiable` requires both, `where` clauses keep long bounds readable

<div align="center">
<img src="./assets/img00.webp" alt="Star Wars style poster May the Trait Be With You, Episode 1 and a half, The Trait Awakens, with a Death Star and a star destroyer" width="450"/><br/>
<!-- <span>In space, no one can hear you scream.</span> -->
</div>


## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}


In the [previous episode]({%link docs/06_programmation/rust/015_traits/traits_00.md%}), we defined our first trait, `Measurable`, implemented it for two temperature sensors and wrote functions that accept any `Measurable` type, everything being resolved at compile time. Now we arrive in Munich, where the sensors are only known at runtime.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 🟢 Part 1 (continued): The Basics









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Dynamic Dispatch
Where the data types are discovered at runtime.




### Running the demo code
{: .no_toc }

* Right click on `assets/01_dyn_dispatch`
* Select the option "Open in Integrated Terminal"
* `cargo run`

<div align="center">
<img src="./assets/img04.webp" alt="Terminal in 01_dyn_dispatch: cargo run prints Reading: 1 and Reading: 77" width="450" loading="lazy"/><br/>
<!-- <span>Running code in Rust Playground</span> -->
</div>



### Explanations 1/2
{: .no_toc }

In the previous sample code everything is fine but everything is known at compile time. This means that when we arrive in Munich at the factory, once the sensors are deployed, we open the source code, we list all the sensors, we compile and run the new version of the monitoring system... This is simply not scalable. Among others because this is not maintainable (we will end up with a custom version per plant).

What we need is a way to dynamically call the right version of `get_temp()`. What we want to write is something like: `println!("Reading: {}", s.get_temp());` no matter if `s` is a sensor of type `TempSensor1` or `TempSensor2`.

This is where dynamic dispatch comes in.




### Show me the code!
{: .no_toc }

```rust
trait Measurable {
    fn get_temp(&self) -> f64;
}

struct TempSensor01 {
    temp: f64,
}
impl Measurable for TempSensor01 {
    fn get_temp(&self) -> f64 {
        self.temp
    }
}

#[allow(dead_code)]
struct TempSensor02 {
    label: String,
    temp: f64,
}
impl Measurable for TempSensor02 {
    fn get_temp(&self) -> f64 {
        self.temp * 9.0 / 5.0 + 32.0
    }
}

fn make_sensor(kind: &str) -> Box<dyn Measurable> {
    match kind {
        "celsius" => Box::new(TempSensor01 { temp: 1.0 }),
        "fahrenheit" => Box::new(TempSensor02 {
            label: "thermocouple".into(),
            temp: 25.0, // 77 °F
        }),
        _ => Box::new(TempSensor01 { temp: 0.0 }),
    }
}

fn main() {
    let mut sensors: Vec<Box<dyn Measurable>> = Vec::new();
    sensors.push(make_sensor("celsius"));
    sensors.push(make_sensor("fahrenheit"));

    for s in &sensors {
        println!("Reading: {}", s.get_temp());
    }
}
```

### Explanations 2/2
{: .no_toc }

The beginning of the code is exactly the same. We define the Measurable trait as before. Then we create the 2 temperature sensors and we implement `get_temp()` for each of them. Nothing new under the sun.

```rust
trait Measurable {
    fn get_temp(&self) -> f64;
}

struct TempSensor01 {
    temp: f64,
}
impl Measurable for TempSensor01 {
    fn get_temp(&self) -> f64 {
        self.temp
    }
}

struct TempSensor02 {
    label: String,
    temp: f64,
}
impl Measurable for TempSensor02 {
    fn get_temp(&self) -> f64 {
        self.temp * 9.0 / 5.0 + 32.0
    }
}
```

Now, the changes are in the `main()` function. First we create a vector of `Measurable` stuff. However, since `Measurable` is not a data type, the [statement]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#statement) looks like this: `let mut sensors: Vec<Box<dyn Measurable>> = Vec::new();`. In plain English this says something like:
* Create a mutable vector (`sensors` with an 's') of boxed trait objects implementing `Measurable`.
* `Box` puts each object on the heap, ensuring a fixed-size pointer is stored in the vector.
* The `dyn` keyword indicates dynamic dispatch, meaning the specific method to call is determined at runtime based on the actual type inside the box.

```rust
fn main() {
    let mut sensors: Vec<Box<dyn Measurable>> = Vec::new();
    sensors.push(make_sensor("celsius"));
    sensors.push(make_sensor("fahrenheit"));

    for s in &sensors {
        println!("Reading: {}", s.get_temp());
    }
}
```

Once the vector `sensors` is created, in the `for` loop we can [invoke]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) the `get_temp()` method on each element of the vector. The appropriate version of `get_temp()` is called. It does not come for free however. Behind the scene, at runtime, the code uses what is called a [fat pointer]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#fat-pointer-and-vtable). This pointer includes a pointer pointing to the data and a second pointer pointing to a table on the heap. In the table (**vtable**), there is a pointer pointing to the memory address were the `get_temp()` method is located.

In the first sample code we had direct calls because everything was known at compile time. Here we point to a table, then we find in the table the address of `get_temp()` and then we invoke it. We get much more flexibility but, again, it comes with a cost at runtime. Please don't start grumbling, don't assume but run benchmarks if you suspect the dynamic dispatch is killing your application.



***What is the `make_sensor()` function call I can see above?*** `sensors` is a vector of boxed trait objects implementing `Measurable`. In this context `make_sensor()` is a kind of factory that creates 2 different flavors of sensor based on the argument (`celsius` or the other, the He-Who-Must-Not-Be-Named). Here is the code of `make_sensor()` :

```rust
fn make_sensor(kind: &str) -> Box<dyn Measurable> {
    match kind {
        "celsius" => Box::new(TempSensor01 { temp: 1.0 }),
        "fahrenheit" => Box::new(TempSensor02 {
            label: "thermocouple".into(),
            temp: 25.0, // 77 °F
        }),
        _ => Box::new(TempSensor01 { temp: 0.0 }),
    }
}
```

Using a match [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions), based on `kind`, it returns either a box containing a pointer to a `TempSensor01` or to a `TempSensor02`. The code is as simple as possible. All sensors of the same type hold the same temperature but this is not the point here.

In the signature of the function (`fn make_sensor(kind: &str) -> Box<dyn Measurable>`) we use the `dyn` keyword to mark the dynamic dispatch while in the body we "simply" return a `Box::new(TempSensor01 OR TempSensor02)`.

Again what really matters is the `for` loop in the `main()` function. Indeed it shows how to invoke the same method on every object of the vector because they implement the `Measurable` trait.

```rust
for s in &sensors {
    println!("Reading: {}", s.get_temp());
}

```




### Exercise
{: .no_toc }

1. In `main()`, add a line `sensors.push(make_sensor("kelvin"));` and make it work
1. Can you explain the difference between `call` and `invoke` to your little sister?
1. Can you explain the difference between `expression` and `statement` to your beloved grandma?



### Summary
{: .no_toc }

* As before, 2 types of temperature sensor with a trait `Measurable`
* Thanks to dynamic dispatch we can invoke `.get_temp()` no matter the kind of sensor
* The vector definition is: `let mut sensors: Vec<Box<dyn Measurable>> = Vec::new();`
* The factory returns `Box<dyn Measurable>` (exempli gratia `Box::new(TempSensor01 { temp: 1.0 })`)









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Default Implementation
When a data type cannot yet implement a method from the trait (interface)



### Running the demo code
{: .no_toc }

* Right click on `assets/02_default_implementation`
* Select the option "Open in Integrated Terminal"
* `cargo run`


<div align="center">
<img src="./assets/img06.webp" alt="Terminal in 02_default_implementation: cargo run prints 100 and -273.15" width="450" loading="lazy"/><br/>
<!-- <span>Running code in Rust Playground</span> -->
</div>



### Explanations 1/2
{: .no_toc }

We arrive in Paris, but — as you can imagine — the team responsible for deploying and calibrating the sensors is still on strike (welcome to France 😁). We’re leaving tomorrow, the customer doesn’t want to cover extra hotel nights or flight changes, and we still need to prove that our software works end-to-end if we want to get paid.

<div align="center">
<img src="./assets/img07.webp" alt="Black and white photo of workers sitting in front of a factory gate with a sign Usine occupée par les ouvriers, a nod to the strike" width="450" loading="lazy"/><br/>
<!-- <span>Running code in Rust Playground</span> -->
</div>

This is exactly where a default implementation comes to the rescue. It lets us demonstrate a fully functional system, even if some sensors aren’t providing real measurements yet. Let’s see how.



### Show me the code!
{: .no_toc }

```rust
pub trait Measurable {
    fn get_temp(&self) -> f64 {
        -273.15
    }
}

struct TempSensor01 {
    temp: f64,
}

impl Measurable for TempSensor01 {
    fn get_temp(&self) -> f64 {
        self.temp
    }
}

struct TempSensor02 {
    label: String,
    temp: f64,
}
impl Measurable for TempSensor02 {}

fn main() {
    let sensor100 = TempSensor01 { temp: 100.0 };
    println!("{}", sensor100.get_temp());

    let sensor200 = TempSensor02 {
        label: "thermocouple".into(),
        temp: 200.0,
    };
    println!("{}", sensor200.get_temp());
}
```


### Explanations 2/2
{: .no_toc }

By now you should know the story. 2 temperature sensors define 2 different data types and a trait `Measurable` propose an interface.

What is new here, is that the trait proposes a default implementation for the `get_temp()` method.

```rust
pub trait Measurable {
    fn get_temp(&self) -> f64 {
        -273.15
    }
}
```
It says something like: if a data type wants to have the `Measurable` trait but is not yet able to define the `get_temp()` method, don't worry, be happy, I will provide a default version for free.

And this is exactly what happens with TempSensor02 with the line:

```rust
impl Measurable for TempSensor02 {}
```

Note that the body is empty. Do you see the `{}`? The `get_temp()` is simply not yet defined for `TempSensor02`. When the monomorphization takes place, the default implementation will be used instead. This is what we can see in the terminal.

* When `println!("{}", sensor100.get_temp());` is executed the value `100` is displayed
* When the line `println!("{}", sensor200.get_temp());` is executed the value `-273.15` is  displayed while one could have expected `200`.

We should also keep in mind that it's not all or nothing. Read the code below. Try to anticipate the outputs. Copy/paste and run the code below in the [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024){:target="_blank"} (I can't do it for you honey).


```rust
pub trait Measurable {
    fn get_temp(&self) -> f64 {
        -273.15
    }

    fn get_label(&self) -> String {
        "No Label".into()
    }
}

struct TempSensor01 {
    temp: f64,
}

impl Measurable for TempSensor01 {
    fn get_temp(&self) -> f64 {
        self.temp
    }
    // `get_label` is not implemented
}

#[allow(dead_code)]
struct TempSensor02 {
    label: String,
    temp: f64,
}

impl Measurable for TempSensor02 {
    // `get_temp` is not implemented

    fn get_label(&self) -> String {
        self.label.clone().into()
    }
}

fn main() {
    let sensor100 = TempSensor01 { temp: 100.0 };
    let sensor200 = TempSensor02 { label: "thermocouple".into(), temp: 200.0 };

    println!("{}°C, label: {}", sensor100.get_temp(), sensor100.get_label());
    println!("{}°C, label: {}", sensor200.get_temp(), sensor200.get_label());
}
```

Now, when your tears of joy have dried, step back and take the time to realize how flexible the "default implementation" option is. For example think about a `Measurable` trait in a lib. The consumers of the lib can use it immediately. The values they obtain may seem strange at first, but at least they can develop the software component they are in charge of. Later, when you are able to replace the default implementation with the real implementation, nothing will change from their point of view. API users will simply obtain more realistic values.



### Exercise
{: .no_toc }

1. Add `get_label()` method with default implementation to `Measurable`
1. Call it on `sensor100` and `sensor200` in `main()`



### Summary
{: .no_toc }

* A trait can propose default implementations for its methods
* Data type willing to implement the trait can cherry pick the methods they want to define
* This is not all or nothing and you can have much more than 52 shades of grey
* From the consumer of the interface everything seems OK.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Multiple Traits
Where using the generic [syntax]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic) allow to add more than one trait bounds to the [parameters]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) of a function

### Running the demo code
{: .no_toc }

* Right click on `assets/03_multiple_traits`
* Select the option "Open in Integrated Terminal"
* `cargo run`


<div align="center">
<img src="./assets/img08.webp" alt="Terminal in 03_multiple_traits: cargo run prints Sensor : NA (100 °C) and Sensor : thermo-8086 (-273.15 °C)" width="450" loading="lazy"/><br/>
<!-- <span>Running code in Rust Playground</span> -->
</div>



### Explanations 1/2
{: .no_toc }

You have played with the last sample code in Rust Playground. Don't you? It is simple, easy to understand and everything looks like we are running a kind of inventory. However, the point was to demonstrate the default implementation and so, in the `main()` function we have a line similar to: `println!("{}°C, label: {}", sensor100.get_temp(), sensor100.get_label());`

Now let's say we want to write a kind of `inventory()` function. One of the constraints *we want to have* is to make sure that the parameters of the function implement the [methods]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) we need. Here we needed to be able to [invoke]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) `.get_temp()` and `.get_label()`.

This is where multiple traits and bounds come into the game since they do exactly that. In the function signature, using the generic syntax, we can specify which trait must be available (no matter if it is via a default implementation or not)

Let's read some code.


### Show me the code!
{: .no_toc }

```rust
// ----------------------------
pub trait Measurable {
    fn get_temp(&self) -> f64 {
        -273.15
    }
}

pub trait Identifiable {
    fn get_id(&self) -> String {
        "NA".into()
    }
}

// ----------------------------
struct TempSensor01 {
    temp: f64,
}
impl Identifiable for TempSensor01 {}
impl Measurable for TempSensor01 {
    fn get_temp(&self) -> f64 {
        self.temp
    }
}

// ----------------------------
struct TempSensor02 {
    label: String,
    temp: f64,
}
impl Measurable for TempSensor02 {}
impl Identifiable for TempSensor02 {
    fn get_id(&self) -> String {
        self.label.clone()
    }
}

// ----------------------------
struct TempSensor03 {
    temp: f64,
}
impl Measurable for TempSensor03 {}

// Static dispatch, generic syntax
fn inventory<T: Measurable + Identifiable>(sensor: &T) {
    println!("Sensor : {} ({} °C)", sensor.get_id(), sensor.get_temp());
}

fn main() {
    let sensor1 = TempSensor01 { temp: 100.0 };

    let sensor2 = TempSensor02 {
        label: "thermo-8086".into(),
        temp: 200.0,
    };

    inventory(&sensor1);
    inventory(&sensor2);

    // let sensor3 = TempSensor03 { temp: 300.0 };
    // inventory(&sensor3); // ! Does not compile : Identifiable is required by this bound in `inventory`
}
```


### Explanations 2/2
{: .no_toc }

At the top of the code we define 2 traits: `Measurable` and `Identifiable`. They both have a unique method and they both propose a default implementation of their respective method: `get_temp()` that we know by heart and `get_id()` which returns the `id` of the temperature sensor.

```rust
pub trait Measurable {
    fn get_temp(&self) -> f64 {
        -273.15
    }
}

pub trait Identifiable {
    fn get_id(&self) -> String {
        "NA".into()
    }
}
```

Then we define our two friends `TempSensor01` and `TempSensor02`. Their respective implementation is not yet complete and they use the default implementations of the trait when needed. For example here is what is written for `TempSensor01`:

```rust
struct TempSensor01 {
    temp: f64,
}
impl Measurable for TempSensor01 {
    fn get_temp(&self) -> f64 {
        self.temp
    }
}
impl Identifiable for TempSensor01 {}
```

There is a last data type, named `TempSensor03`. It has the `Measurable` trait (and it leverages the default implementation) but it does not have the `Identifiable` trait.

```rust
struct TempSensor03 {
    temp: f64,
}
impl Measurable for TempSensor03 {}
```

In the `main()` function we create two sensors and we pass them as [argument]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) to the `inventory()` function.

Sorry, nothing exciting here. What did you expect? In fact, the most interesting part of the code is the definition of the `inventory()` function.

```rust
fn inventory<T: Measurable + Identifiable>(sensor: &T) {
    println!("Sensor : {} ({} °C)", sensor.get_id(), sensor.get_temp());
}
```

In plain French it says: My name is `inventory`. I use the generic syntax <T: Measurable + Identifiable> to declare that I work with any type `T` that implements both the `Measurable` and `Identifiable` traits.

When someone [calls]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) me, they must pass me a `sensor`, which is a reference to such data type. Because of the trait bounds, I know that this parameter will always provide the methods `get_id()` and `get_temp()`, so I can safely print its identifier and temperature.

**Note:** Between you and me I would prefer to write `fn inventory<T: Measurable x Identifiable>(sensor: &T) {...}` because, for me, `x` is associated with `AND` while `+` is associated with `OR`.

**Note:** The syntax may become hard to read if we have many trait bounds. This is where the `where` clause can help. In our case it does not make a big difference however:

```rust
fn inventory<T>(sensor: &T)
where
    T: Measurable + Identifiable,
{
    println!("Sensor : {} ({} °C)", sensor.get_id(), sensor.get_temp());
}
```
But it helps with the code below:

```rust
fn combine<A, B, C>(a: &A, b: &B) -> C
where
    A: Measurable + Identifiable,
    B: Identifiable,
    C: From<(String, f64)>,
{
    C::from((a.get_id(), b.get_id().len() as f64))
}
```






### Exercise
{: .no_toc }

1. Uncomment the lines at the end of `main()`
1. Build and make sure the code does not compile
1. Make the code working with `sensor3`







### Summary
{: .no_toc }

* Using the generic syntax
* We can express the fact that a function requires
    * A type implementing more than one trait
    * Multiple types implementing various traits
* The `where` helps to keep function definition clean and lean









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

In this episode we gained flexibility:
* Dynamic dispatch (`Box<dyn Trait>`) when the types are discovered at runtime.
* Default implementations and multiple trait bounds give us flexibility for free.

{: .important }
> This is the end of 🟢 Part 1. We now have what we need to define and use traits in our everyday Rust code. Just starting with Rust? Stop here, practice, and come back later for Parts 2 and 3.

In [Episode 02]({%link docs/06_programmation/rust/015_traits/traits_02.md%}) we start 🔵 Part 2. We want to write `println!("{}", sensor1)`, and the road goes through `Display` and blanket implementations.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 00: Static dispatch]({%link docs/06_programmation/rust/015_traits/traits_00.md%}) | [Episode 02: Display and blanket implementations →]({%link docs/06_programmation/rust/015_traits/traits_02.md%}) |
