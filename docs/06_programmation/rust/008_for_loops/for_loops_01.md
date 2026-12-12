---
# published: false
lang: en-US
layout: default
title: "Who Owns What in Rust Loops? (And Why It Matters) - 01"
description: "Who owns what in a Rust for loop, episode 01: vectors of complex elements, iter, iter_mut and into_iter, and the for loop as an expression."
image: docs/06_programmation/rust/008_for_loops/assets/cover.webp
parent: "Rust"
#math: mathjax
nav_order: 121
date               : 2025-06-26 17:00:00
last_modified_date : 2026-12-12 22:16:39
---

# Who Owns What in Rust Loops? (And Why It Matters)
{: .no_toc }

## This is Episode 01
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **2 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/008_for_loops/for_loops.md%}): Arrays and vectors of simple and complex types, copy, move or borrow, and why `for &s in &v` does not always work (dereferencing vs destructuring).
> * [Episode 01]({%link docs/06_programmation/rust/008_for_loops/for_loops_01.md%}) **(you are here)**: Vectors of even more complex elements, `.iter()`, `.iter_mut()` and `.into_iter()`, and the `for` loop as an expression.


<div align="center">
<img src="./assets/cover.webp" alt="Illustration of a for loop conveyor belt carrying name tags Ye, Paul Atreides and Naomi Nagata under signs Copy, Move and Reference" width="450"/>
</div>




## TL;DR
In Rust, like in [The Night's Dawn Trilogy](https://en.wikipedia.org/wiki/The_Night%27s_Dawn_Trilogy), everything revolves around possession. In [Episode 00]({%link docs/06_programmation/rust/008_for_loops/for_loops.md%}) we saw what a `for` loop does with arrays and vectors of simple and complex types: copy, move or borrow. In this episode we use even more complex elements, then we let iterators do the work: `.iter()` to read, `.iter_mut()` to modify, `.into_iter()` to consume.





## Can we "play" with a vector of even more complex elements ?

No problem, your wish is my command. But before to read further takes 2 minutes and think about what will happen...

If this is a vector... Where will it be stored? Does the vector implement the Copy trait. Can it be passed by value? Will it be given or borrowed? If the vector is borrowed to the `for` loop, what will be the type of the `for` loop variable ? Will it be a plain value or a reference to ?

OK... Copy, paste and CTRL+ENTER the code below.

```rust

fn main() {
    println!("\nTest05 :");

    const THE_NIGHT_S_DAWN: [&str; 6] = ["Joshua Calvert", "Lagrange Calvert", "Quinn Dexter", "Louise Kavanagh", "Ione Saldana", "Al Capone"];

    // A vector of (index, String) tuples
    let the_night_s_dawn: Vec<(usize, String)> = THE_NIGHT_S_DAWN.iter().enumerate().map(|(i, s)| (i, s.to_string())).collect();

    // Consumes the vector
    for (i, s) in the_night_s_dawn {
        println!("String {} is : {}", i, s);
    }
    println!();

    // The vector was consumed above; we can't reuse it.
    /*
    for (i, s) in the_night_s_dawn {
        println!("String {} is : {}", i, s);
    }
    */

    // New vector (same content)
    let the_night_s_dawn: Vec<(usize, String)> = THE_NIGHT_S_DAWN.iter().enumerate().map(|(i, s)| (i, s.to_string())).collect();

    // Using references
    for (i, s) in &the_night_s_dawn {
        // i is &usize, s is &String
        println!("String {} is : {}", *i, *s);
        println!("String {} is : {}", i, s); // Works due to deref coercion
    }
    println!();

    // This pattern would fail because it tries to move the String
    /*
    // &vec: yields &(T1, T2)
    // Pattern &(x, y): destructures &tuple, trying to move out x and y
    // But if x or y is non-Copy, this move is forbidden
    for &(i, s) in &the_night_s_dawn {
        println!("String {} is : {}", i, s);
    }
    */

    // The iterator yields references to tuples: &(usize, String)
    // Trying to destructure them with `&(i, s)` implies moving the String,
    // which is forbidden without Copy.
}
```

You should get

```
Test05 :
String 0 is : Joshua Calvert
String 1 is : Lagrange Calvert
String 2 is : Quinn Dexter
String 3 is : Louise Kavanagh
String 4 is : Ione Saldana
String 5 is : Al Capone

String 0 is : Joshua Calvert
String 0 is : Joshua Calvert
String 1 is : Lagrange Calvert
String 1 is : Lagrange Calvert
String 2 is : Quinn Dexter
String 2 is : Quinn Dexter
String 3 is : Louise Kavanagh
String 3 is : Louise Kavanagh
String 4 is : Ione Saldana
String 4 is : Ione Saldana
String 5 is : Al Capone
String 5 is : Al Capone
```

### Comments
Let's comment the code but I'm pretty sure you could do it by yourself...
* `THE_NIGHT_S_DAWN` is a constant. It is an array of 6 string slice.
* We use the constant array to create the `the_night_s_dawn` variable, a vector of tuples consisting of an integer and a String
* As usual, the first `for` loop consumes the vector
* The second, commented `for` loop would not compile
* We re-create the `the_night_s_dawn` vector
* In the third loop `i` and `s` have the type `&usize` and `&String` respectively
* We print the content of the vector leveraging deref coercion or not
* For exactly the same reasons explained in Test04 the last `for` loop would not compile











## A last experiment, just to make sure
OK. This one comes from one solution to the [Coding Interview Patterns problems]({%link docs/06_programmation/rust/007_coding_interview_patterns/13_graphs/268_longest_increasing_path.md%})

Copy, paste and CTRL+ENTER the code below.

```rust
fn main() {
    println!("\nTest06 :");

    const DIRECTIONS: [(isize, isize); 4] = [(-1, 0), (1, 0), (0, -1), (0, 1)];

    // All these loops work because the tuple elements are primitive types (isize)

    // Iteration by value (copied)
    for (dr, dc) in DIRECTIONS {
        let (r, c) = (42, 101);
        let (new_r, new_c) = (r as isize + dr, c as isize + dc);
        println!("{} - {}", new_r, new_c);
    }
    println!();

    // Iteration by reference
    for (dr, dc) in &DIRECTIONS {
        let (r, c) = (42, 101);

        let (new_r, new_c) = (r as isize + *dr, c as isize + *dc);
        println!("{} - {}", new_r, new_c);

        let (new_r, new_c) = (r as isize + dr, c as isize + dc);
        println!("{} - {}", new_r, new_c);

    }
    println!();

    // Explicit pattern matching with destructuring
    for &(dr, dc) in &DIRECTIONS {
        let (r, c) = (42, 101);
        let (new_r, new_c) = (r as isize + dr, c as isize + dc);
        println!("{} - {}", new_r, new_c);
    }
    println!();
}
```
This is the expected output :

```
Test06 :
41 - 101
43 - 101
42 - 100
42 - 102

41 - 101
41 - 101
43 - 101
43 - 101
42 - 100
42 - 100
42 - 102
42 - 102

41 - 101
43 - 101
42 - 100
42 - 102
```

### Comments

Again, before reading the explanations below, look at the code and find out the iterable. What is its type? What is the type of its elements... By now you should have enough information to understand what is possible and what is not possible.

* `DIRECTIONS` is a constant. It is an array (on the stack) of 4 tuples. The tuples contains displacement differentials along the rows and columns. Traversing the `DIRECTIONS` array and adding the content of the tuples to a cell whith the coordinates (r, c) we will visit the 4 cells (left, right, up and down) around it.
* The iterable is on the stack and it contains primitive type
* In the first loop the array is copied
* In the second loop it is borrowed and with the help of deref corecion we can [dereference]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#pointer-dereferencing) (or not) the loop variables (`dr`, `dc`)
* Since the elements are primitve we can unstructure and unreference each element `&(dr, dc)`
* `dr` and `dc` are of type `isize` directly












## What about using an iterator?

We will use the code below.

```rust

fn main() {
    println!("\nTest07 :");

    // Array or vector work
    let star_trek = ["James T. Kirk", "Spock", "Dr. Leonard H. McCoy (Bones)", "Nyota Uhura", "Montgomery Scott (Scotty)"];
    // let star_trek = vec!["James T. Kirk", "Spock", "Dr. Leonard H. McCoy (Bones)", "Nyota Uhura", "Montgomery Scott (Scotty)"];

    // .iter() yields &T
    for s in star_trek.iter() {
        // s is of type &&str (reference to a string slice)
        println!("String is : {}", s); // thanks to deref coercion
        println!("String is : {}", *s); // explicit dereferencing
    }

    println!();

    // The original vector is still available because we only borrowed it
    println!("Original vector: {:?}", star_trek);
}
```

The output should be

```
Test07 :
String is : James T. Kirk
String is : James T. Kirk
String is : Spock
String is : Spock
String is : Dr. Leonard H. McCoy (Bones)
String is : Dr. Leonard H. McCoy (Bones)
String is : Nyota Uhura
String is : Nyota Uhura
String is : Montgomery Scott (Scotty)
String is : Montgomery Scott (Scotty)

```

### Explanation
* Comment/uncoment the line you want to either use an array of a vector
* `.iter()` returns an iterator (`&T`) over the slice and the iterator yields all items from start to end
* Here the iterable contains string slices (&str) so the type of `s` is `&&str`
* We print the string slice using `*s` or `s`
* So, now, we can either write `for s in &collection` or `for s in collection.iter()`



### Why ?

Why should I use `for s in collection.iter()`? Even though `for s in &collection` and `for s in collection.iter()` are equivalent, using `.iter()` may have some advantages:

1. It makes your intent explicit, especially in generic code
1. It allows chaining with iterator adaptors like .filter() or .map()
1. It aligns visually with `.iter_mut()` and `.into_iter()`, which are required when mutating or consuming the collection












## `.iter_mut()`... What did you say?

Let's play with the code below


```rust
fn main() {
    println!("\nTest08 :");

    let mut space_1999 = vec!["John Koenig".to_string(), "Docteur Helena Russell".to_string(), "Victor Bergman".to_string(), "Alan Carter".to_string()];

    // .iter_mut() yields &mut T. It returns an iterator over a mutable references. Here &mut String
    for s in space_1999.iter_mut() {
        // s is of type &mut String
        s.push_str(" 💥"); // we can mutate the content via the mutable reference
    }

    // Print the modified vector. Both versions are strictly equivalent
    for s in space_1999.iter() {
        // s is of type &String
        println!("Updated string : {}", s);
    }
    println!();

    for s in &space_1999 {
        // s is of type &String
        println!("Updated string : {}", s);
    }
}
```

The expected output :

```
Test08 :
Updated string : John Koenig 💥
Updated string : Docteur Helena Russell 💥
Updated string : Victor Bergman 💥
Updated string : Alan Carter 💥

Updated string : John Koenig 💥
Updated string : Docteur Helena Russell 💥
Updated string : Victor Bergman 💥
Updated string : Alan Carter 💥
```


### Explanation
* We create a **mutable** iterable. Here, `space_1999` is a mutable vector of `String`
* As the name suggest, `.iter_mut()` returns an iterator (`&mut T`) that allows modifying the values of the mutable iterable
* Again, the iterator yields all items from start to end
* In the loop we modify each String by adding another string (" 💥")
* Once this is done we print the content of `space_1999` vector using 2 strictly equivalent variations : `for s in collection.iter()` and `for s in &collection`




## Is there a way to consume an iterable with an `.iter_xxx()` method ?

Copy, paste and CTRL+ENTER the code below :

```rust

fn main() {
    println!("\nTest09 :");

    let wargames = vec!["Professor Stephen Falken".to_string(), "David Lightman".to_string(), "Joshua".to_string(), "WOPR".to_string()];

    // .into_iter() yields T (moves ownership). It consumes the vector and moves ownership of each String
    for s in wargames.into_iter() {
        // s is of type String (owned)
        println!("String is : {}", s);
    }

    println!();

    // The following line would not compile:
    // println!("{:?}", wargames);
    // because the vector was moved and is no longer accessible
}
```

The output will be

```
Test09 :
String is : Professor Stephen Falken
String is : David Lightman
String is : Joshua
String is : WOPR
```

### Explanation
* We create `wargames`, a vector of `String`
* `.into_iter()` yields `T`
* I have some difficulties with the name `.into_iter()`. Mnemonic : `.into_iter()` → "into the loop, I move ownership in"
* During the loop, the iterator consumes the iterable
* At the end of the loop, the collection is no longer available
* This explains why the commented `println!` would not compile


### What would be the use case ?

OK, the previous code snippet looks somewhat artificial and you want to speak to my supervsior... Look at the code below :

```rust
fn main() {
    println!("\nTest10 (with .iter()):");

    let original = vec!["Neo", "Trinity", "Morpheus"];

    let modified: Vec<String> = original.iter()
        .map(|s| {
            let mut name = s.to_string(); // clone implicit since &str
            name.push_str(" 🦀");
            name
        })
        .collect();

    println!("Original: {:?}", original); // still available
    println!("Modified: {:?}", modified);
}

```

```
Test10 (with .iter()):
Original: ["Neo", "Trinity", "Morpheus"]
Modified: ["Neo 🦀", "Trinity 🦀", "Morpheus 🦀"]
```


Now run this code

``` rust
fn main() {
    println!("\nTest10 (with .into_iter()):");

    let original = vec!["Neo".to_string(), "Trinity".to_string(), "Morpheus".to_string()];

    let modified: Vec<String> = original.into_iter()
        .map(|mut s| {
            s.push_str(" 🦀");
            s
        })
        .collect();

    // println!("{:?}", original); // does not compile: moved
    println!("Modified: {:?}", modified);
}

```

```
Test10 (with .into_iter()):
Modified: ["Neo 🦀", "Trinity 🦀", "Morpheus 🦀"]
```

### Notes
* Use `.into_iter()` when you're done with a value and want to turn it into something else — typically with `.map(...)` and `.collect()`
* It consumes the original collection and returns owned elements (`T`), so we can move or transform them freely
* `.into_iter()` is ideal when we know the original collection won't be needed anymore. It allows us to move, transform, or mutate each element without borrowing or cloning.



### A last example with `.into_iter()`?

```rust
fn rustify_names(names: Vec<String>) -> Vec<String> {
    // `names` is moved into the function and we now fully own it
    // We use .into_iter() to consume the vector and get owned `String` values
    names
        .into_iter()
        .map(|mut name| {
            name.push_str(" 🦀");
            name
        })
        .collect()
}

fn main() {
    println!("\nTest11 :");

    let simpsons = vec![
        "Homer".to_string(),
        "Marge".to_string(),
        "Bart".to_string(),
        "Lisa".to_string(),
        "Maggie".to_string(),
    ];

    // `simpsons` is moved into the function
    let rustified = rustify_names(simpsons);

    // println!("{:?}", simpsons); // would not compile: simpsons was moved
    println!("Updated names: {:?}", rustified);
}

```

```
Test11 :
Updated names: ["Homer 🦀", "Marge 🦀", "Bart 🦀", "Lisa 🦀", "Maggie 🦀"]

```

















## Bonus point... Do you know in Rust a `for` loop is an expression ?
And not a [statement]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#statement)?

Even though we often use a `for` loops for its side effects (like printing), it’s actually an [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions) that evaluates to the unit type ().

So it’s rarely useful to store the result of a for `loop`, but we can include it in larger expressions, like this:

```rust
fn main() {
    println!("\nTest12 :");

    // The for loop in Rust is an expression that evaluates to the unit type ().
    // This means we can assign it to a variable — although it's not very useful.
    // This compiles and runs just fine.
    // The compiler might issue a warning if you don’t use it — but that’s all.

    let result = for x in [1, 2, 3] {
        println!("{x}");
    };

    // `result` hold the unit value ()
    println!("The result of the for loop is: {:?}", result);

    // However, since `for` always evaluates to (), its value is rarely useful.
    // If you want to accumulate a result, you typically do it inside a block:

    let sum = {
        let mut acc = 0;
        for x in [1, 2, 3] {
            acc += x;
        }
        acc // the value returned by the block
    };
    println!("\nThe sum : {sum}");
}
```

```
Test12 :
1
2
3
The result of the for loop is: ()

The sum : 6

```

### To keep in mind
In Rust, almost everything is an expression — including `if`, `match`, `blocks`, and loops (except `while` loops when they do not return a value with a `break`).


















## Conclusion

The examples use array and Vec. This is fine but but what have been said also apply to other data structures like HashMap, HashSet, BTreeMap...

* Iteration in Rust is powerful, but it requires clarity about ownership.
* Default to using references (`&collection`) in for loops to avoid accidentally moving data.
* Be mindful of the types: whether the collection holds primitive values (like `i32` or `&str`) or heap-allocated ones (like `String`).
* Understand what `.iter()`, `.into_iter()`, and `.iter_mut()` do, especially when working with Vec, HashMap, or arrays:
    * `.iter()` → yields shared references
    * `.into_iter()` → yields owned values (moves ownership)
    * `.iter_mut()` → yields mutable references (for in-place edits)
* If the compiler complains, read the error carefully — it usually gives you a clear hint about what's being moved or borrowed.
* In doubt, ask yourself: “What’s being passed — the value, or a reference? Am I trying to move something I only borrowed?”
* Can you explain the difference between **dereferencing vs destructuring** to your 10 years old kid or sister ?

### Webliography
* Feel free to read this page in [THE book](https://doc.rust-lang.org/book/ch19-01-all-the-places-for-patterns.html#for-loops)
* Now, [read the bible](https://doc.rust-lang.org/stable/reference/expressions/loop-expr.html#iterator-loops) you can.
* You’re welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions) on GitHub to help improve this article.
