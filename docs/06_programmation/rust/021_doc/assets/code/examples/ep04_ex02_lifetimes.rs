// cargo run --example ep04_ex02_lifetimes

// Episode 04, Exercise 02: Understanding a Function with Multiple Lifetimes
//
// longest may return x or y: the result is valid as long as BOTH inputs are valid.
// The compiler checks each call by reading the signature only.

fn longest<'a>(x: &'a str, y: &'a str) -> &'a str {
    if x.len() > y.len() { x } else { y }
}

// Solution of question 3.
// fn longest_v2<'a, 'b>(x: &'a str, y: &'b str) -> &'a str  does NOT compile:
// error: lifetime may not live long enough (returning y, which only lives for 'b)
// The bound 'b: 'a ('b outlives 'a) fixes it:
fn longest_v2<'a, 'b: 'a>(x: &'a str, y: &'b str) -> &'a str {
    if x.len() > y.len() { x } else { y }
}

fn main() {
    // Basic usage with string literals (static lifetime)
    let result = longest("short", "much longer string");
    println!("Longest: {}", result);

    // With String references of same scope
    let s1 = String::from("hello");
    let s2 = String::from("hi");
    let result = longest(&s1, &s2);
    println!("Longest: {}", result);

    // Demonstrating lifetime constraint
    let s3 = String::from("long string");
    {
        let s4 = String::from("tiny");
        let result = longest(&s3, &s4);
        println!("Longest (nested scope): {}", result);
        // result is valid here because both s3 and s4 are still alive
    }

    // Solution of question 2: this does NOT compile
    // let result;
    // {
    //     let s5 = String::from("xyz");
    //     result = longest(&s3, &s5);
    // }
    // println!("{result}"); // error[E0597]: `s5` does not live long enough

    // Equal length case (returns second one)
    let result = longest("abc", "xyz");
    println!("Longest (equal length): {}", result);

    println!("longest_v2: {}", longest_v2("ab", "abc"));
}
