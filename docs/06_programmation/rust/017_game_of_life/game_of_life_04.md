---
published: true
lang: en-US
layout: default
title: "Building Conway’s Game of Life in Rust with Pixels and Winit - 04"
description: "Conway's Game of Life in Rust, episode 04: zoom with a fixed board, panning, random pattern loading, and the conclusion of the series."
image: docs/06_programmation/rust/017_game_of_life/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 424
date               : 2025-10-29 07:00:00
last_modified_date : 2026-12-12 22:16:39
---



# Building Conway’s Game of Life in Rust with Pixels and Winit
{: .no_toc }

Conway's Game of Life in Rust, episode 04: zoom with a fixed board, panning, random pattern loading, and the conclusion of the series.
{: .lead }



## This is Episode 04
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **5 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_00.md%}): Introduction, Step 00 and Step 00 II. A first window with Winit and Pixels, from scratch.
> * [Episode 01]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_01.md%}): Steps 01 to 06. Event loop (winit 0.29 and 0.30), keystrokes, resizing the universe, fewer redraws at startup, first living pattern.
> * [Episode 02]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_02.md%}): Steps 07 to 13. Modularization and tests, pattern files, asynchronous error management, CLI arguments, GPU selection, logging.
> * [Episode 03]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_03.md%}): Steps 14 to 18. Logging to files, more tests, invariants, performance measurements, a window icon.
> * [Episode 04]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_04.md%}) **(you are here)**: Steps 19 and 20. Zoom, panning, random pattern loading, and the conclusion.


## TL;DR
{: .no_toc }

* In [Episode 03]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_03.md%}) we added file logging, more tests, [invariants]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#invariant), performance measurements and an icon
* Now we add a zoom and panning, load random patterns, and conclude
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

## Step 19  : Add a Zoom

Try this:
* `cargo run -p step_19`
* `cargo run --release -p step_19`

**Keyboard Controls**

| Action             | Effect                             |
|--------------------|------------------------------------|
| Mouse Wheel Up     | Zoom in (see fewer, larger cells)  |
| Mouse Wheel Down   | Zoom out (see more, smaller cells) |
| `+` key            | Zoom in                            |
| `-` key            | Zoom out                           |
| `F` or `F11`       | Toggle fullscreen                  |
| `O`                | Open pattern file dialog           |


<div align="center">
<img src="./assets/img34.webp" alt="step_19 Add Zoom window: zoomed-in view with large white cells" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


### Comments
{: .no_toc }


Until Step 18, the board was directly tied to the window size. If we resized the window, the simulation grid would change. This approach was simple but limited because the size of the windows was impacting life in our universe.

Step 19 introduces zoom functionality by decoupling the simulation grid from the display window. Now:
- The simulation board stays fixed at 1280×800 cells
- The window can be any size and content is scaled using zoom
- Users can zoom in and out to see different levels of detail
- The simulation is not impacted by zoom operations. This allow to zoom in then zoom out and continue to observe the simulation




### Architecture Change
{: .no_toc }

* From: Variable board size that resizes with zoom/window
* To: Fixed board size with **camera viewport** system


### How Zoom Works?
{: .no_toc }

At this stage the camera viewport position is fixed (see Step 20 for panning). When we zoom, the rendering calculates how many board cells are visible in the window. Let's see in action with some numerical applications.

**Initialization:**
- Window: 1280×800 pixels
- Cell size: 4 pixels
- Default zoom: 1.0

```
cells_visible_width  = 1280 / (4 * 1.0) = 320 cells
cells_visible_height =  800 / (4 * 1.0) = 200 cells
```

<!-- ```
Board
┌─────────────────────────────────────┐
│         Viewport Camera             │
│          ┌───────────┐              │
│          │  320      │              │
│          │           │              │
│          │           │200           │
│          │           │              │
│          └───────────┘              │
│                                     │
└─────────────────────────────────────┘
↑                                    ↑
  (0,0)                     (1280,800)
```
I know, the figure above is not at scale but you get the idea... -->

<div align="center">
<img src="./assets/img34_1.webp" alt="Diagram of the 1280 by 800 board with a 320 by 200 viewport camera centered on it" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

**Zoom in to 2.0:**

```
cells_visible_width  = 1280 / (4 * 2.0) = 160 cells
cells_visible_height =  800 / (4 * 2.0) = 100 cells
```
* We only see half as many cells.
* Each cell appears twice as large.
* The viewport remains centered

<!-- ```
Board
┌─────────────────────────────────────┐
│                                     │
│                                     │
│          Viewport Camera            │
│           ┌────────┐                │
│           │  160   │100             │
│           └────────┘                │
│                                     │
│                                     │
└─────────────────────────────────────┘
↑                                    ↑
  (0,0)                     (1280,800)
``` -->

<div align="center">
<img src="./assets/img34_2.webp" alt="Same diagram after zooming in to 2.0: the viewport camera shrinks to 160 by 100" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>






**Zoom out to 0.5**:
```
cells_visible_width  = 1280 / (4 * 0.5) = 640 cells
cells_visible_height =  800 / (4 * 0.5) = 400 cells
```
* We see four times as many cells.
* Each cell appears half as large.

<!-- ```
┌─────────────────────────────────────┐
│          ┌────────────────┐         │
│          │Viewport Camera │         │
│          │                │         │
│          │                │400      │
│          │                │         │
│          │                │         │
│          │     640        │         │
│          └────────────────┘         │
└─────────────────────────────────────┘
↑                                    ↑
  (0,0)                     (1280,800)
``` -->

<div align="center">
<img src="./assets/img34_3.webp" alt="Same diagram after zooming out to 0.5: the viewport camera grows to 640 by 400" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>



The point to keep in mind: the rendering buffer stays the same size as the board (1280×800 cells), but we sample a potentially smaller or larger region of the board based on the camera position and zoom level.



### Rendering Pipeline
{: .no_toc }

```
Fixed Board (1280×800)
    ↓
Camera Viewport Extraction (based on zoom_level)
    ↓
Pixels Buffer (same as board)
    ↓
GPU Scaling to Window Size (any size)
    ↓
Screen Display
```


When we will add panning, only Camera Viewport Extraction should be impacted. The extraction will take into account `zoom_level` and camera position. For now the camera position is fixed and on the center of the board.



### Benefits of the Fixed Board Approach
{: .no_toc }

* ✅ No data loss when zooming out then back in
* ✅ Consistent simulation (all cells always updated)
* ✅ Natural zoom behavior (like copy.sh/life)
* ✅ Simpler memory management (no reallocation)
* ✅ Adding panning should be easy
* ❌ Higher memory usage (3M cells always in RAM)
* ❌ Lower FPS with large boards (always calculating all cells)


### Change in `config.rs`
{: .no_toc }

```rust
pub const CELL_SIZE: u32 = 4;  // at zoom 1.0
pub const BOARD_WIDTH: u32 = 1280;    // FIXED - simulation grid
pub const BOARD_HEIGHT: u32 = 800;    // FIXED - simulation grid
pub const WINDOW_WIDTH: u32 = 1280;   // startup window size (can change)
pub const WINDOW_HEIGHT: u32 = 800;   // startup window size (can change)

// New zoom constants:
pub const ZOOM_FACTOR: f32 = 1.15;    // Each zoom notch = +15%
pub const ZOOM_MIN: f32 = 0.1;        // Can zoom out 10x

```

Zoom is limited between `ZOOM_MIN` and `ZOOM_MAX`. The later is computed when the window is resized. It prevents zooming in so far that we see less than one cell.






### Change is `state.rs`
{: .no_toc }

The `App` structure is extended with new fields related to the zoom, camera and to express that the board dimensions are now fixed.

```rust
pub struct App {
    pub board_width: u32,       // FIXED at BOARD_WIDTH (1280)
    pub board_height: u32,      // FIXED at BOARD_HEIGHT (800)
    pub surface_w: u32,         // Window width (can change)
    pub surface_h: u32,         // Window height (can change)
    pub zoom_level: f32,        // NEW: Current zoom (1.0 = default)
    pub zoom_max: f32,          // NEW: Max zoom for this window size
    pub camera_x: f32,          // NEW: View center X in board coords
    pub camera_y: f32,          // NEW: View center Y in board coords
    ...
}
```
**The [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) `try_new()`**:
- Initialize board with fixed size: `BOARD_WIDTH × BOARD_HEIGHT`
- Set `zoom_level = 1.0`
- Set `camera_x/y` to board center: `(BOARD_WIDTH/2, BOARD_HEIGHT/2)`
- Calculate initial `zoom_max`

**The function `handle_resize(win_w, win_h)`**:
- Only updates window size (`surface_w/h`), board stays fixed
- Recalculates `zoom_max` based on new window size
- Pixels buffer size = board size (unchanged)
- Only [calls]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) `pixels.resize_surface()`, NOT `resize_buffer()`

**The function `handle_zoom(delta)`**:
- Applies exponential zoom: `zoom_level *= ZOOM_FACTOR` (zoom in) or `/= ZOOM_FACTOR` (zoom out)
- Clamps to `[ZOOM_MIN, ZOOM_MAX]`
- Does NOT resize board (only logs the change)
- Viewport calculation happens in render phase

**The function `recalculate_board_size()`**:
- Has been removed (board size is now fixed)


### Change in `render.rs`
{: .no_toc }

**The function `draw_board_with_camera()`**:
1. Calculate visible area in board cells:
2. Calculate viewport top-left corner:
3. For each pixel in rendering buffer:
   - Map pixel to board cell coordinate
   - Sample cell state from fixed board
   - Handle out-of-bounds as dead cells
   - Draw to frame buffer




### Changes in `events.rs`
{: .no_toc }

**Mouse Wheel Event**:
```rust
WindowEvent::MouseWheel { delta, .. } => {
    let zoom_delta = match delta {
        MouseScrollDelta::LineDelta(_x, y) => y,  // y > 0 = scroll up
        MouseScrollDelta::PixelDelta(pos) => pos.y / 100.0,
    };

    if zoom_delta.abs() > f32::EPSILON {
        self.handle_zoom(zoom_delta);
    }
}
```

**Keyboard Zoom**:
```rust
// Zoom in: +, =
if matches!(logical_key.as_ref(), Key::Character(s) if s == "+" || s == "=") {
    self.handle_zoom(1.0);
    return;
}

// Zoom out: -, _
if matches!(logical_key.as_ref(), Key::Character(s) if s == "-" || s == "_") {
    self.handle_zoom(-1.0);
    return;
}
```

**RedrawRequested**:
- Now it calls `render::draw_board_with_camera()` with camera and zoom parameters

**Performance Logging**:
- Added `zoom={:.2}` to performance output format




















<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 20 : Panning and Random Pattern Load

Try this:
* `cargo run --release -p step_20`
* `cargo run -p step_20`



<div align="center">
<img src="./assets/img35.webp" alt="step_20 Add Panning window showing scattered oscillators and still lifes" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


**Keyboard Controls**



| Action           | Effect                             |
|------------------|------------------------------------|
| `CTRL+Q`         | Exit                               |
| `CTRL+O`         | Open pattern file dialog           |
| `CTRL+R`         | Load random pattern                |
| `F11`            | Toggle full screen                 |
| `ESC`            | Full screen -> Window -> Exit      |
| Mouse Wheel Up   | Zoom in (see fewer, larger cells)  |
| Mouse Wheel Down | Zoom out (see more, smaller cells) |
| Click left + move| Panning                            |
| `+` key          | Zoom in (see fewer, larger cells)  |
| `-` key          | Zoom out (see more, smaller cells) |
| ➡️               | Move the camera left               |
| ⬅️               | Move the camera right              |
| ⬆️               | Move the camera up                 |
| ⬇️               | Move the camera down               |




### Changes in `Cargo.toml`
{: .no_toc }


I add `rand` to `Cargo.toml` because I want to be able to load a random pattern file when pressing `CTRL+R` and when the application starts.

```toml
[package]
name = "step_20"
version = "0.1.0"
edition = "2024"

[dependencies]
clap = "4.5.48"
flexi_logger = { version = "0.31.7", features = ["async"] }
image = "0.25"
log = "0.4.28"
pixels = "0.15"
rand = "0.9.2"
rfd = "0.15.4"
winit = { version = "0.30", features = ["rwh_06"] }

[build-dependencies]
winres = "0.1"
```


### Changes in `config.rs`
{: .no_toc }

The colors are now define in `config.rs`. The dark blue help to identify the area outside the border. See below:

```rust
pub const PAN_STEP: f32 = 20.0;                  // Number of cells to move per arrow key press
pub const COLOR_CELL_ALIVE: u32 = 0xFFFFFFFF;    // White - living cells
pub const COLOR_CELL_DEAD: u32 = 0x101010FF;     // Dark gray - dead cells in board
pub const COLOR_OUT_OF_BOUNDS: u32 = 0x1A1A2EFF; // Blue-gray - area outside board
```





### Changes in `state.rs`
{: .no_toc }

**Added to `App` struct**:
```rust
pub is_panning: bool,                   // Left mouse button held?
pub last_mouse_pos: Option<(f32, f32)>, // Previous mouse position for delta
```

**The function `pan_camera(delta_x, delta_y)`**:
- Moves camera by delta in board coordinates
- Calls `clamp_camera()` to enforce boundaries
- Logs new camera position

**The function `clamp_camera()`**:
- Calculates visible area based on `zoom_level` and window size
- Prevents camera from showing area outside board
- Special case: if viewport > board, centers and locks camera

**The function `handle_zoom()`**:
- Added `clamp_camera()` call after zoom change
- Viewport size changes with zoom → camera limits must update



### Changes in `events.rs`
{: .no_toc }

Add `MouseButton` from winit and new event Handlers

**Mouse Panning** (`WindowEvent::MouseInput`, `CursorMoved`)
- MouseInput detects the start of the panning on left click
- CursorMoved calculate delta while dragging
- MouseInput detects the stop of panning on release
- Note that the delta is inverted while dragging. Indeed, dragging right moves board left => camera moves right

**Keyboard Panning** (`WindowEvent::KeyboardInput`)
- See the calls `pan_camera(-PAN_STEP, 0)`

<!-- The new keyboard controls are supported in the `src/app/events/ApplicationHandler::window_event::WindowEvent::KeyboardInput`. I know the way to point to the function is weird but I like it. To handle the arrow (left, up...) there is a call to `pan_camera()`. Use `F12` on the function to find the defintion. It does nothing except to update the camera position. In `events.rs` look for the call to `pan_camera()`. You will discover that panning is smarter whene done with the mouse than when done with the arrows of the keyboard. -->




### Changes in `render.rs`
{: .no_toc }

- Color Extraction from config (RGBA format: `0xRRGGBBAA`). See:
    ```rust
    let color_alive = extract_rgba(COLOR_CELL_ALIVE);
    let color_dead = extract_rgba(COLOR_CELL_DEAD);
    let color_out_of_bounds = extract_rgba(COLOR_OUT_OF_BOUNDS);
    ```
- Rendering Logic:
    ```rust
    for each pixel in viewport:
        // Map pixel → board cell coordinate
        board_cell_x = view_left + (pixel_x / buffer_width) * visible_width

        // Check bounds
        if cell inside board:
            is_alive = board[cell_idx]
            color = is_alive ? color_alive : color_dead
        else:
            color = color_out_of_bounds  // Visual feedback at edges!

        draw(pixel, color)
    ```









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Conclusion

This project was never just about coding *Conway’s Game of Life* in Rust — it was about using it as a playground to explore real-world development concepts. Step by step, we moved from a minimal prototype (do you remember the Blue Screen of Birth?) to a modular, tested, logged and visually interactive application.

Along the way, we learned how to:

* Structure a Rust workspace and modularize cleanly
* Use winit and Pixels to manage windows, buffers, and rendering
* Handle events, resizing, fullscreen, and input elegantly
* Add logging, error management, and performance metrics
* Understand GPU backends, presentation modes, and resource icons
* Build incrementally — test, measure, and refactor continuously

The real value lies in the journey: understanding how small, focused improvements lead to maintainable and scalable code. From here, the door is open to experiment with shaders, [Hashlife](https://johnhw.github.io/hashlife/index.md.html){:target="_blank"}, or, why not WebAssembly — but the core lessons remain the same: start simple, keep things modular, iterate often.

Other ideas include but are not limited to:
* Multithreading so that I can move the window without blocking life in our universe
* Display messages in the overlay
* Support the largest pattern files
* Code refactoring. In `App` struct, define and use a type `cam_position(x, y)` instead of `camera_x` and `camera_y`. Same thing with `board_dim(w, h)` rather than `board_width` anf `board_height`...
* Systematic testing
* More documentation
* Optimize code








<!-- ### Exercises

1. **Exo 1:**
* ... -->



## Webliography
<!-- `CTRL+click` to open the link in a new tab. -->

* [Life Wiki](https://conwaylife.com/wiki/Main_Page){:target="_blank"}. Where you can download pattern collection.
* [conwaylife.com](https://conwaylife.com/){:target="_blank"}
* [Conway's Game of Life viewer](https://copy.sh/life/){:target="_blank"}. I really like it
* [RLE file format](https://conwaylife.com/wiki/Run_Length_Encoded){:target="_blank"}
* Advanced. Detailed explainations about the [Hashlife algorithm](https://johnhw.github.io/hashlife/index.md.html){:target="_blank"}
* [wgpu Documentation](https://docs.rs/wgpu){:target="_blank"}
* [Pixels Documentation](https://docs.rs/pixels){:target="_blank"}
* [Vulkan vs DirectX Comparison](https://www.khronos.org/vulkan/){:target="_blank"}
* [WGPU Best Practices](https://github.com/gfx-rs/wgpu/wiki){:target="_blank"}
* You’re welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions) on GitHub to help improve this article.




## Videos

No matter if you speak french or not, watch the first video and add caption if needed. It is about an **analogic version of the game of life**. Smoking!

<!-- <div align=center>
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/PlzV4aJ7iMI?si=g3ZipX16w5sUbyZm" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
    <div style="position: relative; padding-bottom: 56.25%; height: 0;">
        <iframe loading="lazy"
        src="https://www.youtube.com/embed/PlzV4aJ7iMI"
        title=""
        style="position: absolute; inset: 0; width: 100%; height: 100%;"
        allowfullscreen>
        </iframe>
    </div>
    <figcaption style="text-align: center;"></figcaption>
</figure>

<!-- <div align=center>
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/S-W0NX97DB0?si=tTe9YI-W1XWLVIoC" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
    <div style="position: relative; padding-bottom: 56.25%; height: 0;">
        <iframe loading="lazy"
        src="https://www.youtube.com/embed/S-W0NX97DB0"
        title=""
        style="position: absolute; inset: 0; width: 100%; height: 100%;"
        allowfullscreen>
        </iframe>
    </div>
    <figcaption style="text-align: center;"></figcaption>
</figure>

