// cargo run --example ep02_ex03_receivers

// Episode 02, Exercise 03: Who Takes What?
//
// .push()      fn push(&mut self, value: T)          on Vec<T>         mutable borrow, hence `let mut`
// .len()       fn len(&self) -> usize                 on Vec<T>         borrow
// .first()     fn first(&self) -> Option<&T>          on [T], via Deref borrow
// .join()      fn join<Separator>(&self, sep: Separator) -> ...  on [T], via Deref borrow
// for x in v   calls IntoIterator::into_iter(self)    consumes v
//
// The original last line, println!("{}", names.len()), fails with
// error[E0382]: borrow of moved value: `names`
fn main() {
    let mut names = vec![String::from("Marty"), String::from("Emmett")];
    names.push(String::from("Jennifer"));
    let count = names.len();
    let first = names.first();
    let joined = names.join(", ");
    println!("{count} {first:?} {joined}");

    // Fix 1: borrow the vector in the loop, it stays usable afterward
    for name in &names {
        println!("{name}");
    }
    println!("{}", names.len());

    // Fix 2: read what we need before the loop consumes the vector
    let total = names.len();
    for name in names {
        println!("{name}");
    }
    println!("{total}");
}
