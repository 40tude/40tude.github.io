// cargo run --example ep03_ex01_keep_even

// Episode 03, Exercise 01: Understanding the Predicate in Option::filter
//
// pub fn filter<P>(self, predicate: P) -> Option<T> where P: FnOnce(&T) -> bool
//
// self                  : filter consumes the Option and returns it, or None
// P: FnOnce(&T) -> bool : the predicate receives a reference to the inner value
//                         FnOnce because filter calls it at most once
// |n| n % 2 == 0        : T is i32, so n is &i32
//                         n % 2 compiles because of impl Rem<i32> for &i32
//                         (see "Trait Implementations" of i32, Rem is the trait behind %)
fn keep_even(opt: Option<i32>) -> Option<i32> {
    opt.filter(|n| n % 2 == 0)
}

// Two other ways to write the same predicate
fn keep_even_v2(opt: Option<i32>) -> Option<i32> {
    opt.filter(|&n| n % 2 == 0)
}

fn keep_even_v3(opt: Option<i32>) -> Option<i32> {
    opt.filter(|n| *n % 2 == 0)
}

fn main() {
    // keep_even_v2 and keep_even_v3 behave exactly like keep_even
    assert_eq!(keep_even_v2(Some(6)), keep_even(Some(6)));
    assert_eq!(keep_even_v3(Some(7)), keep_even(Some(7)));

    println!("keep_even(Some(42)): {:?}", keep_even(Some(42))); // Some(42)
    println!("keep_even(Some(7)) : {:?}", keep_even(Some(7))); // None
    println!("keep_even(None)    : {:?}", keep_even(None)); // None
    println!("keep_even(Some(0)) : {:?}", keep_even(Some(0))); // Some(0)
    println!("keep_even(Some(-4)): {:?}", keep_even(Some(-4))); // Some(-4)

    // Solution of question 3
    println!("keep_even(Some(4)) : {:?}", keep_even(Some(4))); // Some(4)
    println!("keep_even(Some(5)) : {:?}", keep_even(Some(5))); // None
    println!("keep_even(None)    : {:?}", keep_even(None)); // None
}
