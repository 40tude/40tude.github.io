---
published: true
author: 40tude
lang: en-US
layout: default
title: "From Monolith to Distributed Systems in Rust: A Practical Introduction - 05"
description: "From monolith to distributed systems in Rust, episode 05: a message broker with NATS for full topology decoupling, and the conclusion of the series."
image: docs/06_programmation/rust/026_monolith_to_distributed/assets/img14.webp
twitter:
  card: summary_large_image
parent: "Rust"
nav_order: 575
date:               2026-02-11 10:00:00
last_modified_date: 2026-12-12 22:16:39
---


# From Monolith to Distributed Systems in Rust: A Practical Introduction
{: .no_toc }

From monolith to distributed systems in Rust, episode 05: a message broker with NATS for full topology decoupling, and the conclusion of the series.
{: .lead }



## This is Episode 05
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **6 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/026_monolith_to_distributed/monolith_to_distributed.md%}): Introduction, Step 00 (single-file monolith) and Step 01 (multi-file monolith).
> * [Episode 01]({%link docs/06_programmation/rust/026_monolith_to_distributed/monolith_to_distributed_01.md%}): Step 02 (workspace monolith) and Step 03 (trait-based decoupling).
> * [Episode 02]({%link docs/06_programmation/rust/026_monolith_to_distributed/monolith_to_distributed_02.md%}): Step 04 (plugin DLL) and Step 05 (runtime DLL loading).
> * [Episode 03]({%link docs/06_programmation/rust/026_monolith_to_distributed/monolith_to_distributed_03.md%}): Step 06 (multi-process via pipes).
> * [Episode 04]({%link docs/06_programmation/rust/026_monolith_to_distributed/monolith_to_distributed_04.md%}): Step 07 (distributed HTTP).
> * [Episode 05]({%link docs/06_programmation/rust/026_monolith_to_distributed/monolith_to_distributed_05.md%}) **(you are here)**: Step 08 (message broker with NATS), and the conclusion.

<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* In [Episode 04]({%link docs/06_programmation/rust/026_monolith_to_distributed/monolith_to_distributed_04.md%}) we put the services behind HTTP
* Now we route messages through a NATS broker: the app no longer needs to know where the services are
* A message broker gives us topology decoupling. Pick the simplest option that solves the actual problem

**Note**
The [companion project](https://github.com/40tude/mono_to_distributed) is available on GitHub.

<figure style="text-align: center;">
<img src="./assets/img00.webp" alt="A large sci-fi spacecraft splitting into multiple smaller ships flying in formation, connected by light beams, symbolizing the transition from a monolithic application to a distributed system" width="900" loading="lazy"/>
<figcaption>What used to be a single, self-contained system begins to separate into specialized components, still coordinated but no longer bound to the same runtime.</figcaption>
</figure>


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
## Step 08: Message Broker with NATS

<div align="center">
<img src="./assets/img12.webp" alt="Message Broker with NATS" width="900" loading="lazy"/><br/>
<span>Message Broker with NATS</span>
</div>



> **Note:** This section covers both `step08_message_broker` and `step09_message_broker2`. Step 09 is a bonus, a polished version of Step 08. We will walk through Step 08 in detail, then point out what Step 09 adds and let the code speak for itself. Improvements from Step 08 to Step 09 include:
> * **Queue group support**: services now use `queue_subscribe` instead of plain `subscribe`, so NATS load balances across multiple instances of the same service instead of fanning out to all of them (in the code look for `.queue_subscribe()` or `QUEUE_TRANSFORM`). Running multiple instances of service1 (or service2) will now load balance requests across them instead of fanning out to all instances.
> * Multiple values processed and transformed [concurrently]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#concurrency)
> * The equivalent of `Get_Version()` is back
> * Error reporting from Service1 and Service2
> * More tests in Service1 and Service2
> * Graceful shutdown (Ctrl+C handling) in Service1 and Service2


### What is a Message Broker?
{: .no_toc }

A message broker is a middleman that routes messages between producers and consumers. The sender publishes a message to a subject (a named channel). The broker then pushes that message to every subscriber currently listening on that subject. This is important: subscribers do not poll a shared queue. NATS is push based. When a message arrives, the server immediately delivers it to all connected subscribers. If three instances of service1 are subscribed to `"service.process"`, all three receive every message (fan out). If we want load balancing instead (only one instance handles each message), NATS provides queue groups, but we do not use them in Step 08.

In Step 07 (HTTP), the `app` needed to know the exact address of each service:

```
app  POST http://127.0.0.1:3001/process   -> service1
app  POST http://127.0.0.1:3002/transform -> service2
```

With a broker, the `app` sends to a subject (a named channel). It has no idea who is listening:

```
app  "service.process"   -> NATS broker -> service1
app  "service.transform" -> NATS broker -> service2
```



#### **Why does this matter?**
{: .no_toc }

| Problem | HTTP (Step 07) | Broker (Step 08) |
|---------|---------------|-----------------|
| Adding a 2nd instance of service1 | Change orchestrator code or add a load balancer | Start another service1 in a queue group and NATS load balances automatically (Step 09) |
| Service1 restarts | Orchestrator gets a connection error | Publisher retries; NATS delivers when service1 is back |
| Service moves to another machine | Update the URL in orchestrator | Nothing changes, it subscribes to the same subject |


### Key Concepts
{: .no_toc }

Before we dive into the code, let's pin down the four NATS primitives we use:

- **Subject**: a string like `"service.process"`. This is the "address" of a message. Not a URL, not an IP. Just a name. We define ours in `common/src/lib.rs`.
- **Publish**: send a message to a subject.
- **Subscribe**: listen for messages on a subject.
- **Request/Reply**: publish a message and wait for exactly one reply. NATS handles this by creating a temporary "inbox" subject behind the scenes. We look at it below.









### What Changed from Step 07
{: .no_toc }

#### **What was removed**
{: .no_toc }

No HTTP server. Services no longer run Axum. No ports, no routes, no `Router::new()`. The NATS client library handles all networking for us.

No URLs. The `app` does not know `http://127.0.0.1:3001`. It only knows the subject name `"service.process"`.

No `reqwest`. The `app` uses the `Messaging` trait (backed by `async-nats`) instead of HTTP POST.




#### **What was added**
{: .no_toc }

A NATS client (`async-nats` crate) replaces both Axum on the server side and reqwest on the client side. Both the `app` and the services use the same `async_nats::connect()` [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke).

Subject constants defined in `common/src/lib.rs`: `SUBJECT_PROCESS` and `SUBJECT_TRANSFORM`. These are the "addresses" where messages travel.

A timeout on requests. Since the broker is async, the `app` wraps each request in `tokio::time::timeout()` to avoid waiting forever if a service is down.

A `Messaging` trait in `common/src/lib.rs`. This is a transport abstraction: the `app` never touches NATS types directly. It calls `broker.request(subject, payload)` and does not care whether the broker behind it is NATS, RabbitMQ, or an in memory channel. More on this in a moment.




#### **What stayed the same**
{: .no_toc }

Business logic is identical. Input 42, multiply by 2, format as "Value-0084".

Data types (`ProcessRequest`, `ProcessResponse`, `TransformRequest`, `TransformResponse`) are unchanged from Step 07.

[Serialization]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#serialisation-object-serialization) is still JSON via `serde`. The bytes go through NATS instead of HTTP bodies, but `serde_json::to_vec` and `serde_json::from_slice` do the same job.

Unit tests are the same. No NATS server needed since they test pure business logic.



#### **Dependency graph**
{: .no_toc }

```
             common        (shared types + subject constants + Messaging trait)
         /     |      \
        /      |       \
   service1   app   service2
        \      |       /
         \     |      /
     NATS broker (external)
```

Compared to Step 07:

```
Step 07 (HTTP, point to point):

  app  HTTP POST  ->  service1 (Axum on :3001)
  app  HTTP POST  ->  service2 (Axum on :3002)

Step 08 (NATS, broker mediated):

  app  publish  ->  NATS server  <-  subscribe  service1
  app  publish  ->  NATS server  <-  subscribe  service2
```

The `app` no longer talks directly to the services. Everything goes through the broker.

#### **How request/reply works internally**
{: .no_toc }

When we call `client.request("service.process", payload)`:

1. The NATS client creates a temporary inbox subject (something like `_INBOX.abc123`)
1. It subscribes to that inbox
1. It publishes our payload to `"service.process"` with a reply-to header pointing to the inbox
1. Service1 receives the message, processes it, and publishes the response to the reply-to subject
1. The app's inbox subscription receives the response
1. `client.request()` returns it

All of this is hidden behind one line of code. We never see the inbox.











### Show Me the Code
{: .no_toc }

Download the [project](https://github.com/40tude/mono_to_distributed) and open `step08_message_broker` or read the code on GitHub within your browser.

#### **The common crate**
{: .no_toc }

The `common/Cargo.toml` depends on `serde` and `serde_json`. It has no knowledge of NATS or any broker.

In `lib.rs`, we find our four familiar structs:

```rust
#[derive(Debug, Serialize, Deserialize, Clone)]
pub struct ProcessRequest {
    pub value: i32,
    pub request_id: String,
}

#[derive(Debug, Serialize, Deserialize, Clone)]
pub struct ProcessResponse {
    pub value: i32,
    pub processed: bool,
    pub request_id: String,
}
```

`TransformRequest` and `TransformResponse` follow the same pattern. These are identical to Step 07.

What is new is the pair of subject constants and the `Messaging` trait:

```rust
pub const SUBJECT_PROCESS: &str = "service.process";
pub const SUBJECT_TRANSFORM: &str = "service.transform";

pub trait Messaging {
    fn request(
        &self,
        subject: &str,
        payload: Vec<u8>,
    ) -> impl Future<Output = Result<Vec<u8>, Box<dyn std::error::Error + Send + Sync>>> + Send;
}
```

This trait is our transport abstraction. The `app` calls `broker.request(subject, payload)` and gets back raw bytes. It does not know or care if behind the trait there is NATS, RabbitMQ, or a simple in memory channel. This is **Dependency Inversion** (DIP) applied to the messaging layer. The trait lives in `common` so both the `app` and any future adapter can depend on it without circular dependencies.

Notice the return type: `impl Future<...> + Send`. This is **Return Position Impl Trait In Traits** (RPITIT), stabilized in Rust 2024 edition. It lets us write async trait [methods]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) without the `async_trait` macro that older Rust code needed.


#### **The app (publisher)**
{: .no_toc }

The `app/Cargo.toml` depends on `common` for shared types and the `Messaging` trait, then on `async-nats` for the concrete broker connection, `bytes` for zero-copy payload handling (the `async-nats` API takes `Bytes` instead of `Vec<u8>`), `tokio` for the async runtime, and `uuid` for request IDs.

The `main()` [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) is short and linear:

```rust
#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
    println!("\n\nPhase 08: Message Broker Pipeline (NATS)\n");

    println!("[App] Connecting to {NATS_URL}...");
    let broker = NatsMessaging::connect(NATS_URL).await?;
    println!("[App] Connected to NATS broker");

    println!("\n--- Processing Distributed Pipeline ---");

    run_pipeline(&broker, 42).await?;

    println!("\nExecution complete");

    Ok(())
}
```

Connect, run the pipeline, done. All the complexity is hidden behind `NatsMessaging` and `run_pipeline`.

The `NatsMessaging` struct is the concrete NATS adapter. It is the only place in the entire `app` that knows about `async_nats`:

```rust
struct NatsMessaging {
    client: async_nats::Client,
}

impl NatsMessaging {
    async fn connect(url: &str) -> Result<Self, Box<dyn std::error::Error + Send + Sync>> {
        let client = async_nats::connect(url).await?;
        Ok(Self { client })
    }
}

impl Messaging for NatsMessaging {
    async fn request(
        &self,
        subject: &str,
        payload: Vec<u8>,
    ) -> Result<Vec<u8>, Box<dyn std::error::Error + Send + Sync>> {
        let subject = subject.to_owned();
        let reply = tokio::time::timeout(
            REQUEST_TIMEOUT,
            self.client.request(subject, Bytes::from(payload)),
        )
        .await??;
        Ok(reply.payload.to_vec())
    }
}
```

Agai, the double `??` on the `.await??` line is worth pausing on. The outer `?` unwraps the `Result` from `tokio::time::timeout`, which can fail with an `Elapsed` error if the service does not reply within 5 seconds. The inner `?` unwraps the `Result` from `self.client.request()`, which can fail if NATS is unreachable. Two layers of error, two question marks. We saw the same pattern in Step 07's concurrent version with `JoinSet`.

The `run_pipeline` function is broker agnostic. It takes `&impl Messaging`, not a concrete NATS type:

```rust
async fn run_pipeline(
    broker: &impl Messaging,
    input_value: i32,
) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
    let request_id = Uuid::new_v4().to_string();

    // Step 1: Send to Service1 via subject "service.process"
    let process_request = ProcessRequest {
        value: input_value,
        request_id: request_id.clone(),
    };
    let payload = serde_json::to_vec(&process_request)?;

    let reply = broker.request(SUBJECT_PROCESS, payload).await?;
    let result1: ProcessResponse = serde_json::from_slice(&reply)?;

    // Step 2: Send to Service2 via subject "service.transform"
    let transform_request = TransformRequest {
        value: result1.value,
        request_id: request_id.clone(),
    };
    let payload = serde_json::to_vec(&transform_request)?;

    let reply = broker.request(SUBJECT_TRANSFORM, payload).await?;
    let result2: TransformResponse = serde_json::from_slice(&reply)?;

    println!("[App] Final result: {}", result2.transformed);
    Ok(())
}
```

Compare this with Step 07's `main()`. There, we built a `reqwest::Client`, called `.post(url).json(&request).send().await?.json().await?`. Here, we serialize to bytes with `serde_json::to_vec`, call `broker.request(subject, payload).await?`, and deserialize with `serde_json::from_slice`. The structure is the same: build request, send, read response. The transport changed, the shape did not. If we ever swapped NATS for RabbitMQ, only the `NatsMessaging` struct would change. The pipeline function would not need a single edit.


#### **The services**
{: .no_toc }

Let's look at `service1`. Service2 follows the exact same pattern with `transform` instead of `process`.

The `service1/Cargo.toml` depends on `common`, `async-nats`, `bytes`, `serde`, `serde_json`, `tokio`, and `tokio-stream`. Notice that service1 does not use the `Messaging` trait. It works directly with the NATS client. That is a deliberate choice: the trait exists to insulate the `app` (the publisher) from the transport layer, because the `app` is the one that initiates communication and might need to swap brokers someday. The services are listeners; they just subscribe and reply. Wrapping them in the `Messaging` trait would add complexity for no real benefit.

The business logic is the same `process()` function we have seen since Step 01:

```rust
fn process(request: ProcessRequest) -> ProcessResponse {
    let result = request.value * 2;
    ProcessResponse {
        value: result,
        processed: true,
        request_id: request.request_id,
    }
}
```

The `main()` function connects to NATS, subscribes to the `SUBJECT_PROCESS` subject, and enters a loop:

```rust
#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let client = async_nats::connect(NATS_URL).await?;
    let mut subscription = client.subscribe(SUBJECT_PROCESS).await?;

    while let Some(message) = subscription.next().await {
        let request: ProcessRequest = serde_json::from_slice(&message.payload)?;
        let response = process(request);

        if let Some(reply_subject) = message.reply {
            let response_bytes = Bytes::from(serde_json::to_vec(&response)?);
            client.publish(reply_subject, response_bytes).await?;
        }
    }

    Ok(())
}
```

No Axum, no routes, no port binding. The service subscribes to a subject and sits in a `while let` loop. When a message arrives, it deserializes the payload, calls `process(request)`, serializes the response, and publishes it to the `reply_subject` that NATS attached to the incoming message. That reply subject is the temporary inbox we described earlier.

The `if let Some(reply_subject)` guard is there because not all NATS messages carry a reply subject. In pure pub/sub (fire and forget), there is no reply. In our case we always use request/reply, so the guard will always match, but it is good practice.

Worth noting: `subscription.next()` comes from `tokio_stream::StreamExt`. The NATS subscription implements `Stream`, so we can iterate over incoming messages using the same pattern we would use with any async iterator.








#### **Expected output**
{: .no_toc }

Before running, we need a NATS server. Check `QUICK_START.md` in the `step08_message_broker` folder for installation instructions. I can't do it for you but I promise it takes less than 30 seconds. See below :

<div align="center">
<img src="./assets/img15.webp" alt="Installing scoop and nats-server under Windows and Powershell" width="900" loading="lazy"/><br/>
<span>Installing scoop and nats-server under Windows and Powershell</span>
</div>



Once installed, we need four terminals:


```text
# Terminal 1: start NATS
nats-server

# Terminal 2
cargo run -p service1

# Terminal 3
cargo run -p service2

# Terminal 4
cargo run -p app
```

The `app` terminal shows:

```text
Phase 08: Message Broker Pipeline (NATS)

[App] Connecting to nats://127.0.0.1:4222...
[App] Connected to NATS broker

--- Processing Distributed Pipeline ---
[App] Starting request: c907abc8-bccc-47e1-9e96-e10aab766389
[App] Input value: 42

[App] Sending to "service.process"...
[App] Service1 result: value=84, processed=true

[App] Sending to "service.transform"...
[App] Service2 result: original=84, transformed=Value-0084

[App] Pipeline completed successfully!
[App] Final result: Value-0084

Execution complete
```

Service1's terminal after one run of the app:

```text
[Service1] Processing Service (NATS)
[Service1] Connecting to nats://127.0.0.1:4222...
[Service1] Connected. Subscribing to "service.process"...
[Service1] Waiting for requests...
[Service1] Processing request: c907abc8-bccc-47e1-9e96-e10aab766389
[Service1] Input value: 42
```

Service2's terminal after running the `app` twice:

```text
[Service2] Transformation Service (NATS)
[Service2] Connecting to nats://127.0.0.1:4222...
[Service2] Connected. Subscribing to "service.transform"...
[Service2] Waiting for requests...
[Service2] Transforming request: c907abc8-bccc-47e1-9e96-e10aab766389
[Service2] Input value: 84
[Service2] Transforming request: f0666650-8e5d-4fee-8f07-6460b93d406a
[Service2] Input value: 84
```

The services stay alive between runs. We can launch the `app` ten times and the services just keep accumulating requests. They are completely independent processes.

The tests work without a NATS server since they exercise pure business logic:

```text
cargo test -p service1
running 2 tests
test test::negative_value_stays_negative ... ok
test test::process_doubles_value ... ok

test result: ok. 2 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out
```


### About Step 09
{: .no_toc }

The `step09_message_broker2` folder contains a polished version of Step 08. We are not going to walk through every line here; the code is there for the taking and the patterns should feel familiar at this point. But let's highlight what changed and what to look for.

The big picture: Step 09 reuses the same concurrent approach we used in Step 07's `main_multi.bak` variant. Instead of processing a single value, the `app` fires five values through the pipeline at the same time using `tokio::task::JoinSet`. The input array is deliberately chosen to trigger edge cases:

```rust
const INPUT_VALUES: [i32; 5] = [10, 42, 5_000, 50, 1_073_741_824];
```

What happens when the integer passed to Service1 cannot be multiplied by 2? The value `1_073_741_824` is just above `i32::MAX / 2`, so `value * 2` would overflow. In Step 09, Service1 uses `checked_mul(2)` and returns an error response instead of panicking.

What happens when the number passed to Service2 has more than 4 digits? The value `5_000` doubles to `10_000`, which does not fit the `Value-XXXX` format. Service2 validates the range and returns an error response.

To carry these errors cleanly, `ProcessResponse` and `TransformResponse` gain an `error: Option<String>` field. `None` means success, `Some(message)` means a domain error occurred. The `app` checks this field after each service call and propagates the error message in its final output.

In Service1 and Service2, take a look at the main loop. Instead of a plain `while let`, Step 09 uses `tokio::select!` to race between incoming messages and a `tokio::signal::ctrl_c()` future. When we press Ctrl+C, the service prints a shutdown message and exits cleanly instead of being killed mid-request:

```text
[Service1] Initiating Shutdown...
[Service1] Server Exiting.
```

Here is the full output from the `app` in Step 09:

```text
Phase 09: Message Broker Pipeline II

[App] Connecting to nats://127.0.0.1:4222...
[App] Connected to NATS broker
[App] Service1 version: 0.1.618
[App] Service2 version: 0.2.718

--- Processing Distributed Pipeline (5 values concurrently) ---

[App] Spawning pipeline for value=10  request_id=e9456d76
[App] Spawning pipeline for value=42  request_id=5cb2b3f4
[App] Spawning pipeline for value=5000  request_id=e7a70251
[App] Spawning pipeline for value=50  request_id=411f7aa4
[App] Spawning pipeline for value=1073741824  request_id=97d9868f

[e9456d76] Service1 done: value=10 -> processed=20
[5cb2b3f4] Service1 done: value=42 -> processed=84
[e7a70251] Service1 done: value=5000 -> processed=10000
[e9456d76] Service2 done: value=20 -> transformed=Value-0020
[App] Completed: value=10 -> Value-0020  request_id=e9456d76
[411f7aa4] Service1 done: value=50 -> processed=100
[97d9868f] Service1 ERROR: overflow: 1073741824 * 2 exceeds i32 range
[5cb2b3f4] Service2 done: value=84 -> transformed=Value-0084
[App] Completed: value=1073741824 -> ERROR(service1): overflow: 1073741824 * 2 exceeds i32 range  request_id=97d9868f
[App] Completed: value=42 -> Value-0084  request_id=5cb2b3f4
[e7a70251] Service2 ERROR: value 10000 exceeds 4-digit format range [-9999..9999]
[App] Completed: value=5000 -> ERROR(service2): value 10000 exceeds 4-digit format range [-9999..9999]  request_id=e7a70251
[411f7aa4] Service2 done: value=100 -> transformed=Value-0100
[App] Completed: value=50 -> Value-0100  request_id=411f7aa4

--- Final Results (sorted by input value) ---
  10 -> Value-0020  [e9456d76]
  42 -> Value-0084  [5cb2b3f4]
  50 -> Value-0100  [411f7aa4]
  5000 -> ERROR(service2): value 10000 exceeds 4-digit format range [-9999..9999]  [e7a70251]
  1073741824 -> ERROR(service1): overflow: 1073741824 * 2 exceeds i32 range  [97d9868f]

Execution complete
```

Three values make it through. Two trigger domain errors at different stages of the pipeline. The `request_id` lets us trace each value through the noise of interleaved output.


### Why This Step Matters
{: .no_toc }

We just crossed another important threshold. With HTTP in Step 07, we gained network transparency: services could run on different machines. With a message broker, we gain something more: the services and the `app` are truly decoupled. The `app` does not need to know where services live, how many instances are running, or whether they are even online right now.

But let's be honest about where most of us stand. At our level (hobbyists, learners, early professionals), the real takeaway is not "use NATS in production tomorrow." It is this: if we start from a modular monolith and one of our components genuinely needs to become a service, protecting the `app` from transport changes via a `Messaging` trait is a solid strategy. We saw that the `run_pipeline` function in the `app` does not mention NATS at all. If we needed to swap in RabbitMQ, or even a simple in memory channel for testing, we would write a new adapter and nothing else would change.

For those who want to push further, this is essentially the beginning of a [Hexagonal Architecture]({%link docs/06_programmation/rust/024_hexagonal/hexagonal_lite.md%}). The `Messaging` trait is a Port. `NatsMessaging` is an Adapter. We are not using the formal vocabulary here, but the structure is already in place. Naming it explicitly and organizing the code around ports and adapters would be the natural next step for a larger project.










### What Rust Gives Us Here
{: .no_toc }

1. **`async-nats`.** The official NATS client for Rust. Connecting, subscribing, publishing, and request/reply all work through clean async APIs that integrate with tokio. The subscription implements `Stream`, so we consume messages with `while let Some(msg) = subscription.next().await`, the same pattern we would use with any async iterator
1. **The `Messaging` trait with RPITIT.** Rust 2024 edition lets us write `fn request(...) -> impl Future<...> + Send` directly in a trait definition. No need for the `#[async_trait]` macro that older codebases require. This gives us a clean, zero cost abstraction over the transport layer
1. **`bytes::Bytes`.** The `async-nats` API uses `Bytes` (from the `bytes` crate) for message payloads instead of `Vec<u8>`. `Bytes` is a reference counted, cheaply cloneable byte buffer. We convert from `Vec<u8>` with `Bytes::from(payload)` and back with `reply.payload.to_vec()`. In high throughput scenarios, `Bytes` avoids unnecessary copies
1. **`tokio::time::timeout`.** Wrapping a future in `timeout(duration, future).await` gives us a `Result<Result<T, E>, Elapsed>`. The double `??` pattern unwraps both layers cleanly. Without this, a missing service would hang the `app` forever
1. **`serde` everywhere.** Same story as every previous step. Our structs derive `Serialize` and `Deserialize`, and both the `app` and the services use `serde_json::to_vec` / `serde_json::from_slice` to go between structs and bytes. The serialization format is the same whether the bytes travel through HTTP, pipes, or NATS
1. **`tokio::select!` (Step 09).** In the enhanced version, services use `tokio::select!` to race between processing the next message and a `CTRL+C` signal. This gives us graceful shutdown without complex signal handling code. The macro picks whichever future completes first




### Things to Think About
{: .no_toc }

- We used NATS as our broker, but the `Messaging` trait means we could swap it out. It would be a good exercise to try Redis Streams, RabbitMQ, or even a simple `tokio::sync::mpsc` channel as an alternative adapter. How much code changes?
- The `Messaging` trait is already a port in hexagonal architecture terms, and `NatsMessaging` is already an adapter. We are one rename away from making that vocabulary explicit. For a larger project, organizing code around ports and adapters would make the boundaries even clearer
- NATS and Kafka both call themselves "messaging systems" but they serve different use cases. NATS is lightweight, low latency, and ephemeral by default (messages are not stored). Kafka is built for durable, ordered event streams. Understanding when to pick one over the other is worth the research
- Right now, `nats://127.0.0.1:4222` is a hardcoded constant in both the `app` and the services. In a real project, we would read it from an environment variable or a `.env` file. How would we share that configuration across services? A shared config file? A `.env` in the workspace root?
- NATS supports JetStream for persistent messaging (messages survive broker restarts, consumers can replay history). Check the `QUICK_START.md` in the step folder for pointers. If our use case requires durability guarantees, JetStream is the NATS answer to Kafka style persistence
- NATS also supports more patterns than we used here. We only used request/reply (one message, one answer). Pub/sub (fan out to multiple consumers) and queue groups (load balancing across multiple instances of the same service) have no equivalent in plain HTTP and are worth exploring


### When to Move On
{: .no_toc }

This is the last architectural step. The bonus `step09_message_broker2` folder refines the implementation (concurrent processing, error reporting, graceful shutdown, queue groups for load balancing), but it does not introduce a new architecture. The broker pattern is the ceiling of this series.

If we want to push the NATS integration further, queue groups are a natural next move. In Step 08, all subscribers receive every message (fan out). With queue groups, NATS load balances across multiple instances of the same service: start three copies of service1, and each request goes to exactly one of them. Step 09 already uses `queue_subscribe` for this. Beyond that, NATS JetStream adds message persistence, replay, and exactly once delivery for use cases where messages must survive broker restarts.

But before chasing more features, it is worth stepping back and looking at the full journey. That is what the conclusion is for.



### Summary
{: .no_toc }

We replaced HTTP with a NATS message broker. The services dropped Axum and switched to subscribing on NATS subjects (`"service.process"`, `"service.transform"`). The `app` dropped `reqwest` and sends messages through a `Messaging` trait backed by `NatsMessaging`, the only component that knows about the concrete broker. The `common` crate now hosts both the shared data types and the `Messaging` trait, acting as the contract between the `app` and the transport layer. The business logic is unchanged (42 in, "Value-0084" out). We gained full decoupling from service topology: the `app` does not know where services live, how many instances exist, or what broker runs underneath. The tradeoff is an external dependency (NATS server) and the operational overhead of managing a broker. Step 09 extends the pattern with concurrent processing of multiple values, domain error reporting via `Option<String>` fields, and graceful `CTRL+C` shutdown using `tokio::select!`.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

<div align="center">
<img src="./assets/img14.webp" alt="From single file monolith to fully distributed in 8 steps" width="900" loading="lazy"/><br/>
<span>From single file monolith to fully distributed in 8 steps</span>
</div>



We traveled from a single file monolith to a message broker architecture in nine steps. Same input, same output, every single time. The business logic never changed. What changed is how we organize, build, and deploy the code around it.

Let's take one last look at what each level gave us:

| Level | What We Gained | What It Cost |
|-------|---------------|-------------|
| Single file (00) | It works | Everything in one place, hard to navigate |
| Multiple files (01) | Readability, per module tests | Still one crate, one compilation unit |
| Workspace (02) | Independent builds, tests, versions | More files, more `Cargo.toml` to manage |
| Traits (03) | Decoupling, dependency inversion | An extra crate, slightly more abstraction |
| DLL generation (04) | Artifacts ready for external consumers | Unused by the app itself |
| Runtime DLL loading (05) | True binary decoupling, plugin system | `unsafe` everywhere, ABI fragility |
| Separate processes (06) | Crash isolation, independent deployment | Serialization overhead, plumbing code |
| HTTP (07) | Network transparency, concurrent handling | Network dependency, service lifecycle management |
| Message broker (08) | Full topology decoupling, scalability | External infrastructure (NATS server) |

The honest truth is that most of us (amateur, tinkerers, hobbyists, young developers) will not need a message broker for our day to day Rust projects. A well structured modular monolith (Step 02) with trait based decoupling (Step 03) covers the vast majority of real world use cases. And that is perfectly fine. Shipping a monolith that works is infinitely better than shipping a distributed system that sort of works.

The value of walking through all nine steps is not that we should use all nine. It is that we now understand the tradeoffs at each level. Modules give us organization. Workspaces give us build boundaries. Traits give us decoupling. Processes give us isolation. HTTP gives us network transparency. A broker gives us full decoupling from service topology. Each one solves a real problem, and each one introduces new complexity.

The right architecture for any given project is the simplest one that solves the actual problem. If a monolith works, ship the monolith. If one component genuinely needs to scale independently or run on a different machine, we know exactly which steps to take and what tradeoffs come with each one. No premature refactoring, no cargo culting microservices. Just the right tool for the job, chosen with full awareness of the alternatives.

One thing we did not do in this series is handle errors properly. That was a deliberate choice to keep the code focused on architecture. In a real project, each of these steps would benefit from proper error types, recovery strategies, retries, and observability. That is a whole other journey, and it is worth taking once the architecture is settled.

If there is one takeaway from this article, it is this: **start simple, measure, and only add complexity when the problem demands it**. We proved that we can evolve a Rust project from a single file to a distributed system without ever throwing everything away and starting over. That incremental path is always available. There is no rush to take it.













<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliography
* [Learning Modular Monolith Architecture with Rust]({%link docs/06_programmation/rust/025_modular_monolith/modular_monolith_00.md%})
* [Hexagonal Architecture in Rust:]({%link docs/06_programmation/rust/024_hexagonal/hexagonal_lite.md%}) A Beginner’s Guide
* [SOLID principles in Rust:]({%link docs/06_programmation/rust/022_solid/solid_00.md%}) A Practical Guide
* Read [Clean Architecture](https://amzn.eu/d/069Sfh5P)
* [NATS](https://docs.nats.io/)
* (beginners) Would you like to check your knowledge with some [flashcards](https://rust-deck-befcc06ba7fa.herokuapp.com/practice)? Works fine on cell phones. It is hosted for free on Heroku and may be slow to startup.
* You’re welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions) on GitHub to help improve this article.