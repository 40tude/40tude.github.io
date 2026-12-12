---
published: true
lang: en-US
layout: default
title: "Rust Dereferencing vs Destructuring — For the Kids 2/4"
description: "Rust dereferencing explained simply: Box on the heap, Rc and RefCell smart pointers, deref coercion, and the gotchas to avoid. Part 2 of 4."
image: docs/06_programmation/rust/009_dereferencing_destructuring/assets/cover.webp
parent: "Rust"
#math: mathjax
nav_order: 141
date               : 2025-06-27 09:00:00
last_modified_date : 2026-12-12 22:16:39
---


# Rust Dereferencing vs Destructuring — For the Kids 2/4
{: .no_toc }

<div align="center">
<img src="./assets/cover.webp" alt="Cartoon of a boy opening a box labeled Dereferencing and a girl pulling a green block out of a box labeled Destructurung" width="450"/>
<!-- <p>Thanks Chat GPT</p> -->
</div>

This post is the second episode of a series of 4. If needed, start with [episode 1]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_01.md%}). The list of episodes is at the [end of the page](#episodes).

{: .note }
Looking for destructuring? This page used to cover it. It now lives in [episode 3]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_03.md%}) and [episode 4]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_04.md%}).

---
## TL;DR
{: .no_toc }

* `Box::new()` allocates a value on the heap. The `Box` itself stays on the stack and frees the memory when it goes out of scope (RAII).
* Thanks to deref coercion, a `Box<T>` or an `Rc<T>` can most of the time be used like a regular reference to `T`.
* `Rc<T>` lets several owners share the same value. `Rc::clone()` copies nothing: it adds 1 to a counter.
* `Rc<RefCell<T>>` adds shared mutation in a single-threaded context. The borrow rules are then checked at **runtime**, not at compile time.

---
## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}

---
## Where Are We?

In [episode 1]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_01.md%}) we saw how to [dereference]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#pointer-dereferencing) regular references: `&` to get the address of a value, `*` to access the value behind it, the role of mutability, and how references are passed to [functions]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure). We ended with a look at a vector in memory: its control structure is on the stack and its data are on the heap.

<div align="center">
<img src="./assets/stack_heap.webp" alt="Memory diagram: vec0 on the stack holds pointer 0x7ffeefbff700, len 3 and capacity 10, pointing to 22, 44, 66 on the heap" width="900" loading="lazy"/>
</div>

In this episode we stay with dereferencing, but behind smart pointers this time.


## Dereferencing: Allocations on the Heap

```rust
fn main() {
    println!("\nDereferencing 04 : Box, Rc and Deref\n");
    // Function that takes a value by reference
    fn print_ref(v: &i32) {
        println!("Value: {}", *v);
        println!("Value: {}", v);
    }
    // Function that takes a Box<i32>
    fn print_box(v: Box<i32>) {
        println!("Boxed value: {}", v);
    }
    // Create a value on the heap using Box
    let b = Box::new(123);
    println!("Address of the heap in the Box : {:p}", b);
    println!("Address of b on the stack      : {:p}", &b);
    println!("Dereferenced Box: {}", *b); // explicit deref
    println!("Dereferenced Box: {}", b);  // works, thanks to deref coercion
    // The function expects &i32, but we give it &Box<i32>
    // Thanks to deref coercion, this works
    print_ref(&b);
    // Can also pass the Box directly if signature matches
    print_box(b); // b is moved here
}
```


### Expected output
{: .no_toc }
```
Dereferencing 04 : Box, Rc and Deref
Address of the heap in the Box : 0x5dcf88fe1b10
Address of b on the stack      : 0x7ffe596c76d8
Dereferenced Box: 123
Dereferenced Box: 123
Value: 123
Value: 123
Boxed value: 123
```


### Explanations
{: .no_toc }
* We first define 2 functions `print_ref` and `print_box`
* Then, in order to allocate memory on the heap we use `Box::new()` (`let b = Box::new(123);`)
* Let's keep in mind that in a single-threaded context, it creates a unique pointer that own the pointed area.
* Here the required space to store the value 123 (an `i32`, 4 bytes) is allocated on the heap

Here is how it looks in memory:

<div align="center">
<img src="./assets/b_stack_heap.webp" alt="Memory diagram: b on the stack holds address 0x5dcf88fe1b10, which points to the i32 value 123 on the heap" width="900" loading="lazy"/>
</div>



* `b` a variable of type `Box<i32>` remains on the stack. `b` is a smart pointer which implements **RAII**
* RAII = Ressource Acquisition Is [Initialisation]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#assignment-vs-initialization). This term is pretty well known in C++. This creates a wrapper around the allocated memory and warranty that the memory will be automatically freed when `b` goes out of scope (even if a `panic` or an early `return` happens)
* Once the variable `b` exists, using a regular `println!` we print, the address on the heap which is in the Box (`println!("Address of the heap in the Box : {:p}", b);`).
* Just to make sure we understand that the address of `b` (data type `Box<i32>`) on the stack has nothing to do with the address in the boxe (pointing to the heap) we print the address of `b` so that we can compare (`println!("Address of b on the stack      : {:p}", &b);`).
* Next we dereference the boxe `b` and print the value it points to (`println!("Dereferenced Box: {}", *b);`). This is really cool because once the boxe is created, we use `b` has a regular reference to an `i32`.
* Even cooler and more idiomatic we can print the value pointed to with `println!("Dereferenced Box: {}", b);`
* In the [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) to `print_ref` we pass a reference to the box (`print_ref(&b);`). The box is borrowed and it remains available after the call.
* In the `print_ref` function the first `println!("Value: {}", *v);` is what we should write but the deref coercion allow us to write the second (`println!("Value: {}", v);`)
* In the last call, make sure to understand that `b` (a variable on the stack) is moved and no longer available right after the call to `print_box`. This is at this point that RAII mechanism will work behind the scene and deallocate the memory on the heap.


**Side Note** : Rust compiler is optimized (thanks to LLVM) and it may decide to NOT allocate memory on the heap if this is not absolutely necessary. This is what is called : **allocation elision**. For example if you allocate memory on the heap in a function but do not return the pointer. It is smarter to allocate locally. Same thing if you allocate 1 i32? Why not store it in a local variable. OK, you get the point.


---
***Ok. Now I know how to safely allocate memory on the heap. But can I have 2 boxes pointing to the same area?*** I know what you mean. The heap allocated memory could be a picture of your brand new [Aprilia RSV4](https://www.aprilia.com/en_EN/models/rsv4/) and you would like to make sure your friends can look at it without modifying it. This is not possible with a box directly. So let's find out another solution...



## Dereferencing: `Rc<T>` and Reference-counted Smart Pointers
Indeed, in order to manage memory efficiently we need to be smarter than a `Box` and to include a counter in order to know how many people are currently watching the picture of your motorbike. Let's look at the code below :

```rust
use std::rc::Rc;
fn dereferencing05() {
    println!("\nDereferencing 05 : Rc<T> and Reference Count\n");
    // Function that takes Rc<i32>
    fn print_rc(v: &Rc<i32>) {
        println!("From print_rc : {}", v);
    }
    // Create an Rc pointing to a value on the heap
    let rc1 = Rc::new(999);
    println!("Initial value: {}", rc1);
    println!("Address in Rc: {:p}", Rc::as_ptr(&rc1));
    println!("Reference count after creation: {}", Rc::strong_count(&rc1)); // 1
    print_rc(&rc1);
    // Create a clone of rc1 — this does not copy the value
    let rc2 = Rc::clone(&rc1);
    println!("\nAfter cloning rc1 into rc2:");
    println!("rc1 points to: {}", rc1);
    println!("rc2 points to: {}", rc2);
    println!("Reference count (rc1): {}", Rc::strong_count(&rc1)); // 2
    println!("Reference count (rc2): {}", Rc::strong_count(&rc2)); // 2
    {
        // Introduce a new scope
        let rc3 = Rc::clone(&rc2);
        println!("\nInside inner scope with rc3:");
        println!("rc3 points to: {}", rc3);
        println!("Reference count: {}", Rc::strong_count(&rc3)); // 3
    } // rc3 goes out of scope here
    println!("\nAfter rc3 is dropped:");
    println!("Reference count (rc1): {}", Rc::strong_count(&rc1)); // 2
}
```


### Expected output
{: .no_toc }
```
Dereferencing 05 : Rc<T> and Reference Count
Initial value: 999
Address in Rc: 0x56d9e7fceb20
Reference count after creation: 1
From print_rc : 999

After cloning rc1 into rc2:
rc1 points to: 999
rc2 points to: 999
Reference count (rc1): 2
Reference count (rc2): 2

Inside inner scope with rc3:
rc3 points to: 999
Reference count: 3

After rc3 is dropped:
Reference count (rc1): 2
```



### Explanations
{: .no_toc }

* We first create a reference-counted smart pointer, pointing to the memory on the heap (`let rc1 = Rc::new(999);`)
* Again, just to make sure we are in sync : `Rc` is for single-threaded only
* This said, we print the value and the address on the heap. I really don't like the fact that `Box` and `Rc` don't have similar API. For example why I can't write :

```rust
use std::rc::Rc;

fn main(){
    let b = Box::new(999);
    println!("Dereferenced Box: {}", b); // 999
    println!("Dereferenced Box: {}", *b); // 999
    println!("Address in the Box : {:p}", b); // 0x5eca24b8eb10
    // Does'nt compile use of unstable library feature `box_as_ptr`
    // println!("Address in the Box : {:p}", Box::as_ptr(&b));

    println!();

    let rc1 = Rc::new(999);
    println!("Initial value: {}", rc1); // 999
    println!("Initial value: {}", *rc1); // 999
    println!("Initial value: {:p}", rc1); // 0x5eca24b8eb40
    println!("Address in Rc: {:p}", Rc::as_ptr(&rc1)); // 0x5eca24b8eb40
}
```
* Finally we demonstrate how to dereference an `Rc` when we call `print_rc(&rc1);`. Nothing fundamentally new here.

Then it becomes interesting...

* We print the value of the counter of the smart pointer (`println!("Reference count after creation: {}", Rc::strong_count(&rc1)); // 1`). At this point, only one pointer is pointing to area where `999` is stored

Then it becomes *really* interesting...

* Indeed we `.clone()` the smart pointer we had (`let rc2 = Rc::clone(&rc1);`). It is important to keep in mind that no copy or worst, no deep copy happens. When applied to a reference-counted smart pointer, `.clone()` simply add 1 to the counter. The `.clone()` operation is atomic, fast and cheap.
* Once rc2 is created we print the value it points to and the current value of the counter (`println!("Reference count (rc2): {}", Rc::strong_count(&rc2)); // 2`). This should not be a surprise but the counter of `rc1` and `rc2` are equal (otherwise we would be in be trouble)

In a last experiment we create a scope (`{` and `}`) where we create another clone (`let rc3 = Rc::clone(&rc2);`).
* Before the end of the scope we display the counter of one of the clones (`println!("Reference count: {}", Rc::strong_count(&rc3)); // 3`)
* After the scope we display the counter of one of the clones (`println!("Reference count (rc1): {}", Rc::strong_count(&rc1)); // 2`). It goes from 3 to 2 since `rc3` no longer exists.


{: .note-title }
> To keep in mind
>
> * `Rc`, reference-counted smart pointer
> * With `let rc2 = Rc::clone(&rc1);` **NO copy** takes place
> * `.clone()` add 1 to a counter. The operation is atomic, fast and cheap.









---
***Well, well, well... I know you will NOT talk about references in a multithreaded context but... What if I need to mutate the heap allocated memory ?*** This could represent allocated memory acting as your bank account—where your company deposits your salary and you check your available balance. To do so, we need to be even smarter than before...

## Dereferencing: `Rc<RefCell<T>>` for Shared Mutation (single-threaded)

However, the good news it that instead of learning a new smart pointer, we will reuse what we already know about `Rc` (reference-counted smart pointer) and add interior mutability to the heap allocated memory. This is done using ``RefCell``. First thing first, let's run the code below :

```rust
use std::cell::RefCell;
use std::rc::Rc;
fn dereferencing06() {
    println!("\nDereferencing 06 : Rc<RefCell<T>> for shared mutation (single-thread)\n");
    // Rc enables multiple ownership, RefCell enables interior mutability
    let shared_vec = Rc::new(RefCell::new(vec![1, 2, 3]));
    println!("shared_vec: {:?}", shared_vec);
    println!("Reference count: {}", Rc::strong_count(&shared_vec));
    // Clone the Rc to get multiple owners
    let a = Rc::clone(&shared_vec);
    let b = Rc::clone(&shared_vec);
    println!("Reference count: {}", Rc::strong_count(&shared_vec)); // 3
    // Mutate the shared vector from owner `a`
    {
        let mut vec_ref = a.borrow_mut(); // borrow `a` as mutable
        vec_ref.push(4);
        println!("a pushed 4: {:?}", vec_ref);
    }
    // Read from the shared vector via owner `b`
    {
        let vec_ref = b.borrow(); // borrow `b` as immutable
        println!("b sees the vector: {:?}", vec_ref);
    }
    // Shows that the compiler doesn't see borrow conflicts, but the runtime does.
    {
        let _first = shared_vec.borrow_mut();
        // let _second = shared_vec.borrow_mut(); // panics at runtime
    }
    // Reference count stays at 3 until `a`, `b`, and `shared_vec` go out of scope
    println!("Reference count: {}", Rc::strong_count(&shared_vec)); // 3
}
```


### Expected output
{: .no_toc }
```
Dereferencing 06 : Rc<RefCell<T>> for shared mutation (single-thread)
shared_vec: RefCell { value: [1, 2, 3] }
Reference count: 1
Reference count: 3
a pushed 4: [1, 2, 3, 4]
b sees the vector: [1, 2, 3, 4]
Reference count: 3
```


### Explanations
{: .no_toc }

* Let's say we want to share on the heap a vector `shared_vec` of`i32`
* We would write : `let shared_vec = Rc::new(vec![1, 2, 3]);`
* Since we want to add interior mutability (ability to mutate the content of the vector) we write : `let shared_vec = Rc::new(RefCell::new(vec![1, 2, 3]));`
* Everthing we said about cloning and inspecting the counter remains valid. After all, ``shared_vec`` is a `Rc<Vec<i32>>`
* This is true but ``shared_vec`` is a `Rc<RefCell<Vec<i32>>>` and this is what allow us to mutate the heap allocated memory safely (almost)

Then we create the first scope (more on this in few lines)
* Inside the scope, we create `vec_ref` (`let mut vec_ref = a.borrow_mut();`). To make a long story short it borrow the wrapped object (`vec![1, 2, 3]`) with the ability to mutate it (`.borrow_mut()`).
* Then we push a value in the borrowed vector (`vec_ref.push(4);`) and print it
* And the scope ends right after the `}`, `vec_ref` goes out of scope and no one is borrowing the heap allocated vector

We then create a second scope
* We create a new version `vec_ref` (`let vec_ref = b.borrow();`). This time it borrows `b` without the ability to mutate it (`.borrow()` not `.borrow_mut()`).
* The print shows that the mutably shared vector has been mutated

***Why do we need scopes here ?***
This is the one million dollars question baby! And you should know the answer. Make a test. Remove the scope and the code will panic on line `let vec_ref = b.borrow();`. Can you say why?

Without the scopes, when we reach the line `let vec_ref = b.borrow();`, on stage we have one borrower with mutability capabilities and we would like to add a borrower with read-only capabilities. No way. You know the rule : Only one writer or multiple readers.

One thing to keep in mind however. The conflict among borrowers happen at runtime **not** at compile time.

This is what is demonstrated in the last scope.
* If you uncomment the second line `// let _second = shared_vec...`
* The code panic at runtime



{: .note-title }
> To keep in mind
>
> * `Rc<RefCell<T>>` for shared mutation in a single-threaded context
> * Checking happens at **runtime** NOT compile time




---
***Any tips and tricks to share ?*** Here are a few common traps and surprises you might encounter (I did)

## Rust Gotchas: Dereferencing Edition

**1. References are not pointers (exactly)**

They behave similarly but are *not* the same. You can't do pointer arithmetic, and they must always be valid and non-null.

**2. `&mut` vs `mut`**

* `mut x`: you're allowed to modify `x`.
* `&mut x`: you're allowed to modify the *value* `x` points to (&mut is a compound operator in Rust, it is a single “logical keyword”, which reads "mutable reference to")
* But `let mut x = &y;` only means that `x` (the reference) can change to point elsewhere — not that `y` is mutable!

**3. Shadowing vs reassignment**

You can "reassign" an immutable reference via *shadowing* (`let x = &y;` again), but trying to reassign without `let` won’t compile.

**4. Boxing isn't cloning**

`Box::new(value)` allocates `value` on the heap. It does *not* create a deep copy when passed by value — it moves ownership unless you explicitly `.clone()` the inner value.

**5. `Rc<T>` cloning doesn’t clone the value**

It just increments the reference counter. Great for sharing read-only access — but not safe across [threads]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#threads) or for mutation without `RefCell`.

**6. Deref coercion looks like magic**

But it's not: it follows well-defined `Deref` rules. Still, don’t rely on it blindly — sometimes explicit `*` helps readability and prevents surprises.

**7. Borrow checker checks borrows at compile time... until `RefCell` enters the game**

`RefCell<T>` defers checks to *runtime*. That means your code compiles, but can still panic if you violate borrow rules (e.g., two mutable borrows).



That's it for dereferencing. In [episode 3]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_03.md%}) we open the box and peek inside: destructuring.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The Posts Of The Series
{: .no_toc #episodes}
* [Episode 1]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_01.md%}): dereferencing references, mutability, references as arguments
* [Episode 2]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_02.md%}): dereferencing smart pointers, `Box`, `Rc`, `RefCell`
* [Episode 3]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_03.md%}): destructuring tuples, structs, and enums with `let`
* [Episode 4]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_04.md%}): destructuring in parameters and `for` loops, answers, and takeaways
