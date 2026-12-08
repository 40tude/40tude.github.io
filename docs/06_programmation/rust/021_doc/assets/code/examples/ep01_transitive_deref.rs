// cargo run --example ep01_transitive_deref

// Deref coercion is transitive. At compile time, Rust follows the chain:
// Box<String> -> String -> str, and finds is_ascii() on str.
fn main() {
    let bgroup_01 = Box::new(String::from("Kool and the Gang"));
    let bgroup_02 = Box::new(String::from("Earth Wind & Fire 🦀"));

    println!("{} is all ascii? {}", bgroup_01, bgroup_01.is_ascii());
    println!("{} is all ascii? {}", bgroup_02, bgroup_02.is_ascii());
}
