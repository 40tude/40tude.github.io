// cargo run --example ep03_three_versions

// Episode 03: three equivalent ways to write the closures of our main example,
// then the same pattern with Option<String>, which is not Copy.

fn main() {
    let numbers = vec![Some(1), Some(15), Some(25), None, Some(5)];

    // .iter(): yields &Option<i32>
    // .map():  |&opt| pattern matches &Option<i32>, binds opt as Option<i32> (copy of inner value)
    //          opt.filter() receives opt: Option<i32>, returns Option<i32>
    // .filter: |&n| pattern matches &i32 (from Some variant), binds n as i32
    let filtered: Vec<Option<i32>> = numbers.iter().map(|&opt| opt.filter(|&n| n > 10)).collect();
    println!("Raw numbers: {:?}", numbers);
    println!("Filtered   : {:?}", filtered);

    //
    //
    //
    // .iter(): yields &Option<i32>
    // .map():  |opt| binds opt as &Option<i32> (reference, no pattern matching)
    //          opt.filter() receives opt: &Option<i32>, calls Option::filter() on reference
    // .filter: |&n| pattern matches &i32 (from Some variant), binds n as i32
    let filtered: Vec<Option<i32>> = numbers.iter().map(|opt| opt.filter(|&n| n > 10)).collect();
    println!("Raw numbers: {:?}", numbers);
    println!("Filtered   : {:?}", filtered);

    //
    //
    //
    // .iter(): yields &Option<i32>
    // .map():  |opt| binds opt as &Option<i32> (reference, no pattern matching)
    //          opt.filter() receives opt: &Option<i32>, calls Option::filter() on reference
    // .filter: |n| binds n as &i32 (reference, no pattern matching), requires *n to dereference
    let filtered: Vec<Option<i32>> = numbers.iter().map(|opt| opt.filter(|n| *n > 10)).collect();
    println!("Raw numbers: {:?}", numbers);
    println!("Filtered   : {:?}", filtered);

    //
    //
    //
    let my_strings = vec![
        Some("riri".to_string()),
        Some("fifi".to_string()),
        Some("loulou".to_string()),
        None,
        Some("donald".to_string()),
    ];

    // .iter(): yields &Option<String>
    // .map():  |opt| binds opt as &Option<String> (reference, no pattern matching)
    //          opt.clone() creates Option<String> (owned value, String is NOT Copy)
    //          .filter() receives Option<String>, returns Option<String>
    // .filter: |current_str| binds current_str as &String (reference from Some variant)
    //          current_str.len() auto-derefs &String to access len()
    let filtered: Vec<Option<String>> = my_strings
        .iter()
        .map(|opt| opt.clone().filter(|current_str| (*current_str).len() > 4))
        .collect();
    println!();
    println!("Raw Strings: {:?}", my_strings);
    println!("Filtered   : {:?}", filtered);
}
