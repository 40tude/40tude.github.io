// cargo run --example ep03_ex03_heavy_data

// Episode 03, Exercise 03: Clone or Borrow? Filtering Heavy Data
//
// Option::as_ref(&self) -> Option<&T>            : &Option<T> -> Option<&T>, no ownership taken
// Option::map_or(self, default, f) -> U          : default if None, f(value) otherwise
//
// Watch the output: the second way does NOT give the same result.
// Option::filter() replaces by None, Iterator::filter() removes the item.

#[derive(Debug, Clone)]
#[allow(dead_code)]
struct HeavyData {
    name: String,
    value: i32,
}

fn main() {
    let heavy_data = [
        Some(HeavyData { name: "Alice".to_string(), value: 10 }),
        Some(HeavyData { name: "Bob".to_string(), value: 50 }),
        None,
        Some(HeavyData { name: "Charlie".to_string(), value: 100 }),
        Some(HeavyData { name: "Diana".to_string(), value: 30 }),
    ];

    // INEFFICIENT: clones all structures just to filter
    // .iter()        : yields &Option<HeavyData>
    // opt.clone()    : Option<HeavyData> (clones EVERY structure, String included)
    // Option::filter : Option<HeavyData>, None if value <= 42
    let filtered_cloned: Vec<Option<HeavyData>> = heavy_data
        .iter()
        .map(|opt| opt.clone().filter(|data| data.value > 42))
        .collect();
    println!("Inefficient (clone all): {:?}", filtered_cloned);

    // EFFICIENT: filter first with references, clone only what passes
    // .iter()          : yields &Option<HeavyData>
    // Iterator::filter : closure receives &&Option<HeavyData>, as_ref() gives Option<&HeavyData>
    //                    REMOVES the items that fail the test (None included)
    // .map()           : clones only the items that passed
    let filtered_smart: Vec<Option<HeavyData>> = heavy_data
        .iter()
        .filter(|opt| opt.as_ref().map_or(false, |data| data.value > 42))
        .map(|opt| opt.clone())
        .collect();
    println!("Efficient (filter first): {:?}", filtered_smart);

    // Same thing, more readable
    let filtered_smart_2: Vec<Option<HeavyData>> = heavy_data
        .iter()
        .filter(|opt| opt.as_ref().is_some_and(|data| data.value > 42))
        .cloned()
        .collect();
    println!("Efficient (is_some_and) : {:?}", filtered_smart_2);

    // ZERO-CLONE: work with references only
    // as_ref()       : Option<&HeavyData>
    // Option::filter : Option<&HeavyData>
    let filtered_refs: Vec<Option<&HeavyData>> = heavy_data
        .iter()
        .map(|opt| opt.as_ref().filter(|data| data.value > 42))
        .collect();
    println!("Zero-clone (references): {:?}", filtered_refs);
}
