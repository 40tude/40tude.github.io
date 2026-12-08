// cargo run --example ep02_ex02_map_collect

// Episode 02, Exercise 02: Complex Signatures with Where Clauses
//
// fn map<B, F>(self, f: F) -> Map<Self, F>
// where
//     Self: Sized,
//     F: FnMut(Self::Item) -> B,
//
// words      : Vec<&str>
// .iter()    : std::slice::Iter<'_, &str>, Self::Item = &&str
// .map()     : the closure receives w: &&str and returns w.len(): usize, so B = usize
//              (method calls dereference w automatically)
//              returns Map<Iter<'_, &str>, {closure}>
// .collect() : returns a B where B: FromIterator<Self::Item>
//              B is chosen by the caller: the annotation Vec<usize> on lengths does it
fn main() {
    let words = vec!["rust", "is", "awesome"];
    let lengths: Vec<usize> = words.iter().map(|w| w.len()).collect();
    println!("{:?}", lengths);
}
