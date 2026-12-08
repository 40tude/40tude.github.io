// cargo run --example ep03_ex00_apply_twice

// Episode 03, Exercise 00: Reading and Understanding a Generic Function Signature
//
// T            : the type of the value, declared in <T, F>, can be any type
// F            : the type of the function (in practice a closure)
// F: Fn(T) -> T: required because the body calls func(func(value)):
//                func must accept a T and return a T
// Fn           : the closure can be called many times
// value: T     : taken by value. The first call consumes value and returns a new T,
//                the second call consumes it. Nothing is used twice, so String works
//                even though it is not Copy
fn apply_twice<T, F>(value: T, func: F) -> T
where
    F: Fn(T) -> T,
{
    // Apply the function twice
    func(func(value))
}

fn main() {
    // Example 1: Double a number twice (x4)
    let result = apply_twice(5, |x| x * 2);
    println!("5 doubled twice: {}", result); // 20

    // Example 2: Add 10 twice
    let result = apply_twice(100, |x| x + 10);
    println!("100 + 10 + 10: {}", result); // 120

    // Example 3: With a String
    let result = apply_twice(String::from("Hello"), |s| s + "!");
    println!("String result: {}", result); // Hello!!

    // Solution of question 3: with a Vec<i32>
    // The closure receives the vector by value, so it can declare it mut and modify it
    let result = apply_twice(vec![1, 2], |mut v| {
        v.push(0);
        v
    });
    println!("Vec result: {:?}", result); // [1, 2, 0, 0]
}
