---
published: true
lang: en-US
layout: default
title: "Building Conway’s Game of Life in Rust with Pixels and Winit - 02"
description: "Conway's Game of Life in Rust, episode 02: modularization and tests, pattern files, async error management, CLI arguments, GPU selection, logging."
image: docs/06_programmation/rust/017_game_of_life/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 422
date               : 2025-10-29 07:00:00
last_modified_date : 2026-12-12 22:16:39
---



# Building Conway’s Game of Life in Rust with Pixels and Winit
{: .no_toc }

Conway's Game of Life in Rust, episode 02: modularization and tests, pattern files, async error management, CLI arguments, GPU selection, logging.
{: .lead }



## This is Episode 02
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **5 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_00.md%}): Introduction, Step 00 and Step 00 II. A first window with Winit and Pixels, from scratch.
> * [Episode 01]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_01.md%}): Steps 01 to 06. Event loop (winit 0.29 and 0.30), keystrokes, resizing the universe, fewer redraws at startup, first living pattern.
> * [Episode 02]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_02.md%}) **(you are here)**: Steps 07 to 13. Modularization and tests, pattern files, asynchronous error management, CLI arguments, GPU selection, logging.
> * [Episode 03]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_03.md%}): Steps 14 to 18. Logging to files, more tests, invariants, performance measurements, a window icon.
> * [Episode 04]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_04.md%}): Steps 19 and 20. Zoom, panning, random pattern loading, and the conclusion.


## TL;DR
{: .no_toc }

* In [Episode 01]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_01.md%}) we got the event loop, keystrokes, resizing and a first living pattern
* Now we modularize the code, test it, load pattern files, manage errors, parse CLI [arguments]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters), select a GPU and add logging
* The Rust workspace is on [GitHub](https://github.com/40tude/rust_game_of_life)

<div align="center">
<img src="./assets/img00.webp" alt="A glowing human silhouette standing on a dark grid of lit blue cells with one orange glow, evoking the Game of Life" width="900" loading="lazy"/><br/>
<span>Game of Life in Rust using Winit and Pixels crates.</span>
</div>


## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 07 and Step 08 : Modularization + Testing in `gol/utils.rs` + Open Pattern File

Try this:

* `cargo run -p step_07`
* `cargo test -p step_08`
* `cargo run -p step_08`
* `cargo test -p step_08`

Below you can see how, between step 06 and 08 the project organization has evolved.

<div align="center">
<img src="./assets/img21.webp" alt="Explorer tree of packages 06, 07 and 08 showing the split into gol, app, config, error and lib modules" width="225" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

If opening the different files in the `07` and `08` directories you do not understand 110% of what you read... No worry. Take a break then read this [post]({%link docs/06_programmation/rust/013_no_more_mod_rs/no_more_mod_rs.md%}) which is dedicated to the "modern" way of modularizing projects.

If you enter `cargo test -p step_08` you should the results below

<div align="center">
<img src="./assets/img22.webp" alt="cargo test -p step_08: the gol::utils::tests::test_glider test passes" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

The goal here isn't to be exhaustive, but to add features step by step. Testing is a key milestone—if I can test one module, I should be able to replicate that process for the others. That's the idea here.

### Comments
{: .no_toc }

In order to select a pattern we need to display a dialog box. We need to add the crate `rfd` (Rust File Dialog?) in our project.

```toml
[package]
name = "step_08"
version = "0.1.0"
edition = "2024"

[dependencies]
pixels = "0.15"
rfd = "0.15.4"
winit = { version = "0.30", features = ["rwh_06"] }
```


* Nothing sexy here. It is just source code reorganization. At the end `main.rs()` is only few lines of code

```rust
use step_08::{Result, app::state::App};
use winit::event_loop::{ControlFlow, EventLoop};

fn main() -> Result<()> {
    let event_loop = EventLoop::new()?;
    event_loop.set_control_flow(ControlFlow::Poll);

    let mut app = App::try_new()?;
    event_loop.run_app(&mut app)?;

    Ok(())
}
```

* `src/gol/utils.rs` now includes some tests.
* While the code is running, if you press `o`, you can load a new pattern. See `src/app/event.rs`

```rust
if matches!(logical_key.as_ref(), Key::Character(s) if s.eq_ignore_ascii_case("o"))
    && let Some(path) = FileDialog::new().add_filter("RLE files", &["rle"]).set_directory("rle/").pick_file()
{
    println!("File selected: {:?}", path);
    // TODO call read_rle(&path) ...
    let _ = self.load_pattern(&path);
}
```


<div align="center">
<img src="./assets/img23.webp" alt="Windows open file dialog listing RLE pattern files of the rle folder, backrake3.rle selected" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


<div align="center">
<img src="./assets/img24.webp" alt="Step_08 Modularization++ and Load pattern window running a symmetric loaded pattern" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

The workspace comes with a small set of patterns. If you want more, visit [this page](https://conwaylife.com/wiki/Main_Page) and put the new patterns in the rle/ directory.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 09 : Better Asynchronous Error Management

Try this:

* `cargo run -p step_09`


### Comments
{: .no_toc }

While reading patterns file for example, errors can happen and this is why we added testing. You can search for the code fragment below at the end of `src/gol/utils/read_rle()`

```rust
if data_lines.is_empty() {
    return Err("No RLE data found in file.".into());
}
```
OK, but rather than printing the message in the console would'nt it be better to notice the end user in the window for few seconds. This is where `render::draw_error_overlay()` can help. It displays an overlay for few second on the window content.

```rust
pub fn draw_error_overlay(pixels: &mut Pixels, error_message: &str, buffer_width: u32, buffer_height: u32) {
    let frame = pixels.frame_mut();

    // Draw a semi-transparent red bar at the top (20 pixels height)
    let bar_height = 20.min(buffer_height);

    for y in 0..bar_height {
        for x in 0..buffer_width {
            let pixel_idx = ((y * buffer_width + x) * 4) as usize;

            // Semi-transparent red background
            frame[pixel_idx] = 0xCC; // R
            frame[pixel_idx + 1] = 0x33; // G
            frame[pixel_idx + 2] = 0x33; // B
            frame[pixel_idx + 3] = 0xDD; // A (semi-transparent)
        }
    }

    // For text rendering we need a font rendering library like `fontdue`
    // For now, we just show a colored bar.
}
```

`render::draw_error_overlay()` is [called]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) once the board have been redrawn. See `WindowEvent::RedrawRequested` in `events.rs`.

```rust
WindowEvent::RedrawRequested => {
    // Update the board
    life::step_life(&self.board_current, &mut self.board_next, self.board_width, self.board_height);
    std::mem::swap(&mut self.board_current, &mut self.board_next);

    // Draw the current board
    if let Some(pixels) = &mut self.pixels {
        render::draw_board(pixels, &self.board_current, self.board_width, self.board_height);

        // Draw error overlay if there's an error
        if let Some(error_msg) = &self.last_error {
            render::draw_error_overlay(pixels, error_msg, self.board_width, self.board_height);
        }
    }
}
```

It will not be a big surprise but the `App` structure has been extended once again. It now includes the error message (`last_error`) to display (if any, this is an `Option<T>`) and for how long it should be on screen (`error_display_until`)

```rust
pub struct App {
    pub window: Option<&'static Window>,
    pub pixels: Option<Pixels<'static>>,
    pub last_frame: Instant,
    pub board_width: u32,
    pub board_height: u32,
    pub board_current: Vec<bool>, // current grid of cells
    pub board_next: Vec<bool>,    // next grid of cells
    pub full_screen: bool,
    pub pending_resize: Option<(u32, u32)>,
    pub surface_w: u32, // size
    pub surface_h: u32,
    pub last_error: Option<String>,           // Error message to display
    pub error_display_until: Option<Instant>, // When to clear the error
}
```

Cool... Let see how we could pass a filename containing a pattern as an argument to the application
















<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 10 : Handling CLI Arguments

Try this:

* `cargo run -p step_10 -- -p rle/spaceships`
* `cargo run -p step_10 -- --pattern rle/spaceships`
* `cargo run -p step_10 -- --pattern do_not_exist`
* `cargo run -p step_10 -- -p do_not_exist`
* `cargo run -p step_10 -- -help`
* `cargo run -p step_10 -- --version`

<div align="center">
<img src="./assets/img25.webp" alt="Step_10 window, an rle file passed as argument: three small spaceships on black" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


### Comments
{: .no_toc }

Oh by the way... The project now have a `README.md`. Yeah! Calm down... In fact, in this context, the `README.md` are mainly places where I store notes, ideas, TODO, copy and pasts console outputs... Do not expect to much from them.

The easiest way to manage arguments is to use CLAP and to do so we need to extend `Cargo.toml`.

```toml
[package]
name = "step_10"
version = "0.1.0"
edition = "2024"

[dependencies]
clap = "4.5.48"
pixels = "0.15"
rfd = "0.15.4"
winit = { version = "0.30", features = ["rwh_06"] }
```

In `main()` I call `handle_parameters()` and I take advantage of the fact that `match` is an [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions) (not a [statement]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#statement)) so that `pattern_path` is updated.



```rust
fn main() -> Result<()> {
    // Handle parameters and exit gracefully on error
    let pattern_path = match handle_parameters() {
        Ok(p) => {
            // println!("Using pattern file: {}", p.display());
            p
        }
        Err(_) => std::process::exit(1),
    };

    let event_loop = EventLoop::new()?;
    ...

```

Next comes `handle_parameters()`. Here I'm only interested in "playing" with the patterns so only the `p/pattern` argument is supported. The `is_valid_file_path()` helps to confirms that the path is a file that we can open.

```rust

// Handle CLI parameters and return parsed values if valid
fn handle_parameters() -> Result<PathBuf> {
    let cli = Command::new("step_10")
        .version("0.1.0")
        .author("Philippe <philippe@gmail.com>")
        .about("Simple Game of Life")
        .arg(
            Arg::new("pattern")
                .short('p')
                .long("pattern")
                .value_name("PATTERN")
                .value_parser(clap::value_parser!(PathBuf)) // specify the PathBuf type
                .help("Path to the pattern file without .rle extension (e.g. \"rle/gosperglidergun\")")
                .required(false),
        )
        .after_help("Example: step_10 --pattern rle/canadagoose");

    let matches = cli.clone().get_matches();

    // Try to get and parse the path to .rle
    let path_to_pattern = match matches.get_one::<PathBuf>("pattern") {
        Some(p) => {
            let mut path = p.clone(); // Clone to get an owned PathBuf
            path.set_extension("rle");
            if !is_valid_file_path(&path) {
                let err_msg = format!("Invalid path to pattern file: {:?}", path);
                eprintln!("{err_msg}");
                return Err(err_msg.into());
            }
            path
        }
        None => {
            // Use default pattern from config if no argument provided
            let path = PathBuf::from(step_10::config::DEFAULT_PATTERN_PATH);
            if !is_valid_file_path(&path) {
                let err_msg = format!("Default pattern file not found: {:?}", path);
                eprintln!("{err_msg}");
                return Err(err_msg.into());
            }
            println!("No pattern specified, using default: {:?}", path);
            path
        }
    };

    Ok(path_to_pattern)
}

// Check if the path points to a valid file
fn is_valid_file_path(path: &Path) -> bool {
    // Check if path exists and is a file
    if !path.exists() || !path.is_file() {
        return false;
    }

    // Try opening the file to ensure it's accessible (permissions OK)
    File::open(path).is_ok()
}
```
Again, like for testing, I learn how to implement one argument. I don't want to be exhaustive here but I know I can add arguments if I want to.











<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 11  : Understanding GPU

Read this [dedicated post]({%link docs/06_programmation/rust/017_game_of_life/gpu.md%})

The conclusion is :
* In the current code of our Game Of Life all the processing is done on the CPU (not the GPU).
* Nonetheless, it is better to know what we talk about when we talk about backend, integrated/discrete GPU and presentation mode
* Keep in mind, that, since we do not use shaders we could use `Pixels::new()` and its default values (integrated GPU, Vulkan backend and Fifo presentation mode) and we should be good to go











<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 12  : Asking for GPU, Setting Backend and Presentation Mode

Try this:
* `cargo run -p step_12`

<div align="center">
<img src="./assets/img27.webp" alt="Step_12 GPU window running a large symmetric pattern" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

### Comments
{: .no_toc }


We extend the `Cargo.toml` we had in Step 10 to include `env_logger`. This crate helps to display messages from `wgpu` in the console (see Step 11)

```toml
[package]
name = "step_12"
version = "0.1.0"
edition = "2024"

[dependencies]
clap = "4.5.48"
env_logger = "0.11.8"
pixels = "0.15"
rfd = "0.15.4"
winit = { version = "0.30", features = ["rwh_06"] }
```

Based on what we learn in Step 11, I decided to implement the flexibility to ask for a specific GPU, set the backend and the presentation mode BUT I put these values to their default values. The main change is in `src/app/state.rs`. In the `handle_resize()` [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure), the code change from this:

```rust
// Create or resize pixels
if let Some(pixels) = &mut self.pixels {
    ...
} else if let Some(window) = self.window {
    // Create pixels
    // self.window is an Option<T> created in App::resumed() with event_loop.create_window()
    // Create a surface texture attached to the window
    let surface = SurfaceTexture::new(win_w, win_h, window);
    // Create a Pixels with a rendering buffer (buffer_w, buffer_h)
    self.pixels = Some(Pixels::new(buffer_w, buffer_h, surface).expect("pixels"));
}
```

In the code above we were basically calling `Pixels::new()`. Now the code looks like that:

```rust
// Create or resize pixels
if let Some(pixels) = &mut self.pixels {
    ...
} else if let Some(window) = self.window {
    // Create pixels
    // self.window is an Option<T> created in App::resumed() with event_loop.create_window()
    // Create a surface texture attached to the window
    let surface = SurfaceTexture::new(win_w, win_h, window);

    // Create a Pixels with a rendering buffer (buffer_w, buffer_h)
    let mut pixels = PixelsBuilder::new(buffer_w, buffer_h, surface)
        .request_adapter_options(wgpu::RequestAdapterOptions {
            // 1 - GPU: Pick one or the other
            power_preference: wgpu::PowerPreference::::LowPower,
            // power_preference: wgpu::PowerPreference::HighPerformance,

            compatible_surface: None,
            force_fallback_adapter: false,
        })
        // 2 - Backend: Pick one or the other
        .wgpu_backend(wgpu::Backends::VULKAN)
        // .wgpu_backend(wgpu::Backends::DX12)

        .build() // or .build_async().await
        .expect("Failed to create Pixels with high-performance GPU");

    // 3 - PresentationMode: Pick one or the other
    pixels.set_present_mode(wgpu::PresentMode::Fifo);
    // pixels.set_present_mode(wgpu::PresentMode::Immediate);

    println!("Present mode: {:?}", pixels.present_mode());

    self.pixels = Some(pixels);
}
```
Later, if needed we will be able to make changes.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 13 : Add Logging

Try this:
* `cargo run -p step_13`
* `$env:RUST_LOG='warn'; cargo run -p step_13; Remove-Item env:RUST_LOG`. Display only warning and above

<div align="center">
<img src="./assets/img28.webp" alt="cargo run -p step_13 with timestamped INFO logs: logger initialized, default pattern linepuffer.rle, centered, resized, terminated" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

### Comments
{: .no_toc }

We add the `log` crate to `Cargo.toml` and yes it comes in addition to the `env_logger` we already have. See below :

```toml
[package]
name = "step_13"
version = "0.1.0"
edition = "2024"

[dependencies]
clap = "4.5.48"
env_logger = "0.11.8"
log = "0.4.28"
pixels = "0.15"
rfd = "0.15.4"
winit = { version = "0.30", features = ["rwh_06"] }
```

Just to make sure we’re on the same page… Logging is a two-stage process. We need a frontend (`log`), which provides an interface — think of it as a *trait* or an abstract class in C++. It defines a set of standardized macros like `info!()`, `error!()`, and so on.
On the other hand, we also need a backend — the component that does the real work and implements the behavior behind `info!()`, `error!()`, etc.

If my code only `use`s the `log` crate, then when I call `info!()`, nothing actually happens (because there’s no backend).

Now, suppose my program `use`s a module like `wgpu`, which itself depends on the `log` crate. If my code doesn’t use a backend such as `env_logger` (or any other logging backend), then I won’t see any messages from `wgpu` printed in the terminal.

If I want to see log messages from `wgpu` *and* log my own messages using macros like `info!()` in my source code, then my program must depend on both the `log` and `env_logger` crates.

It’s all a matter of flexibility — or, more precisely, a matter of [indirection]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#indirection). For instance, if my application uses `red_log` as a backend, all log messages will appear in red, and `wgpu` won’t need to know anything about it.

`wgpu` simply uses the familiar macros provided by the `log` frontend. Note that while `wgpu` calls `error!()`, it doesn’t initialize any logger — my application does.

The key point is that if my code switches to a new backend like `avatar_log`, all log messages become blue without any modification to my own code or to `wgpu`. Pretty cool, right?

So, instead of calling `println!()`, we can use `info!()` or `error!()`, while still applying everything we know about formatting.

Since we want to be able to log from anywhere in the codebase, one option is to modify `lib.rs` to include a `prelude` module. See below:


```rust
// src/lib.rs

pub mod app;
pub mod config;
pub mod error;
pub mod gol;

// re-export lib from crate root
pub use self::error::{Error, Result};

// help to have them everywhere
pub mod prelude {
    pub use log::{debug, error, info, trace, warn};
}
```

Next, if in `src/app/render.rs` I want `info!()` a message I just need to add the line `use crate::prelude::*;` at the top of the code. See below:

```rust
// src/app/render.rs

use crate::prelude::*; // see lib.rs
use pixels::Pixels;
```

Then in the code I can write : `error!("Error displayed: {}", error_message);`

That is fine but personnaly I have an issue with that. Indeed I like to be explicit and to write `log::error!()`. Six months from now, reviewing the code I want to "read" that the `error!()` comes from the `log` crate and not from one of my module.

Let's make a test and we will see how it goes.
1. I create a `prelude` module in `lib.rs`
1. In `main.rs` I use `log::info!()`
1. While in `src/app/state.rs` I use `info!()`

One last point of **attention**. Now in `main()`, when we setup `env_logger`, if we want to see our own messages we have to add the name of the package to the filter. Remember in Step 11 when we were only interrested in the log messages from `wgpu` we had:

```rust
env_logger::Builder::from_env(env_logger::Env::default().default_filter_or("wgpu_core=info,wgpu_hal=warn,wgpu=warn")).init();
```
Now I have:

```rust
env_logger::Builder::from_env(env_logger::Env::default().default_filter_or("step_13=info, wgpu_core=info, wgpu_hal=warn, wgpu=off, naga=off")).init();
```

Did you see the `step_13=info`?

Now, knowing how it works we could define some logging profiles:
* Very discrete (clean prod/dev): `step_13=info, wgpu_core=off, wgpu_hal=off, wgpu=off, naga=off`
* Light WGPU debugging: `step_13=info, wgpu_core=warn, wgpu_hal=warn, wgpu=warn`
* Verbal WGPU debugging: `step_13=info, wgpu_core=info, wgpu_hal=info, wgpu=info`

To conclude this section, the following arrays are mostly **for me**. Believe it or not I **CANNOT** remember the priority between `trace`, `debug`... and so I'm never sure to use the right one.

| Level     | Macro      | When to use it                                                                | Example                                                       |
| --------- | ---------- | ------------------------------------------------------------------------------| ------------------------------------------------------------- |
| **trace** | `trace!()` | Ultra-fine details, often in loops, calculations, or very low-level debugging | `trace!(“Cell updated at ({}, {})”, x, y);`                   |
| **debug** | `debug!()` | To understand the behavior of the program, useful during development.         | `debug!(“Loaded {} cells”, cell_count);`                      |
| **info**  | `info!()`  | Normal information, useful to the user or for monitoring the program.         | `info!(“Pattern loaded successfully”);`                       |
| **warn**  | `warn!()`  | Something abnormal or unexpected, but not blocking.                           | `warn!(“Pattern size exceeds viewport, scaling down”);`       |
| **error** | `error!()` | Serious errors that prevent the current task from completing.                 | `error!(“Failed to open pattern file: {}”, path. Display());` |

**A level includes higher levels**. For example, if I choose `info`, I will see `info`, `warn`, and `error` logs, but not `debug` or `trace` logs.

| Use case   | Level              | Command                              |
| -----------| ------------------ | ------------------------------------ |
| Dev        | `info`             | `$env:RUST_LOG = "info"; cargo run`  |
| Debug      | `debug` or `trace` | `$env:RUST_LOG = "trace"; cargo run` |
| Production | `warn` or `error`  | `$env:RUST_LOG = "warn"; cargo run`  |











<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

The code is modular, configurable and talks to us through the console. In [Episode 03]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_03.md%}) we log to files, test more, check the [invariants]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#invariant), measure performances, and add an icon.
