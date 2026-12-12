---
published: true
lang: en-US
layout: default
title: "Building Conway’s Game of Life in Rust with Pixels and Winit - 03"
description: "Conway's Game of Life in Rust, episode 03: logging to files, more tests, invariants and error management, performance measurements, and a window icon."
image: docs/06_programmation/rust/017_game_of_life/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 423
date               : 2025-10-29 07:00:00
last_modified_date : 2026-12-12 22:24:27
---



# Building Conway’s Game of Life in Rust with Pixels and Winit
{: .no_toc }

Conway's Game of Life in Rust, episode 03: logging to files, more tests, invariants and error management, performance measurements, and a window icon.
{: .lead }



## This is Episode 03
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **5 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_00.md%}): Introduction, Step 00 and Step 00 II. A first window with Winit and Pixels, from scratch.
> * [Episode 01]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_01.md%}): Steps 01 to 06. Event loop (winit 0.29 and 0.30), keystrokes, resizing the universe, fewer redraws at startup, first living pattern.
> * [Episode 02]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_02.md%}): Steps 07 to 13. Modularization and tests, pattern files, asynchronous error management, CLI arguments, GPU selection, logging.
> * [Episode 03]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_03.md%}) **(you are here)**: Steps 14 to 18. Logging to files, more tests, invariants, performance measurements, a window icon.
> * [Episode 04]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_04.md%}): Steps 19 and 20. Zoom, panning, random pattern loading, and the conclusion.


## TL;DR
{: .no_toc }

* In [Episode 02]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_02.md%}) we modularized the code and added tests, CLI [arguments]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters), GPU selection and logging
* Now we log to files, add tests, check the invariants, measure performances and add an icon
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

## Step 14  : Add Logging in Files

Try this:
* `cargo run -p step_14`

<div align="center">
<img src="./assets/img29.webp" alt="Explorer tree with a logs folder holding step_14_r00001.log, step_14_r00002.log and step_14_rCURRENT.log" width="225" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

### Comments
{: .no_toc }


We replace the `env_logger` crate with `flexi_logger` in `Cargo.toml`. See below:

```toml
[package]
name = "step_14"
version = "0.1.0"
edition = "2024"

[dependencies]
clap = "4.5.48"
flexi_logger = { version = "0.31.7", features = ["async"] }
log = "0.4.28"
pixels = "0.15"
rfd = "0.15.4"
winit = { version = "0.30", features = ["rwh_06"] }
```

I keep the feature `async` here. It does'nt hurt but it does'nt work under Windows 11. One may want to give it a try if using Linux or other. See the code below.

<div align="center">
<img src="./assets/img29_2.webp" alt="VS Code Compare with Selected of step_13 and step_14 Cargo.toml: env_logger replaced by flexi_logger 0.31.7" width="450" loading="lazy"/><br/>
<span>Display of "Compare with selected" in VSCode</span>
</div>


Content of the console:

<div align="center">
<img src="./assets/img29_1.webp" alt="cargo run -p step_14 console: INFO, WARN and ERROR test messages, then wgpu Vulkan adapter info and app logs" width="225" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


Content of the file `./logs/step_14_rCURRENT.log`:

```
INFO [step_14] This is an INFO message
WARN [step_14] This is a WARNING message
ERROR [step_14] This is an ERROR message
INFO [step_14] Logger initialized.
INFO [step_14] No pattern specified, using default: "rle/linepuffer.rle"
INFO [step_14] Using pattern file: rle/linepuffer.rle
INFO [step_14::gol::utils] place_pattern_centered(): Pattern (156x32) centered in buffer (178x100).
INFO [step_14] App initialized successfully, starting event loop...
WARN [wgpu_hal::vulkan::instance] InstanceFlags::VALIDATION requested, but unable to find layer: VK_LAYER_KHRONOS_validation
INFO [wgpu_core::instance] Adapter Vulkan AdapterInfo { name: "Intel(R) Iris(R) Xe Graphics", vendor: 32902, device: 18086, device_type: IntegratedGpu, driver: "Intel Corporation", driver_info: "Intel driver", backend: Vulkan }
INFO [step_14::app::state] Present mode: Fifo
INFO [step_14::gol::utils] place_pattern_centered(): Pattern (178x100) centered in buffer (178x100).
INFO [step_14::app::state] handle_resize(): Window new size = 712x400 pixels and buffer new size = 178x100.
INFO [step_14] Application terminated.
```

Just to let you know. I decided to comment out the `prelude` module in `lib.rs` and to be explicit everywhere. I also created a `setup_logging()` [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) in `main.rs`. Here it is:

```rust
fn setup_logging() -> Result<()> {
    Logger::try_with_str("step_14=trace, wgpu_core=info, wgpu_hal=warn, wgpu=off, naga=off")?
        .log_to_file(FileSpec::default().basename("step_14").directory("./logs"))
        .rotate(
            Criterion::AgeOrSize(Age::Day, 1_000_000),
            Naming::Numbers,          // app.log, app.r001.log, app.r002.log, ...
            Cleanup::KeepLogFiles(2), // keep the last 2 + current
        )
        .duplicate_to_stdout(Duplicate::All) // try `Duplicate::Info` to display Info and above
        // .write_mode(WriteMode::Async) // async does NOT work under WIN 11
        .write_mode(WriteMode::BufferAndFlush) // kind of compromise between async and sync
        .start()?;

    // TRACE DEBUG INFO WARN ERROR
    log::trace!("This is a TRACE message");
    log::debug!("This is a DEBUG message");
    log::info!("This is an INFO message");
    log::warn!("This is a WARNING message");
    log::error!("This is an ERROR message");

    Ok(())
}
```

There are many options possible. Here I decide to store the logs files in a `logs/` directory (check out the basename `step_14`). In the code I indicate I want to create log files per day, not bigger than 10MB and to keep the last two... Again many options are available and I'm very happy (except for the `WriteMode::Async` that does not work) to have found this crate.

It is a good opportunity to look for `println!()` and other `eprintln!()` and to replace them.

Last point. Make sure to add `logs/` to `.gitignore`






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 15  : More Testing in `src/gol/utils.rs`

Try this:
* `cargo test -p step_15`

<div align="center">
<img src="./assets/img30.webp" alt="cargo test -p step_15: the four gol::utils tests on place_pattern_centered and read_rle pass" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

### Comments
{: .no_toc }

Read the code in `src/gol/utils.rs`






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 16  : Check the Invariants, Improve Error Management

Try this:
* `cargo run -p step_16`

<div align="center">
<img src="./assets/img31.webp" alt="cargo run -p step_16 console with TRACE to ERROR messages, then wgpu warnings about D3D12 debug interface and downlevel flags" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

### Comments
{: .no_toc }

For a while now, I’ve known I needed to revisit those questions about error handling and [invariants]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#invariant) — but you know how it goes… We keep putting it off, because those are the kinds of things that take time and thought, while what we *really* want is to see cells live and die.

And yet… here’s an example. Open the file `16/src/gol/utils.rs` and look at the code for the function `place_pattern_centered()`. Right now, it returns a `Result<()>`. But is that really necessary, given that there’s no actual error being generated inside the function body?
If not, we should change the function’s signature and, of course, update all the places where it’s [called]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke). Fortunately, VSCode makes this easy: just press **SHIFT+F12** while the cursor is on the name `place_pattern_centered`.

Well, you won — we need to ask ourselves the same kind of question for the other functions too.

Here’s another example. Take the `step_life()` function in `gol/life.rs`. Right now, it has this signature and it starts like this:

```rust
pub fn step_life(board_current: &[bool], board_next: &mut [bool], buffer_width: u32, buffer_height: u32) -> Result<()> {
    if board_current.len() != board_next.len() {
        return Err("Current and next board must have the same size.".into());
    }
    ...
```

Here again, we can remove the `Result<()>`, since it doesn’t add any real value.
More importantly, it’s kind of silly to have that `if` [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions) breaking the flow. Better to remove it altogether.
If we really want to keep the check, we can replace it with a `debug_assert_eq!()`, which will only run in **debug mode** (not in release mode). The code then becomes:

```rust
pub fn step_life(board_current: &[bool], board_next: &mut [bool], buffer_width: u32, buffer_height: u32) {

    debug_assert_eq!(board_current.len(), board_next.len());
    ...
```

Once that’s decided, we have to make sure that before calling `step_life()`, the program logic guarantees that `board_current` and `board_next` always have the same size. That’s actually an **invariant** of our program. At any moment, `board_current` and `board_next` must have the same length — period.

So, we should search through the code for the places where the size of `board_current` or `board_next` changes and verify that they stay in sync. Again, **SHIFT+F12** on `board_current` helps confirm that every time we modify it, we also adjust `board_next` (see `try_new()` and `handle_resize()`).

In short, this kind of code review:

* Identifies the invariants
* Checks that the code actually guarantees them
* Cleans up unnecessary `if` expressions


Things to look for:
* `if` expressions that break the flow
* Defensive programming
* ...





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 17  : Measure Performances

Because if we measure, we can track and see whether performances are improving or deteriorating.

Try this:
* `cargo run --release -p step_17_winit_030 -- --pattern rle/glider`
* `cargo run --release -p step_17_winit_030 -- --pattern rle/112P51_synth`
* `cargo run --release -p step_17_winit_029 -- --pattern rle/112P51_synth`



<div align="center">
<img src="./assets/img32.webp" alt="step_17_winit_030 Performance Measurements window running 112P51_synth, with per-frame step and render timings in the terminal" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


Here is what I can read with
* Pattern: `112P51_synth`
* Power supply: 140 W
* Release
* Integrated GPU: Intel
* Backend: Vulkan
* Presentation mode: Fifo

```
cargo run --release -p step_17_winit_030 -- --pattern rle/112P51_synth
    Finished `release` profile [optimized] target(s) in 0.25s
     Running `target\release\step_17_winit_030.exe --pattern rle/112P51_synth`
INFO [step_17_winit_030] Logger initialized.
INFO [step_17_winit_030] Using pattern file: rle/112P51_synth.rle
INFO [step_17_winit_030] App initialized successfully, starting event loop...
INFO [wgpu_core::instance] Adapter Vulkan AdapterInfo { name: "Intel(R) Iris(R) Xe Graphics", vendor: 32902, device: 18086, device_type: IntegratedGpu, driver: "Intel Corporation", driver_info: "Intel driver", backend: Vulkan }
INFO [step_17_winit_030::app::state] Present mode: Fifo
INFO [step_17_winit_030::app::events] Perf: step=  0.30ms (p95=  0.30ms) | render=  1.56ms | total=  1.86ms | theo_fps= 538 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.30ms) | render=  0.50ms | total=  0.78ms | theo_fps=1285 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.32ms) | render=  0.51ms | total=  0.79ms | theo_fps=1261 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.29ms) | render=  0.50ms | total=  0.78ms | theo_fps=1290 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.28ms) | render=  0.25ms | total=  0.53ms | theo_fps=1904 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.28ms) | render=  0.21ms | total=  0.49ms | theo_fps=2040 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.29ms) | render=  0.23ms | total=  0.51ms | theo_fps=1980 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.28ms) | render=  0.24ms | total=  0.52ms | theo_fps=1926 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.28ms) | render=  0.23ms | total=  0.51ms | theo_fps=1968 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.28ms) | render=  0.25ms | total=  0.53ms | theo_fps=1879 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.31ms) | render=  0.28ms | total=  0.56ms | theo_fps=1785 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.29ms) | render=  0.26ms | total=  0.54ms | theo_fps=1865 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.28ms) | render=  0.23ms | total=  0.51ms | theo_fps=1960 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.30ms) | render=  0.25ms | total=  0.53ms | theo_fps=1886 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.30ms) | render=  0.25ms | total=  0.54ms | theo_fps=1869 | board=356x200
INFO [step_17_winit_030::app::events] Perf: step=  0.28ms (p95=  0.30ms) | render=  0.26ms | total=  0.54ms | theo_fps=1862 | board=356x200
INFO [step_17_winit_030] Application terminated.

```


### Observations
{: .no_toc }

1. **CPU (step_life) = 0.28ms**
   - Grid 356×200 = 71_200 cells
   - Fast (~285_000 cells/ms)
   - We could have a 17x larger grid and still maintain 60 FPS

2. **GPU (render) = 0.25ms**
   - But still widely acceptable

3. **Total = 0.54ms**
   - Frame budget @ 60 FPS = 16.67ms
   - We're only using 3% of our time budget
   - Huge margin: 15.85ms available (~97% idle)

4. **Theoretical FPS = 1900**
   - Without VSync, we could run at >1000 FPS
   - VSync limits us to 60 FPS (hence the gap)

5. **p95 = 0.28-0.31ms**
   - Very stable, few spikes
   - Good frame-to-frame consistency





### First log usually slower
{: .no_toc }

**Why?**
- Probable GPU warmup (first frame)
- GPU buffer allocation ?
- Normal, ignorable

### Stabilization:
{: .no_toc }

**After stabilization**:
- Render stabilizes around 0.21-0.51ms
- Complex pattern (187×187) does not significantly impact the CPU
- GPU remains the relative bottleneck because we *know* (see step 11) it could be much faster with shaders








### Impact of grid size — Board = 712×400 (284_800 cells)
{: .no_toc }

Prediction:
- `step ≈ 1.13ms` (4x more cells)
- `render ≈ 0.6ms` (4x more pixels)
- Total ≈ 1.73ms → 580 theoretical FPS
- Still well above 60 FPS

`cargo run --release -p step_17_winit_030 -- --pattern rle/112P51_synth` when W=712 and H=400

```
INFO [step_17_winit_030::app::events] Perf: step=  1.13ms (p95=  1.13ms) | render=  1.24ms | total=  2.37ms | theo_fps= 421 | board=712x400
INFO [step_17_winit_030::app::events] Perf: step=  1.13ms (p95=  1.15ms) | render=  0.88ms | total=  2.01ms | theo_fps= 497 | board=712x400
INFO [step_17_winit_030::app::events] Perf: step=  1.12ms (p95=  1.19ms) | render=  0.87ms | total=  1.99ms | theo_fps= 501 | board=712x400
INFO [step_17_winit_030::app::events] Perf: step=  1.12ms (p95=  1.17ms) | render=  0.91ms | total=  2.02ms | theo_fps= 494 | board=712x400
INFO [step_17_winit_030::app::events] Perf: step=  1.12ms (p95=  1.20ms) | render=  0.60ms | total=  1.72ms | theo_fps= 581 | board=712x400
INFO [step_17_winit_030::app::events] Perf: step=  1.13ms (p95=  1.21ms) | render=  0.60ms | total=  1.73ms | theo_fps= 579 | board=712x400
INFO [step_17_winit_030::app::events] Perf: step=  1.12ms (p95=  1.21ms) | render=  0.59ms | total=  1.71ms | theo_fps= 583 | board=712x400
INFO [step_17_winit_030::app::events] Perf: step=  1.14ms (p95=  1.23ms) | render=  0.60ms | total=  1.74ms | theo_fps= 575 | board=712x400
INFO [step_17_winit_030::app::events] Perf: step=  1.12ms (p95=  1.18ms) | render=  0.60ms | total=  1.72ms | theo_fps= 582 | board=712x400
```




### Possible optimizations to improve `render` (current bottleneck?)
{: .no_toc }

1. Compute shaders (GPU calculates + draws)
2. Dirty rectangles (only redraw modified areas)
3. Pixel scale (1 cell = 2×2 pixels instead of 4×4)

### Possible optimizations to improve `step` (already fast)
{: .no_toc }

1. Parallelization with Rayon**
2. SIMD with std::simd (nightly)
3. HashLife [algorithm]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) (repetitive patterns)
   - Exploits repetition
   - Exponential gains on stable patterns
   - Complex to implement

### Decision regarding optimization
{: .no_toc }

It is **not** yet time to optimize anything.

**Why?**
- We are at 3% of the CPU budget
- We could display 17x more cells
- **"Premature optimization is the root of all evil"**

**When to optimize?**
- If we want grids >3000×2000 (6M cells)
- If we want >240 FPS (high-frequency monitor)
- If we want to implement **HashLife** (may be, I like this idea...)




### Comments about the code
{: .no_toc }


* `App` structure is extended and receive a `perf_metrics` field of type `perfs::PerformanceMetrics`
* `PerformanceMetrics` is defined in `src/app/perfs.rs`

```rust
use std::time::{Duration, Instant};
pub struct PerformanceMetrics {
    step_times: Vec<Duration>,   // N last measurements of step_life()
    render_times: Vec<Duration>, // N last measurements of render()
    last_log: Instant,           // Time of the last display
    sample_size: usize,          // How many frame to average (ex: 60)
}

impl PerformanceMetrics {
    pub fn new(sample_size: usize) -> Self {
        Self {
            step_times: Vec::with_capacity(sample_size),
            render_times: Vec::with_capacity(sample_size),
            last_log: Instant::now(),
            sample_size,
        }
    }

    pub fn record_step(&mut self, duration: Duration) {
        if self.step_times.len() >= self.sample_size {
            self.step_times.remove(0);
        }
        self.step_times.push(duration);
    }

    pub fn record_render(&mut self, duration: Duration) {
        if self.render_times.len() >= self.sample_size {
            self.render_times.remove(0);
        }
        self.render_times.push(duration);
    }

    pub fn avg_step_time(&self) -> Option<Duration> {
        if self.step_times.is_empty() {
            return None;
        }
        let sum: Duration = self.step_times.iter().sum();
        Some(sum / self.step_times.len() as u32)
    }

    pub fn avg_render_time(&self) -> Option<Duration> {
        if self.render_times.is_empty() {
            return None;
        }
        let sum: Duration = self.render_times.iter().sum();
        Some(sum / self.render_times.len() as u32)
    }

    pub fn should_log(&mut self, interval: Duration) -> bool {
        let now = Instant::now();
        if now - self.last_log >= interval {
            self.last_log = now;
            true
        } else {
            false
        }
    }

    pub fn percentile_95_step(&self) -> Option<Duration> {
        if self.step_times.is_empty() {
            return None;
        }
        let mut sorted = self.step_times.clone();
        sorted.sort();
        let idx = (sorted.len() as f64 * 0.95) as usize;
        Some(sorted[idx])
    }
}
```
In the rest of the code `app.perf_metrics` is initialized in `App::try_new()`. Then the recording and the display every 60 frames (see `PERF_LOG_INTERVAL_SECS` and `PERF_SAMPLE_SIZE` in `17_winit_030/src/config.rs`) occurs in `WindowEvent::RedrawRequested` (see `17_winit_030/src/app/events.rs`)



























<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 18  : Add an Icon

Try this:
* `cargo run -p step_18`

<div align="center">
<img src="./assets/img33.webp" alt="step_18 Add icon window running a busy pattern, the custom 40tude icon visible in the Windows taskbar" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

### Comments
{: .no_toc }

It took me more time than anticipated.

You need a ressource compiler installed on your system. Go to this [page](https://visualstudio.microsoft.com/fr/downloads/). At the bottom of the page click "Tools for Visual Studio" then "Build Tools for Visual Studio 2022". Download and Install.

<div align="center">
<img src="./assets/img33_1.webp" alt="Visual Studio All Downloads page, Tools for Visual Studio, Build Tools for Visual Studio 2022 framed in red" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

* Create an `.ico` file. You can go on this [page](https://www.icoconverter.com/), generate all resolutions
* `cargo add winres --build`. ⚠️ Don't mess with Texas and don't forget the `--build`
* Take few minutes to read the [winres crates](https://crates.io/crates/winres) page on [crates.io](https://crates.io/)
* Create a file named `build.rs` at the root of the package. See below its content:


```rust
// build.rs

fn main() {
    if cfg!(target_os = "windows") {
        let mut res = winres::WindowsResource::new();
        res.set_icon("../assets/40tude.ico"); // .ico + relative path
        res.compile().unwrap();
    }
}
```
* `build.rs` is built and executed at build time. If the target OS is Windows it uses `winres::WindowsResource` to add the `.ico` file to the ressources, compile them (using a ressource compiler). When this is done, it update `cargo:rustc-link-lib` and `cargo:rustc-link-search` on the console, so that the cargo build script can link the compiled resource file to the final executable.

Next we need to make sure the icon appears in the task bar.

* `cargo add image`
* See below `Cargo.toml`:

```toml
[package]
name = "step_18"
version = "0.1.0"
edition = "2024"

[dependencies]
clap = "4.5.48"
flexi_logger = "0.31.7"
image = "0.25"
log = "0.4.28"
pixels = "0.15"
rfd = "0.15.4"
winit = { version = "0.30", features = ["rwh_06"] }

[build-dependencies]
winres = "0.1"
```

* In `src/app/events` add `fn load_icon() -> Option<Icon> {...}`

```rust
fn load_icon() -> Option<Icon> {
    const ICON_DATA: &[u8] = include_bytes!("../../../assets/40tude.ico");
    let image = image::load_from_memory(ICON_DATA).ok()?.to_rgba8();
    let (width, height) = image.dimensions();
    let rgba = image.into_raw();
    Icon::from_rgba(rgba, width, height).ok()
}
```

* At the begining of `resumed()` in `src/app/events.rs`, once the attributes for the window are created, if `load_icon()` returns an `icon`, then we add it to the attributes. See below:

```rust
fn resumed(&mut self, event_loop: &ActiveEventLoop) {
    let mut window_attributes = Window::default_attributes()
        .with_title(config::TITLE)
        .with_inner_size(winit::dpi::PhysicalSize::new(config::WINDOW_WIDTH, config::WINDOW_HEIGHT));

    if let Some(icon) = load_icon() {
            window_attributes = window_attributes.with_window_icon(Some(icon));
    }
    ...

```



















<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

The application is robust and we know where the time goes. In [Episode 04]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_04.md%}), the last one, we add a zoom and panning, load random patterns, and wrap up the series.
