// cargo run --example ep03_fn_traits

// Episode 03: what a closure does with what it captures decides its trait.
fn main() {
    let name = String::from("Marty");

    // Fn: only reads what it captures. Can be called many times
    let greet = || println!("Hello {name}");
    greet();
    greet();

    // FnMut: modifies what it captures. Can be called many times
    let mut count = 0;
    let mut increment = || count += 1;
    increment();
    increment();
    println!("count = {count}");

    // FnOnce: gives away what it captures. Can be called only once
    let consume = move || name; // returns name, so name leaves the closure
    let owned = consume();
    // consume(); // error: the closure has already given name away
    println!("{owned}");
}
