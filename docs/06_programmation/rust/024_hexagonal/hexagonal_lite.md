---
published: true
lang: en-US
layout: default
title: "Hexagonal Architecture in Rust: Ports and Adapters - 00"
description: "Hexagonal architecture in Rust for beginners: ports, adapters and a domain you can test, built step by step from a practical example."
image: docs/06_programmation/rust/024_hexagonal/assets/img00.webp
parent: "Rust"
nav_order: 520
date:               2026-01-24 15:00:00
last_modified_date: 2026-12-14 01:51:58
---


# Hexagonal Architecture in Rust: A Beginner’s Guide
{: .no_toc }

Learn how to structure your Rust code with ports, adapters, and clean separation of concerns using practical examples.
{: .lead }


## This is Episode 00
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **2 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/024_hexagonal/hexagonal_lite.md%}) **(you are here)**: Ports, adapters and the `application` module, from `ex00.rs` to testing the use case without any `main()`.
> * [Episode 01]({%link docs/06_programmation/rust/024_hexagonal/hexagonal_lite_01.md%}): Fixing the trick used in `ex00.rs`, several adapters on the same port, then multiple ports and multiple adapters.





<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span>
</h2> -->




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* For beginners, tinkerers, hobbyists, amateurs, and early-career developers...
* Ports = Traits
* Adapters = Implementations
* `application` owns the use case
* `application` borrows adapters
* The caller decides which `adapter` to plug in
* `application` is **NOT** a container for `adapters`, but a consumer of `ports`.
* `application` orchestrates the **use case**, `ports` define the contracts and `adapters` plug concrete behavior into those contracts

All the [examples](https://github.com/40tude/hexagonal_lite) are on GitHub

<!-- **Note**
The [companion project](https://github.com/40tude/coroutines_and_friends) with all the examples is available on GitHub. -->

<div align="center">
<img src="./assets/img00.webp" alt="War of the Worlds style scene: giant tripod machines attacking a city under a beam of light marked Rust" width="1024" loading="lazy"/><br/>
<span>2005: When Hexagonal Architecture emerged and War of the Worlds hit theaters.</span>
</div>














<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}














<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Introduction
Just to make sure you did'nt reach this page in order to learn how to draw an hexagon on screen with Rust... Hexagonal Architecture is a way to structure an application around its **use cases** rather than its technical details. In this article, we explore how the application core acts as an orchestrator, coordinating work without owning the implementation. Don’t worry about the fancy terminology: hexagons, architecture, ports, adapters, business rules. At the end of the day, this all boils down to writing traits, implementing structs, and defining a few enums.

This said... Don't ask me why but our company wants to develop its own Orders Management System. We had a first meeting with the board: CFO, COO, CEO... They speak "business" they have their own vocabulary, rules, [invariants]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#invariant)... To tell the truth, they don't care if they receive orders via email or by owl. They don't care if orders are tracked in a database or on papyrus... They want to process orders as fast as possible, ship products in a matter of minutes and send the invoices within the same second.

If we must write an application for these guys one of the idea is to decouple the business from the external concerns like user interfaces, databases... What  "Uncle Bob's" call the "details" in the book [Clean Architecture](https://www.amazon.fr/dp/0134494164).

<div align="center">
<img src="./assets/img05.webp" alt="Cover of Clean Architecture, A Craftsman's Guide to Software Structure and Design, by Robert C. Martin" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

Do not misinterpret the word "business" above. We could be talking about "how to operate a nuclear plant" or "how to operate a cabaret"... In each case the business is different but a business remains a business.

One option could be to apply the Dependency Inversion Principle. You can read more about DIP on this [page]({%link docs/06_programmation/rust/022_solid/solid_04.md%}). However real applications are complex: they need storage, payment systems, notification services... How do we scale DIP to handle all of that?

This is the purpose of the **Hexagonal Architecture** which leverages what we already know about [SOLID]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#solid) and DIP but goes one step further.

At the heart of Hexagonal Architecture are the concepts of **Ports** and **Adapters**.
* Ports are **interfaces** that define contracts for the communications between the business and the components.
* Adapters are **implementations** of these interfaces.


**Note:**
Think of it that way: "Ciao ragazze! I'm the latest Ferrari cell phone and you know what? If you want to reload my battery, connect an external drive or a ledger, like on any car you will have to use an OBD-II port."

<div align="center">
<img src="./assets/img03.webp" alt="An OBD-II diagnostic connector under a car dashboard, a real-world example of a port" width="450" loading="lazy"/><br/>
<span>This is an OBD-II connector</span>
</div>

I know this is ridiculous... However keep in mind that, in this context, this is the phone which impose the port. As a supplier, if you want to get the "Ferrari Compatibility Label" you have no choice than to provide an OBD-II compliant connector for your wired earphones. Good luck!

As on any electronic device there are two types of Ports:
* **Output Ports:** aka driven ports (secondary). Describe the [methods]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) the business is ready to use to send "Stuff" outside. Here, "Stuff" may be a invoice, notifications... I say "ready to use" because I want to insist on the fact that this is the business, the core, which defines the means to be used. This is nothing else than DIP in action.
* **Input Ports:** aka driving ports (primary). Describe how the business is ready to receive "Stuff" from external systems. Here "Stuff" could be a messages, an order... Again, the core define the methods that external systems will have to use to trigger actions in the core. The keyword here is "will have to use". Yes, this is 4 words but the point is that this is mandatory. If you don't use the input port the business will not take your request/call into account.

Things to keep in mind:
* **Ports = Traits** (Interfaces in plain Rust)
* **Adapters = Implementations** (Rust `impl Xyz for Abc`)


**Note:**
Why DIP alone isn't sufficient? DIP is a principle, it explains what we have to do but not how to organize our architecture. For example DIP doesn't tell us where to place our abstractions (traits), nor how to organize dependencies between layers and what depends on what at the architectural level. On the other hand, the Hexagonal Architecture clearly defines what is the domain (the business logic, the center of the hexagon), what are the ports (interfaces defining how the outside world interacts with our domain) and what are the adapters (concrete implementations of ports, outside the hexagon). Keep in mind: DIP = What | Hexagon Architecture = How.


Now... The one million dollar question. Is there a way to demonstrate an Hexagonal Architecture in less than 100 lines of code?


<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Show me the code!
Get the [Rust project](https://github.com/40tude/hexagonal_lite) from the repo. The examples are in the `examples/` folder. Run the first sample with:

```powershell
cargo run --example ex00
```

Expected output:

```text
[Console] Order #1 confirmed! Total: 4999
Success! Order #1 processed.
```


I want to make sure "we learn how to walk before we try to run". So let's take some time to review the code of `ex00.rs` and understand how this works at the simplest level. Open the code. Good news, it is 85 LoC.

**Lines 1-20**

We left the meeting with the board and now, we know more about their vocabulary. So, we create a module named `domain` where we recreate the entities we heard about.

```rust
mod domain {
    use std::fmt;

    #[derive(Debug, Clone)]
    pub struct Order {
        pub id: u32,
        pub total: u32,
    }

    #[derive(Debug)]
    pub enum OrderError {
        // Failed,
    }

    impl fmt::Display for OrderError {
        fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
            write!(f, "{self:?}")
        }
    }
}
```
First we create the type `Order`. What is an `Order`? An `Order` is an `id` associated with a `total`. We may not agree but, if tomorrow morning we cross the CFO at the cafeteria, we can discuss with him using *his* vocabulary. He will not be lost and more than happy to help us. If needed we will be able to add field to the `struct` later.

Second, we create a type `OrderError`. What is an `OrderError`? It is not yet crystal clear but we know for sure that an error is only one kind of error at a time so we create an empty `enum`. Once we know more about the kind of business errors they encounter in their domain we will be able to add variants to the `enum`. At the end, we implement the `Display` trait for the `OrderError`.

**Note:**

Here, all the modules are in the same source file. In a real application each module would be in its own folder.


**Lines 22-28**

```rust
mod ports {
    use crate::domain::{Order, OrderError};

    pub trait OrderNotifier {
        fn process(&self, order: &Order) -> Result<(), OrderError>;
    }
}
```

We create a `ports` module. "Remember the Alamo" but remember that **ports = traits**. So we "just" define which methods must be available if something want to be considered as a valid `OrderNotifier`.

Note that the module `ports` depends on `domain` because the `.process()` method sends a `domain::Order` and return a `Result<(), domain::OrderError>`.



**Lines 30-45**

```rust
mod adapters {
    use crate::domain::{Order, OrderError};
    use crate::ports::OrderNotifier;

    pub struct ConsoleNotifier;

    impl OrderNotifier for ConsoleNotifier {
        fn process(&self, order: &Order) -> Result<(), OrderError> {
            println!(
                "[Console] Order #{} confirmed! Total: {}",
                order.id, order.total
            );
            Ok(())
        }
    }
}
```

We said **adapters = implementations**. In this module we define a `ConsoleNotifier`, a concrete data type. Once this is done, since we want that the objects of type `ConsoleNotifier` being used to process orders, we implement the `OrderNotifier` trait for the `ConsoleNotifier`. In our case this consist in defining what will happen when the `.process()` method will be [invoked]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke).

Note that in the module `adapters` we depend on `domain` and `ports` because we implement a trait defined in `ports` which act on objects defined in `domain` (`Order` for example)



**Lines 47-74**

For me, this is where the magic takes place.

```rust
mod application {
    use crate::domain::{Order, OrderError};
    use crate::ports::OrderNotifier;

    pub struct OrderService<N: OrderNotifier> {
        notifier: N,
        next_id: u32,
    }

    impl<N: OrderNotifier> OrderService<N> {
        pub fn new(notifier: N) -> Self {
            Self {
                notifier,
                next_id: 1,
            }
        }

        pub fn process_order(&mut self, total: u32) -> Result<Order, OrderError> {
            let order = Order {
                id: self.next_id,
                total,
            };
            self.next_id += 1;
            self.notifier.process(&order)?;
            Ok(order)
        }
    }
}
```

The code of the module `application` is important because this is where we define and implement a generic `OrderService` data type over the trait `OrderNotifier`. Realize that this means that *any* concrete type having the `OrderNotifier` trait can be used. Thanks to Rust, expressing this intent is almost natural.

So far, only the `ConsoleNotifier` data type has the trait `OrderNotifier` but, tomorrow, we can easily extend the application with a `BellNotifier` (people ring a bell when an order is received).

Once the generic `OrderService` is defined, then we write its implementation which consist of 2 methods: `new()` and `.process_order()`. The latter use the `.process()` method that any object having the `OrderNotifier` trait has.

Take some time to *read* and understand each line of the code above. At the end you must be convinced that `application` is the place where we describe the **use case**: receive an order, ring the bell, send an invoice... And we do this without knowing how this will happens. When `.ring_the_bell()` is invoked, does someone get up to go to the bell and use a hammer, or do they press a button on their desk or on their screen? I don't know, and that's not the point.

Note that in the module `application` we depend on `domain` and `ports` because we create an `OrderService` data type which depends on an `OrderNotifier` trait defined in `ports` which act on object defined in `domain` (`Order` for example)


**Lines 76-86**

```rust
fn main() {
    use adapters::ConsoleNotifier;
    use application::OrderService;

    let mut service = OrderService::new(ConsoleNotifier);

    match service.process_order(4999) {
        Ok(order) => println!("Success! Order #{} processed.", order.id),
        Err(e) => println!("Error: {e}"),
    }
}
```
Show time! All the pieces fit together. The code involved is very short. This is **NOT** the problem here. No, in fact my main concern is to make sure we all understand that above, the `application` module is **NOT** an executable. For obvious didactic reasons I keep all the modules in one source code, but, repeat after me, `application` is **NOT** an executable but should be considered more like a lib.

In this context `main()` is:
* Not part of Hexagonal Architecture
* Not part of the `application` core
* Just a delivery mechanism
* A primary adapter

Think of it as a "client", a proof that the architecture works. `main()` belongs to an adapter and does not include any business logic. From the files and folders stand point you can keep this model in mind if this helps:

```text
my_app/
├── domain/
├── application/
├── adapters/
├── ports/
├── main.rs
```

Now, having all this in mind we can *read* the code of `main()`. We create a new `OrderService` based on the data type `ConsoleNotifier` which implements the trait `OrderNotifier`. Then we [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) `.process_order()` and print the results.






**Note:**
* Naming is difficult. Order, Invoice, Notifier... I realize things should/could be better. Welcome to the club! Hopefully, intellisense (F2) is our friend.

**Note:**

From a pragmatic point of view I would suggest to:
1. Start by "fixing the vocabulary". I mean, first, work on the `domain` module and define the data types of the business you are modeling. Make sure everybody agree.
1. Then I would work on the `ports` (interface, traits)
1. Using the ports, write the **use cases** in the `application` module as you would describe, in plain English, what is going on during such or such **use case**.
1. Write the `adapters` modules and the concrete implementation.
1. Finalize the `main()` [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) adding the needed `use...` statements
1. Sleep on it
1. Review it with a colleague tomorrow morning.












<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## `ex00.rs` types organization

* Below I use `Sender` instead of `OrderNotifier`
* The arrows show the dependencies: `ports` depends on `domain`, `domain` depends on no one.

<div align="center">
<img src="./assets/img01.webp" alt="Diagram: domain defines Order and Error, ports defines the trait Sender, application and adapters depend on them, main() wires a concrete Mean" width="900" loading="lazy"/><br/>
<span>Visual Representation of our Hexagonal Architecture </span>
</div>

The graph above helps to understand why, quite often, the ports are defined in the `domain`. Doing so simplify the graph. For example, this is the organization I use in this [project](https://github.com/40tude/hexagonal_architecture).















<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## About ex01.rs
The code is the same but the domain is slightly different. I just want to make sure we understand that business/domain can be anything.

```powershell
cargo run --example ex01
```

**Expected output:**
```text
[Megaphone] 🎪 Act #1 is ON! Silliness level: 9001
🤡 Success! Clown act #1 scheduled.
```

Skim over the code because, compared to `ex00.rs` I just renamed some variables.


<div align="center">
<img src="./assets/img02.webp" alt="A red and white circus big top lit up at night among city towers" width="900" loading="lazy"/><br/>
<span>Optional comment</span>
</div>





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Testing `application`

Again, the previous `main()` function was, may be, misleading. So let's go extreme and let's remove it completely. And you know what? Let's remove also the `adapter` that `main()` was using. Remember, adapters are replaceable and owned by the caller, not by the `application`.

Ok... But what can we do next? Easy, let's write some test. Try this:

```powershell
cargo test --example ex02
```

Expected output:

```text
running 1 test
test tests::process_order_successfully ... ok

test result: ok. 1 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.00s
```

Obviously, since we removed `main()` we cannot `cargo run --example ex02` but this simple experimentation is an attempt to demonstrate some of the key ideas are of the Hexagonal Architecture:

* The `domain` and `application` do not depend on infrastructure
* The `application` is driven by `ports`, **NOT** by a runtime entry point (`main()`)
* We can exercise the system without any real `adapters` and this is really smart.

So let's keep in mind that by replacing `main()` with one focused test we prove ourselves that:
* The `application` core is usable in isolation
* Adapters are just plug-ins
* The system is testable by construction

Let's see the making of and let's open `ex02.rs`

**Lines 62-85**

The rest of the code is untouched so we can focus our attention to the test module.

```rust
#[cfg(test)]
mod tests {
    use crate::application::OrderService;
    use crate::domain::{Order, OrderError};
    use crate::ports::OrderNotifier;

    struct TestNotifier;

    impl OrderNotifier for TestNotifier {
        fn process(&self, _order: &Order) -> Result<(), OrderError> {
            Ok(())
        }
    }

    #[test]
    fn process_order_successfully() {
        let mut service = OrderService::new(TestNotifier);

        let order = service.process_order(4999).unwrap();

        assert_eq!(order.id, 1);
        assert_eq!(order.total, 4999);
    }
}
```
If you remember, in `ex00.rs`, `main()` was using a `ConsoleNotifier` which was defined and implemented in the `adapters` module (lines 30-45 of `ex00.rs`). Here, we no longer have the `adapters` module.

So, first thing first, at the top of the `tests` module we start by creating our own `TestNotifier` and we implement `OrderNotifier` for it. In other words we are creating our test adapter.

When this is done, we can write the test `process_order_successfully()` test function, where, as before in the `main()` function, we create a new `OrderService` based on the data type `TestNotifier` which implements the trait `OrderNotifier`. Then we call `.process_order()` and check the results.

By now, it should be clear that in an Hexagonal Architecture the `application` never knows whether it’s being used by a CLI, a web server, a test... The caller decides which adapter to plug in.

Finally, let's realize that tests are not special. They are just another driving adapter.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## To Be Continued

We have our first hexagon: `domain`, `ports`, `adapters` and an `application` that we can drive from a `main()` or from tests. However, to keep `ex00.rs` simple, I cheated a little. In [Episode 01]({%link docs/06_programmation/rust/024_hexagonal/hexagonal_lite_01.md%}) I confess, we fix the design, then we plug several adapters on the same port, and finally we move to multiple ports and multiple adapters.
