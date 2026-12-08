// cargo run --example ep04_ex03_sized

// Episode 04, Exercise 03: Reading a Signature Using ?Sized
//
// ?Sized removes the implicit T: Sized bound, so T can be str (unsized).
// An unsized value cannot be passed by value: it must be behind a reference (&T).
// ToString is implemented for every T: Display + ?Sized.
// [u8] does not implement Display, so print_any(&[1u8, 2, 3][..]) does not compile:
// error[E0277]: the trait bound `[u8]: ToString` is not satisfied
// Other ?Sized examples in std: Box<T, A>, Rc<T>, Arc<T>, AsRef<T>, Borrow<T>, ToString...

use std::fmt;

fn print_any<T: ?Sized + ToString>(val: &T) {
    println!("{}", val.to_string());
}

struct Point {
    x: i32,
    y: i32,
}

impl fmt::Display for Point {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "({}, {})", self.x, self.y)
    }
}

fn main() {
    print_any(&42); // T = i32
    print_any(&String::from("Hello, world!")); // T = String
    print_any("I'm a string slice!"); // T = str, unsized: needs ?Sized
    print_any(&'c'); // T = char
    print_any(&Point { x: 10, y: 20 }); // T = Point, via Display

    // Another unsized type: a trait object
    let d: &dyn fmt::Display = &3.14;
    print_any(d); // T = dyn Display

    // Box accepts unsized types too: pub struct Box<T, A = Global> where T: ?Sized
    let boxed: Box<str> = "boxed str".into();
    print_any(&*boxed); // T = str
}
