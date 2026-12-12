---
published: true
lang: en-US
layout: default
title: "Hexagonal Architecture in Rust: A Beginner’s Guide - 01"
description: "Hexagonal architecture in Rust, episode 01: application borrows adapters, several adapters on one port, then multiple ports and multiple adapters."
image: docs/06_programmation/rust/024_hexagonal/assets/img00.webp
parent: "Rust"
nav_order: 521
date:               2026-01-24 15:00:00
last_modified_date: 2026-12-12 22:16:39
---


# Hexagonal Architecture in Rust: A Beginner’s Guide
{: .no_toc }

Hexagonal architecture in Rust, episode 01: application borrows adapters, several adapters on one port, then multiple ports and multiple adapters.
{: .lead }



## This is Episode 01
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **2 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/024_hexagonal/hexagonal_lite.md%}): Ports, adapters and the `application` module, from `ex00.rs` to testing the use case without any `main()`.
> * [Episode 01]({%link docs/06_programmation/rust/024_hexagonal/hexagonal_lite_01.md%}) **(you are here)**: Fixing the trick used in `ex00.rs`, several adapters on the same port, then multiple ports and multiple adapters.

<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* In [Episode 00]({%link docs/06_programmation/rust/024_hexagonal/hexagonal_lite.md%}) we built a first hexagon (`domain`, `ports`, `adapters`, `application`) and drove it from tests
* Now we fix the trick used in `ex00.rs`: `application` borrows adapters instead of owning them
* Then we plug several adapters on the same port, take a break to internalize the shape, and move to multiple ports and adapters

All the [examples](https://github.com/40tude/hexagonal_lite) are on GitHub

<div align="center">
<img src="./assets/img00.webp" alt="War of the Worlds style scene: giant tripod machines attacking a city under a beam of light marked Rust" width="1024" loading="lazy"/><br/>
<span>2005: When Hexagonal Architecture emerged and War of the Worlds hit theaters.</span>
</div>


## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## I'm a liar

In order to keep `ex00.rs` as simple as possible I used a trick and I'm not very proud of. So let's look at it in detail because, as you know... The evil is in the details.

<div align="center">
<img src="./assets/img07.webp" alt="Poster of the film Liar Liar with Jim Carrey, arms wide open, under the words Trust me" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

To make a long story short, in `ex00.rs` the module `application` was owning a `Notifier`. Open `ex00.rs`, search the `application` module. We have:

```rust
pub struct OrderService<N: OrderNotifier> {
    notifier: N,
    next_id: u32,
}
```
This is **NOT** wrong. This a choice of design with some advantages:
* Simple to understand
* No lifetimes
* No references
* Works perfectly if:
    * there is only one adapter
    * the adapter has no observable state
    * we never need to access the adapter again (because it is given)

For a first contact with Hexagonal Architecture ideas, it was totally fine. However, this becomes a problem as soon as we want to experiment with more advanced, but typical, Hexagonal scenarios:
* Multiples adapters on the same port
* An adapter with internal state
* Observing what an adapter did
* Reusing the same adapter instance elsewhere

With the original design, the adapter is hidden inside the `application`, the outside world cannot see it and accessing it would require:
* exposing internal fields (bad)
* or even worse, adding getters just for adapters
* or redesigning later anyway

So now that we understand the basic implementation (`ex00.rs`) let's slightly refine the initial design without changing the behavior. No worries, we will go one step at a time.

**Step 1:**
Most important change. In the `application` module, we start with:

```rust
pub struct OrderService<N: OrderNotifier> {
    notifier: N,
    next_id: u32,
}
```
and we end with:

```rust
pub struct OrderService<'a, N: OrderNotifier> {
    notifier: &'a N,
    next_id: u32,
}
```
Now the application has a reference to the `Notifier` (more accurately, it has a reference to a variable which possess the trait `OrderNotifier`)

The lifetime specifier `'a` is mandatory. It’s a nudge for the compiler and a promise from us that the referenced notifier will live at least as long as the `OrderService` that uses it.

Then the implementation has to be modified. We go from:

```rust
impl<N: OrderNotifier> OrderService<N> {
    pub fn new(notifier: N) -> Self {
        Self {
            notifier,
            next_id: 1,
        }
    }
    // Same as before
}
```

To

```rust
impl<'a, N: OrderNotifier> OrderService<'a, N> {
    pub fn new(notifier: &'a N) -> Self {
        Self {
            notifier,
            next_id: 1,
        }
    }
    // Same as before
}
```
The last change occurs in `main()` where we transition from:

```rust
fn main() {
    // Same as before
    let mut service = OrderService::new(ConsoleNotifier);
    // Same as before
}
```
To

```rust
fn main() {
    // Same as before
    let notifier = ConsoleNotifier;
    let mut service = OrderService::new(&notifier);
    // Same as before
}
```
Do you see the reference used as an [argument]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters)?. Cool, but does this work?

```powershell
cargo run --example ex03
```

Expected output:

```text
[Console] Order #1 confirmed! Total: 4999
Success! Order #1 processed.
```

Let's keep in mind that the `application` is **NOT** a container for adapters. It is a consumer of `ports`.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## More than one adapters on the same port

In a typical hexagonal architecture
1. it is OK to have more than one adapter to the same port.
1. adding a new adapter to an existing port does not require any changes to the `domain`, `ports`, or `application` modules.

In VSCode if you compare `ex03.rs` and `ex04.rs` you should realize that:
* the `domain` module remains untouched
* `ports` is not modified
* `application` is not modified either

You should see something like this:

<div align="center">
<img src="./assets/img04.webp" alt="VS Code diff of ex04.rs and ex03.rs: two adapters on the same port, a RefCell import added on the left" width="900" loading="lazy"/><br/>
<span><code>domain</code>, <code>ports</code> and <code>application</code> modules remain untouched when adding a new adapter.</span>
</div>

Obviously we must add a new adapter in the `adapters` module. This is done by adding `use std::cell::RefCell;` at the top of the module plus the lines below:

```rust
    pub struct InMemoryNotifier {
        messages: RefCell<Vec<String>>,
    }

    impl InMemoryNotifier {
        pub fn new() -> Self {
            Self {
                messages: RefCell::new(Vec::new()),
            }
        }

        pub fn messages(&self) -> Vec<String> {
            self.messages.borrow().clone()
        }
    }

    impl OrderNotifier for InMemoryNotifier {
        fn process(&self, order: &Order) -> Result<(), OrderError> {
            self.messages.borrow_mut().push(format!(
                "Order #{} stored, total = {}",
                order.id, order.total
            ));
            Ok(())
        }
    }
```

The second and last modification occurs in the `main()` [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure). We first bring the brand new `InMemoryNotifier` into the local scope and then we use it as shown below:

```rust
let memory_notifier = InMemoryNotifier::new();
let mut memory_service = OrderService::new(&memory_notifier);
memory_service.process_order(42).unwrap();

for message in memory_notifier.messages() {
    println!("[Memory] {message}");
}
```

That's all. But does it works? Let's test how the 2 adapters work on the same port.

```powershell
cargo run --example ex04
```

Expected output:

```text
[Console] Order #1 confirmed! Total: 4999
[Memory] Order #1 stored, total = 42
```










<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Tea Time! Let's take a break

<div align="center">
<img src="./assets/img08.webp" alt="Rage comic of a programmer staring at a screen: It doesn't work... why? then It works... why?" width="225" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

Let's step back for a while in order to internalize the shape of the Hexagonal Architecture, forget the details and avoid to be distracted by the behaviors. At this point I want to make sure we remember that:
* `domain` contains the entities of the business
* **ports = traits**, they are stable contracts
* **adapters = implementation**, they are placeholders
* `application` borrows adapters
* tests show how the system is driven

Now let's *read* the "template" below:

```rust
mod domain {
    #[derive(Debug, Clone, PartialEq)]
    pub struct Stuff {
        pub value: u32,
    }

    #[derive(Debug)]
    pub enum StuffError {}
}

mod ports {
    use crate::domain::{Stuff, StuffError};

    pub trait StuffHandler {
        fn handle(&self, stuff: &Stuff) -> Result<(), StuffError>;
    }
}

mod adapters {
    use crate::domain::{Stuff, StuffError};
    use crate::ports::StuffHandler;

    pub struct MyAdapter;

    impl StuffHandler for MyAdapter {
        fn handle(&self, _stuff: &Stuff) -> Result<(), StuffError> {
            todo!("Adapter implementation goes here");
        }
    }
}

mod application {
    use crate::domain::{Stuff, StuffError};
    use crate::ports::StuffHandler;

    pub struct StuffService<'a, H: StuffHandler> {
        handler: &'a H,
    }

    impl<'a, H: StuffHandler> StuffService<'a, H> {
        pub fn new(handler: &'a H) -> Self {
            Self { handler }
        }

        pub fn process(&self, value: u32) -> Result<Stuff, StuffError> {
            let stuff = Stuff { value };
            self.handler.handle(&stuff)?;
            Ok(stuff)
        }
    }
}

#[cfg(test)]
mod tests {
    use crate::application::StuffService;
    use crate::domain::{Stuff, StuffError};
    use crate::ports::StuffHandler;

    struct TestHandler;

    impl StuffHandler for TestHandler {
        fn handle(&self, _stuff: &Stuff) -> Result<(), StuffError> {
            Ok(())
        }
    }

    #[test]
    fn process_stuff_successfully() {
        let service = StuffService::new(&TestHandler);

        let stuff = service.process(42).unwrap();

        assert_eq!(stuff.value, 42);
    }
}
```

Does this code tells you a story? Do you hear it? For me, again, the key is in the `application` module when we define (then implement) a generic `StuffService` data type over the trait `StuffHandle`.


```rust
pub struct StuffService<'a, H: StuffHandler> {
    handler: &'a H,
}
```
The template could be shorter without the test module but I hate code fragment that doesn't work. Here you can use the template. You can either copy and past it in [Rust Playground](https://play.rust-lang.org/) or try this:

```powershell
cargo test --example ex05
```

Expected output:

```text
running 1 test
test tests::process_stuff_successfully ... ok

test result: ok. 1 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.00s
```















<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Multiple ports, multiple adapters

Now everything should be in place in our brain. We can accelerate and study a case where we have multiple ports and multiple adapters. But first, let's make sure it works:


```powershell
cargo run --example ex06
```

Expected output:

```text
[InMemory] Saving order #1
[Console] Order #1 confirmed! Total: 4999
Success! Order #1 processed.

Retrieving order #1...
[InMemory] Finding order #1
Found: Order #1, total: 4999
```

Open `ex06.rs` and if you want to compare the changes with one of the previous examples, select `ex03.rs`. The `domain` module remains the same but the `ports` module now hosts a new port, the trait `OrderRepository`:

```rust
pub trait OrderRepository {
    fn save(&mut self, order: &Order) -> Result<(), OrderError>;
    fn find(&self, id: u32) -> Result<Option<Order>, OrderError>;
}
```

In the `adapters` module we define a new concrete adapter named `InMemoryOrderRepository`. Once this is done we implement the trait `OrderRepository` on it.

```rust
pub struct InMemoryOrderRepository {
    orders: HashMap<u32, Order>,
}

impl InMemoryOrderRepository {
    pub fn new() -> Self {
        Self {
            orders: HashMap::new(),
        }
    }
}

impl OrderRepository for InMemoryOrderRepository {
    fn save(&mut self, order: &Order) -> Result<(), OrderError> {
        println!("[InMemory] Saving order #{}", order.id);
        self.orders.insert(order.id, order.clone());
        Ok(())
    }

    fn find(&self, id: u32) -> Result<Option<Order>, OrderError> {
        println!("[InMemory] Finding order #{id}");
        Ok(self.orders.get(&id).cloned())
    }
}
```


In the `application` module things become interesting. Indeed we define a generic `OrderService` that depends on two ports, `OrderRepository` and `OrderNotifier`.

```rust
pub struct OrderService<'a, R: OrderRepository, N: OrderNotifier> {
    repository: &'a mut R,
    notifier: &'a N,
    next_id: u32,
}
```

Then we define a new version of the `process_order` **use case** which:
* creates an `Order`
* saves it through the `repository` port
* notifies through the `notifier` port

```rust
pub fn process_order(&mut self, total: u32) -> Result<Order, OrderError> {
    let order = Order {
        id: self.next_id,
        total,
    };
    self.next_id += 1;

    self.repository.save(&order)?;
    self.notifier.process(&order)?;

    Ok(order)
}
```
It is important to realize that the `application` does **NOT** know:
* how the order is saved. See the line `self.repository.save(&order)?;`
* how the notification is sent. See `self.notifier.process(&order)?;`

However we can say that the `application`:
* owns the **use case**
* orchestrates the workflow

The `application`:
* [calls]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) the **repository port** to persist data
* calls the **notifier port** to emit a side effect

The `application`:
* never touches adapters
* never imports infrastructure code

I know I'm being a pain. I will stop here... At the end, in the `main()` function things become concrete with the lines below:

```rust
let mut repo = InMemoryOrderRepository::new();
let notifier = ConsoleNotifier;

let mut service = OrderService::new(&mut repo, &notifier);
```
Pay attention, both arguments are references but `&mut repo` is a mutable reference because... No, you don't win a million but yes, `repo` will be modified.


If we step back, we should be able to see that:
* `OrderService` defines **what must happen**
* `ports` define **what the application needs**
* `adapters` define **how it actually happens**
* `main()` decides **which adapters are used**

In other words, the `application` orchestrates the **use case**, `ports` define the contracts and `adapters` plug concrete behavior into those contracts.


May be, one key to understand Hexagonal Architecture, as well as the behavior of the preceding sample code, is to consider the `application` as an orchestrator. It drives the execution of a **use case** by coordinating its steps, issuing requests for actions without implementing them directly. **The knowledge and technical know-how needed to fulfill those requests exist outside the application boundary**, which is exactly what the hexagonal model is meant to illustrate.

The distinction is not between layers or milestones, no, the distinction is between **inside** and **outside**. The hexagon provides an image with 6 ports where more than one adapter can be plugged.

<div align="center">
<img src="./assets/img09.webp" alt="Hexagonal architecture diagram: domain at the center, use cases in the application, ports on the hexagon sides and adapters outside" width="900" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>






























<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Optional: `ex07.rs` code review

Does it works?
```powershell
cargo run --example ex07
```

Expected output:
```text
--- In-memory configuration ---

  [MockPayment] Charging $179.98
  [InMemory] Saving order OrderId(1)
  [Console] Order OrderId(1) confirmed, total $179.98

  Success! Order OrderId(1) placed.


--- External services configuration ---

  [Stripe] Charging $179.98
  [Postgres] INSERT order OrderId(1)
  [SendGrid] Sending confirmation for order OrderId(1)

  Success! Order OrderId(1) placed.

  [Postgres] SELECT order OrderId(1)
  Retrieved: 2 items, total $179.98
```

Now open `examples/ex07.rs`. You have all the tools to understand what is going on. Feel free to read the comments, rename variable, traits... Break everything and make it work again.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliography
* The [original paper](https://alistair.cockburn.us/hexagonal-architecture) from 2025.
* A set of 5 blog posts about [SOLID with Rust]({%link docs/06_programmation/rust/022_solid/solid_00.md%})
    * Full of examples
    * The last one focus on the  [Dependency Inversion Principle]({%link docs/06_programmation/rust/022_solid/solid_04.md%})
* The [companion repo](https://github.com/40tude/hexagonal_lite) of this post is on GitHub
* This [project](https://github.com/40tude/hexagonal_architecture) demonstrates an Hexagonal Architecture where all components are in individual crates (Modular Monolith)
* (beginners) Would you like to check your knowledge with some [flashcards](https://rust-deck-befcc06ba7fa.herokuapp.com/practice)? Works fine on cell phones. It is hosted for free on Heroku and may be slow to startup.
* Read [Pragmatic programmer](https://amzn.eu/d/05VM572a). It cannot hurt.
* You’re welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions) on GitHub to help improve this article.

