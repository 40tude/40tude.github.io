// cargo run --example ep02_ex04_filter_options

// Episode 02, Exercise 04: Autonomous Investigation (Bonus)
//
// The code of the exercise does not compile:
//
//     let filtered: Vec<i32> = data
//         .iter()
//         .filter(|x| x.is_some())
//         .collect();
//
// .iter()    yields &Option<i32>
// .filter()  fn filter<P>(self, predicate: P) -> Filter<Self, P> where P: FnMut(&Self::Item) -> bool
//            keeps or drops items, never changes their type: still &Option<i32>
// .collect() needs Vec<i32>: FromIterator<&Option<i32>>
//            but Vec only has impl<T> FromIterator<T> for Vec<T>: it is built from i32 items only
fn main() {
    let data = vec![Some(1), None, Some(3)];

    // Solution 1: filter_map with an explicit dereference
    // F: FnMut(Self::Item) -> Option<B>
    // x: &Option<i32>, *x: Option<i32> (Option<i32> is Copy), so B = i32
    let s1: Vec<i32> = data.iter().filter_map(|x| *x).collect();
    println!("filter_map(|x| *x)      : {:?}", s1);

    // Solution 2: same thing, with pattern matching in the closure
    // |&x| matches &Option<i32> and binds x: Option<i32>
    let s2: Vec<i32> = data.iter().filter_map(|&x| x).collect();
    println!("filter_map(|&x| x)      : {:?}", s2);

    // Solution 3: flatten + copied
    // flatten() requires Self::Item: IntoIterator
    // impl<'a, T> IntoIterator for &'a Option<T> { type Item = &'a T; ... }
    // so flatten() yields &i32, and copied() turns each &i32 into an i32
    let s3: Vec<i32> = data.iter().flatten().copied().collect();
    println!("iter().flatten().copied(): {:?}", s3);

    // Solution 4: into_iter + flatten
    // into_iter() on Vec<Option<i32>> yields Option<i32>
    // impl<T> IntoIterator for Option<T> { type Item = T; ... }, so flatten() yields i32
    // data is consumed: it can no longer be used afterward
    let s4: Vec<i32> = data.into_iter().flatten().collect();
    println!("into_iter().flatten()   : {:?}", s4);
}
