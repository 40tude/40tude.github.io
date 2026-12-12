---
published: true
lang: en-US
layout: default
title: "Rust Dereferencing vs Destructuring — For the Kids 1/4"
description: "Rust dereferencing explained simply: references, the * operator, mutability, and references passed as function arguments. Part 1 of 4."
image: docs/06_programmation/rust/009_dereferencing_destructuring/assets/cover.webp
parent: "Rust"
#math: mathjax
nav_order: 140
date               : 2025-06-27 09:00:00
last_modified_date : 2026-12-12 22:16:39
---

<!-- <h2 align="center">
<span style="color:red"><b>This post is still being written.</b></span>
</h2> -->

# Rust Dereferencing vs Destructuring — For the Kids 1/4
{: .no_toc }

<div align="center">
<img src="./assets/cover.webp" alt="Cartoon of a boy opening a box labeled Dereferencing and a girl pulling a green block out of a box labeled Destructurung" width="450"/>
<!-- <p>Thanks Chat GPT</p> -->
</div>

This post is the first episode of a series of 4. The list of episodes is at the [end of the page](#episodes).

---
## TL;DR
{: .no_toc }

* **[Dereferencing]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#pointer-dereferencing)**: accessing the value behind a reference or smart pointer (e.g., `*x`, or implicit via `Deref`). Used to read or mutate the underlying data, respecting Rust’s borrowing rules (`&T`, `&mut T`).
* **Destructuring**: breaking apart composite values (tuples, structs, enums) using pattern matching [syntax]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic). Can move or borrow parts depending on context.

In this episode:
* A reference (`&my_value`) holds the address of a value, and `*` gives access to the value behind it. Thanks to deref coercion, we can often skip the `*`.
* A reference looks like a pointer, but it is never null and allows no arithmetic.
* There are 2 kinds of mutability: `&mut` lets us modify the value through the reference, while `let mut` lets the binding hold another reference.
* Passing a reference (or a slice `&[T]`) to a [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) borrows the value instead of moving it, and only costs an address.

---
## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}


---

## Introduction

If you're learning Rust and the concepts of ownership, borrowing, and references still feel unfamiliar or intimidating — you're not alone.

Coming from languages like Python or C++, it's easy to assume that Rust's `&`, `*`, and smart pointers behave the same way. But Rust has its own philosophy, built around memory safety and enforced by strict compile-time rules.

This article aims to clarify the difference between **dereferencing** and **destructuring** — two concepts that are often confused, especially outside of `match` [expressions]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions).

### Why the Confusion?

At first glance, dereferencing (using `*`) and destructuring (in `let`, `if let`, or `match` patterns) can *look* similar when working with references. Consider the following lines:

```rust
let r = &Some(5);
if let Some(val) = r {
    println!("val = {val}");
}
```

No explicit `*r` — yet the pattern matches. How?



<!--
```rust
// r is of type &Option<i32>, so if let Some(val) = r works because Rust automatically matches &Some(5) with Some(val) when using pattern matching on references.
// val is a reference to the inner value (&5), but Rust lets you use it directly in the println! macro.

fn main() {
    // Create a reference to an Option containing the value 5
    let r = &Some(5);

    // Use if let to destructure the Option reference and extract the value
    if let Some(val) = r {
        // val is a reference to the inner value, so we can print it
        println!("val = {val}");
    } else {
        println!("No value found");
    }
}

```
-->


Now look at this one-liner:

```rust
let Some(x) = &Some(42);
```
Is this dereferencing, destructuring, or both?

<!--
```rust
// let Some(x) = &opt else { ... }; is a new syntax available in the 2023 edition of Rust
// allowing you to destructure with a guard for the None case.
// x is of type &i32 because we matched on a reference to the Option<i32>.
// If opt were None, the else block would be executed and the program would panic.

fn main() {
    // Create a reference to an Option containing the value 42
    let opt = Some(42);

    // Destructure the Option using a let statement with pattern matching
    // This will only work if the Option is a Some variant; otherwise, it will panic
    let Some(x) = &opt else {
        // Handle the None case (this block is required in Rust 2023 edition and later)
        panic!("Expected Some, found None");
    };

    // x is a reference to the value inside the Option
    println!("The value is: {x}"); // The value is: 42
}

``` -->



One last example. Can you explain what's going on here?

```rust
let b = Box::new((42, "hello"));
let (x, y) = *b;
let (x, y) = b; // Doesn't compile
```

<!-- ```rust
// let b = Box::new(...) allocates a tuple on the heap and returns a Box<(i32, &str)>.
// *b dereferences the box to get the tuple (42, "hello"), which is then destructured.
// The line let (x, y) = b; doesn't compile because Rust does not apply Deref coercion in let destructuring
// — unlike when calling methods or indexing.

fn main() {
    // Create a Box containing a tuple (i32, &str)
    let b = Box::new((42, "hello"));

    // Dereference the Box to extract the values from the tuple
    let (x, y) = *b;

    // Now x and y hold the copied values from the Box
    println!("x = {x}, y = {y}"); // x = 42, y = hello

    // let (x, y) = b; // Does not compile

    // Reason: you cannot directly destructure a Box<T> like that.
    // The compiler does not automatically dereference Box<T> during pattern matching in let bindings.
    // You must explicitly dereference it using *b or use pattern matching with Box:
}

``` -->


All three examples seem simple — but do you really understand why they behave this way?[^1]

If you already know the answers, maybe this article isn’t for you. But if you’ve ever hesitated, been surprised by a compilation error, or struggled to explain why one line works and another doesn’t… then you’re in the right place.

This article won’t just define dereferencing and destructuring — it will show you how Rust treats them, how the compiler helps (or confuses) you, and when the distinction truly matters.


### What This Series Covers
1. **Dereferencing references**: [Episode 1]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_01.md%}). How to access values through references, how mutability affects this, and what happens when references are passed to functions.
1. **Dereferencing smart pointers**: [Episode 2]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_02.md%}). How to access values through `Box`, `Rc`, and `RefCell`.
1. **Destructuring with `let`**: [Episode 3]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_03.md%}). How to unpack tuples, structs, and enums, partially or not, including when working with references.
1. **Destructuring everywhere else**: [Episode 4]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_04.md%}). Function and closure [parameters]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters), `for` loops, and the answers to the three questions above.

No multithreading knowledge required. For a threaded use case, see this [post on Multithreaded Mandelbrot sets (in French)]({% link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread.md %}).

Whether you're just starting with Rust or adjusting your mental model, this post is for you.



<!-- ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->
<!-- ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->
<!-- ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->
<!-- ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->
<!-- ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->
<!-- ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->
<!-- ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->
<!-- ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->
<!-- ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->
<!-- ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->



---
## Dereferencing: A Smooth Start

Copy and paste the code below in the [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024&gist=95688f886df53f6776df8a63c0599ccd) then hit CTRL + ENTER

With the others sample code I will only show the function of interest, not the `main()` function.

```rust
fn dereferencing01() {
    println!("\nDereferencing 01 : 101");
    let my_value = 5; // => my_value: i32
    println!("my_value : {}", my_value);
    let addr_of_my_value = &my_value; // => addr_of_my_value: &i32
    println!("addr_of_my_value : {:p}", addr_of_my_value);
    let content_at_addr_of_my_value = *addr_of_my_value; // content_at_addr_of_my_value => i32
    println!("content_at_addr_of_my_value : {}", content_at_addr_of_my_value);
}
fn main(){
    dereferencing01();
}
```

### Expected output
{: .no_toc }
{: .no_toc }

```
Dereferencing 01 : 101
my_value : 5
addr_of_my_value : 0x7ffeac669fa4
content_at_addr_of_my_value : 5
```


### Explanations
{: .no_toc }
* `my_value` is a **binding** (a variable) of type `i32` and initialized with the value 5. If the difference between initialization and assignment is not clear, read this [page (US)]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#assignment-vs-initialization). Same thing... If you are not sure about the difference between binding and variable keep the term variable in mind for now, **but**, stand up, put your right hand on your heart and swear you will read this [page (US)]({%link docs/06_programmation/rust/004_mutability/mutability_us.md%}).
* Next come the interesting part. `addr_of_my_value` is a binding whose value is a **reference** to `my_value`, that is, it holds the memory address of `my_value`. Its type is `&i32` because `my_value` is of type `i32`. You should already know that every variable, data structure, code... Are somewhere in the memory of the PC. So, they all have a memory address. The syntax is what it is and the `&my_value` means, in plain English : "address of `my_value`".
* `content_at_addr_of_my_value` is a binding of type `i32`. It is initialized by **dereferencing** the reference `addr_of_my_value`, i.e., accessing the value stored at the memory address it points to.




Just to make sure...
* **addr_of_my_value** is a binding, just like **my_value**. It is initialized by referencing `my_value` (`&my_value`). The term reference describes the value that this binding holds: in this case, a memory address produced by the `&` operator.
* Saying "`addr_of_my_value` is a reference" is an acceptable simplification, but more precisely, we should say "`addr_of_my_value` is a binding whose value is a reference to `my_value`."






***Ah OK. So a reference is a pointer. Right?*** Almost because they are both used to indirectly access and manipulate objects but **no** because they have key differences. Since there is no pointer in Rust (yes, I know `*const T` and `*mut T` exist but let's avoid them for today), let's illustrate de differences between pointers and references using C++. No worries, the syntax is very similar.

### References and Pointers comparaison in C++
{: .no_toc }


#### **1. Syntax and Declaration**
{: .no_toc }
- **Pointer**: Declared with `*`, can be reassigned to point to different objects (or `nullptr`).
  ```cpp
  int x = 10;
  int* ptr = &x; // ptr is a pointer pointing to x
  int y = 20;
  ptr = &y;      // Now pointer is pointing to y
  ```
- **Reference**: Declared with `&`, must be initialized upon declaration and **cannot be reassigned**.

  ```cpp
  int x = 10;
  int& ref = x; // ref is an alias, another name, for x
  int y = 20;
  ref = y;      // Doesn't make ref point to y; instead, assigns y's value to x
                // because ref is an alias of x
  ```

#### **2. Nullability**
{: .no_toc }
- **Pointer**: Can be `nullptr` (uninitialized or explicitly set to null).
  ```cpp
  int* ptr = nullptr;   // Valid
  ```
- **Reference**: Must always refer to a valid object (no null references).
  ```cpp
  int& ref;  // Does'nt compile: Must be initialized
  ```

#### **3. Memory Address Handling**
{: .no_toc }
- **Pointer**: Stores the memory address of an object. You can perform arithmetic (e.g., `ptr++`).
  ```cpp
  int arr[3] = {1, 2, 3};
  int* ptr = arr;
  ptr++;  // Moves to next element
  ```
- **Reference**: Acts as an **alias** (another name) for an existing variable. No arithmetic.
  ```cpp
  int x = 10;
  int& ref = x; // ref is just another name for x; no address manipulation.
  ```

#### **4. Indirection & Dereferencing**
{: .no_toc }
- **Pointer**: Requires explicit dereferencing (`*`) to access the value.
  ```cpp
  int x = 10;
  int* ptr = &x;
  cout << *ptr;  // Outputs 10
  ```
- **Reference**: Automatically dereferenced (no need for `*`).
  ```cpp
  int x = 10;
  int& ref = x;
  cout << ref;  // no * needed. ref acts as an alias
  ```

#### **5. Safety**
{: .no_toc }
- **Pointer**: Risk of dangling pointers (pointing to freed memory).
- **Reference**: Safer (cannot be null, always bound to an object).

#### **Summary Table**
{: .no_toc }

| Feature           | Pointer (`*`)                          | Reference (`&`)         |
|-------------------|----------------------------------------|-------------------------|
| Syntax            | `int* ptr = &x;`                       | `int& ref = x;`         |
| Reassignable?     | Yes                                    | No                      |
| Can be null?      | Yes                                    | No                      |
| Memory arithmetic | Yes                                    | No                      |
| Dereferencing     | Explicit dereferencing `cout << *ptr;` | No `cout << ref;`       |






{: .note-title }
> To keep in mind
>
> * Syntax
>   * `let ref_to_value = &my_value;`
>   * `let content      = *ref_to_value;`
> * Where
>    * `&my_value` is a reference to `my_value`
>    * `ref_to_value` is a binding (immutable here) initialized with the reference to `my_value`. AKA a "reference" to `my_value`.
>    * `content` is a binding (immutable here) initialized by dereferencing `ref_to_value`.
> * Not dangling. A "reference" is always bound to a variable (`&variable`)
> * Mutable. If the binding which receive the reference is mutable (`let mut ref_to_value...`), it can be assigned another reference (of same datatype)
> * No arithmetic on a "reference" (binding whose value is a reference to a variable)









---
## Dereferencing: Mutability

Just to make sure we are on the same page. There are 2 kinds of mutability to consider here :
1. Mutability of the reference target controls whether we can modify the value through the reference.
1. Mutability of the binding controls whether we can assign a new reference to the variable.

If you don't feel confident enough to explain this concept to your kids, read this [page about Mutability]({%link docs/06_programmation/rust/004_mutability/mutability_04_us.md%}).

In the the code below we focus on the mutability of the reference. Let's run the code!

<!--
```rust
fn main(){
    // In Rust, the term “mutable reference” (&mut) refers only to the right to modify the pointed data,
    // not to the possibility of reassigning the reference itself.
    // The mutability of the binding (let vs let mut) is a distinct and independent notion.

    let my_value = 5;
    let ref_to_my_value = &my_value; // immutable reference to an immutable variable
    // my_value +=1; // does not compile because my_value is not mut
    // *ref_to_my_value += 1; // does not compile because it refers to &my_value not to &mut my_value
    println!("{}", ref_to_my_value); // 5

    let my_value = 5;
    // let ref_to_my_value = &mut my_value; // does not compile because my_value in not mut
    println!("{}", my_value); // 5

    let mut my_value = 5;
    my_value +=1;
    let ref_to_my_value = &my_value; // immutable reference to a mutable variable
    // my_value +=1; // does not compile compile because my_value is borrowed
    // *ref_to_my_value += 1; // does not compile because it refers to &my_value not &mut my_value
    println!("{}", ref_to_my_value); // 6
    // my_value +=1; // possible as soon as ref_to_my_value goes out of scope (end of borrowing)

    let mut my_value = 5;
    my_value +=1;
    let ref_to_my_value = &mut my_value; // mutable reference to a mutable variable
                                         // &mut my_value creates a mutable reference (&mut T), which can be used to modify the pointed value.
    *ref_to_my_value += 1; // the
    println!("{}", ref_to_my_value); // 7
}
```
-->



```rust
fn dereferencing02_1() {
    println!("\nDereferencing 02_1 : Mutability of the reference\n");
    let my_value = 5; // immutable variable
    println!("my_value : {}", my_value);
    let ref_to_my_value = &my_value; // immutable reference to immutable variable
    println!("ref_to_my_value : {}", ref_to_my_value);
    println!();

    // *ref_to_my_value = 24; // => does not compile
                              // ref_to_my_value is a `&` ref so the data it refers to cannot be written

    let mut my_mutable_value = 55; // mutable variable
    println!("my_mutable_value : {}", my_mutable_value);
    let ref_to_my_mutable_value = &mut my_mutable_value; // mutable reference to mutable variable
                                                         // &mut my_mutable_value creates a mutable reference
                                                         // which can be used to modify the pointed value
                                                         // my_mutable_value is already a mutable variable
    println!("ref_to_my_mutable_value : {}", ref_to_my_mutable_value);
    println!();
    *ref_to_my_mutable_value += 1;
    println!("ref_to_my_mutable_value : {}", ref_to_my_mutable_value);
    println!("my_mutable_value : {}", my_mutable_value);
    println!();
}
```

### Expected output
{: .no_toc }

```
Dereferencing 02_1 : Mutability of the reference
my_value : 5
ref_to_my_value : 5
my_mutable_value : 55
ref_to_my_mutable_value : 55
ref_to_my_mutable_value : 56
my_mutable_value : 56
```



### Explanations
{: .no_toc }

* Like in the very first code snippet, we create a variable (immutable variable, `let my_value = 5;`) and print its content
* Then we create an immutable binding to the immutable reference (`let ref_to_my_value = &my_value;`) and print its content
* It is important to realize that `&my_value` is an immutable reference (this should not be a big issue) while on left hand side, no matter its name, `ref_to_my_value` is an immutable variable, an immutable binding (a name associated to the state of an instance of a datatype + properties of mutability, ownership, borrowing and lifetime. Again, you can read this [post]({%link docs/06_programmation/rust/004_mutability/mutability_us.md%}) if this is not crystal clear.)
* The commented line does not compile (`*ref_to_my_value = 24;`). With this setup we cannot mutate the content of the reference (and the variable)

Here's how we can address this issue
* We create and print a mutable variable (`let mut my_mutable_value = 55;`)
* Then we create (`let ref_to_my_mutable_value = &mut my_mutable_value;`) and print the content of a mutable reference to a mutable variable. The point I did'nt get at the beginning is that this is the `&mut my_mutable_value` that creates a mutable reference which is assigned to a non mutable variable named `ref_to_my_mutable_value` (`let ref_to_my_mutable_value...`).
* We mutate the content of the reference (`*ref_to_my_mutable_value += 1;`)
* Finally we print both, the content of the reference and the variable


Now, let's run this code :

```rust
fn dereferencing02_2() {
    println!("\nDereferencing 02_2 : Mutability of the binding\n");
    let my_value = 5; // immutable variable
    println!("my_value : {}", my_value);
    let other_value = 42;
    println!("other_value : {}", other_value);
    println!();
    let ref_to_my_value = &my_value; // immutable reference to immutable variable
    println!("ref_to_my_value : {}", ref_to_my_value);
    println!();

    // ref_to_my_value = &other_value; // => does not compile
                                       // cannot assign twice to immutable variable `ref_to_my_value`

    let ref_to_my_value = &other_value; // => shadowing. Does compile
    println!("ref_to_my_value : {}", ref_to_my_value); // => ref_to_my_value: &i32
    println!();
    let mut mut_ref_to_my_value = &my_value; // mutable reference to immutable variable
    println!("mut_ref_to_my_value : {}", mut_ref_to_my_value);
    mut_ref_to_my_value = &other_value; // mut_ref_to_my_value now reference other_value
    println!("mut_ref_to_my_value : {}", mut_ref_to_my_value);
    let other_value = std::f64::consts::PI; // => other_value: f64
    println!("other_value : {}", other_value);

    // mut_ref_to_my_value = &other_value; // => does not compile: expected `&{integer}`, found `&f64`
}
```

### Expected output
{: .no_toc }

```
Dereferencing 02_2 : Mutability of the binding
my_value : 5
other_value : 42
ref_to_my_value : 5
ref_to_my_value : 42
mut_ref_to_my_value : 5
mut_ref_to_my_value : 42
other_value : 3.141592653589793
```
### Explanations
{: .no_toc }

In the code we look at the mutability of the binding. We want the "reference" being able to "point to" different variables.

Just to make sure... It must be clear that there is no "reference" pointing to a different variable. There will be mutable binding which links a name (`mut_ref_to_my_value`) to a reference (`&my_value`) at one time then to another (`&other_value`) in a second time. It is really like a mutable binding linking a name to an `i32` value, then to another `i32` value. Here instead of `i32` we deal with `&i32`. Nothing more.

This said let's read the code :

* We create 2 immutable variables (`let my_value = 5;`, `let other_value = 42;`)
* We create an immutable reference to an immutable variable (`let ref_to_my_value = &my_value;`)
* The commented line does not compile (`ref_to_my_value = &other_value;`). Indeed the reference is immutable. It cannot mutate, it cannot "point to" another variable.

Here's what we can do
* We could "write over" (shadowing) the previous reference (`let ref_to_my_value = &other_value;`)

Here's another option
* We create a mutable binding to an immutable variable (`let mut mut_ref_to_my_value = &my_value;`).
* The binding `mut_ref_to_my_value` can then be mutated and "point to" another variable (`let mut mut_ref_to_my_value = &my_value;` first then `mut_ref_to_my_value = &other_value;`)
* Like a binding to an `i32` can only host `i32`, our mutable binding can only points to variable of the same type. The first version of `other_value` was an `i32`. Now if we create an `f64` version of `other_value` (`let other_value = std::f64::consts::PI;`), `mut_ref_to_my_value` cannot point to it. The very last line does not compile.







{: .note-title }
> To keep in mind
>
> There are 2 kinds of mutability:
> 1. Mutability of the reference target controls whether we can modify the value through the reference. `let ref = &mut my_mutable_val;`. This is the `&mut my_mutable_value` that creates a mutable reference which is assigned to a non mutable variable (`ref`).
> 1. Mutability of the binding controls whether we can assign a new reference to the variable. `let mut mut_ref = &my_val;`. There is no “reference” pointing to a different variable. There will be mutable binding which links a name (`mut_ref`) to a reference (`&my_val`) at one time then to another (`&other_value`) in a second time.











---
***That is fine but why should I care? I mean, what is the purpose?*** One of the key usage of references is to pass efficiently [arguments]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) to functions. Let's see how it works now.

## Dereferencing: Reference as Argument

```rust
fn dereferencing03() {
    println!("\nDereferencing 03 : ref as argument\n");
    fn my_function01(v: Vec<i32>) {
        println!("{:?}", v);
    }
    fn my_function02(v: &Vec<i32>) {
        println!("{:?}", *v);
        println!("{:?}", v); // deref coercion in action
    }
    fn my_function03(v: &[i32]) {   // accept reference to vectors or arrays
        // println!("{:?}", *v);    // Does not compile because *v is of type [i32] with no Sized trait
                                    // Sized trait expected by println!()
                                    // Only references like `&[i32]` implement the `Debug` trait;
                                    // `[i32]` alone doesn't, as it's dynamically sized)
        println!("{:?}", &*v);      // Overkill ?
        println!("{:?}", v);
    }
    let my_vector = vec![42, 43, 44];
    my_function01(my_vector); // after the call my_vector disappears

    // println!("{:?}", my_vector); // Does not compile

    let my_vector = vec![42, 43, 44]; // must recreate my_vector
    my_function02(&my_vector); // pass a reference
    my_function03(&my_vector);
    let my_array = [142, 143, 144]; // an array on the stack
    my_function03(&my_array);
}
```


### Expected output
{: .no_toc }
```
Dereferencing 03 : ref as argument
[42, 43, 44]
[42, 43, 44]
[42, 43, 44]
[42, 43, 44]
[42, 43, 44]
[142, 143, 144]
[142, 143, 144]
```


### Explanations
{: .no_toc }
* Yes we can! Yes we can have function definitions inside function definition
* `my_function01` has a unique parameter of type vector of `i32`
* `my_function02` has a unique parameter of type reference to a vector of `i32`
* `my_function03` has a unique parameter of type slice (`&[T]`) of `i32`.
    * It is the preferred function signature because the function can be [called]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) with arrays or vector as argument (more flexibility)

#### Pass by value
{: .no_toc }
Then we create `my_vector` (`let my_vector = vec![42, 43, 44];`), a vector of `i32` and we give it as an argument to `my_function01`
* The argument is passed by value
* So it is given to the function and we lost it (RIP)
* After the call to `my_function01` we cannot print `my_vector`

Before to move forward we must recreate `my_vector` (`let my_vector = vec![42, 43, 44];`)

#### Pass by reference
{: .no_toc }
The 2 calls to `my_function02` and `my_function03` are much more interesting
* In both calls `my_vector` is passed by reference (`my_function02(&my_vector);`)
* `my_vector` is **borrowed** to the functions
* It is not given, it does not disappear after the call
* This is why `my_vector` is still available after the first call and can be reused in the second (`my_function03(&my_vector);`)





***This is all good... But why do we do this?***
What I will say here is not 100% accurate but stick with me because the idea is to get the concept first, then I'll tell you the truth. I promise.

* In the call to `my_function01` we passed the vector by value. It is like passing the 3 values. We push them on the stack. Call the function. In the function, we pop the values from the stack, then work on them. It was OK because we only had 3 `i32`. What if we had 1_000_000? This would be inefficient.
* In the calls to `my_function02` and `my_function03` we pass a reference, the address of the `my_vector`. No matter the length of the vector we will always use 8 bytes (on a 64 bit OS, a memory address is on 8 bytes). This is much smarter and much faster.





***OK... But what is going on in `my_function02`?***
* In `my_function02`, `v` is a parameter of type reference to a vector of `i32` (`&Vec<i32>`). If we want to get access to its content, we must dereference it. This is why the first `println!` has `*v` as an argument (`println!("{:?}", *v);`).
* However, like in C++, in the second call to `println!` we can use `v` as a parameter (`println!("{:?}", v);`). The Rust compiler will then apply **deref coercion**, to transform, at compile time, the `&Vec<i32>` (`v`) into a `Vec<i32>` (`*v`). How does this work here ?
    * `println!` expects a type which implement Debug trait but `&Vec<i32>` doesn’t
    * The compiler looks for Deref trait implementations on `&Vec<i32>`
    * `Vec<T>` implements `Deref<Target = [T]>`, meaning `&Vec<i32>` can auto-convert to `&[i32]` (a slice of `i32`)
    * And `&[i32]` implements the Debug trait, so the reference to a vector of `i32` is printed as a slice of `i32`.




***And what about `my_function03`?***
* In `my_function03`, `v` parameter is a slice of `i32` (`&[i32]`)
* The commented `println!` does not compile (`println!("{:?}", *v);`). Indeed, `*v` is of type `[i32]` and this type does not implement the Sized trait expected by `println!`
* If we really want to dereference the parameter then we can use the second `println!` but it looks weird (`println!("{:?}", &*v);`)
* The third `println!` is the way to go (`println!("{:?}", v);`)


* Last but not least, we create an array (`my_array`) and pass a reference to it as an argument to `my_function03` (`my_function03(&my_array);`)
    * This demonstrates that `my_function03` works fine when it receives as a parameter either a reference to vector or an array (thanks to deref coercion).



***You promised to tell the truth about what happens when you pass a vector by value...***
In fact, the content (the buffer) of a vector `vec0` is allocated on the heap (let's say `[22, 44, 66]`) and you can view a vector as a kind of "`struct`" with 3 fields (PLC) :
1. address of the data on the heap (P, pointer)
1. the len of the vector (L, len)
1. the capacity of the vector (C, capacity >=len)

Here is how it looks in memory:

<div align="center">
<img src="./assets/stack_heap.webp" alt="Memory diagram: vec0 on the stack holds pointer 0x7ffeefbff700, len 3 and capacity 10, pointing to 22, 44, 66 on the heap" width="900" loading="lazy"/>
</div>

We can interpret the situation as follows:

* The local variable `vec0` is on the stack.
* The field P of the "`struct`" is a pointer that holds the address, on the heap, where the buffer part of the vector is.

So, yes, I lied. When we pass by value a vector of 100 `i32` we do not pass 100 values. We only pass 3 `i64`(address, len and capacity). Nevertheless what is false for a vector is true for an array. An array is just a set of contiguous memory addresses on the stack and if we pass an array by value we pass its content by value.












---
***You mentioned data on the heap. How to dereference this kind of data?*** You read my mind. This is what [episode 2]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_02.md%}) is about: `Box`, `Rc`, and `RefCell`.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The Posts Of The Series
{: .no_toc #episodes}
* [Episode 1]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_01.md%}): dereferencing references, mutability, references as arguments
* [Episode 2]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_02.md%}): dereferencing smart pointers, `Box`, `Rc`, `RefCell`
* [Episode 3]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_03.md%}): destructuring tuples, structs, and enums with `let`
* [Episode 4]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_04.md%}): destructuring in parameters and `for` loops, answers, and takeaways


----

[^1]: The answers to the questions are at the end of [episode 4]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_04.md%})
