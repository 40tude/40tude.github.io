---
# published: false
lang: en-US
layout: default
title: "Who Owns What in Rust Loops? (And Why It Matters) - 00"
description: "Who owns what in a Rust for loop? Arrays and vectors of simple and complex types: when values are copied, moved or borrowed, deref vs destructuring."
image: docs/06_programmation/rust/008_for_loops/assets/cover.webp
parent: "Rust"
#math: mathjax
nav_order: 120
date               : 2025-06-26 17:00:00
last_modified_date : 2026-12-12 22:16:39
---

# Who Owns What in Rust Loops? (And Why It Matters)
{: .no_toc }

## This is Episode 00
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **2 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/008_for_loops/for_loops.md%}) **(you are here)**: Arrays and vectors of simple and complex types, copy, move or borrow, and why `for &s in &v` does not always work (dereferencing vs destructuring).
> * [Episode 01]({%link docs/06_programmation/rust/008_for_loops/for_loops_01.md%}): Vectors of even more complex elements, `.iter()`, `.iter_mut()` and `.into_iter()`, and the `for` loop as an expression.


<div align="center">
<img src="./assets/cover.webp" alt="Illustration of a for loop conveyor belt carrying name tags Ye, Paul Atreides and Naomi Nagata under signs Copy, Move and Reference" width="450"/>
</div>


## TL;DR
In Rust, like in [The Night's Dawn Trilogy](https://en.wikipedia.org/wiki/The_Night%27s_Dawn_Trilogy), everything revolves around possession. If you just want to read data, pass it by reference. If you want to modify it, use a mutable reference. And if you want to consume them, be aware that you won't be able to use them afterwards. The compiler helps you, but you still have to listen to what it's telling you.


## Let's start simple

Copy and paste the code below in [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024&gist=790748b4aaa4bcc5e0f423c7966dc9f9) then hit **CTRL+ENTER**.

```rust
fn main() {
    println!("\nTest01 :");

    let the_3_body_problem = ["Ye Wenjie", "Wang Miao", "Shi Qiang", "Mike Evans", "Sophon"];

    for s in the_3_body_problem {
        println!("String is : {}", s);
    }
    println!();

    for s in the_3_body_problem {
        println!("String is : {}", s);
    }
    println!();

    for s in &the_3_body_problem {
        println!("String is : {}", *s);
        println!("String is : {}", s);
    }
}
```
Everything should work as expected and you should see

```
Test01 :
String is : Ye Wenjie
String is : Wang Miao
String is : Shi Qiang
String is : Mike Evans
String is : Sophon

String is : Ye Wenjie
String is : Wang Miao
String is : Shi Qiang
String is : Mike Evans
String is : Sophon

String is : Ye Wenjie
String is : Ye Wenjie
String is : Wang Miao
String is : Wang Miao
String is : Shi Qiang
String is : Shi Qiang
String is : Mike Evans
String is : Mike Evans
String is : Sophon
String is : Sophon
```
Now the question is... How and why does this work ?

### What’s going on here?

The array `the_3_body_problem[]` is an array of string slices (`&str`). This is a primitive, copyable type. You can think of this type as being similar to a `u64`: it's lightweight and can be efficiently manipulated by modern processors.

Next, there is the line `for s in the_3_body_problem {...`. Here my recommendation is to view the `for` loop like a [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) and to imagine something like : `for(s, the_3_body_problem);`. Having this model in mind we can now apply everything we know about passing [arguments]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) in function calls. Here for example, since the array is on the stack (not on the heap) and since the elements it hold are primitive, we "know" that the argument is passed by value. The argument is copied.

Note that `s` is of type string slice (`&str`). This should not be a surprise since the `the_3_body_problem[]` array is an array of `&str`. Every value of the array is copied in `s` and in the body of the loop we pass `s` as an argument to the `println!()` macro.

### Why the second loop works?
Then we reach the second `for` loop. You may ask why should I bother? The point is to demonstrate that the `the_3_body_problem[]` array is still there, and that it can be used a second loop. Exactly as if after passing it by value in a first function call we would pass it again by value in a second function call.

In the last `for` loop, we become smarter and we pass the `the_3_body_problem[]` array by reference (`&the_3_body_problem`). This is smart because now we do not copy the content of the array (let's say 1MB), we just provide the address of its first element (let's say 8 bytes).

### Smarter iteration: passing by reference
But... In this case the `s` variable is of type "address of the element in the collection". So here, `s` is of type address of a `&str`, that is `&&str`. And yes, the two ampersands may look weird — but don't panic, it's perfectly normal Rust. Knowing this, if we want to print the actual string value pointed to by `s`, we need to [dereference]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#pointer-dereferencing) it using `*s`. That’s why the first `println!` uses explicit dereferencing: `*s` turns our `&&str` into a `&str`. However, Rust compiler is smart enough to apply what it calls "deref coercion" and to print something even if we pass an `s` (of type `&&str`)


The code below is the same as the previous one, but with additional comments

```rust
fn main() {
    println!("\nTest01 :");

    // An array of &str (string slices — a primitive, copyable type)
    let the_3_body_problem = ["Ye Wenjie", "Wang Miao", "Shi Qiang", "Mike Evans", "Sophon"];

    // Since &str implements the Copy trait, the array is implicitly copied rather than moved
    // You can think of a for loop as taking ownership (or borrowing) from the iterable, depending on its type
    // Think to a function call which would look like : `for(s, the_3_body_problem);`
    // It behaves as if each element is passed by value into the loop body
    // This is possible here because the array lives on the stack and holds only Copy elements
    for s in the_3_body_problem {
        // s is of type &str
        println!("String is : {}", s);
    }
    println!();

    // We can reuse the array because it was copied, not moved
    for s in the_3_body_problem {
        println!("String is : {}", s);
    }
    println!();

    // For better efficiency, we can iterate by reference
    for s in &the_3_body_problem {
        // s is of type &&str (reference to a string slice)
        println!("String is : {}", *s); // Explicit dereferencing
        println!("String is : {}", s); // Deref coercion works automatically
    }
}
```





## What happen with an array of non-primitive type?

This is a very good question. We will use the code below in Rust Playground to illustrate the point. Same thing as before, copy, paste then CTRL+ENTER.

```rust
fn main() {
    println!("\nTest02 :");

    // An array of owned Strings (non-primitive type, allocated on the heap)
    let dune = [
        "Paul Atréides (Muad'Dib)".to_string(),
        "Lady Jessica".to_string(),
        "Leto Atréides".to_string(),
        "Chani".to_string(),
        "Stilgar".to_string(),
        "Vladimir Harkonnen".to_string(),
    ];

    // This consumes the array - it's moved into the loop
    for s in dune {
        // s is of type String (ownership is moved here)
        println!("String is : {}", s);
    }
    println!();

    // Uncommenting the following would not compile because `dune` was moved in the previous loop.
    /*
    for s in dune {
        println!("String is : {}", s);
    }
    */

    // To fix that, re-create the array and iterate by reference:
    let dune = [
        "Paul Atréides (Muad'Dib)".to_string(),
        "Lady Jessica".to_string(),
        "Leto Atréides".to_string(),
        "Chani".to_string(),
        "Stilgar".to_string(),
        "Vladimir Harkonnen".to_string(),
    ];

    // Using references to avoid moving
    for s in &dune {
        // s is of type &String
        println!("String is : {}", *s); // Explicit dereference
    }
    println!();

    for s in &dune {
        // s is of type &String
        println!("String is : {}", s); // Deref coercion makes this valid
    }
    println!();
}
```

Everything should work and you should see :


```
Test02 :
String is : Paul Atréides (Muad'Dib)
String is : Lady Jessica
String is : Leto Atréides
String is : Chani
String is : Stilgar
String is : Vladimir Harkonnen

String is : Paul Atréides (Muad'Dib)
String is : Lady Jessica
String is : Leto Atréides
String is : Chani
String is : Stilgar
String is : Vladimir Harkonnen

String is : Paul Atréides (Muad'Dib)
String is : Lady Jessica
String is : Leto Atréides
String is : Chani
String is : Stilgar
String is : Vladimir Harkonnen


```
### The first loop
Now let's comment the code. First thing first, `dune` is an array of non-primitive type. Here I use String which are allocated to the heap.

We then reach the first `for` loop. If we consider the loop as a function call `for(s, dune);` and since the array is an array of non-primitive types, we "know" `dune` will NOT be copied. It will be moved into the `for` loop.

Once in the `for` loop, life is easy. `s` is of type String and we can print it.

What is not so cool is the fact the if we try to uncomment the second loop, then the code no longer compile. Indeed, `dune` was moved in the first loop and it is no longer available.

### How to fix that?

Since `dune` has disappeared, we first re-create it. Then we apply the same technique has before : pass `dune` by reference to the `for` loop. Then everything we said remains true and we can print the strings using `*s` or `s`.










## What if I have a vector of primitive type?

Haha! Looks like you become addict to Rust Playground... Welcome to the club. You know the song now : copy, paste, CTRL+ENTER



```rust
fn main() {
    println!("\nTest03 :");

    // A vector of &str
    let the_expanse = vec!["James Holden (Jim)", "Naomi Nagata", "Alex Kamal", "Amos Burton", "Chrisjen Avasarala", "Rocinante"];

    // The vector is moved into the loop and no longer accessible afterward.
    for s in the_expanse {
        println!("String is : {}", s);
    }
    println!();

    // The following will not compile because `the_expanse` was moved above.
    /*
    for s in the_expanse {
        println!("String is : {}", s);
    }
    println!();
    */

    // To reuse it, recreate and borrow it instead
    let the_expanse = vec!["James Holden (Jim)", "Naomi Nagata", "Alex Kamal", "Amos Burton", "Chrisjen Avasarala", "Rocinante"];

    for s in &the_expanse {
        // s is of type &&str
        println!("String is : {}", *s); // Explicit dereference
    }
    println!();

    for s in &the_expanse {
        println!("String is : {}", s); // Works due to deref coercion
    }
    println!();
}

```

No surprise, you should see :

```
Test03 :
String is : James Holden (Jim)
String is : Naomi Nagata
String is : Alex Kamal
String is : Amos Burton
String is : Chrisjen Avasarala
String is : Rocinante

String is : James Holden (Jim)
String is : Naomi Nagata
String is : Alex Kamal
String is : Amos Burton
String is : Chrisjen Avasarala
String is : Rocinante

String is : James Holden (Jim)
String is : Naomi Nagata
String is : Alex Kamal
String is : Amos Burton
String is : Chrisjen Avasarala
String is : Rocinante

```


I guess we can, now, start to speed up while commenting the code
* `the_expanse` is a vector of string slice (`&str`). "Remember Barbara", unlike arrays, which are on the stack, vectors are allocated on the heap.
* A vector does not have a Copy trait. So when we pass `the_expanse` to the `for` loop, it is not copied, it is moved into the loop.
* The first loop works like a charm
* If we uncomment the second one the code does'nt compile because the vector is no longer accessible
* Before going further, we must recreate a `the_expanse` vector
* It's becoming a habit now, we pass the vector by reference in the last 2 loops
* We can print the string slice using `*s` or `s`.















## And what about a vector of non-primitive type ?

Let's use the code below to illustrate the point.

<!--
/*
fn main() {
    let s1 = String::from("Trisolaris");
    let string_ref: &String = &s1; // This is what we get from the iterator : &String

    match string_ref {
        &s => {println!("s: {}", s);} // pattern `&s` veut dire : dé-référencer `item`, stocker le contenu (de type `String`) dans `s`
    }
}
*/
-->


```rust

fn main() {
    println!("\nTest04 :");

    // A vector of owned Strings
    let foundation: Vec<String> = vec!["Hari Seldon", "Salvor Hardin", "Hober Mallow", "The Mule", "Bayta Darell"]
        .into_iter()
        .map(|s| s.to_string())
        .collect();

    // The vector is moved into the loop and no longer accessible afterward
    for s in foundation {
        println!("String is : {}", s);
    }
    println!();


    // To reuse the vector, recreate and borrow it instead
    let foundation: Vec<String> = vec!["Hari Seldon", "Salvor Hardin", "Hober Mallow", "The Mule", "Bayta Darell"]
        .into_iter()
        .map(|s| s.to_string())
        .collect();


    // Using references
    for s in &foundation {
        // s is of type &String
        println!("String is : {}", *s); // Explicit dereference
    }
    println!();

    for s in &foundation {
        println!("String is : {}", s); // Works due to deref coercion
    }
    println!();

    // The following loop will not compile:
    /*
    for &s in &foundation {
        println!("String is : {}", s);
    }
    */
}
```

You should get the output below :

```
Test04 :
String is : Hari Seldon
String is : Salvor Hardin
String is : Hober Mallow
String is : The Mule
String is : Bayta Darell

String is : Hari Seldon
String is : Salvor Hardin
String is : Hober Mallow
String is : The Mule
String is : Bayta Darell

String is : Hari Seldon
String is : Salvor Hardin
String is : Hober Mallow
String is : The Mule
String is : Bayta Darell

```

### Comments
* We first create `foundation` a vector of `String`
* The vector is on the heap and the elements of the vector are also on the heap
* When we pass the vector to the `for` loop it is moved (not copied)
* After the first loop ,`foundation` is no longer available
* We re-create it
* And we pass it by reference to the `for` loop
* We print the string slice using `*s` or `s`

As explained in the comments, the last `for` loop does'nt compile.

```rust
for &s in &foundation {
    ...
}
```
Here, we want to be very smart. Indeed, the vector holds non-primitive elements so we may want to use a reference to them before printing. This would show to the rest of the universe how smart we are since this would involve no copy at all. Mouah ah, ah... Master of the world !

Yes, but no. In fact it tooks me a while to understand what happens so let's dedicate a specific section to the topic





## Why does'nt `for &s in &foundation {...` work here?

Copy, paste and CTRL+ENTER the code snippet below

```rust
fn main() {
    println!("\nTest04 bis :");

    let foundation: Vec<String> = vec!["Hari Seldon", "Salvor Hardin", "Hober Mallow", "The Mule", "Bayta Darell"]
        .into_iter()
        .map(|s| s.to_string())
        .collect();

    // The following loop will not compile:
    for &s in &foundation {
        println!("String is : {}", s);
    }
}
```
The compiler says :

```
9 |     for &s in &foundation {
  |          -    ^^^^^^^^^^^
  |          |
  |          data moved here
  |          move occurs because `s` has type `String`, which does not implement the `Copy` trait
```

At first glance, you might think: “I know `foundation` holds `String`, so iterating over `&foundation` gives me `&String`, right? So using `&s` should just give me a reference to that reference.”

But remember — Rust is not just looking at types, it's also deeply concerned with ownership [semantics]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#semantic). So let’s follow the white rabbit and really understand what’s happening here.


### Step 1 - Easy, we already know (more or less)
* `foundation` is a `Vec<String>`
* `&foundation` is `&Vec<String>`
* A `for` loop over `&foundation` implicitly calls `.iter()` which provides an `Iterator<Item = &String>`
* At the end, the loop iterates over `&String`

### Step 2 - Brand new stuff
* What does `for &s in ...` really means?
* You can read this section in [The Rust Programming Language](https://doc.rust-lang.org/book/ch19-01-all-the-places-for-patterns.html#for-loops) book.
* It is said : "In a `for` loop, the value that directly follows the keyword `for` is a **pattern**..."
* Again `i`, `x`, `s`, `(dr, dc)`... That we use to see in our `for` loops are NOT variables, they are patterns
* So `&s` is a pattern - specifically, a **destructuring pattern**.
* In plain English it says : "I expect to receive a `&T`. Then I will unstructure it to become the owner of the `T` value itself."
* But here, the `&String` is a shared reference. We can't extract the `String` from a simple reference. Indeed the `String` is already owned by someone else.
* So the Rust compiler says: “You're trying to make a move from a reference - but this type (String) isn't Copy, so I refuse”.


#### Summary
* In a `for` loop, the part right after `for` is not just a variable — it's a pattern.
* Writing `for &s in &collection` means: “I expect to get a reference like `&T`, and I will extract and owned the inner `T`”.
* But this only works if `T` implements `Copy` — otherwise Rust refuses to move it from a shared reference.

### What I did'not understood
At this point you may think that **dereferencing** and **destructuring** are similar. Yes, but no (again). Indeed, in Rust, there's a subtle but important difference between :

**Dereferencing a variable**

``` rust
let s: &String = "Zoubida".to_string(); // create a new reference to the String
let val = *s; // explicit dereferencing

```
* We access what is pointed to by the reference, via a controlled, explicit operation in an instruction.




**Destructuring a value via a pattern**

```rust
let s = String::from("Zoubida");
let &t = &s; // does not compile

```
* `&t` is a destructuring pattern, used in a `let`, `match`, or `for`, which says: "If I get a `&T`, I want to move out the inner `T`".
* And this destructuring **implies a move** of what is referenced, unless `T` implement the Copy trait. This is the key point.


### TL;DR — Deref vs Destructuring
- `*s` (dereferencing): I open the box and **look inside**
- `let &x = something` (destructuring): I open the box and **take what's inside**

Rust allows the first (read), but forbids the second (move from a reference) unless the type implements `Copy`.

**Sumary of the summary** : Pattern matching destructures and attempts to move by default.


So next time you write `for &x in ...`, remember: you're not just accessing the data — you're asking to own it. And Rust will only say yes if it's Copy.

Feel free to read this 4-episode series dedicated to [dereferencing versus destructuring.]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_01.md%})





## To Be Continued

We now know what happens when a `for` loop walks an array or a vector: values of primitive types are copied, heap-allocated values are moved unless we borrow the collection, and a pattern like `&s` destructures rather than dereferences.

In [Episode 01]({%link docs/06_programmation/rust/008_for_loops/for_loops_01.md%}) we push the experiments further with even more complex elements, then we meet `.iter()`, `.iter_mut()` and `.into_iter()`, and finally discover that a `for` loop is an [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions).
