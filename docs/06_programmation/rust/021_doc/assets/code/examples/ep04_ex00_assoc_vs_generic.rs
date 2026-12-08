// cargo run --example ep04_ex00_assoc_vs_generic

// Episode 04, Exercise 00: Associated Types vs Generic Parameters
//
// WithGeneric<i32> and WithGeneric<String> are two different traits: a type can implement both.
// WithAssoc is one trait: one implementation per type, so one Item per type.
// Iterator uses an associated type: a given iterator yields one kind of item,
// so the compiler always knows it, no annotation needed.

trait WithGeneric<T> {
    fn get(&self) -> T;
}

trait WithAssoc {
    type Item;

    fn get(&self) -> Self::Item;
}

// Implementation using generic trait
struct ContainerGeneric<T> {
    value: T,
}

impl<T: Clone> WithGeneric<T> for ContainerGeneric<T> {
    fn get(&self) -> T {
        self.value.clone()
    }
}

// Implementation using associated type
struct ContainerAssoc {
    value: i32,
}

impl WithAssoc for ContainerAssoc {
    type Item = i32;

    fn get(&self) -> Self::Item {
        self.value
    }
}

// Solution of question 1: ONE type implementing the generic trait TWICE
struct Both;

impl WithGeneric<i32> for Both {
    fn get(&self) -> i32 {
        1
    }
}

impl WithGeneric<String> for Both {
    fn get(&self) -> String {
        String::from("one")
    }
}

// Solution of question 3
struct Boxed<T>(T);

// T: Clone because get() takes &self and must return a T without taking it out of the box
impl<T: Clone> WithAssoc for Boxed<T> {
    type Item = T;

    fn get(&self) -> Self::Item {
        self.0.clone()
    }
}

fn unbox<T: Clone>(b: &Boxed<T>) -> T {
    b.get()
}

fn main() {
    // Using the generic trait
    let gen_container = ContainerGeneric { value: 42 };
    let val: i32 = WithGeneric::get(&gen_container);
    println!("WithGeneric: {}", val);

    // ContainerGeneric<String> is another type, with its own WithGeneric<String> implementation
    let str_container = ContainerGeneric { value: String::from("Hello") };
    let val: String = WithGeneric::get(&str_container);
    println!("WithGeneric (String): {}", val);

    // Using the associated type trait
    let assoc_container = ContainerAssoc { value: 100 };
    let val = assoc_container.get(); // Type is inferred from associated type
    println!("WithAssoc: {}", val);

    // Both implements WithGeneric twice: the annotation picks the implementation
    // let x = Both.get(); // error: type annotations needed
    let a: i32 = Both.get();
    let b: String = Both.get();
    println!("Both: {} and {}", a, b);

    // Boxed
    let boxed = Boxed(String::from("in a box"));
    println!("unbox: {}", unbox(&boxed));
}
