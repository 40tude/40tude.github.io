---
published: true
lang: en-US
layout: default
title: "Rust Build System: From Source File to Executable - 00"
description: "Rust build system, episode 00: how Cargo, rustc and the linker turn one or more source files into an .exe, with external crates, features, and build tips."
image: docs/06_programmation/rust/014_build_system/assets/img_00.webp
parent: "Rust"
#math: mathjax
nav_order: 220
date               : 2025-08-25 14:45:00
last_modified_date : 2026-12-12 22:16:39
---

# From Source File to Executable: A Gentle Walk Through the Rust Build System
{: .no_toc }

## This is Episode 00
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **2 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/014_build_system/from_src_to_exe.md%}) **(you are here)**: One binary crate. Build pipeline, module tree, external crates, features, and build tips.
> * [Episode 01]({%link docs/06_programmation/rust/014_build_system/from_src_to_exe_01.md%}): Libraries. The `.rlib` format, a lib and a bin in the same package, `use` statements, and several binaries sharing one lib.

<!-- <h2 align="center">
<span style="color:orange"><b>This post is still under construction.</b></span>
</h2> -->


## TL;DR
* For beginners, tinkerers, hobbyists, amateurs, and early-career developers...
* Explain how Cargo builds crates and how they get linked into executables or libraries
* Do not explain how to navigate the module tree to [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) a [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) or how to decide what’s visible to the outside world. Read this [post]({%link docs/06_programmation/rust/013_no_more_mod_rs/no_more_mod_rs.md%}) instead.

<div align="center">
<img src="./assets/img_00.webp" alt="Dark poster in the style of the Alien film with an old computer, titled From Source File to Executable: The Rust Build System" width="450" loading="lazy"/><br/>
<span>In space, no one can hear you scream.</span>
</div>


## Introduction
In this [post]({%link docs/06_programmation/rust/004_mutability/mutability_us.md%}) and this [one]({%link docs/06_programmation/rust/013_no_more_mod_rs/no_more_mod_rs.md%}) I had the opportunity to say few words about the Rust build system. I mean the process by which source files are compiled into object code, linked, and turned into executables or libraries. During this process, Cargo, `rustc` and the linker are working together.

Understanding how this pipeline works is more than just trivia. It helps explain why Rust feels different from languages like Python, C#, or Java, and why certain patterns in Rust make sense only when you know what happens under the hood.

So why should you care about the Rust build system? Here are three good reasons:

1. **Better error handling** – Many of Rust’s compile-time errors (ownership, lifetimes, borrowing, threading issues) come directly from how the compiler transforms your code. Knowing the steps makes the error messages less mysterious.

2. **Smaller and faster binaries** – Understanding dependency resolution, features, and linking helps you control binary size and performance. For example, choosing the right crate features can literally remove chunks of code from the final executable.

3. **Sharper debugging skills** – When something goes wrong (strange linker error, missing symbol, unexpected binary growth), having a mental model of the build process helps you diagnose and fix the problem quickly.

In the rest of this article, we’ll start simple—with just one source file—and progressively add modules, external crates, a library crate, and multiple binaries. Step by step, we’ll see how Cargo and `rustc` turn Rust code into something your processor can run.

















## Why do you say “building code"?

If you come from a Python background, you might be wondering what I mean by *building code*, or why it even matters. Before to dive in, let’s take a step back.

When you run a Python program with:

```bash
python my_app.py
```

you are not actually *executing the source code directly*. What happens instead is that the **Python interpreter** reads your code line by line, parses it, understands it, and executes it on the fly. Double check the line above. We pass the source code `my_app.py` as an [argument]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) to `python.exe`, the interpreter. In plain English we are saying : "Hey, mister Python, please open and load my source file `my_app.py` then execute the lines one by one.

This design has key advantages:

* It’s flexible and interactive — you can try out ideas quickly.
* You don’t need a special build step before running your program.

But it also comes with downsides:

* **Errors show up at runtime**. If you forgot a variable name or mismatched types, you only discover it when that line of code runs. Personally, I hate that, but I suppose it's because of my background in C/C++.
* **It’s slower**. Each line has to be parsed and interpreted before execution.

Other ecosystems have taken different approaches to balance these trade-offs. For example, in TypeScript the source code is *transpiled* into JavaScript. This allows type errors to be caught early, but at the end of the day the output is still JavaScript source code. And even though modern JavaScript engines are extremely fast, the code is still interpreted. By contrast, in **C#** or **Java**, the source code is compiled into an **intermediate language** (bytecode). The compiler verifies the code up front (so many errors are caught earlier), and at runtime a virtual machine executes this bytecode, often with just-in-time optimizations. This is much faster than pure interpretation, but the CPU still isn’t running the instructions directly.

In languages like **C** (78) and **C++** (85), the model is different again. The compiler translates the source code straight into **machine instructions** that the processor can run directly. This is not assembly language (`push rbp`) this is machine code (48 89 E5). The build step takes more time, but the payoff is speed at runtime.

This is where **Rust** (06) comes in. Like C and C++, Rust compiles down to native machine code, so execution is fast. But Rust adds something unique: **a compiler that enforces strong guarantees** about memory safety, lifetimes, and [concurrency]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#concurrency). That means many classes of bugs (dangling pointers, data races, invalid memory accesses) are caught at compile time, before your program ever runs. Of course, dividing by zero will still be an error — but with Rust you get both:

* The speed of native code,
* And the safety of a compiler that’s actively looking out for you.

This transformation — from source code into an executable file that the processor can run directly — is what we call **the build process**. And that’s exactly what we’re going to explore in the rest of this post.

PS : In Rust if you divide an int by 0, you get an error from rustc (``attempt to divide by zero``) but you got the idea : Compilers make sure the good things happen — the logical errors are on you.



















## A project with 1 file

Suppose we have a Rust project with only one `src/main.rs` file. No other files. There aren't even any modules defined in `main.rs` or any external crates such as `uuid`.

In that case the process is "straightforward":

1. **Parsing & expansion**: The compiler reads `main.rs` which is the root of the crate (binary crate here). Then the compiler expands macros, and inserts the prelude (basic std items automatically in scope).
2. **HIR/MIR/LLVM IR**: It goes through its internal stages (HIR → MIR → LLVM IR).
3. **Codegen**: Everything needed (our code + prelude symbols + whatever `std` pulls in) is lowered to machine code.
4. **Linking**: The linker is invoked with a single object file plus the standard library crates (`std`, `core`, `alloc`, etc.), which are precompiled and shipped with Rust.
5. **Output**: We get a binary on the disk (`target/debug/my_app.exe` under WIN11 for example)


<div align="center">
<img src="./assets/img_02.webp" alt="Cover of the 1986 Dragon Book, Compilers: Principles, Techniques, and Tools by Aho, Sethi and Ullman" width="450" loading="lazy"/><br/>
<span>1986...</span>
</div>


### Note - Build pipeline
When I say "straightforward" it is a lie. Here is the Rust build pipeline and its main steps and tools involved.

|Stage	                         | Quick description  |
|:-------------------------------|:-------------------|
| Lexing / Parsing 	             | The source code is tokenized then organized |
| AST Construction	             | Construction of an Abstract [Syntax]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic) Tree (AST) |
| Name Resolution	             | Resolving paths ( ``foo::bar``), variables, modules |
| Type Checking	                 | Each [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions), function, variable is strictly typed |
| Trait Resolution	             | Traits constraints are checked |
| Lifetime Analysis	             | Analysis of lifetimes ( ``'t``, etc.) for references |
| Borrow Checking	             | Ensures that there are no mutability or aliasing conflicts |
| Const Evaluation	             | ``const`` are calculated for validation |
| MIR Construction	             | Rust transforms the code into an intermediate representation optimized for analysis (the MIR) |
| MIR Optimizations	             | Rust optimizes the MIR before passing it to LLVM (low level virtual machine, see clang for example) |
| Code Generation (LLVM IR)	     | Rust generates LLVM intermediate code |
| LLVM Optimizations	         | LLVM optimizes even more |
| Machine Code	                 | The binary code is produced |

### More info about the Build pipeline

**Lexing / Parsing**

*Lexing* (lexical analysis) turns raw source code (characters) into a stream of tokens (keywords, identifiers, operators). *Parsing* then organizes these tokens into a structured form according to Rust’s grammar. This is the first step where the compiler starts to “understand” our code rather than just read text.

**AST Construction**

**AST** stands for *Abstract Syntax Tree*. It’s a tree-like representation of the source code structure (functions, blocks, expressions). The AST is easier for the compiler to analyze than raw text and becomes the foundation for later stages of analysis.

**Name Resolution**

This stage ensures that when we write `foo::bar`, the compiler knows exactly which module, function, or variable we are talking about. It walks the module tree, handles imports (`use`), and checks visibility. If something can’t be resolved, we will get errors like *cannot find function in this scope*.

**Type Checking**

Rust enforces strict typing. At this stage, the compiler verifies that each expression and variable has a consistent type and that function calls match their signatures. This is where type inference also happens: the compiler deduces types when we don’t explicitly write them (similar to what happen with `auto` in C++)

**Trait Resolution**

Traits in Rust are like contracts for behavior. Here the compiler ensures that when we call a [method]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) on a type, the required trait implementation exists. This is also where generic type constraints are enforced (`T: Display`). If a trait bound is missing, you’ll see errors about methods not being found.

**Lifetime Analysis**

Rust uses explicit lifetimes (like `'a`) to reason about how long references are valid. This stage checks that references don’t outlive the data they point to. It’s an important step for memory safety, ensuring no “dangling pointers” can exist at runtime.

**Borrow Checking**

The borrow checker enforces Rust’s rules about ownership, borrowing, and mutability. It ensures we never have two mutable references at the same time or a mutable and immutable reference to the same data. This is the core of Rust’s promise: memory safety without a garbage collector.

**Const Evaluation**

**Const evaluation** computes constant expressions at compile time. If we write `const N: usize = 1 + 2;`, the compiler will evaluate `1 + 2` before the program ever runs. It’s also used to validate that constants used in array sizes, generics, or attributes are valid and safe.

**MIR Construction**

**MIR** stands for *Mid-level Intermediate Representation*. It’s a simplified version of our program designed for easier analysis and optimization. The compiler lowers the AST into MIR to perform checks (like borrow checking) and prepare for backend code generation.

**MIR Optimizations**

Once MIR is built, Rust applies optimizations such as removing dead code, simplifying control flow, and improving memory usage. These optimizations happen before handing things over to LLVM. This keeps the final machine code leaner and often faster.

**Code Generation (LLVM IR)**

The compiler translates MIR into **LLVM IR** (*Low-Level Virtual Machine Intermediate Representation*). This is where monomorphization happens (when the compiler turns generics into specialized, monomorphic (single-type) code). Before handing code to LLVM, Rust’s codegen pass instantiates generics into monomorphic MIR, producing specialized MIR/LLVM IR for each concrete usage. LLVM IR is a portable, assembly-like language that LLVM understands. It bridges the gap between Rust’s high-level checks and actual machine code generation.

**LLVM Optimizations**

LLVM applies its powerful set of optimizations to LLVM IR: inlining functions, eliminating redundant calculations, and rearranging instructions for efficiency. Many of the performance wins in Rust programs come from this stage.

**Machine Code**

Finally, LLVM lowers the optimized IR into actual **machine code instructions** for the target architecture (x86, ARM, etc.). This produces object files, which the linker later combines into our final executable. At this point, our program is something the CPU can run directly.




### From Machine Code to Object File Format

When we say “Machine Code” in the compiler pipeline, we usually mean **raw instructions for the target CPU architecture** (x86-64, ARM, etc.). But... But the CPU can’t just “run a blob of instructions” — those instructions must be wrapped into a proper **object file format** that the operating system and linker understand.

* **On Windows (MSVC toolchain)** → object files use the **COFF** format (*Common Object File Format*).
* **On Linux** → object files use **ELF** (*Executable and Linkable Format*).
* **On macOS** → object files use **Mach-O**.

#### Who does it, and when?

* **LLVM backend (part of `rustc`)**

  * After all MIR → LLVM IR → LLVM optimizations, LLVM’s *codegen backend* runs.
  * It emits not only the machine instructions, but also the full **object file** (with symbol tables, relocation info, section headers) in the format appropriate for the target OS/ABI.
  * That’s why after a successful `cargo build`, we often find intermediate `.o` or `.obj` files in `target/` (depending on your platform).

* **The linker (system linker or `lld`)**

  * Takes these `.o`/`.obj` files and combines them into the final executable (COFF, ELF binary, Mach-O binary).
  * The linker doesn’t generate object files — it consumes them.


#### Timeline

From the previous table:

1. MIR → LLVM IR → LLVM Optimizations
2. **Machine Code** → This is *already* instructions plus the wrapping into an object file format (COFF/ELF/Mach-O). LLVM does both.
3. Then → The linker combines those object files with libraries into the final binary.


### The right way to describe what happens is:

* The **compiler (via LLVM)** produces **object files** (`.o`/`.obj`) that contain machine code in the right **container format** (COFF, ELF, Mach-O).
* The **linker** takes those object files and builds the final **executable** or **library**.









<div align="center">
<img src="./assets/img_03.webp" alt="Cover of the 2024 book Writing a C Compiler by Nora Sandler, No Starch Press, with a robot and a dragon" width="450" loading="lazy"/><br/>
<span>2024...</span>
</div>


















## A project with 2 files

What happens if the project is made of a `src/main.rs` and `src/file01.rs` ?

In fact the situation remains very similar. Indeed, when we add another file like `file01.rs` and declare it in `main.rs` with

```rust
mod file01;
```

The compiler does the following:

1. **Module tree building**:

   * `main.rs` is still the root of the crate (binary crate here).
   * The `mod file01;` declaration tells the compiler to load `file01.rs` as a child module.
   * The compiler inserts its contents into the module tree during compilation (not at link time).

2. **Name resolution**:

   * All functions, structs, etc. declared in `file01.rs` become available under the `file01` module path.
   * Since the compiler sees both files in a single **compilation unit** (one crate), it knows all the symbols.

3. **Codegen**:

   * Internally, the compiler generates a single object file for the entire crate.
   * Both `main.rs` and `file01.rs` are part of that same object file.

4. **Linking**:

   * Just like before, the linker sees *one* object file for our crate + the precompiled standard library crates.
   * Nothing extra is added because we haven’t introduced an external crate yet.

From the build system point of view, the only thing that matters is the **module tree**. Can I build a tree with all the modules, all the functions, traits, structures...? If yes, then I know who is who, who call who and I can try to compile/link the code.

It is important to understand that on one hand, as a developer, I can use many different files, libraries... Organize these files in a hierarchy of directories and sub-directories BUT... At the end of the day, the only thing that matters for the build system is the module tree. So as a developer I must understand what a module tree is and I must provide the information required by the build system so that it can create the module tree in memory. If needed read this [post]({%link docs/06_programmation/rust/013_no_more_mod_rs/no_more_mod_rs.md%}) which talks more specifically of the module tree.

Anyway, even with 2 source code files, the life is easy, we are still in the “all-in-one” world: one crate, one object file, one binary.

























## Adding an external crate

What happens when I add an external crate like `uuid` in `Cargo.toml`?

```rust
cargo add uuid --features "v4"
```

If you don't know yet, [uuid](https://crates.io/crates/uuid) is an easy to use crates which generates 128 bits unique Id (`67e55044-10b1-426f-9247-bb680e5fe0c8` is an example).

1. **Dependency resolution**

   * Cargo downloads and builds `uuid` (and its dependencies) into `target/`.
   * Each of those crates is compiled separately into its own `.rlib` (Rust static library).

2. **Crate graph**

   * Our crate now has a dependency edge to `uuid`.
   * The compiler builds the module tree for our crate, and when it sees `use uuid::...`, it knows to import from that external crate.

3. **Codegen for our crate**

* Our crate is still compiled into a single object file.
* When our code calls into `uuid`, the compiler generates a **symbol reference**, not a direct memory address.
  You can think of it like this: in the object file there is an instruction such as `call new_v4`, but at this point it’s only a placeholder.
* Why? Because during compilation the compiler does not know where the function `Uuid::new_v4` will actually live in memory. It only knows that such a function exists, and it leaves a symbolic marker for it.
* The job of resolving that marker is deferred to the linker.

4. **Linking**

* The linker takes our object file **plus** the precompiled object files (`.rlib`s) for `uuid` (and transitively `rand`, `getrandom`, etc., if needed).
* These get combined into the final executable.

You can think of this phase as follows:

* The linker looks at the unresolved symbol `new_v4` in our object file.
* It searches through `uuid.rlib` until it finds the corresponding compiled function.
* If that function itself depends on other code (e.g., random number generation), the linker pulls in those object files as well.
* Then it “glues everything together” into the final program.

At this stage the linker knows exactly how the operating system will load the program in memory. That means it can compute the final address of `Uuid::new_v4()` in the executable and replace the placeholder `call new_v4` with the correct instruction: **“call the code at memory address X.”**

We should keep in mind:
* **Compiler:** translates code and leaves symbolic calls.
* **Linker:** resolves symbols, pulls in needed code, and patches the calls with real addresses.


Conceptually, nothing “magical” changes — the module tree expands to include external crates, but after that the same process applies: all symbols are resolved, everything is lowered to object files, and the linker glues them together.


### Note - extern prelude

When we declare a dependency like `uuid` in `Cargo.toml`, Cargo/rustc automatically puts that crate into the **extern prelude**. That means:

* You can refer to items starting with the crate name (`uuid::Uuid::new_v4()`) **without writing `extern crate uuid;`** (that was needed before Rust 2018).
* The extern prelude is basically a set of crate roots that are available to us by default, once the dependency is declared (via `Cargo.toml`)
* We don’t strictly need `use uuid::Uuid;` if we are fine with fully qualified calls.

So yes — both work:

```rust
// Without `use`, fully qualified
let id = uuid::Uuid::new_v4();
```

```rust
// With `use`, shorter
use uuid::Uuid;
let id = Uuid::new_v4();
```
Most developers still prefer the `use` form because it shortens the function calls and improves readability.

















## What happens when I specify `--features "v4"` ?

In Rust, **features** in `Cargo.toml` act like switches that enable or disable optional parts of a crate. For `uuid`, if we write something like:

```toml
[dependencies]
uuid = { version = "1", features = ["v4"] }
```

We are telling Cargo: *“I only want the functionality required to generate UUID v4.”*

Here’s what happens:

1. **Dependency graph trimming**

   * Without specifying features, `uuid` might bring in extra code (e.g. parsing, formatting, v1/v3/v5 generation, maybe even `serde` if enabled).
   * By selecting only `v4`, Cargo compiles just the parts of `uuid` needed for random v4 generation, leaving the rest out.

2. **Compilation**

   * The crate is built with conditional compilation (`#[cfg(feature = "v4")]`), so only the relevant source files/functions are included.
   * This means fewer symbols, less code generated, shorter compilation time.

3. **Binary size**

   * Since Rust does whole-program optimization (especially in release builds), unused code tends to get eliminated anyway.
   * But **feature flags prevent code from ever being compiled in the first place**, which can cut down both build time and binary size.

So choosing features like `v4` is about tailoring the crate to our actual needs so we don’t carry around unnecessary baggage.









## What happens if I specify `--features "v4,v7"` but only use v4 function calls?

The final executable will not “paste in all of `uuid`.” Even if we enable `v4` and `v7`, but only call v4 APIs, the linker will only pull in the pieces that are actually referenced.

Here’s what happens under the hood:

* **`uuid` builds as an `.rlib`** (a static archive of object files). With both `v4` and `v7` features enabled, both code paths are compiled **into the archive**, but that doesn’t mean they all end up in our executable.

* **Archive extraction rule:** linkers (MSVC on Windows, GNU/LLD on Linux) scan the archive and **extract only object files that satisfy unresolved symbols**. If we never reference any `v7` symbol, the object(s) that contain only `v7` code aren’t pulled in.

* **Function-level GC:** once the needed objects are selected, **dead code elimination** kicks in:

  * MSVC: `/OPT:REF` removes unreferenced functions/data inside those objects.
  * GNU/LLD: `--gc-sections` removes unused sections (rustc compiles with function/data sections so this works well).
  * In **release** builds this is on by default, so unused items are stripped.

* **LTO (Link Time Optimization) makes it even tighter:** enabling `lto = "thin"` (or `true`) lets LLVM see across crate boundaries and DCE (Dead Code Elimination) even more aggressively. Pairing with `codegen-units = 1` can squeeze a few extra kB. (`panic = "abort"` also trims size.)

Feel free to [read this page](https://doc.rust-lang.org/cargo/reference/profiles.html#lto).

Caveats worth knowing:

* **Build time vs. binary size:** enabling `v7` still means that code **compiles** (so build time and incremental artifacts grow), but it won’t bloat the final executable if it’s unused.
* **Feature side-effects:** some features pull extra deps (e.g., `serde`, `time`, `getrandom`). If none of their symbols are referenced, their code won’t land in the executable — but we still pay compile time. Occasionally, auto trait impls or proc-macro–generated glue can cause tiny bits to stick around, but it’s usually negligible.

So selecting only `v4` is the cleanest way to keep things lean, but **having `v7` enabled without calling it won’t meaningfully bloat the final binary**—especially in a release build with the usual optimizations.








## Can you share some tips that affect the speed of build or size?

As a starting point, in `Cargo.toml` add a `[profile.release]` section with the following options  :

   * `[profile.release]` options:
     * `lto = "thin"` (great default),
     * `codegen-units = 1` (smaller, slower build),
     * `panic = "abort"` (smaller, removes unwinding),
     * `strip = "symbols"` (newer Cargo; or use platform tools).
   * Function/data sectioning enables aggressive dead-code elimination.

Read [this page](https://doc.rust-lang.org/cargo/reference/profiles.html)

Watch this video

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/q8irLfXwaFM?si=6DHQi7zkd8mhMFmn" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/q8irLfXwaFM"
    title=""
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;"></figcaption>
</figure>





## To Be Continued

We now know how a single binary crate is built: the pipeline from source file to executable, the module tree, external crates and their features, and a few knobs to speed up the build or shrink the binary.

So far, though, everything ended up in one executable. In [Episode 01]({%link docs/06_programmation/rust/014_build_system/from_src_to_exe_01.md%}) we write our own library: what a `.rlib` really is, how a package can host a library and binaries side by side, and how several binaries can share the same lib.
