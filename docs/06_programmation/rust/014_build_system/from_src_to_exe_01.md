---
published: true
lang: en-US
layout: default
title: "Rust Build System: From Source File to Executable - 01"
description: "Rust build system, episode 01: .rlib static libraries, a lib and a bin in the same package, use statements, and several binaries sharing one lib."
image: docs/06_programmation/rust/014_build_system/assets/img_00.webp
parent: "Rust"
#math: mathjax
nav_order: 221
date               : 2025-08-25 14:45:00
last_modified_date : 2026-12-12 22:16:39
---

# From Source File to Executable: A Gentle Walk Through the Rust Build System
{: .no_toc }

## This is Episode 01
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **2 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/014_build_system/from_src_to_exe.md%}): One binary crate. Build pipeline, module tree, external crates, features, and build tips.
> * [Episode 01]({%link docs/06_programmation/rust/014_build_system/from_src_to_exe_01.md%}) **(you are here)**: Libraries. The `.rlib` format, a lib and a bin in the same package, `use` statements, and several binaries sharing one lib.



## TL;DR
* For beginners, tinkerers, hobbyists, amateurs, and early-career developers...
* Explain what a Rust static library (`.rlib`) is and how it differs from a classic `.lib`/`.a`
* Show how a package can host a library crate and one or more binary crates, and how the binaries use the lib
* Do not explain how to navigate the module tree to [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) a [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) or how to decide what’s visible to the outside world. Read this [post]({%link docs/06_programmation/rust/013_no_more_mod_rs/no_more_mod_rs.md%}) instead.


<div align="center">
<img src="./assets/img_00.webp" alt="Dark poster in the style of the Alien film with an old computer, titled From Source File to Executable: The Rust Build System" width="450" loading="lazy"/><br/>
<span>In space, no one can hear you scream.</span>
</div>



## Introduction
In [Episode 00]({%link docs/06_programmation/rust/014_build_system/from_src_to_exe.md%}) we followed Cargo, `rustc` and the linker from a single source file to an executable. Then we added a second file, an external crate, and played with its features. In every case, the result was one binary crate.

In this episode we write our own library. We start with what a `.rlib` is, then we build a static lib project, say a few words about the `use` statements, and finally we see how one package can host a library and several binaries that share it.





## What is a Rust static lib (`.rlib`) ?

* **Rust-specific static library.** It’s an archive (like `ar`) that contains:

  * Compiled object code for the crate,
  * **Rust metadata** (types, generics, crate graph info). This is where `.rlib` files differ from "classic" `.lib` files
  * References to any native libs it needs.
* **Purpose:** linking **from Rust to Rust**. `rustc` understands the metadata to do name resolution, monomorphization decisions, and (optionally) LTO across crates. Let's keep in mind that generics are instantiated where used; code may be duplicated across crates without LTO. **LTO/ThinLTO** can de-duplicate and inline across crate boundaries.

* **Not a stable ABI.** ABI stands form Application Binary Interface. It’s not meant for C/C++ or other languages to consume directly. Just to be clear : from C/C++ you cannot link with `.rlink` files.




### How is `.rlib` different from a classic static lib (`.a`/`.lib`)?

* **`.a` / `.lib` (MSVC)** are *pure* archives of object files. No Rust metadata. Any toolchain linker can use them.
* **`.rlib`** adds Rust metadata and layout conventions that only `rustc` understands.
* **Interoperability:**

  * If we need a static library that **C can link to**, let's build a **`staticlib`** crate type, which outputs a platform native static archive (`.a` on Unix, `.lib` on Windows) with a **C ABI**.
  * If you’re staying within Rust crates, use the default **`lib` → `.rlib`**.




### Do DLLs/SOs exist in Rust?

Yes—two flavors of dynamic libraries:

1. **`dylib`** (Rust-dynamic):

   * Output: `.so` (Linux), `.dylib` (macOS), `.dll`+import lib (Windows).
   * **Rust-to-Rust** dynamic linking (includes Rust metadata).
   * Rare in typical apps because Rust’s crate ABI is not stable across compiler versions; useful for special cases (e.g., `prefer-dynamic`, tools, or plugin systems compiled with the same toolchain).
   * With `-C prefer-dynamic` we may save few bytes in our final executable, but a runtime dependency. We must be sure the DLLs is available on the target machine.


2. **`cdylib`** (C-ABI dynamic):

   * Output: `.so` / `.dylib` / `.dll` intended for **non-Rust consumers**.
   * **No Rust metadata**; exports a stable **C ABI** surface we define (e.g., `#[no_mangle] extern "C" fn ...`).
   * This is what we choose to provide a plugin or shared lib to C/C++/Python/… via FFI.
   * Again we save few bytes in the executable, win some flexibility in the maintenance but we must be sure the dll is available on the target machine

### Note - Which crate-type should I use?

* **Rust library used by other Rust crates:** `lib` → **`.rlib`** (default).
* **Static library for C/C++ consumers:** `staticlib` → **`.a`/`.lib`**.
* **Dynamic library for C/C++/Python/etc.:** `cdylib` → **`.so`/`.dylib`/`.dll`**.
* **Dynamic library for other Rust crates:** `dylib` (niche; same toolchain/versions).

### Notes

* **Binary size & dead code:** whether linking `.rlib` or native archives, release builds use function/section GC; unused symbols don’t land in the final binary.
* **LTO/ThinLTO:** works across `.rlib`s and can significantly reduce size + improve inlining (`[profile.release] lto = "thin"`).
* **Standard library:** typically linked statically from `.rlib`s; we can opt for dynamic std with `-C prefer-dynamic` (platform/toolchain dependent).
* **On Windows:** “static lib” files are `.lib`; dynamic libraries are `.dll` with a companion import `.lib` for link-time resolution.

























## A static lib project

We now have a single `src/lib.rs`  file at the root of the project. So it's a library crate. There are other files in sub-directories and modules. Provided that the module tree is correctly constructed, we compile and link, and at the end we have a `.rlib` file. Right ?

Yes, that’s correct. With a `lib.rs` at the root (no `main.rs`), we have a **library crate**. As long as our module tree is valid (all `mod` declarations resolve, paths line up, features/`cfg`s are satisfied), the flow is:

1. **Compile the whole crate** (all modules/files) into object code.
2. **Emit a Rust static library**: by default Cargo/rustc outputs an **`.rlib`** for the crate type `lib`.

A few clarifications that help mental models:

* **No final executable** is produced here—just the `.rlib`. The real “final” link step happens later when some *binary crate* (or another crate) depends on the library and the linker combines our `.rlib` with others.
* The `.rlib` contains:
  * Object code for our definitions,
  * Rust metadata (for downstream Rust crates to understand items, generics, etc.).
* **`pub` vs private** only affects what *other crates* can use; it doesn’t change whether the code compiles into our `.rlib` (dead-code elimination affects binaries at final link, not the fact that items exist in the library archive).
* If we ever need a different output (e.g., `staticlib`, `cdylib`, `dylib`), we would set `crate-type` in `Cargo.toml`. Otherwise, default `lib` → `.rlib`.
















## Can you say few words about the `use` statements ?

In the previous case (building a library crate), all the files involved can use the statement `use crate::...` to simplify the code. Since we are compiling a library crate, starting a `use` line with `crate::` is correct because it refers to the crate currently being built (the library crate). Is that right?

Oui! When you’re inside a **library crate** (i.e., `lib.rs` + its modules), we can write:

```rust
use crate::some_module::some_item;
```

Because:

* `crate` is a special keyword that always refers to **the current crate being compiled** (here, our library crate).
* This works from **any file that is part of the module tree** of that crate (`lib.rs`, submodules, nested modules…).
* It’s the same idea as starting with the crate name from the *outside*, but while you’re inside the crate being built, we use the `crate` keyword.

So yes — `use crate::...` is the canonical way to reference items from *within* the crate you’re currently compiling.

**This may help:**

* **Inside our lib’s own code**, we write `use crate::...`.
* **Outside consumers** (another crate that depends on our lib, a client...) we write `use the_lib::...`.
* Read this [post]({%link docs/06_programmation/rust/013_no_more_mod_rs/no_more_mod_rs.md%})

















## What happens when `/src/lib.rs` and `src/main.rs` are at the root of the project ?

I don't know. What do *you* think ? Take your time... And, by the way, think twice about the `use` statements in the `main.rs` file... I wait for you...

I will create an application (`.exe` under WIN11 for example) with `main.rs` but even if I can compile the code I will not be able to link the code until the library is built. Indeed the application [invokes]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) some of the functions which are defined in the library (`my_addition()`, `my_division()`...).

My belief is that the project is then a library crate that contains a binary crate. When we do `cargo build`, we start by building the lib, and everything happens as in the previous section (see "Simple case - `src/lib.rs` only"). Then the build system creates the binary crate, which needs the lib it just build.

Additionally in the `main.rs` file, I can't write `use crate...` because `crate` refers to the lib, not the bin. I have to specify the crate name that is in `cargo.toml`. Either it has the same name as the library crate by default, or we have to specify something else in `cargo.toml`. Is that right?

You're thinking like the build system and becoming an expert! When we have **both** `lib.rs` and `main.rs` in the same package here is what happens:

1. **Cargo builds two crates**:

   * A **library crate** → produces an `.rlib` (from `lib.rs`).
   * A **binary crate** → produces an `.exe` (from `main.rs`).
     They’re built from the same package, but they’re separate **compilation units**.

2. **Build order**:

   * Cargo compiles the library first.
   * Then the binary is compiled and linked **against that library crate** (as if it were an external dependency).

3. **Inside `lib.rs` and its modules**:

   * We use `crate::...` for internal navigation, because we are inside the library crate there.

4. **Inside `main.rs`**:

   * `crate::...` would refer to the **binary crate’s module tree** (which is basically just `main.rs` itself).
   * To bring in items from the **library crate**, we use its crate name (by default, the package name from `Cargo.toml`, unless overridden with `name = "..."` in `[lib]`).

   Example: if `Cargo.toml` has

   ```toml
   [package]
   name = "mylib"
   ```

   then in `main.rs`:

   ```rust
   use mylib::some_module::some_function;
   ```

   Keep in mind:
   * `crate::...` = “current crate I’m compiling right now.”
   * In the **lib crate**, that’s the library
   * In the **bin crate**, that’s the binary itself

5. **Each crate gets its own module tree**:
   * When Cargo builds the **library crate**, `rustc` constructs the module tree rooted at `lib.rs` (plus its `mod` files). That tree is compiled and emitted as `my_lib.rlib` with metadata.

   * When Cargo builds the **binary crate** (from `main.rs` or `src/bin/*.rs`), `rustc` constructs a **separate** module tree for that binary. This tree includes modules declared in `main.rs` (and any files under its `mod`s).

  * The trees are not merged. From the binary’s point of view, the library is an **external crate**. You access it via its crate name (e.g., `use my_lib::foo::bar;`). Inside the library, you navigate with `crate::...`; inside the binary, `crate::...` points to the binary’s own (usually tiny) tree.


### Compilation units for tests/benches/examples
The situation is similar for files under `tests/` (integration tests), `benches/`, and `examples/`. Each compile as **separate crates** that depend on our lib. This is why integration tests can access only our public API.




















## What if, in the same package, I need 2 clients of the same lib ?

<!-- Here’s how it works when we have **one library crate plus multiple binaries** under `src/bin/`. -->

### How Cargo discovers and builds them?

* **Library crate**: `src/lib.rs` → produces an `.rlib` (Rust static lib with metadata).

* **Multiple binaries**:

  * Each file `src/bin/foo.rs` is its **own binary crate** named `foo`.
  * Or a folder form: `src/bin/foo/main.rs` (lets us add extra modules under `src/bin/foo/`).

* **`cargo build`** (no filters) will:

  1. compile the **lib** first,
  2. then compile **each bin** independently,
  3. and **link** each bin against the lib and all other deps.
     We can build just one with `cargo build --bin foo` (and run with `cargo run --bin foo`).


<div align="center">
<img src="./assets/img_01.webp" alt="Build pipeline diagram: project files become one lib and two bin module trees, each compiled then linked with the preludes into main.exe and extra.exe" width="900" loading="lazy"/>
</div>

Cargo first compiles the library crate (`lib.rs`) into a Rust static library (`.rlib`). Then each binary crate (`main.rs`, `bin/extra.rs`) is compiled into object files (`.obj`). Finally, the linker combines those objects with the library and external crates to produce independent executables (`main.exe`, `extra.exe`).




### How the bins use our lib?

* Inside **`src/lib.rs`** and its modules, use paths like `use crate::...`.
* Inside **any bin** (`src/main.rs` or `src/bin/foo.rs`), we import the lib by **its crate name**:

  ```rust
  // If our [lib] name is "mylib" (defaults to package name with '-' → '_')
  use mylib::some_module::some_fn;
  ```

  The bin and lib are separate crates; the bin depends on the lib **implicitly** (no extra `[dependencies]` entry needed in `Cargo.toml`).

#### File layout example

```
my_pkg/
├─ Cargo.toml
└─ src/
   ├─ lib.rs              # library crate
   ├─ main.rs             # (optional) default binary
   └─ bin/
      ├─ cli_a.rs         # binary "cli_a"
      └─ cli_b/
         └─ main.rs       # binary "cli_b" with its own module tree
```




### Linking & artifacts

* The lib builds once into an **`.rlib`** (per profile: debug/release).
* Each bin is compiled and **linked separately** into its own executable:

  * Windows: `target/debug/cli_a.exe`, `cli_b.exe`
  * Linux/macOS: `target/debug/cli_a`, `cli_b`
* Linkers only pull in **referenced** object code; unused functions get removed (section GC), especially in **release** builds.




### Features and multiple bins

Remember, we already talked about features with uuid and the V4  and V7 features.

* **Features are additive.** If any target (bin / test / example / bench) in the **same build invocation** needs a feature on a dependency, that feature becomes **enabled for that dependency for the whole build plan**.
* Cargo builds a **single dependency graph** for the entire set of things you’re building at once. That graph has **one instance** of each dependency version, and its enabled features are the **union** of all requested features.

* Cargo’s **feature unification** means: if we build **both** `cli_a` and `cli_b` in a single `cargo build`, the dependency graph is resolved once and **features are the union** required by all built targets.
* If we want a bin to exist **only when a feature is enabled**, use `required-features` in `Cargo.toml`:

**Concrete example**:

```toml
[package]
name = "app"
version = "0.1.0"
edition = "2024"

[dependencies]
uuid = { version = "1.18.0", default-features = false, features = [] }

[[bin]]
name = "cli_a"
path = "src/bin/cli_a.rs"
required-features = ["feat-a"]

[[bin]]
name = "cli_b"
path = "src/bin/cli_b.rs"
required-features = ["feat-b"]

[features]
feat-a = ["uuid/v4"]  # cli_a wants v4
feat-b = ["uuid/v7"]  # cli_b wants v7
```

**Case A – build both at once**

```bash
cargo build --features "feat-a feat-b"
# or simply: cargo build   # if both bins have no required-features gate
```

* Dependency graph is resolved **once**.
* `uuid` is built with **features = { v4, v7 }\`** (the union).
* Result:

  * `cli_a` links against `uuid` built with v4+v7.
  * `cli_b` links against the same `uuid` (v4+v7).
* **Binary size/runtime:** only the referenced code is linked in (section GC), but you still **compile** the parts for both v4 and v7.

**Case B – build one bin at a time**

```bash
cargo build --bin cli_a --features "feat-a"
# Later:
cargo build --bin cli_b --features "feat-b"
```

* Each command creates its own build plan.
* First build: `uuid` with **v4 only**.
* Second build: `uuid` with **v7 only** (stored in a different target cache “slot” because the feature set differs).
* This can **reduce compile time per build** and keep each binary’s dependency feature set minimal for that invocation.

**Why I should care ?**

* **Compile time:** building many targets at once can enable extra features you didn’t expect, increasing compilation work.
* **Binary size concerns:** even though the final link strips unused code, enabling more features may still pull in more transitive deps and increase compile time.
* **Reproducibility:** if a bin should only exist with certain features, guard it with `required-features` so `cargo build` won’t silently unify more than intended.


**Naming nuances**
* The **lib crate name** defaults to `[package].name` with hyphens replaced by underscores (we can override with `[lib] name = "..."`).
* Binaries are named from their file/folder under `src/bin` (or via `[[bin]] name = "..."`).

**This look complicated. Any advise?**

* Want strict control per binary? **Build them separately** (separate `cargo build` commands with the exact `--features` you want).
* Want to ensure a bin never builds unless its feature is on? Use `required-features` in `[[bin]]`.
* Need minimal deps for a single shipping binary? Run `cargo build --release --bin the_one --no-default-features --features "exact-set"`.

**One more nuance (workspaces)**

* Feature unification happens **within a single build plan**.

* In a workspace, each member is its own crate graph root; features unify **per dependency graph**, not globally across the whole workspace—but `cargo build` may still unify for the set of targets being built together. Subtle behavior; worth a deep dive if we split clients into separate packages.





## Conclusion

Across the two episodes, we walked from a single `main.rs` to a package with a library and several binaries. Here is what I would keep in mind:

* The build system only cares about the **module tree** and the **crate graph**, not about how we organize directories.
* Each crate is a **compilation unit**. Libraries are compiled once into a `.rlib` (object code + Rust metadata), then linked into every binary that uses them.
* **Features** are unified within a single build plan. Building binaries separately, or using `required-features`, keeps each binary's dependency set minimal.
* The linker only keeps what is reachable, and a few `[profile.release]` options go a long way to shrink the final executable.

Next time Cargo or the linker complains, we have a mental model to read the error message instead of just staring at it.





















<!-- ## Any other topics I should have heard about before we leave?

1. **`build.rs` (build scripts) and native linking**

   * A `build.rs` can probe the system, generate code, or emit `cargo:rustc-link-lib=...`/`cargo:rustc-link-search=...` lines to link native libs.
   * Important when binding to C libraries or controlling link search paths.

2. **Crate types & outputs beyond defaults**

   * We mentioned `.rlib`, `staticlib`, `cdylib`, `dylib`, but also:

     * **`rmeta`**: metadata-only artifact sometimes used by incremental builds.
     * Multiple crate types at once via `[lib] crate-type = ["rlib","cdylib"]`.

3. **`std` vs `no_std`**

    * We can target embedded/`no_std`; then we link only `core`/`alloc`, and often provide our own entry point/allocator. Linker scripts and target specs matter here.

4. **Toolchains and linkers on Windows**

    * **MSVC** vs **GNU** toolchain differ in linker flags, `.lib` vs `.a`, and how import libraries for DLLs work. Behavior is similar conceptually but flags differ (`/OPT:REF` vs `--gc-sections`, etc.).

5. **Symbol visibility & inlining**

    * `#[inline]` and `#[inline(always)]` affect codegen boundaries; visibility and LTO determine if cross-crate inlining happens.
    * `#[no_mangle] extern "C"` defines stable symbol names for FFI.

6. **Procedural macros & codegen effects**

    * Proc-macros compile as special crates, then expand into our crate before codegen. They can impact what gets compiled/linked even if the surface API looks small.

7. **Deterministic/reproducible builds**

    * Cargo/rustc aim for reproducibility, but environment, target, linker, and `build.rs` side effects can influence binary differences.

 -->
