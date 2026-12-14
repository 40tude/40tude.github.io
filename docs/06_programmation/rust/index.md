---
layout: default
lang: en-US
title: "Rust"
parent: "Programmation"
# math: mathjax
date:               2025-03-27 13:00:00 +0000
last_modified_date: 2026-12-14 19:55:34
#last_modified_date: 2025-01-05 14:00:00 +0000
nav_order: 0
permalink: /rust/
image: docs/06_programmation/rust/assets/img00.webp
---

# Rust
{: .no_toc }

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="{{ '/docs/06_programmation/rust/assets/img00.webp' | relative_url }}"
    alt="A smiling 1970s-style developer in a flowery suit and tinted glasses points at the viewer, sitting at a vintage computer showing code and a glowing gear, surrounded by psychedelic swirls, a disco ball, a lava lamp, and floating architecture diagrams."
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Yes, you. Grab a seat, the reading path starts right here.</figcaption>
</figure>

A reading path through the Rust articles of this site, from the first install to software architecture.
{: .lead }

## How to Use This Page
{: .no_toc }

The articles are listed in the sidebar in a suggested reading order. If you are new to Rust, start at the top and move down. If you already know the basics, jump to the step that matches your level.

The path is split into steps. Each step builds on the previous ones, but nothing is set in stone: if a topic catches your eye, go for it and come back later.

## Step 0: Get Started
{: .no_toc }

Install the tools and get a working environment.

* [Rust on Windows 11, My Complete Setup Guide]({%link docs/06_programmation/rust/005_my_rust_setup_win11/my_rust_setup_win11.md%}): the toolchain, VS Code, and the settings I use every day.
* [Using Rust in Jupyter Notebooks on Windows]({%link docs/06_programmation/rust/001_rust_jupyter/rust_jupyter.md%}): a nice way to experiment with small snippets.
* [Rust, mon setup pour CodinGame]({%link docs/06_programmation/rust/010_codingame_setup/codingame_setup.md%}) (in French): practice Rust on coding puzzles.

## Step 1: Language Basics
{: .no_toc }

The core ideas that make Rust different: bindings, ownership, references, and [functions]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure).

* [Bindings in Rust: Much More Than Just Variables]({%link docs/06_programmation/rust/004_mutability/mutability_us.md%}) (4 episodes): mutability, ownership, references, and lifetimes. A French version is also [available]({%link docs/06_programmation/rust/004_mutability/mutability.md%}).
* [Rust std Docs: How to Read the Standard Library]({%link docs/06_programmation/rust/021_doc/doc_00.md%}) (7 episodes): the documentation is our best friend, provided we know how to read it. Read Episodes 00 to 03 (Part 1) now, and come back to Episodes [04]({%link docs/06_programmation/rust/021_doc/doc_04.md%}) to [06]({%link docs/06_programmation/rust/021_doc/doc_06.md%}) (Parts 2 and 3) once traits and generics feel familiar (Step 3).
* [Who Owns What in Rust Loops? (And Why It Matters)]({%link docs/06_programmation/rust/008_for_loops/for_loops.md%}) (2 episodes): ownership and borrowing applied to `for` loops.
* [Rust Dereferencing vs Destructuring — For the Kids]({%link docs/06_programmation/rust/009_dereferencing_destructuring/dereferencing_destructuring_01.md%}) (4 episodes): `*`, `&`, and patterns, explained step by step.
* [Rust and Functional Programming: A Beginner’s Top 10 Functions]({%link docs/06_programmation/rust/006_rust_fp_top_10_functions/rust_fp_top_10_functions.md%}): `map`, `filter`, `fold`, and friends.
* [Functions, Methods, Closures, Iterators, and Coroutines in Rust]({%link docs/06_programmation/rust/023_coroutine/coroutine.md%}): a short reminder with working examples.

## Step 2: Organize the Code
{: .no_toc }

As soon as a project grows beyond a single file, we need modules, crates, and an understanding of what the build does.

* [Rust Modules Without mod.rs: Build a Clean Module Tree]({%link docs/06_programmation/rust/013_no_more_mod_rs/no_more_mod_rs.md%}): from folders to crates, the modern way. Many later articles rely on it.
* [Rust to .exe: How Cargo, rustc and the Linker Build It]({%link docs/06_programmation/rust/014_build_system/from_src_to_exe.md%}) (2 episodes): what happens between `cargo build` and the `.exe`.

## Step 3: Types and Abstractions
{: .no_toc }

`Option`, `Result`, and traits are everywhere in Rust code. These three series are best read in this order.

* [Option in Rust: 15 Examples from Beginner to Advanced]({%link docs/06_programmation/rust/020_some/some_00.md%}) (3 episodes): from `if let` to combinators.
* [Rust Error Handling, Demystified]({%link docs/06_programmation/rust/016_errors/errors_00.md%}) (13 episodes): `Result`, the `?` operator, custom errors with `anyhow` and `thiserror`, then from experiments to production code. Read Episodes 00 to 05 (Part 1) now, and come back to Episodes [06]({%link docs/06_programmation/rust/016_errors/errors_06.md%}) to [12]({%link docs/06_programmation/rust/016_errors/errors_12.md%}) (Parts 2 and 3) when your own projects grow.
* [Rust Traits: Defining Character]({%link docs/06_programmation/rust/015_traits/traits_00.md%}) (10 episodes): from basic [syntax]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic) to plugins, with temperature sensors as the common thread. Read Episodes 00 and 01 (Part 1) now. Episodes [02]({%link docs/06_programmation/rust/015_traits/traits_02.md%}) to [06]({%link docs/06_programmation/rust/015_traits/traits_06.md%}) (Part 2) cover the trait patterns we meet in `std`: blanket implementations, orphan rules, newtypes, associated types. Episodes [07]({%link docs/06_programmation/rust/015_traits/traits_07.md%}) to [09]({%link docs/06_programmation/rust/015_traits/traits_09.md%}) (Part 3) build a plugin architecture with modules and `once_cell`: they rely on Step 2 and are a good bridge to Step 5.

## Step 4: Projects
{: .no_toc }

Time to put everything together in complete programs.

* [Multithreaded Mandelbrot Sets in Rust]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread.md%}) (3 episodes, in French): [threads]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#threads) and performance on a visual problem.
* [Rust Pixels Crate Tutorial: Game of Life with Winit]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_00.md%}) (5 episodes), followed by [Rust wgpu, Winit & Pixels: Pick the iGPU or dGPU]({%link docs/06_programmation/rust/017_game_of_life/gpu.md%}) (2 episodes).
* [How to Deploy Your Rust API on Heroku (The Easy Way)]({%link docs/06_programmation/rust/011_api_heroku/api_heroku.md%}), followed by [CI/CD for Rust: Automating Tests and Heroku Deployment of Your API]({%link docs/06_programmation/rust/012_api_heroku_2/api_heroku_2.md%}).
* [From Zero to Ready to Contribute: Illustrated with Microsoft Edit]({%link docs/06_programmation/rust/018_msedit/ms_edit.md%}) (2 episodes): from the first fork to the first pull request on a real project.

## Step 5: Software Architecture
{: .no_toc }

How to structure an application so that it stays easy to change. Read these in order, each one builds on the previous.

* [SOLID Principles in Rust: A Practical Guide]({%link docs/06_programmation/rust/022_solid/solid_00.md%}) (5 episodes).
* [Hexagonal Architecture in Rust: Ports and Adapters]({%link docs/06_programmation/rust/024_hexagonal/hexagonal_lite.md%}) (2 episodes).
* [Learning Modular Monolith Architecture with Rust]({%link docs/06_programmation/rust/025_modular_monolith/modular_monolith_00.md%}) (7 episodes and a bonus).
* [From Monolith to Distributed Systems in Rust: A Practical Introduction]({%link docs/06_programmation/rust/026_monolith_to_distributed/monolith_to_distributed.md%}) (6 episodes): from a single file to services behind a NATS broker.

## Step 6: Tools and AI
{: .no_toc }

Working with AI coding assistants on Rust projects.

* [Claude Code Rust Skill: Microsoft Rust Guidelines Plugin]({%link docs/06_programmation/rust/019_ms_rust/ms_rust.md%}) (2 episodes): install the ms-rust plugin so that Claude Code follows the guidelines and keep it up to date, then see how it is built and kept in sync with Microsoft's guidelines. The [History page]({%link docs/06_programmation/rust/019_ms_rust/ms_rust_history.md%}) tells how it started.
* [Spec-Driven Development with Rust and GitHub Spec Kit]({%link docs/06_programmation/rust/027_speckit/speckit.md%}): build and evolve a small Axum web app from specs.

## Practice
{: .no_toc }

* [Coding Interview Patterns in Rust]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}): my solutions to the problems of a classic coding interview book. A good playground at any level once Step 1 is done.
