---
published: true
lang: en-US
layout: default
title: "Rust Traits: Defining Character - 00"
description: "Rust traits explained with temperature sensors: what a trait is, how to implement it, and static dispatch with impl Trait and generics."
image: docs/06_programmation/rust/015_traits/assets/img00.webp
parent: "Rust"
#math: mathjax
nav_order: 350
date               : 2025-09-03 14:00:00
last_modified_date : 2026-12-14 19:52:53
---

<!--
TODO :
* Ecrire une introduction
* Vérifier tous les summary
* Ajouter des questions du lecteur. Entre autres pour passer d'une section à l'autre
* DONE : Avant le résumer, donner des exercices des trucs à faire
* Ajouter des liens sur le vocabulaire :
    * DONE paramètre, argument,
    * DONE level of indirection
    * DONE statement
    * DONE expression
    * DONE fat pointer + vtable
    * DONE Walder's law
    * DONE call vs invoke
* ???
-->


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


<!-- <h2 align="center">
<span style="color:orange"><b>This post is under construction.</b></span>
</h2> -->

## This is Episode 00
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **3 parts** and **10 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: The Basics.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/015_traits/traits_00.md%}) **(you are here)**: Introduction, how the series is organized, a first trait and static dispatch with `impl Trait` and generics.
> * [Episode 01]({%link docs/06_programmation/rust/015_traits/traits_01.md%}): Dynamic dispatch with `Box<dyn Trait>`, default implementations, multiple traits and `where` clauses.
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

* 3 parts, colored like ski slopes: 🟢 easy, 🔵 intermediate, 🔴 difficult. New to Rust? Part 1 (Episodes 00 and 01) is enough
* **Traits** define shared behavior across different data types: a contract, implemented with `impl Trait for Type`
* **Static dispatch**: compiler knows all concrete types at compile time (fast, zero runtime cost)
* [Functions]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) can accept any type implementing a trait (`&impl Trait` or generics with bounds `<T: Trait>`)
* Method call sugar: `my_sensor.get_temp()` is `<TempSensor01 as TempSensor>::get_temp(&my_sensor)` (UFCS form)

<div align="center">
<img src="./assets/img00.webp" alt="Star Wars style poster May the Trait Be With You, Episode 1 and a half, The Trait Awakens, with a Death Star and a star destroyer" width="450"/><br/>
<!-- <span>In space, no one can hear you scream.</span> -->
</div>


## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Introduction

In Rust, traits are an elegant way to define behavior that can be shared across different data types. What I really like is that I can first focus on defining my data types. Later, if I notice they share some common ground, I can extract that into a trait (think of it like a personality trait several people might share). Once the trait exists, I can enrich my data types with it—without touching their original definition. And if an external library already provides a trait, I can still implement it for my own types.

For example, imagine a trait called `Loggable`. If I have a type `Dog`, I can make it implement `Loggable` and suddenly it gains the ability to integrate with logging.

That may sound a bit abstract, so I started experimenting with a very simple project: measuring temperature with sensors that all share a `Measurable` trait. From there, I wondered whether traits could be used to structure an application around the idea of plugins. Think of an app that needs to support different file formats for reading and writing. Or one that can read data from Ethernet, serial, or Bluetooth connections. In every case, you discover at runtime which protocols/files format/sensor you need to support but they all have commonalities that can be expressed as traits.

Step by step, I experimented and discovered more and more aspects of traits. The result is this series, organized in 3 parts (see below). By the end, my hope is not just that you’ll understand how traits work and what they can do, but that you’ll have built the reflex to actually use them. I’m convinced that sometimes all it takes is hearing the same concept explained slightly differently for the “click” to happen—that *aha moment*.

### How to read
{: .no_toc }

On the technical side, I assume you’re a beginner. I don’t take anything for granted except that you have Rust and VS Code installed. I start from zero—or almost—and take the time to explain everything line by line. I show how to run code examples, encourage you to experiment, break things, and fix them again.

Each post is self-contained but meant to be read in order. They’re long—sorry!—but I wanted to take the time to explain things thoroughly. Each episode has its own table of contents and links to the others. At the beginning of every section, I show a working example along with its output. When I comment on code, I always include the full listing for clarity. And of course, everything is available in a single [GitHub repo](https://github.com/40tude/traits_as_plugins){:target="_blank"}.

So here we go. Imagine you’re chatting with a friend or a colleague. I don’t claim to know everything—I’m still learning Rust myself. There will probably be mistakes or things that could be improved. But hey, two heads are better than one, and I’m confident we’ll figure things out together.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## How This Series Is Organized

Like on ski slopes, colors tell the difficulty. The series has **3 parts**, spread over **10 episodes**:

| Part | Level | Episodes | What we learn | For whom |
|------|-------|----------|---------------|----------|
| 🟢 Part 1: The Basics | Easy | [00]({%link docs/06_programmation/rust/015_traits/traits_00.md%}), [01]({%link docs/06_programmation/rust/015_traits/traits_01.md%}) | Define and implement a trait, static vs dynamic dispatch, default implementations, multiple traits and `where` clauses | Everyone |
| 🔵 Part 2: Trait Patterns | Intermediate | [02]({%link docs/06_programmation/rust/015_traits/traits_02.md%}), [03]({%link docs/06_programmation/rust/015_traits/traits_03.md%}), [04]({%link docs/06_programmation/rust/015_traits/traits_04.md%}), [05]({%link docs/06_programmation/rust/015_traits/traits_05.md%}), [06]({%link docs/06_programmation/rust/015_traits/traits_06.md%}) | Blanket implementations, orphan rules, the newtype pattern, trait bounds [inheritance]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#composition-vs-inheritance), extension traits, associated types, functions and constants | Those who write their own traits and want to understand the ones of `std` |
| 🔴 Part 3: From Traits to Plugins | Difficult | [07]({%link docs/06_programmation/rust/015_traits/traits_07.md%}), [08]({%link docs/06_programmation/rust/015_traits/traits_08.md%}), [09]({%link docs/06_programmation/rust/015_traits/traits_09.md%}) | Modules and crates, factories, sensors and actuators that register themselves with `once_cell` | Those who want to structure an application around plugins |

A word about the red. There are no orange runs on ski slopes (yet), but every skier knows that some red runs are easier than others. Part 3 is one of them: it brings few new concepts, it mostly puts together what we learnt in Parts 1 and 2 to build a real architecture. It is red because it combines everything, not because it is abstract.

{: .important }
> Just starting with Rust? Read Part 1 (Episodes [00]({%link docs/06_programmation/rust/015_traits/traits_00.md%}) and [01]({%link docs/06_programmation/rust/015_traits/traits_01.md%})), then stop. Write code, create your own traits, hit your first walls, and come back for Parts 2 and 3 a few weeks later: the same lines will make much more sense. No shame in that, Rust is a big language and nobody learns it in one go.

Every section ends with an **exercise** and a **summary**. Try the exercise first, then read the summary.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 🟢 Part 1: The Basics









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## A Gentle Start - Static Dispatch
Where data type are known at compile time.

### Running the demo code
{: .no_toc }

I'm not going to explain how to run the code every time, so stay with me and pay attention.

* Get the project from [GitHub](https://github.com/40tude/traits_as_plugins){:target="_blank"}
* Open the folder with VSCode
* Once in VS Code, right click on `assets/00_static_dispatch`
* Select the option "Open in Integrated Terminal"




<div align="center">
<img src="./assets/img01.webp" alt="VS Code Explorer, right-click on assets/00_static_dispatch with Open in Integrated Terminal highlighted" width="450" loading="lazy"/><br/>
<span>Open in Integrated Terminal</span>
</div>




***Why do I need to open a terminal in a specific directory before to run the code?*** Simply because the project include multiple projects and some of them are more than few lines of code dropped in a `examples/demo01.rs` file.


* Enter `cargo run`



<div align="center">
<img src="./assets/img02.webp" alt="VS Code terminal in 00_static_dispatch: cargo run prints 25, 25, 77, 25 and 77" width="450" loading="lazy"/><br/>
<span>Click the images to zoom in</span>
</div>



* If you don't want to run the code locally, until the section about **Modules & Crates** ([Episode 07]({%link docs/06_programmation/rust/015_traits/traits_07.md%})), you should be able to copy and paste the code in the excellent [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024&gist=d2d109f3055e1780562c8e7a97279470){:target="_blank"}.
    * For this time, and for this time only, you can click the previous link. The source code is already in Rust Playground and so you can press CTRL+ENTER once the web page is open
    * Otherwise... Select and copy the code below.
    * Paste it in [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024){:target="_blank"}
    * Press CTRL + ENTER

Make sure the code compiles and runs otherwise this is less fun.

<div align="center">
<img src="./assets/img03.webp" alt="Rust Playground running the Measurable trait example with static dispatch, output 25, 25, 77, 25, 77" width="450" loading="lazy"/><br/>
<span>Running code in Rust Playground</span>
</div>


### Explanations 1/2
{: .no_toc }

In this section, I suggest approaching the problem from the end user standpoint. Instead of explaining what a trait is and then looking at its use in source code, we will start with a problem. We'll see how traits provide a solution and then study how they are implemented in the code.

Imagine... Imagine that we work in industry. We deploy monitoring and control systems at various sites around the world. Don't worry about it. Our task is simple: we install temperature sensors in the factory and we want to read them. Once we have the values, we can display them, store them...

<div align="center">
<img src="./assets/img05.webp" alt="Industrial plant room with blue motor pumps, white pressure tanks and colored pipes" width="450" loading="lazy"/><br/>
<!-- <span>Temperature sensors in industry</span> -->
</div>


But we have to anticipate... Sure, we're so efficient and so bright that we'll be asked to deploy other types of sensors: pressure sensors, strain gauges, flow meters, cameras... And while we're at it, we'll be asked to install actuators to close valves, unlock doors, turn on alarms...

First thing first, let's focus on the temperature sensors. Depending on the region of the world, we are asked to support both °C and °F (nobody's perfect...). On the other hand, not all sensors are the same. Some of them may be already in place... Some of them may have different communication link (serial, EtherCAT...). Some of them may return values using `f64` while other use `int16` encoding (microcontroller). So we can imagine that we have different types of temperature sensors, but this should be transparent from the software stand point.

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/LgrXd0NM2y8?si=11oJOk0zxRrH9Dsr" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/LgrXd0NM2y8"
    title="What the Fahrenheit?! - Veritasium"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">What the Fahrenheit?! - Veritasium</figcaption>
</figure>

OK... Then what?

What I just described exists under other forms in many other situations. So there are some people who are smarter than others, who took a step back from all this and said to themselves: what you actually want is for all thermocouples to be measurable. It's a bit like describing people's characters. Some are touchy, others are cheerful, and still others are candid. They are all different people, men, women, young, old... But they all have certain character traits. Well, you know what, we're going to give Rust a way to add character traits to existing data types.

For example, I create a `Dog` type with a `struct{}`. Then I create a `Cat` type with another `struct{}`. Next, I describe what the `Deceitful` character trait is. Finally, I can then enrich the `Dog` and `Cat` types with the trait `Deceitful`. If I decide that all the cats are deceitful but not the dogs, I only add the trait `Deceitful` to `Cats`. I guess, you get the idea.

I would like to underline the fact that from the developer point of view you "extend" existing data type with traits. This can be traits that already exist or some traits that you decide to create because you realized this and this features are present in more than one of your data type and so it makes sense to refactor the code and create a trait. Many traits are already available in [Rust std](https://doc.rust-lang.org/std/all.html#traits){:target="_blank"}.

Before we look at the first source code example, there is one last point to keep in mind. Given that Rust is quite strict (to say the least) when it comes to type-related issues, we can write functions that take, as [parameters]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters), only data type with certain traits. For example, I can write a function that takes, as a parameter, any animal that has the trait `Deceitful`. It will then be able to deal with `Cats`, `Parrots` and all sorts of animal owning the `Deceitful` trait. Similarly, I can create vectors that only contain animals with the trait `Deceitful`. This is pretty cool, because I can also rely on the compiler's rigor to warn me during compilation if I accidentally call the function with an  [argument]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) whose type does not have the `Deceitful` character trait. You know the story: *Compilers makes sure the good things happen — the logical errors are on you.*

Okay, let's move on to studying the first source code and see how all this apply to our thermocouples.





### Show me the code!
{: .no_toc }



```rust
pub trait Measurable {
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

// static dispatch - known at compile time
fn get_temp_from_any_sensor_static1(t: &impl Measurable) {
    println!("{}", t.get_temp());
}

// static dispatch - generic syntax
fn get_temp_from_any_sensor_static2<T: Measurable>(t: &T) {
    println!("{}", t.get_temp());
}

fn main() {
    let my_sensor = TempSensor01 { temp: 25.0 };
    println!("{}", my_sensor.get_temp());

    let sensor1 = TempSensor01 { temp: 25.0 };
    let sensor2 = TempSensor02 {
        label: "thermocouple".into(),
        temp: 25.0, // 77 °F
    };

    get_temp_from_any_sensor_static1(&sensor1);
    get_temp_from_any_sensor_static1(&sensor2);

    get_temp_from_any_sensor_static2(&sensor1);
    get_temp_from_any_sensor_static2(&sensor2);
}
```

### Explanations 2/2
{: .no_toc }

Here, I will go very slowly. Reading the source code out of order, telling you a story and making sure we all have the same basic understanding.

I first create a data type `TempSensor01`. It is very basic and it only have a float field representing the current temperature.

```rust
struct TempSensor01 {
    temp: f64,
}
```

Then I create a second data type `TempSensor02`. This one is much more sophisticated. It has fields for the current temperature and its label.

```rust
struct TempSensor02 {
    label: String,
    temp: f64,
}
```

At this point we have 2 temperature sensors, which are of 2 different data types. They are 2 different beasts, and we cannot use a `TempSensor01` in place of `TempSensor02`. This is a very good thing most of the time but ideally we would like to be able to read temperature measurements from all of them using the same function.

This is where traits comes into play. First, I create a trait named `Measurable`. Below we are saying something like: If a data type wants to be `Measurable` it must provide a `get_temp()` [method]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) which returns an `f64`. We could be stricter here and define our own data type for the temperatures to be returned (think at `type Temp = f64;` or `struct Temp(f64);`) but this is not the point here.

```rust
pub trait Measurable {
    fn get_temp(&self) -> f64;
}
```

As we can see, a trait is a kind of **contract** or a kind of **interface**. We define what is needed without defining the implementation.

That is fine but now, if we want `TempSensor01` and `TempSensor02` to be `Measurable`, we must define the `get_temp()` method **for each of them**. This is done using the `impl` (implement, implementation) keyword and then defining the `get_temp()` method. Both methods are not the same and for example, the `get_temp()` method from `TempSensor02` returns °F (what a pity...).

Additionally if the trait requires other methods we could define them here. There is no restriction but I find it useful to define everything in a single `impl` block (one per data type).

```rust
impl Measurable for TempSensor01 {
    fn get_temp(&self) -> f64 {
        self.temp
    }
}

impl Measurable for TempSensor02 {
    fn get_temp(&self) -> f64 {
        self.temp * 9.0 / 5.0 + 32.0
    }
}
```

Now let's look how it works in the `main()` function. Below I first create `my_sensor` which is of type `TempSensor01`. Since I have implemented the trait `Measurable` for the data type `TempSensor01` this means I added the `get_temp()` method to the data type `TempSensor01`. This means I can [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke)`.get_temp()` on `my_sensor`.

Next I create 2 sensors of respective type `TempSensor01` and `TempSensor02`. And now, this is really cool. Indeed I can use reference to either `TempSensor01` or `TempSensor02` as argument of the function `get_temp_from_any_sensor_static1()`.

```rust
fn main() {
    let my_sensor = TempSensor01 { temp: 25.0 };
    println!("{}", my_sensor.get_temp());

    let sensor1 = TempSensor01 { temp: 25.0 };
    let sensor2 = TempSensor02 {
        label: "thermocouple".into(),
        temp: 25.0, // 77 °F
    };

    get_temp_from_any_sensor_static1(&sensor1);
    get_temp_from_any_sensor_static1(&sensor2);
}
```

Now the question is: how the `get_temp_from_any_sensor_static1()` function is defined? See below.

The most remarkable point is that the parameter `t` is of type `&impl Measurable`. This is not true, but this is good enough for now. The code below says something like: My name is `get_temp_from_any_sensor_static1()` and I take a reference to any parameter which implements the `Measurable` trait (this is true).


```rust
fn get_temp_from_any_sensor_static1(t: &impl Measurable) {
    println!("{}", t.get_temp());
}
```
The good thing is that since I know that `t` has the trait `Measurable`, then I can call the method `get_temp()` on `t` in the body of `get_temp_from_any_sensor_static1()`.


***OK, this sounds great but how does it works?*** In fact, at compile time, when `rustc` (our best friend, the compiler) see the `impl` keyword it [monomorphizes](https://en.wikipedia.org/wiki/Monomorphization){:target="_blank"} (expand) the code for every concrete type that implements the `Measurable` trait.

Imagine that the source code is modified so that it has a definition for `fn get_temp_from_any_sensor_static1_1(t: &TempSensor01) {...}` then another for `fn get_temp_from_any_sensor_static1_2(t: &TempSensor02) {...}`. The compiler "copy and paste" source code, it expands the source, it duplicates function calls... Pick the one that click best for you.

Keep in mind that, here, everything is static. I mean once the monomorphization (source code expansion) is done, the compiler compiles the expanded code as usual. The source code is longer, the compilation takes more time but there is no penalty at runtime. More important: from the end user standpoint (you, me, your young sister) everything looks like if the function `get_temp_from_any_sensor_static1()` could accept any type of argument as long as it implements the trait `Measurable`. However, you, me, not your young sister must understand that `fn get_temp_from_any_sensor_static1_1(t: &TempSensor01) {...}` and `fn get_temp_from_any_sensor_static1_2(t: &TempSensor02) {...}` are two different functions that has nothing to do one with the other. Indeed, their signatures are completely different. One has a parameter of type `&TempSensor01` while the other has a parameter of type `&TempSensor02`. Again, 2 totally different signatures and so 2 totally different methods.

***I see `get_temp_from_any_sensor_static2()` function calls in `main()`. What is that?*** In fact when I write `fn get_temp_from_any_sensor_static1(t: &impl Measurable) {...}`, the keyword `impl` is a syntactic sugar. We can use the generic way of doing and write `fn get_temp_from_any_sensor_static2<T: Measurable>(t: &T) {...}`

```rust
fn get_temp_from_any_sensor_static2<T: Measurable>(t: &T) {
    println!("{}", t.get_temp());
}
```
Nothing sexy here. Before the list of parameters, we declare the trait `T` as `Measurable` (do you see the `<T: Measurable>`?). At the end of the day the monomorphized code is similar to the previous one. However this [syntax]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic) allow us to define functions with multiple traits: `fn get_temp_from_any_sensor_static3<T: Measurable + Identifiable>(sensor: &T) {...}`. We will use this syntax in the Multiple Traits section of [Episode 01]({%link docs/06_programmation/rust/015_traits/traits_01.md%}#multiple-traits).


### Optional - Because the evil is in the details
{: .no_toc }

Copy and paste the code fragment below in Rust Playground

```rust
pub trait TempSensor {
    fn get_temp(&self) -> f64;
}

struct TempSensor01 {
    temp: f64,
}
impl TempSensor for TempSensor01 {
    fn get_temp(&self) -> f64 {
        self.temp
    }
}

fn main() {
    let my_sensor = TempSensor01 { temp: 25.0 };
    println!("{}", my_sensor.get_temp());
}
```

<div align="center">
<img src="./assets/img27.webp" alt="Rust Playground: the TempSensor trait implemented for TempSensor01, main prints 25" width="450" loading="lazy"/><br/>
<!-- <span>Running code in Rust Playground</span> -->
</div>




Do you fully understand what happens here?

#### 1.On the side of the trait `TempSensor`
{: .no_toc }

```rust
pub trait TempSensor {
    fn get_temp(&self) -> f64;
}
```
* I don't want `self` as a parameter because `get_temp()` would take ownership of the object on which `get_temp()` is called.
* Then the caller would not be able to use the object afterwards.
* That would be silly. It is much better to expect a `&self` as a first parameter.

#### 2. On the side of the caller `main()`
{: .no_toc }

```rust
println!("{}", my_sensor.get_temp());
```

* Because the method’s receiver (see `fn get_temp(&self) -> f64 {...}`) expect `&self` as a first parameter, the call site needs a shared borrow as a first argument.
* Rust’s method-call sugar applies auto-borrow (and auto-deref when needed), so we don’t have to write the `&` ourselves.
* `my_sensor.get_temp()` is "desugared" to something like:

```rust
println!("{}", <TempSensor01 as TempSensor>::get_temp(&my_sensor));
```
Do you see the `&` in front of `my_sensor` in `::get_temp(&my_sensor)`? `<TempSensor01 as TempSensor>::get_temp(&my_sensor)` is called the **UFCS** (Uniform Function Call Syntax) form.

Again, if the normal method call is:

```rust
let my_sensor = TempSensor01 { temp: 25.0 };
println!("{}", my_sensor.get_temp());
```

Then the UFCS form (desugared equivalent) is:

```rust
println!("{}", TempSensor::get_temp(&my_sensor));
```

And if there could be ambiguity (multiple traits with `get_temp()` for example), it can be disambiguate with the concrete type:

```rust
println!("{}", <TempSensor01 as TempSensor>::get_temp(&my_sensor));
```


#### 3. Two questions, just to make sure
{: .no_toc }

*1. In Rust Playground, what happens if you modify `main()` as below?*

```rust
fn main() {
    let my_sensor = TempSensor01 { temp: 25.0 };
    println!("{}", &my_sensor.get_temp());
}
```

It works apparently and 25 is printed. We can imagine that we helped the compiler, showing that we know the call is desugared as: `<TempSensor01 as TempSensor>::get_temp(&my_sensor)`. But **NO**. In fact, due to precedence of the operators, instead it means something like "call `get_temp()`, *then* take a reference to the return value". In other words: `& (my_sensor.get_temp())` which is a `&f64`.





*2. In Rust Playground, what happens if you modify `main()` as below?*

```rust
fn main() {
    let my_sensor = TempSensor01 { temp: 25.0 };
    println!("{}", (&my_sensor).get_temp());
}
```
It works, 25 is printed and it corresponds to our intent. Indeed `(&my_sensor)` is an explicit borrow of `my_sensor`. The method `.get_temp(&self)` expects `&self`, so the types match perfectly. However, it’s redundant and unnecessary because the compiler would have inserted the `&` automatically in `my_sensor.get_temp()`.



At this point we should have everything we need to understand this first sample code. Read it, read it again. Run it, modify it. Break it. Make it run again. I can't do it for you.







### Exercise
{: .no_toc }

1. Add a `get_label()` method to the `Measurable` trait
1. Implement it for `TempSensor01` and `TempSensor02`
1. Use it in `get_temp_from_any_sensor_static1` to display the label (if any)
1. Copy and paste the code below in Rust Playground. Make sure you understand each line

```rust
pub trait TempSensor {
    fn get_temp(&self) -> f64;
}

struct TempSensor01 {
    temp: f64,
}
impl TempSensor for TempSensor01 {
    fn get_temp(&self) -> f64 {
        self.temp
    }
}

fn main() {
    let my_sensor = TempSensor01 { temp: 25.0 };

    let t1 = my_sensor.get_temp();                                  // auto-borrow
    let t2 = (&my_sensor).get_temp();                               // explicit borrow
    let t3 = TempSensor::get_temp(&my_sensor);                      // UFCS form
    let t4 = <TempSensor01 as TempSensor>::get_temp(&my_sensor);    // fully explicit UFCS

    println!("{} {} {} {}", t1, t2, t3, t4);
}
```



### Summary
{: .no_toc }

* We have 2 types of temperature sensor
* We define a trait Measurable
    * Kind of contract/interface with a set of methods, functions, variables to be implemented
* We implement the method of the trait for the data type of interest
* We can define a function that take as parameter any variable with the trait Measurable
    * We can either use the `impl` keyword or the generic syntax
* So far everything is known at compile time. There is no impact at runtime.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

In this episode we defined our first trait and used it with static dispatch:
* A trait is a contract: we define it once, then implement it for each data type.
* `&impl Trait` and `<T: Trait>` accept any type implementing the trait, and the compiler monomorphizes the code for each of them.
* `my_sensor.get_temp()` is sugar for `<TempSensor01 as TempSensor>::get_temp(&my_sensor)`.

In [Episode 01]({%link docs/06_programmation/rust/015_traits/traits_01.md%}) we arrive in Munich: the sensors are only known at runtime, and static dispatch is no longer enough.




----

| Previous episode | Next episode |
|:---|---:|
|  | [Episode 01: Dynamic dispatch and defaults →]({%link docs/06_programmation/rust/015_traits/traits_01.md%}) |
