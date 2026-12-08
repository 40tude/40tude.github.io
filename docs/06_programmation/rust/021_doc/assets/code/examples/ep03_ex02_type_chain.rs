// cargo run --example ep03_ex02_type_chain

// Episode 03, Exercise 02: Tracking Type Transformations in an Iterator Chain
//
// data       : Vec<&str>
// .iter()    : std::slice::Iter<'_, &str>, Self::Item = &&str
// .map()     : Map<Iter<'_, &str>, {closure}>, yields usize (str::len() returns usize)
// .filter()  : P: FnMut(&Self::Item) -> bool, so the closure receives &usize: *l > 3
//              Filter<Map<...>, {closure}>, still yields usize
//              filter only lends the item: it must hand it over intact to the next step
// .collect() : Vec<usize>
#[allow(unused_assignments)] // w is overwritten before being read, on purpose
fn main() {
    let data = vec!["rust", "rocks", "hard"];
    let result = data
        .iter()
        .map(|w| w.len())
        .filter(|l| *l > 3)
        .collect::<Vec<_>>();

    println!("{:?}", result); // [4, 5, 4]

    // Question 3: this version does NOT compile
    //     .map(|mut w| { w = "test"; w.len() })
    // error[E0308]: mismatched types, expected `&&str`, found `&str`
    // w is a &&str, "test" is a &str. `mut w` only makes the local variable mutable,
    // it has nothing to do with FnMut. This one compiles:
    let result = data
        .iter()
        .map(|mut w| {
            w = &"test";
            w.len()
        })
        .collect::<Vec<_>>();
    println!("{:?}", result); // [4, 4, 4]
}
