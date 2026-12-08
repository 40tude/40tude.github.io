// cargo run --example ep01_is_ascii

// String has no is_ascii() method of its own.
// Since String implements Deref<Target = str>, deref coercion
// turns &String into &str and str::is_ascii() is called.
fn main() {
    let group_01 = "Level 42".to_string();
    let group_02 = "Earth Wind & Fire 🦀".to_string();
    println!("{} is all ascii? {}", group_01, group_01.is_ascii());
    println!("{} is all ascii? {}", group_02, group_02.is_ascii());
}
