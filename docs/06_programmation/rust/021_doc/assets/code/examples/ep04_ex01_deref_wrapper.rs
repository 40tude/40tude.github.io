// cargo run --example ep04_ex01_deref_wrapper

// Episode 04, Exercise 01: Analyzing a Deref Implementation
//
// Deref with Target = T: a Wrapper<T> behaves like a T when we READ it.
// w.len(): Wrapper has no len(), the compiler follows Deref to String and finds String::len.
// Deref::deref takes &self: read-only. Methods taking &mut self (push...) need DerefMut.

use std::ops::{Deref, DerefMut};

struct Wrapper<T>(T);

impl<T> Deref for Wrapper<T> {
    type Target = T;

    fn deref(&self) -> &Self::Target {
        &self.0
    }
}

// Solution of question 4. Without this impl, w.push(6) below gives:
// error[E0596]: cannot borrow data in dereference of `Wrapper<Vec<i32>>` as mutable
// Note the supertrait: pub trait DerefMut: Deref
impl<T> DerefMut for Wrapper<T> {
    fn deref_mut(&mut self) -> &mut Self::Target {
        &mut self.0
    }
}

fn print_str(s: &str) {
    println!("print_str: {}", s);
}

fn main() {
    // Wrapper around an i32
    let wrapped_int = Wrapper(42);
    println!("Wrapped int: {}", *wrapped_int); // Explicit deref

    // Method call goes through Deref: String::len
    let wrapped_string = Wrapper(String::from("Hello, Rust!"));
    println!("Length: {}", wrapped_string.len());

    // Deref coercion: &Wrapper<String> -> &String -> &str
    print_str(&wrapped_string);

    // Wrapper<Vec<i32>> -> Vec<i32> -> [i32]: first() is a slice method
    let mut wrapped_vec = Wrapper(vec![1, 2, 3, 4, 5]);
    println!("First element: {:?}", wrapped_vec.first());
    println!("Vec length: {}", wrapped_vec.len());

    // Needs DerefMut
    wrapped_vec.push(6);
    println!("After push: {:?}", *wrapped_vec);

    // Nested wrapper (double deref)
    let nested = Wrapper(Wrapper(100));
    println!("Nested value: {}", **nested);
}
