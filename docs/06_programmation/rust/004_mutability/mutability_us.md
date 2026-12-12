---
# published: true
layout: default
lang: en-US
title: "Bindings in Rust: Much More Than Just Variables - 01"
description: "Rust, episode 1: talk about bindings rather than variables, immutable is not const, where to put mut. Example taken from the Rustlings move_semantics3 exercise."
image: docs/06_programmation/rust/004_mutability/assets/stack_heap.webp
parent: "Rust"
#math: mathjax
nav_order: 100
date               : 2025-05-15 11:00:00
last_modified_date : 2026-12-12 22:16:39
---

# Bindings in Rust: Much More Than Just Variables
{: .no_toc }

Bindings rather than variables, and binding mutability
{: .lead }

The French version of this page is available [here]({%link docs/06_programmation/rust/004_mutability/mutability.md%})

This post is the first episode of a series of 4. The list of episodes is at the [end of the page](#episodes).

## TL;DR
{: .no_toc }
In a Rust context, I think it's better to stop talking about variables and instead talk about bindings. Indeed, a binding is richer than a classic variable.

1. It associates a name with the state of an instance of a type ``<T>``
1. It adds properties
    * of mutability
    * of ownership
    * of borrowing
    * of lifetime
1. Static code analysis ensures that the properties of the bindings are respected.

In this episode:
* In Rust, by default, everything is immutable. And *immutable* is not *constant* (``const``).
* ``mut`` qualifies the binding, not the type: we write ``fn fill_vec(mut vec: Vec<i32>)``, not ``fn fill_vec(vec: mut Vec<i32>)``.
* A ``Vec<T>`` is made of 2 pieces: a control structure on the stack and the data on the heap.

To keep in mind for the whole series:
* ``blah_blah_blah`` is a mutable/immutable binding that binds the name to the **state** of a concrete instance of a type ``<T>``.
* **Ownership rule** : Each concrete instance has a single owner at any given time and is automatically dropped when that owner goes out of scope.
* **Reference rule** : At any given time you can have **either** one mutable reference (writer) or multiple immutable references (readers).
* Compilers make sure the good things happen — the logical errors are on you.

## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}

## Introduction

Like many people new to Rust, I installed [Rustlings](https://github.com/rust-lang/rustlings). Here is the code for the exercise ``move_semantics3.rs``.

```rust
// TODO: Fix the compiler error in the function without adding any new line.
fn fill_vec(vec: Vec<i32>) -> Vec<i32> {
    vec.push(88);
    vec
}

fn main() {
    // You can optionally experiment here.
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn move_semantics3() {
        let vec0 = vec![22, 44, 66];
        let vec1 = fill_vec(vec0);
        assert_eq!(vec1, [22, 44, 66, 88]);
    }
}
```

Don't waste any time. Copy and paste the code above into the excellent [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024) page and press ``Test``. You should see a message that looks like this:

```rust
Compiling playground v0.0.1 (/playground)
error: expected type, found keyword `mut`
 --> src/main.rs:1:18
  |
1 | fn fill_vec(vec: mut Vec<i32>) -> Vec<i32> {
  |                  ^^^ expected type

error[E0423]: expected value, found macro `vec`
 --> src/main.rs:2:5
  |
2 |     vec.push(88);
  |     ^^^ not a value

error[E0423]: expected value, found macro `vec`
 --> src/main.rs:3:5
  |
3 |     vec
  |     ^^^ not a value

For more information about this error, try `rustc --explain E0423`.
error: could not compile `playground` (bin "playground") due to 3 previous errors
```

In short, it doesn't pass the compilation and the goal of the exercise is precisely to correct the code in order to satisfy the compiler.

### Note
When I say that "it doesn't compile" it's a misnomer. In fact, when we "compile" here are the main steps and the different tools used. In what follows, I will continue to say "it doesn't compile" but now we agree on what that implies. I have put in bold 2 of the steps that we will have the opportunity to discuss again.

|Stage	                         | Quick description  |
|:-------------------------------|:-------------------|
| Parsing / Lexing	             | The source code is tokenized then organized |
| AST Construction	             | Construction of an Abstract [Syntax]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic) Tree (AST) |
| Name Resolution	             | Resolving paths ( ``foo::bar``), variables, modules |
| Type Checking	                 | Each [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions), [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure), variable is strictly typed |
| Trait Resolution	             | Traits constraints are checked |
| **Lifetime Analysis**	         | Analysis of lifetimes ( ``'t``, etc.) for references |
| **Borrow Checking**	         | Ensures that there are no mutability or aliasing conflicts |
| Const Evaluation	             | ``const`` are calculated for validation |
| MIR Construction	             | Rust transforms the code into an intermediate representation optimized for analysis (the MIR) |
| MIR Optimizations	             | Rust optimizes the MIR before passing it to LLVM (low level virtual machine, see clang for example) |
| Code Generation (LLVM IR)	     | Rust generates LLVM intermediate code |
| LLVM Optimizations	         | LLVM optimizes even more |
| Machine Code	                 | The binary code is produced |

OK... Let's go back to the code. In the section ``test`` we create a vector ``vec0`` that we pass as an [argument]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) to a function ``fill_vec()``. The latter returns a vector ``vec1`` that is none other than the previous one to which we have added the value 88 (see the line ``assert``).

On its side, the function ``fill_vec()`` has a [parameter]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) ``vec`` which is a vector of ``i32`` and it returns a vector of ``i32``. In the body of the function there is a ``.push(88)`` which modifies the contents of the vector.

Here is the solution I proposed:

```rust
// TODO: Fix the compiler error in the function without adding any new line.
fn fill_vec(mut vec: Vec<i32>) -> Vec<i32> {
    //      ^^^----- Do you see the `mut` here?
    vec.push(88);
    vec
}

fn main() {
    // You can optionally experiment here.
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn move_semantics3() {
        let vec0 = vec![22, 44, 66];
        let vec1 = fill_vec(vec0);
        assert_eq!(vec1, [22, 44, 66, 88]);
    }
}
```

In the function signature ``fill_vec()`` I added a ``mut`` in front of the parameter ``vec``.

***Okay, great... So?*** Well... Now we're going to have to explain what's going on and that's going to allow us to revisit a lot of topics.


















## Binding mutability
We are interested in the first line of code

```rust
let vec0 = vec![22, 44, 66];
```

Here ``vec0`` is an immutable binding that binds the name ``vec0`` to the full state of a concrete instance of type ``Vec<i32>``

***Hey, hey, hey. Can you start again? You've lost me... I see what a vector of ``i32`` is. It's an array whose size can vary and which contains 32-bit integers. On the other hand, binding... Why don't you just say that we declare a variable ``vec0``?***

In fact, if we were in another programming language, C++ for example, yes, we would say that the line corresponds to the declaration of the variable ``vec0``. After that, I would explain that, basically, we associate with the name ``vec0`` (which we will manipulate in the program) a memory area that contains values.

In Rust the notion of binding goes further:

1. There is always the association of a name with a value. We will see later that it is rather the association of a name with the state of an instance but that is not important for the moment.
1. That we enrich with additional properties. Examples: Who owns it? Can it be changed? Can it be loaned? For how long?...
1. These properties are used at compile time (not at runtime) to prove that the code is managing memory correctly (reading, writing, freeing, [concurrent]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#concurrency) accesses, etc.)



A binding is therefore a strong commitment (a contract). We sign it with our blood to the compiler, and the latter will refuse to compile our code if we don't keep our word. As you can see, the atmosphere in Rust is quite nice, but hey, it's for our own good.

That being said, I propose that from now on we start using the word binding instead of the word variable.

Now, you have to know this, but in Rust, by default, **everything is immutable** . Where, for example, in C++, everything is mutable by default.

```cpp
// code C++
int       x = 42; // non const by default
const int y = 42; // a constant
```


In Rust, it's the opposite:

```rust
let mut x               = 42; // mutable binding
let     y               = 42; // immutable binding by default
const   MAX_SCORE: u32  = 42; // a constant
                              // to show constants exist in Rust
```




{: .note-title }
>Why Rust Says "Immutable" Instead of "Constant"?
>
> In Rust, variables are **immutable by default**, and the opposite of *mutable* is *immutable*—**not** *constant*. That’s intentional.
>
>`let` creates a **binding**, which links a name to a value. By default, this binding is **immutable**.
>
>Using `mut` allows to change the value that the binding refers to.
>
>This is different from declaring a **constant**, which uses the `const` keyword.
>
>A `const` in Rust is:
>* Evaluated at compile time
>* Inlined wherever it’s used
>* Never mutable, not even with `mut`
>* Not tied to a memory location like a binding
>
>So even though both immutable bindings and constants can't be modified, they are **different concepts**:
>
>* `immutable` refers to whether a binding can be reassigned or not
>* `const` defines a compile-time constant value that is embedded in the binary
>
>That’s why Rust talks about **immutability** instead of *const-ness* when dealing with variables. They may seem similar, but they serve very different purposes.










Ok, let's go back on track. Regarding the previous code, it's not better or worse in C++, it's just a different philosophy. In C++ I have to specify if I want a variable to be constant. In Rust I have to specify if I want a binding to be mutable. From a security/safety point of view there is undoubtedly an advantage to everything being constant by default. It's true that if we can avoid breaking a rocket at takeoff by writing a 1 where it shouldn't, it's not so bad. For the rest, I'm certain that if tomorrow we could rewrite the ISO specifications of C++ it's the choice we would make (C dates from 72 and C++ from 85 while Rust only dates from 2006).

Now that we've talked about binding and immutability by default, if I go back to the first line of code:

```rust
let vec0 = vec![22, 44, 66];
```

``vec0`` is indeed an immutable binding on a ``Vec<i32>``.

***Um... Wait... Is it the binding that's immutable? Isn't it the contents of the vector? Are you sure about that?***






### Binding mutability test

{: .note }
Use the [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024). Run tests, crash everything, read compiler messages, and “waste time" trying to figure out what's going on. No one can do it for you, and it's much better than watching kitten shorts on YouTube.

OK... “You talkin to me?". You take it that way? Come on, get out if you're a man. We're going to go do a test outside. Copy and paste the code below into [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024) and press ``Run`` (CTRL+ENTER). It's the same code as before except I put everything in the function ``main()`` and, to make you happy, I also added a ``mut`` in front of ``Vec<i32>`` in the function signature ``fill_vec()``.

```rust
fn fill_vec(vec: mut Vec<i32>) -> Vec<i32> {
    vec.push(88);
    vec
}

fn main() {
    let vec0 = vec![22, 44, 66];
    let vec1 = fill_vec(vec0);
    assert_eq!(vec1, [22, 44, 66, 88]);
}
```


If you try to run the code, this is the message from the compiler:

```rust
Compiling playground v0.0.1 (/playground)
error: expected type, found keyword `mut`
 --> src/main.rs:1:18
  |
1 | fn fill_vec(vec: mut Vec<i32>) -> Vec<i32> {
  |                  ^^^ expected type

error[E0423]: expected value, found macro `vec`
 --> src/main.rs:2:5
  |
2 |     vec.push(88);
  |     ^^^ not a value

error[E0423]: expected value, found macro `vec`
 --> src/main.rs:3:5
  |
3 |     vec
  |     ^^^ not a value

For more information about this error, try `rustc --explain E0423`.
error: could not compile `playground` (bin "playground") due to 3 previous errors
```




Basically... It says that on the first line of the code there is a syntax error. Indeed, after the colon that follow the parameter name ``vec``, it expects a type and it read ``mut``. Now, if you modify the code as below (in the signature of ``fill_vec()``, ``mut`` is in front of the binding name ``vec``) everything should go well.

```rust
fn fill_vec(mut vec: Vec<i32>) -> Vec<i32> {
    vec.push(88);
    vec
}

fn main() {
    let vec0 = vec![22, 44, 66];
    let vec1 = fill_vec(vec0);
    assert_eq!(vec1, [22, 44, 66, 88]);
}
```

I'm still stuck on the first line of code. So I don't want to talk about function [calls]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) etc. for the moment. But hey, the little test we just did confirms what I was saying. Mutability is a property of the binding, it's not a property of the data (``[22, 44, 66]``) and even less of the name (``vec0``).

***Ok... Mutability is associated with binding... But then the data is modifiable? I don't understand anything!***

### A first detour to understand what happens in memory
Don't move. We're going to have to take a detour to understand what's happening in memory. This should allow us to realize that in the latter, physically, all areas are potentially mutable. What saves us is that in the code we announce what we want (mutable, immutable) and then the compiler, aka Vinz Clortho, Gozer's Key Master, keeps an eye on things and authorizes (or not) that this or that memory area be modified.

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/o1T-D_37qz0?si=SJxX45O-FpypvG-1&amp;start=14" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/n_b2no3-1tc?si=IE1ZqkvIcFx3je0U" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/n_b2no3-1tc"
    title=""
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;"></figcaption>
</figure>


Come on, let's go, I'll explain it to you and it's a good thing because the data type ``Vec<T>``(vector containing data of type ``T``: ``i32``, ``f64``...) is interesting. Indeed, even if in the code we manipulate it as a single entity, it is made up of 2 parts:

1. On one side, there is a control structure. I call it PLC. It's not the official term. I think I read "structure Vec<T>", "internal representation" or "metadata".
1. and on the other the data set ( ``[22, 44, 66]``in our example). There, I believe that the official term is simply “buffer".

**The PLC control structure contains 3 fields:**

1. **P** : the address where the data ( ``[22, 44, 66]``) is stored in memory. It is a pointer.
1. **L** : the current length of the vector (3 in our example)
1. **C** : the capacity of the vector (10 for example). If this were the case, the vector would contain 3 elements of type ``i32`` and it would have the possibility of receiving 7 more before having to be resized.






**The dataset:**

* It is a memory area that contains the 3 32-bit integers:``[22, 44, 66]``

Additionally, the 2 components of the data type ``Vec<T>`` are stored in 2 different memory areas:

1. The control structure (PLC) is on the stack
1. The dataset is on the heap

If you want, you can imagine that in memory the situation looks like this:

<div align="center">
<img src="./assets/stack_heap.webp" alt="Rust stack heap" width="900" loading="lazy"/>
</div>

***Okay... But why is a vector split into 2 pieces? And you still haven't answered: is the data modifiable or not?***

To answer these two questions we will have to take a second detour, through parameter passing, the stack, and the heap. That's the program of [episode 2]({%link docs/06_programmation/rust/004_mutability/mutability_02_us.md%}).





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The Posts Of The Series
{: .no_toc #episodes}
* [Episode 1]({%link docs/06_programmation/rust/004_mutability/mutability_us.md%}): bindings rather than variables, binding mutability
* [Episode 2]({%link docs/06_programmation/rust/004_mutability/mutability_02_us.md%}): parameter passing, stack, heap, and the state of an instance
* [Episode 3]({%link docs/06_programmation/rust/004_mutability/mutability_03_us.md%}): ownership, move, and copy
* [Episode 4]({%link docs/06_programmation/rust/004_mutability/mutability_04_us.md%}): references, borrowing, and lifetimes
