// cargo run --example ep03_fix_compile_error

// Episode 03, Part 1 (continued): fixing a compilation error using the documentation
//
// With .into_iter() (fn into_iter(self)), words is consumed and the for loop fails:
// error[E0382]: use of moved value: `words`
// With .iter() (fn iter(&self)), words is only borrowed.
// Note: the for loop itself calls into_iter() on words. Fine here, it is the last use.
// Use `for word in &words` to keep words available after the loop.
fn main() {
    let words = vec!["hello", "world", "rust"];

    let result: Vec<String> = words
        // .into_iter()
        .iter()
        .map(|word| word.to_uppercase())
        .collect();

    println!("Uppercase: {:?}", result);

    // Now let's try to use the original vector
    for word in words {
        println!("Original: {}", word);
    }
}
