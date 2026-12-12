---
published: true
lang: en-US
layout: default
title: "Rust Dereferencing vs Destructuring — For the Kids 3/4"
description: "Rust destructuring explained simply: patterns, tuples, structs and enums with let, partial and range destructuring, moves and borrows. Part 3 of 4."
image: docs/06_programmation/rust/009_dereferencing_destructuring/assets/cover.webp
parent: "Rust"
#math: mathjax
nav_order: 142
date               : 2025-06-27 09:00:00
last_modified_date : 2026-12-12 22:24:27
---


# Rust Dereferencing vs Destructuring — For the Kids 3/4
{: .no_toc }

<div align="center">
<img src="./assets/cover.webp" alt="Cartoon of a boy opening a box labeled Dereferencing and a girl pulling a green block out of a box labeled Destructurung" width="450"/>
<!-- <p>Thanks Chat GPT</p> -->
</div>

This post is the third episode of a series of 4. If needed, start with [episode 1]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_01.md%}). The list of episodes is at the [end of the page](#episodes).

---
## TL;DR
{: .no_toc }

* A **pattern** matches the shape of a value. **Destructuring** uses a pattern to break the value apart and extract its pieces.
* Patterns are not limited to `match`: `let` uses them all the time.
* With `..` and `_` we can destructure only part of a tuple, an array, or a struct.
* Destructuring moves or borrows the pieces depending on their type and on the pattern (`String` vs `&str`, `ref`, `&`).

---
## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}

---
## Where Are We?

[Episode 1]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_01.md%}) started with three short code samples that mix references and patterns, and then focused on [dereferencing]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#pointer-dereferencing) regular references. [Episode 2]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_02.md%}) did the same with smart pointers (`Box`, `Rc`, `RefCell`).


## Patterns and Destructuring Patterns in Rust

***What is Destructuring?*** **Destructuring** is the act of using a pattern to **break a value apart** and extract its inner pieces. As we will see, we are not just assigning a value, we are **unpacking** it. However before diving into **destructuring**, it’s important to understand what a **pattern** is.

In Rust, a **pattern** is a [syntax]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic) that **matches the shape of a value**. You’ve probably already seen patterns in `match` expressions, `if let`, or `while let` — but patterns are **everywhere**: in `let` bindings, [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) and closure [parameters]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters), and `for` loops.

***OK... But what is a pattern?***

A **pattern** tells the compiler: "I expect a value of a certain shape — and I want to extract pieces from it." Ok, let's not waste time and go and see some code.




---
## Destructuring: A Smooth Start

Too often we, me first, associate the concept of destructuring to ``match`` but this is too restrictive. Let's start with some `let` [statements]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#statement). Copy and paste the code below in the [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024&gist=b4641da4e16c60950e1014c003f7de51) then hit CTRL + ENTER

```rust
fn destructuring01() {
    println!("\nDestructuring 01 : 101\n");
    let (x, y) = (1, 2); // (x, y) is a pattern
    println!("{x}, {y}");
    let (x, y) = (1, 3.14); // tuple => we can have different data type
    println!("{x}, {y}");
    let [a, b, c] = [10, 20, 30]; // [a, b, c] is a pattern
    println!("{a}, {b}, {c}");
    let x = 42; // `x` is a very simple pattern: it matches any value and binds it to the name `x`
    println!("{x}");
    let ((x1, y1), (x2, y2)) = ((1, 2), (3, 4)); // nested destructuring
    println!("{x1}, {y1}, {x2}, {y2}");
}

fn main(){
    destructuring01();
}
```

### Expected output
{: .no_toc }
```
Destructuring 01 : 101
1, 2
10, 20, 30
42
1, 2, 3, 4

```

### Explanations
{: .no_toc }

* As I said, destructuring is the act of using a pattern to break a value apart and extract its inner pieces. In this context, a pattern is a syntax that matches the shape of a value. I like to compare it to regular expressions. Does the sequence of digits look like a phone number? If yes, extract the relevant parts.
* The first `let` statement matches `(x, y)` to `(1, 2)`. Once the shapes match, the value 1 is assigned to `x` and 2 to `y`. I told you. A smooth start.
    * I hope you know why `let` is a statement and not an [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions). If you're not sure, you can start with this [Computer Science Vocabulary page]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#statement) then this [page](https://doc.rust-lang.org/stable/reference/statements.html?highlight=statement#statements).
* Let's talk again about the first `let ` but with other words. Just to make sure... When destructuring, the pattern, the left-hand side must match the shape of the value on the right hand side. In this case, a 2-element tuple is matched by a 2-element pattern.
    * We are not surprised with a line like `let x = 1;`. We understand that the Rust compiler infer the data type of `x`. This also happens here. After all, with or without destructuring, the statement is a `let` statement.
* The second `let` statement is similar to the first one except that `x` and `y` have different data type. Nothing magic here. Tuples can hold values of different datatype. The more important question is: "Does the shape on the left-hand side match the shape on the right-hand side?" This must be checked first, because even if both sides are tuples, they might have different numbers of elements. Once the shape is validated, one could imagine that the `let` statement is unfold as a set of 2 "regular" `let` statements (`let x=1;` and `let y=2;`)
* The third `let` is similar to the first one but since we are matching two arrays, `a`, `b` and `c` will all have the same data type (the type of the element in the rhs array). Again one coud imagine that once the shape is checked, the let statement is unfold as a set of 3 lines similar to : `let a:i32 = 10;`. You get the idea.
* The fourth might be surprising, but first, if the notion of **binding** is not crystal clear, you can read this
[post (US)]({%link docs/06_programmation/rust/004_mutability/mutability_us.md%}). Here, the pattern on the left (`x`) is a simple binding — it matches any value and assigns it to `x`.
* The last `let` statement shows nested destructuring, where like with Russian Dolls, match act at different levels. Again think at the regular expression where we can define sub-patterns (also called groups).

At this point I would like to decompose the "process" in 2 steps. Indeed, everything looks like :
1. Matching : Check if the left-hand side has the same shape as the right-hand side (think regular expressions).
2. Destructuring : If matching is successful, break down the value and assign the components accordingly — effectively unfolding the `let` into multiple individual `let` statements.

So, the good news is: everything we already know about `let` statements applies here too. For instance, destructuring works with custom data types, references, dereferencing, and so on. This also means that some bindings will `move`, while others `copy`, and in some cases, the compiler may perform deref coercion behind the scene. That’s part of the fun…

Let's keep all this in mind for the moment and let's look at some of syntactic options that the destructuring brings with it.













---
## Destructuring: Partial and Range Destructuring

As explained, destructuring can be seen as a 2 steps process : matching then unfolding. As a developer we can imagine that during the matching part, it is useful to enhance the syntax of the left-hand side so that it can describe the set of items with some wildcards. Think about what we can do when we want to list the files of the current directory : `ls my_file.*`, or `ls my_?ile.*` for example.

Run the code below :

```rust
fn destructuring02() {
    println!("\nDestructuring 02 : partial and range destructuring\n");
    let (mut x, ..) = (41, 2, 3); // ignore the rest
    x += 1;
    println!("x: {x}");
    let (.., z) = (1, 2, 101); // ignore the rest
    println!("z: {z}");
    let age = 15;
    match age {
        1..=17 => println!("No way to access the dance floor."),
        _ => println!("Welcome to Studio 54!"),
    }
    let x = Some(1984);
    match x {
        Some(y) if y > 1964 => println!("Your are young."),
        Some(_) => println!("Your are old."),
        None => println!("Nothing."),
    }
    let pair = ("Hari Seldon", 12050);
    let (_, just_the_year) = pair;
    println!("We only care about the year: {}", just_the_year);
    let num = Some(10);
    match num {
        Some(n @ 1..=10) => println!("In the range [1;10]: {n}"),
        _ => println!("Other"),
    }
}
```

### Expected output
{: .no_toc }

```
Destructuring 02 : partial and range destructuring
x: 42
z: 101
No way to access the dance floor.
Your are young.
We only care about the year: 12050
In the range [1;10]: 10
```

### Explanations
{: .no_toc }

This post is not a reference so I just show few of the "facilities" available in the matching step. The reference is [here](https://doc.rust-lang.org/stable/reference/patterns.html?highlight=destructuring#destructuring).

* `let (mut x, ..) = (41, 2, 3);` : shows that we can use a `mut` and that it is possible to extract only the first element
* `let (.., z) = (1, 2, 101);` : shows we can extract only the last element
    * This is not shown but yes you can write `let (x, .., z) = (31, 32, 33, 34, 35);`
* The third example (`1..=17 => println!(...`) : shows how the pattern can be tested against a range of values
* The fourth example (`Some(y) if y > 1964 => println!(...`) : shows how to add a pattern guard in a `match`
* `let (_, just_the_year) = pair;` : shows how to extract the parts of interest
* The last example (`Some(n @ 1..=10) => println!(...`) : shows binding with subpattern (aka @ binding pattern). It brings filtering and binding at the same time.

{: .note-title }
> To keep in mind
>
> Destructuring is a 2 steps process (matching, unfolding) and in the matching step we have means to describe the components we want to extract (think at `ls *.rs`)





Let's stay on the subject of partial destructuring and study the code below, in which we want to extract a member from a tuple that is not of primitive data type (`String` for example)

```rust
fn destructuring02_bis() {
    println!("\nDestructuring 02 bis : partial and range destructuring\n");

    let data = (String::from("Obi-Wan"), 42);

    // This would move the String out of the tuple, making it unusable afterward:
    let (s, _) = data;
    println!("s: {}", s);
    // println!("data.0: {}", data.0); // does not compile

    let mut data = (String::from("Obi-Wan"), 42); // re-create data

    // Instead, we can use `ref` to borrow the String by reference
    let (ref s_ref, _) = data;
    println!("Using `ref`: {}", s_ref); // s_ref is a &String
    println!("Original still usable: {}", data.0); // data.0 is still valid

    // Now let's use `ref mut` to get a mutable reference to the String
    let (ref mut s_mut_ref, _) = data;
    s_mut_ref.push_str(" Kenobi");
    println!("Using `ref mut`: {}", s_mut_ref); // Modified through &mut String
    println!("Original mutated: {}", data.0); // Shows the mutation
}
```

### Expected output
{: .no_toc }

```
Destructuring 02 bis : partial and range destructuring
s: Obi-Wan
Using `ref`: Obi-Wan
Original still usable: Obi-Wan
Using `ref mut`: Obi-Wan Kenobi
Original mutated: Obi-Wan Kenobi
```

### Explanations
{: .no_toc }

* `data` is a tuple consisting of a `String` (not primitive) and an `i32` (primitive)
* We extract (`let (s, _) = data;`) and print the string part of the data.
* The issue is that since String cannot Copy it is moved and `data` is no longer available
* The commented-out `println!` line does not compile

What can we do ?
* We must re-create `data` as a mutable tuple (`let mut data = (String::from("Obi-Wan"), 42);`)
* Then we use `ref` in the pattern to create an immutable reference instead of moving the value

If we need to be able to modify the extracted sub component
* We use `ref mut` which allows mutating the original value via a mutable reference.





Just to make sure we talked about it... `ref` (`ref_mut`) can be used in `match` expressions as well. See below :

```rust
fn destructuring02_ter() {
    println!("\nDestructuring 02 ter : ref in match expression\n");
    let val = Some(String::from("Kenobi"));
    // Match using `ref` to borrow the inner String instead of moving it
    match val {
        Some(ref x) => {
            // x is a &String (reference), so we can use it without consuming `val`
            println!("Borrowed from Some: {}", x);
        },
        None => println!("Got nothing"),
    }
    // We can still use `val` here because we didn't move its content
    match val {
        Some(x) => println!("Moved from Some: {}", x),
        None => println!("Still nothing"),
    }
    // println!("{:?}", val); // does not compile: `val` was moved
}
```

### Expected output
{: .no_toc }

```
Destructuring 02 ter : ref in match expression
Borrowed from Some: Kenobi
Moved from Some: Kenobi
```

### Explanations
{: .no_toc }

* `val` is an `Option` on a non primitive data type (a `String` here)
* In the first `match` expression
    * We write `Some(ref x)` (rather than `Some(x)`) because, as in the previous code snippet, we don't want to move (and loose) `val`
    * `x` is of type `&String` so we should `println!` `*x` but thanks to deref coercion we can use `x`
* In the second `match expression`
    * We can use `val` because it was not moved
    * However, here, we consume `val` (`match val {...`)
* After this second match, `val` is no longer accessible
* The commented-out `println!` does not compile



***Hm... What is the difference between `ref x` and `*x`?*** Again let's use some code :

```rust
fn main() {
    let &x = &42; // &x is a pattern
    println!("x = {}", x); // x = 42

    let x = &42; // a reference
    println!("x = {}", x); // x = 42
    println!("*x = {}", *x); // x = 42

    let ref x = 42; // a reference
    println!("x = {}", x); // x = 42
    println!("*x = {}", *x); // x = 42
}
```

* `let &x = &42;`
    * Right: `&42` is a reference to an integer (`&i32`)
    * Left: `&x` is a **pattern** that says: "I expect a reference, and I want to extract its value"
    * The `&` in the pattern means: "I want to deconstruct a reference".
    * Rust compiler implicitly dereferences ``&42`` (`*(&42)`) to extract 42, and assigns it to `x`.
* `let x = &42;`
    * Right : `&42` is a reference to an integer (`&i32`)
    * Left : `x` is a binding whose value is a reference to the value
* `let ref x = 42;`
    * Right: 42 is an `i32`.
    * Left: `ref x` means: "Instead of getting the value, I want a reference to the value"

The second and third lines are functionally equivalent but the context differs
* `&` is an operator, used in expression, on the right hand side (rhs)
* `ref` is keyword, used in patterns (`let`, `match`, `if let`...) to create a reference.
    * We cannot use `&` in a pattern because it already have another meaning ("I expect a reference, and I want to extract its value")











---
## Destructuring: `struct` of `i32` with `let`
```rust
fn destructuring03() {
    println!("\nDestructuring 03 : struct of i32 with let");
    #[derive(Debug)]
    struct Point4D {
        x: i32,
        y: i32,
        z: i32,
        t: i32,
    }
    let pt = Point4D { x: 1, y: 2, z: 3, t: 2054 };
    let Point4D { x, t, .. } = pt; // copy
    println!("x: {x} and time: {t}");
    println!("{:?}", pt); // pt is available
}

```

### Expected output
{: .no_toc }
```
Destructuring 03 : struct of i32 with let
x: 1 and time: 2054
Point4D { x: 1, y: 2, z: 3, t: 2054 }
```

### Explanations
{: .no_toc }

This one is easy.
* We create a new type named `Point4D`. This is a `struct` with 4 fields of type `i32` (`struct Point4D {...`). `#[derive(Debug)]` is mandatory if we want to `println!("{:?}..."`
* Then we create and initialize a variable `pt` of that type (`let pt = Point4D { x: 1, y: 2, z: 3, t: 2054 };`)
* The line `let Point4D { x, t, .. } = pt;` is a `let` statement that uses pattern destructuring to extract the fields `x` and `t` from the `Point4D` struct, while ignoring the other fields.
* The pattern "wants" a variable of type `Point4D` that it will break apart (`let Point4D { x, t, .. } = pt; `)
    * Note that no matter the order, we only extract `x` and `t`
    * Since the components are primitive type (`i32`), `pt` is copied before the components are extracted
* At the end, the 2 `println!` show how to use the extracted components and demonstrate that `pt` remains available after the `let` statement.





---
## Destructuring: `struct` of `String` with `let`
```rust
fn destructuring03_bis() {
    println!("\nDestructuring 03 bis : struct of String with let");
    #[derive(Debug)]
    struct Person {
        last_name: String,
        first_name: String,
    }
    let luke = Person {
        last_name: "Skywalker".to_string(),
        first_name: "Luke".to_string()
    };
    let Person {last_name, first_name } = luke; // move because String does'nt have Copy trait
    println!("{}-{}", last_name, first_name);
    // println!("{:?}", luke); // does not compile
}
```

### Expected output
{: .no_toc }
```
Destructuring 03 bis : struct of String with let
Skywalker-Luke
```

### Explanations
{: .no_toc }

This is the same code except that the `struct` is now a `struct` of non-primitive datatype (part of the String in on the stack but the "chars" (the buffer) are on the heap). They are not primitive datatype like `i32` or `&str`...
* We create a new type named `Person`. This is a `struct` with 2 fields of type `String`.
* Then we create and initialize a variable `luke` of that type (`let luke = Person { ...`)
* The `let` statement (`let Person {last_name, first_name } = luke;`) uses pattern destructuring to extract the fields
* The patterns "wants" a variable of type `Person` that it will break apart (`let Person {last_name, first_name } = luke;`)
    * Since the components are String `luke` is **moved** before the components are extracted
* The `println!` show how to use the extracted components
* The commented-out `println!` does not compile because `luke` has been moved and is no longer available (RIP)





---
## Destructuring: `struct` of `&str` with `let`
In order to avoid the move (and the lost of `luke`) we may decide to use string slice (`&str`). The first idea of code we may have does not compile

```rust
fn destructuring03_ter() {
    println!("\nDestructuring 03 ter : struct of `&str` with let");
    #[derive(Debug)]
    struct Person<'t> {
        last_name: &str,
        first_name: &str,
    }
    let luke = Person {
        last_name: "Skywalker",
        first_name: "Luke"
    };
    let Person {last_name, first_name } = luke;
    println!("{}-{}", last_name, first_name);
    println!("{:?}", luke);
}
```
The compiler complains because it wants to get, from us, the confirmation that the string slices will live long enough (it says : "expected named lifetime parameter" on each of the struct Person fields)

Below is a version that compile :

```rust
fn destructuring03_ter() {
    println!("\nDestructuring 03 ter : struct of `&str` with let");
    #[derive(Debug)]
    struct Person<'t> {
        last_name: &'t str,
        first_name: &'t str,
    }
    let luke = Person {
        last_name: "Skywalker",
        first_name: "Luke"
    };
    let Person {last_name, first_name } = luke; // copy of &str
    println!("{}-{}", last_name, first_name);
    println!("{:p} - {:p}", last_name, first_name);
    println!("{:?}", luke); // does compile
    println!("{:p} - {:p}", luke.last_name, luke.first_name);
}
```


### Expected output
{: .no_toc }
```
Destructuring 03 ter : struct of &str with let
Skywalker-Luke
Pointer { addr: 0x5bb07cc760d7, metadata: 9 } - Pointer { addr: 0x5bb07cc76057, metadata: 4 }
Person { last_name: "Skywalker", first_name: "Luke" }
Pointer { addr: 0x5bb07cc760d7, metadata: 9 } - Pointer { addr: 0x5bb07cc76057, metadata: 4 }
```

### Explanations
{: .no_toc }

Basically, it's the same code as the one that used String. We use `&str` instead and we had to indicate the lifetime
* We create a new type named `Person`. This is a `struct` with 2 fields of type `&'t str` `(&str` + lifetime annotation)
* Then we create and initialize a variable `luke` of that type (`let luke = Person { ...`)
* The `let` statement (`let Person {last_name, first_name } = luke;`) uses pattern destructuring to extract the fields
* In the `let` statement, the patterns "wants" a variable of type `Person` that it will break apart (`let Person {last_name, first_name } = luke;`)
    * Since the components are of type `&str`, `luke` is copied before the components are extracted
* The first 2 `println!` show how to use extracted components and display their respective addresses
* The last 2  `println!` demonstrate that `luke` is still available after the `let` statement. They also display the addresses of the components so that we can check they are the same as the one already printed.
* This confirm that when the copy took place only the addresses were copied, not the buffer (the "chars").


















---
## Destructuring: `struct` of `&str` with `let`

Here is another implementation of the same code. It does exactly the same thing and is not faster/slower. Only the `let` statement syntax differs.

```rust
fn destructuring03_qua() {
    println!("\nDestructuring 03 qua : struct of &str with let");
    #[derive(Debug)]
    struct Person<'t> {
        last_name: &'t str,
        first_name: &'t str,
    }
    let luke = Person {
        last_name: "Skywalker",
        first_name: "Luke"
    };
    let &Person {last_name, first_name} = &luke;
    // The line above is similar to the 2 lines below
    // let ref = &luke;
    // let Person {last_name, first_name} = ref;
    println!("{} - {}", last_name, first_name);
    println!("{:p} - {:p}", last_name, first_name);
    println!("{:?}", luke);
    println!("{:p} - {:p}", luke.last_name, luke.first_name);
}
```


### Expected output
{: .no_toc }
```
Destructuring 03 qua : struct of &str with let
Skywalker - Luke
Pointer { addr: 0x56815ba0b0d7, metadata: 9 } - Pointer { addr: 0x56815ba0b057, metadata: 4 }
Person { last_name: "Skywalker", first_name: "Luke" }
Pointer { addr: 0x56815ba0b0d7, metadata: 9 } - Pointer { addr: 0x56815ba0b057, metadata: 4 }
```

### Explanations
{: .no_toc }

Code similar to the previous one except the `let` statement.

* The `let` statement (`let &Person {last_name, first_name} = &luke;`) uses pattern destructuring to extract the fields
* In the `let` statement, the pattern "wants" a reference to a Person that it will dereference before to extract the parts
* It does a `*(&luke)` to get access to ``luke``. Then the components are extracted
* The 4 `println!` display exactly the same information and confirmation
    * `luke` was copied
    * Only the addresses were copied, NOT the buffer.










---
## Destructuring: `enum` with `let`

```rust
fn destructuring04() {
    println!("\nDestructuring 04 : enum with let\n");
    enum Role {
        Emperor,
        Trader(String),
        Scientist { name: String, field: String },
    }
    let characters = vec![
        Role::Emperor,
        Role::Trader("Hober Mallow".to_string()),
        Role::Scientist {
            name: "Hari Seldon".to_string(),
            field: "Psychohistory".to_string(),
        },
    ];
    for role in characters { // role is Role, characters is consumed
        match role {
            Role::Emperor => println!("The Emperor rules... vaguely."),
            Role::Trader(name) => println!("A trader named {name}"),
            Role::Scientist { name, field } => {
                println!("Scientist {name} specializes in {field}")
            }
        }
    }
    println!("{}, characters"); // does not compile
    let Some(x) = Some(5) else { todo!() }; // Some is an enum
    println!("x: {x}");
}
```

### Expected output
{: .no_toc }

```
Destructuring 04 : enum with let
The Emperor rules... vaguely.
A trader named Hober Mallow
Scientist Hari Seldon specializes in Psychohistory
x: 5
```

### Explanations
{: .no_toc }
The first part of the sample code shows how one could build and print a collection of characters using a `for` loop and a `match` expression.

* First we define `Role` as an ``enum`` (`enum Role {...`) which have three variants:
    * Emperor, a `unit` variant with no associated data,
    * Trader, a `tuple` variant containing a single `String`,
    * Scientist, a `struct` variant with two named fields: name (`String`) and field (`String`).
* Then we build a collection of characters in a vector (`let characters = vec![...`)
    * The collection have 3 members
    * Each element is defined and  initialized
* Now comes the interesting part where we print the content of the collection using a `for` loop and a `match`
    * At each iteration the current role is matched with **all** the possible variants
    * Depending the role, more or less information are printed

**Important** : We must realize that in the `for` loop, `role` is of type `Role`. Indeed, we pass `characters` to the for loop, so behind the scene, the `for` loop [calls]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) `.into_iter()` which consume the vector and return a `Role`.

At the very end, since `Some` is an enum, the one on the rhs is destructured and its inner value is use to initialize `x`.











---
## Destructuring: `enum` with `let`

Since we may not want to consume the collection of characters, the easiest way of doing is to use a reference and to destructure it in the `match` expression.


```rust
fn destructuring04_bis() {
    println!("\nDestructuring 04_bis : enum with let\n");
    #[derive(Debug)]
    enum Role {
        Emperor,
        Trader(String),
        Scientist { name: String, field: String },
    }
    let characters = vec![
        Role::Emperor,
        Role::Trader("Hober Mallow".to_string()),
        Role::Scientist {
            name: "Hari Seldon".to_string(),
            field: "Psychohistory".to_string(),
        },
    ];
    for role in &characters { // role is &Role, characters not consumed
        match role {
            Role::Emperor => println!("The Emperor rules... vaguely."),
            Role::Trader(name) => println!("A trader named {name}"),
            Role::Scientist { name, field } => {
                println!("Scientist {name} specializes in {field}")
            }
        }
    }
    println!("{:?}", characters);
    let Some(x) = Some(5) else { todo!() }; // Some is an enum
    println!("x: {x}");
}
```




### Expected output
{: .no_toc }

```
Destructuring 04_bis : enum with let
The Emperor rules... vaguely.
A trader named Hober Mallow
Scientist Hari Seldon specializes in Psychohistory
[Emperor, Trader("Hober Mallow"), Scientist { name: "Hari Seldon", field: "Psychohistory" }]
x: 5
```

### Explanations
{: .no_toc }
* The key difference is the way we pass `characters` to the `for` loop.
* By reference (`for role in &characters {...`)
* In the `match` expression, this time `role` is of type `&Role`

**Hep, hep, hep! Break! OK, but the rest of the code is the same. How can this work ?** You are right. Strictly speaking we should write something like :

```rust
match role {
    &Role::Emperor => ...
    &Role::Trader(ref name) => ...
    &Role::Scientist { ref name, ref field } => ...
}
```
Indeed, in the for loop `role` is of type `&Role` so the match can be done with values of type `&Role`.

However, behind the scene, Rust compiler will do an implicit dereferencing of the pattern (see this [page](https://doc.rust-lang.org/reference/patterns.html#r-patterns.ident.binding.auto-deref){: loading="lazy"}).

In plain English :
1. The compiler detects `&Role` on the `match` side and `Role` on the variant side
1. The compiler automatically does a `*(role)`. In terms of data type it is similar to do a `*(&Role)`. Tadaa! Now, on the match side, the compiler have a `Role` in hands it can match with `Role` values on the variant side.


{: .note-title }
> To keep in mind
>
> In a `match` expression, Rust automatically applies a series of `*(references)` as long as this allows the pattern on the `match` side to match the values type on the variants side.


{: .note-title }
> To keep in mind
>
> Pass reference to `for` loop (`for val in &array {...`)


















So far we destructured with `let`. In [episode 4]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_04.md%}) we will see that patterns are also at work in function and closure parameters and in `for` loops, and we will finally answer the three questions of episode 1.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The Posts Of The Series
{: .no_toc #episodes}
* [Episode 1]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_01.md%}): dereferencing references, mutability, references as arguments
* [Episode 2]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_02.md%}): dereferencing smart pointers, `Box`, `Rc`, `RefCell`
* [Episode 3]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_03.md%}): destructuring tuples, structs, and enums with `let`
* [Episode 4]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_04.md%}): destructuring in parameters and `for` loops, answers, and takeaways
