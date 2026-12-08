// cargo run --example ep02_ex00_to_uppercase

// Episode 02, Exercise 00: Basic Navigation
//
// 1. to_uppercase() is not in the "Methods" section of String.
//    It appears in "Methods from Deref<Target = str>": it is defined on str.
//    Deref coercion turns &String into &str.
// 2. Signature: pub fn to_uppercase(&self) -> String
//    It returns a brand new String.
// 3. It takes &self: text is only borrowed and can still be used after the call.
fn main() {
    let text = String::from("Hello Rust");
    let uppercase = text.to_uppercase();
    println!("{}", uppercase);

    // text is still valid: to_uppercase() only borrowed it
    println!("{}", text);
}
