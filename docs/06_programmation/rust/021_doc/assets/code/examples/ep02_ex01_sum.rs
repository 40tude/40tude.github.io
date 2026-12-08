// cargo run --example ep02_ex01_sum

// Episode 02, Exercise 01: Following Deref Chains and Traits
//
// numbers           : Vec<i32>
// .iter()           : slice method, reached through deref coercion (Vec<T>: Deref<Target = [T]>)
//                     returns std::slice::Iter<'_, i32>
//                     impl<'a, T> Iterator for Iter<'a, T> { type Item = &'a T; ... }
//                     so the iterator yields &i32
// .sum()            : defined on the Iterator trait
//                     fn sum<S>(self) -> S where Self: Sized, S: Sum<Self::Item>
//                     Self::Item is &i32, S is i32 (from the annotation `let sum: i32`)
//                     i32: Sum<&i32> holds because of impl<'a> Sum<&'a i32> for i32
//
// Without the annotation `: i32` the compiler could not choose S (same story as collect()).
fn main() {
    let numbers = vec![1, 2, 3, 4, 5];
    let sum: i32 = numbers.iter().sum();
    println!("Sum: {}", sum);

    // Same result with the turbofish instead of the annotation
    let sum = numbers.iter().sum::<i32>();
    println!("Sum: {}", sum);
}
