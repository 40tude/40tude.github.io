---
published: true
lang: en-US
layout: default
title: "Building Conway’s Game of Life in Rust with Pixels and Winit - 01"
description: "Conway's Game of Life in Rust, episode 01: event loop with winit 0.29 and 0.30, keystrokes, window resize, fewer redraws, and a first living pattern."
image: docs/06_programmation/rust/017_game_of_life/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 421
date               : 2025-10-29 07:00:00
last_modified_date : 2026-12-12 22:16:39
---



# Building Conway’s Game of Life in Rust with Pixels and Winit
{: .no_toc }

Conway's Game of Life in Rust, episode 01: event loop with winit 0.29 and 0.30, keystrokes, window resize, fewer redraws, and a first living pattern.
{: .lead }



## This is Episode 01
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **5 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_00.md%}): Introduction, Step 00 and Step 00 II. A first window with Winit and Pixels, from scratch.
> * [Episode 01]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_01.md%}) **(you are here)**: Steps 01 to 06. Event loop (winit 0.29 and 0.30), keystrokes, resizing the universe, fewer redraws at startup, first living pattern.
> * [Episode 02]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_02.md%}): Steps 07 to 13. Modularization and tests, pattern files, asynchronous error management, CLI arguments, GPU selection, logging.
> * [Episode 03]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_03.md%}): Steps 14 to 18. Logging to files, more tests, invariants, performance measurements, a window icon.
> * [Episode 04]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_04.md%}): Steps 19 and 20. Zoom, panning, random pattern loading, and the conclusion.


## TL;DR
{: .no_toc }

* In [Episode 00]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_00.md%}) we opened a window and drew a first universe with Winit and Pixels
* Now we handle the event loop, keystrokes and resizing, then we bring the first pattern to life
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

## Step 01: Action !

### winit 0.29 version
{: .no_toc }

Try this:

* `cargo run -p step_01_winit_029`

<div align="center">
<img src="./assets/img10.webp" alt="Step_01_winit_029 Animation window: a white square moving on a black background" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

Let's see how it works but again, do not spend too much time on it because I'll use mostly winit `0.30`

```rust
use pixels::{Pixels, SurfaceTexture};
use std::time::{Duration, Instant};
use winit::{
    event::{Event, WindowEvent},
    event_loop::{/*ControlFlow,*/ EventLoop},
    window::{Window, WindowBuilder},
};

const WIDTH: u32 = 320;
const HEIGHT: u32 = 240;
const FPS: u64 = 60;
const FRAME_DURATION: Duration = Duration::from_micros(1_000_000 / FPS);

type Error = Box<dyn std::error::Error>;
type Result<T> = std::result::Result<T, Error>;

struct App {
    window: &'static Window, // This is not an Option
    pixels: Pixels<'static>, // This is not an Option
    last_frame: Instant,
    x_pos: i32,
    x_dir: i32,
}

impl App {
    fn new(event_loop: &EventLoop<()>) -> Result<Self> {
        let window = WindowBuilder::new().with_title("Step_01_winit_029: Animation").build(event_loop)?;

        let size = window.inner_size();
        let window_ref: &'static Window = Box::leak(Box::new(window));
        let surface = SurfaceTexture::new(size.width, size.height, window_ref);
        let pixels = Pixels::new(WIDTH, HEIGHT, surface)?;

        Ok(Self {
            window: window_ref,
            pixels,
            last_frame: Instant::now(),
            x_pos: 0,
            x_dir: 2,
        })
    }

    fn handle_window_event(&mut self, event: WindowEvent) -> bool {
        match event {
            WindowEvent::CloseRequested => true, // Signal pour quitter
            WindowEvent::RedrawRequested => {
                self.render();
                false
            }
            _ => false,
        }
    }

    fn render(&mut self) {
        // Animation
        self.x_pos += self.x_dir;
        if self.x_pos > WIDTH as i32 - 40 || self.x_pos < 0 {
            self.x_dir = -self.x_dir;
        }

        // Render
        let frame = self.pixels.frame_mut();
        frame.fill(0);
        for y in 100..140 {
            for x in self.x_pos..(self.x_pos + 40) {
                if x >= 0 && x < WIDTH as i32 {
                    let idx = ((y * WIDTH as i32 + x) * 4) as usize;
                    frame[idx] = 0xFF;
                    frame[idx + 1] = 0xFF;
                    frame[idx + 2] = 0xFF;
                    frame[idx + 3] = 0xFF;
                }
            }
        }
        self.pixels.render().unwrap();
    }

    fn request_redraw(&self) {
        self.window.request_redraw();
    }
}

fn main() -> Result<()> {
    let event_loop = EventLoop::new()?;
    let mut app = App::new(&event_loop)?;

    event_loop.run(move |event, elwt| {
        // elwt.set_control_flow(ControlFlow::Poll);

        match event {
            Event::WindowEvent { event, .. } => {
                let should_exit = app.handle_window_event(event);
                if should_exit {
                    elwt.exit();
                }
            }
            Event::AboutToWait => {
                let now = Instant::now();
                // Limit to 60 FPS
                if now - app.last_frame >= FRAME_DURATION {
                    app.last_frame = now;
                    app.request_redraw();
                }
            }
            _ => {}
        }
    })?;

    Ok(())
}
```

#### Comments
{: .no_toc }

* The code has been reorganized around a `struct App {...}`
* In the `main()` we still have the `match` [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions). Note how the limit to 60 frames per second is achieved. I simply measure the time between now and the instant of the last [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke). If needed, `app.request_redraw()` is called which does nothing else than calling `.request_redraw()` as in the previous sample code.
* At one point the event `WindowEvent::RedrawRequested` happens and `self.render()` get called.
* `App.render()` includes 2 sections. One to animate the shape and another to draw our universe.




### winit 0.30 version
{: .no_toc }

In the terminal enter the command : `cargo run -p step_01_winit_030`

<div align="center">
<img src="./assets/img11.webp" alt="Step_01_winit_030 Animation window: the same white square on black" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

```rust
use pixels::{Pixels, SurfaceTexture};
use std::time::{Duration, Instant};
use winit::{
    application::ApplicationHandler,
    event::WindowEvent,
    event_loop::{ActiveEventLoop, ControlFlow, EventLoop},
    window::Window,
};

const WIDTH: u32 = 320;
const HEIGHT: u32 = 240;
const FPS: u64 = 60;
const FRAME_DURATION: Duration = Duration::from_micros(1_000_000 / FPS);

pub type Error = Box<dyn std::error::Error>;
pub type Result<T> = std::result::Result<T, Error>;

struct App {
    window: Option<&'static Window>,
    pixels: Option<Pixels<'static>>,
    last_frame: Instant,
    x_pos: i32,
    x_dir: i32,
}

impl Default for App {
    fn default() -> Self {
        Self {
            window: None,
            pixels: None,
            last_frame: Instant::now(),
            x_pos: 0,
            x_dir: 2,
        }
    }
}

impl ApplicationHandler for App {
    fn resumed(&mut self, event_loop: &ActiveEventLoop) {
        let window = event_loop.create_window(Window::default_attributes().with_title("Step_01_winit_030: Animation")).unwrap();

        let size = window.inner_size();
        let window_ref: &'static Window = Box::leak(Box::new(window));
        let surface = SurfaceTexture::new(size.width, size.height, window_ref);

        let pixels = Pixels::new(WIDTH, HEIGHT, surface).unwrap();

        self.window = Some(window_ref);
        self.pixels = Some(pixels);
    }

    fn window_event(&mut self, event_loop: &ActiveEventLoop, _: winit::window::WindowId, event: WindowEvent) {
        match event {
            WindowEvent::CloseRequested => {
                event_loop.exit();
            }
            WindowEvent::RedrawRequested => {
                self.x_pos += self.x_dir;
                if self.x_pos > WIDTH as i32 - 40 || self.x_pos < 0 {
                    self.x_dir = -self.x_dir;
                }

                if let Some(pixels) = &mut self.pixels {
                    let frame = pixels.frame_mut();
                    frame.fill(0);
                    for y in 100..140 {
                        for x in self.x_pos..(self.x_pos + 40) {
                            if x >= 0 && x < WIDTH as i32 {
                                let idx = ((y * WIDTH as i32 + x) * 4) as usize;
                                frame[idx] = 0xFF;
                                frame[idx + 1] = 0xFF;
                                frame[idx + 2] = 0xFF;
                                frame[idx + 3] = 0xFF;
                            }
                        }
                    }

                    pixels.render().unwrap();
                }
            }
            _ => {}
        }
    }

    fn about_to_wait(&mut self, _: &ActiveEventLoop) {
        let now = Instant::now();
        // Limit to 60 FPS
        if now - self.last_frame >= FRAME_DURATION {
            self.last_frame = now;
            self.window.expect("Bug - Window should exist").request_redraw();
        }
    }
}

fn main() -> Result<()> {
    let event_loop = EventLoop::new()?;
    event_loop.set_control_flow(ControlFlow::Poll);

    let mut app = App::default();
    event_loop.run_app(&mut app)?;

    Ok(())
}
```

#### Comments
{: .no_toc }

The structure of the code is very similar to one of the first winit 0.30 sample code.

The FPS speed limitation use the same method as in the 0.29 version. Same comment concerning the animation of the shape.

It is really a matter of code re-organization.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->


## Step 02 : Handle Keystroke and Resize

Cool... Now we have a better understanding of the loop and a code structure we can extend. Let's see how we can manage window resizing. In addition, pressing `F11` will allow us to set the window full screen.

Try this:
* `cargo run -p step_02`

Press `F11` (or `f` key).

<div align="center">
<img src="./assets/img12.webp" alt="Step_02 window: a red and green gradient grid with black borders, the buffer keeping its size" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


### Comments
{: .no_toc }

The `App` structure has been updated according to our need. It now have a `fullscreen` boolean for example. In addition it no longer derive the `Default` trait but has it own `Default` implementation.

```rust
// #[derive(Default)]
struct App {
    window: Option<&'static Window>,
    pixels: Option<Pixels<'static>>,
    last_frame: Instant,
    frame_count: u32,
    fullscreen: bool,
}

impl Default for App {
    fn default() -> Self {
        Self {
            window: None,
            pixels: None,
            last_frame: Instant::now(),
            frame_count: 0,
            fullscreen: false,
        }
    }
}
```


The handler now responds to `WindowEvent::Resized`. This is important because if the window is resized it make sense to update the size of the surface texture. Do not hesitate to review the figure "Winit and Pixels rendering pipeline".

```rust
WindowEvent::Resized(size) => {
    if let Some(pixels) = &mut self.pixels {
        pixels.resize_surface(size.width, size.height).unwrap();
    }
}
```

The handler also responds to the keystrokes. To tell the truth I'm not a big fan of the way the code is written. I'm afraid I will not be able to "read" it easily 6 months from now. See below:

```rust
WindowEvent::KeyboardInput {
    event: KeyEvent {
        logical_key,
        state: ElementState::Pressed,
        repeat: false,
        ..
    },
    ..
} => {
    // F11 or F to toggle fullscreen
    let is_fullscreen_key = matches!(logical_key, Key::Named(NamedKey::F11)) || matches!(logical_key.as_ref(), Key::Character(s) if s.eq_ignore_ascii_case("f"));

    if is_fullscreen_key {
        self.fullscreen = !self.fullscreen;

        if let Some(window) = &self.window {
            if self.fullscreen {
                window.set_fullscreen(Some(Fullscreen::Borderless(None)));
            } else {
                window.set_fullscreen(None);
            }
        }
    }
}
```

**11/06/25:** I realize I could have written something like this:

```rust
fn is_fullscreen_toggle_key(event: &KeyEvent) -> bool {
    event.state == ElementState::Pressed
        && !event.repeat
        && (matches!(event.logical_key, Key::Named(NamedKey::F11))
            || matches!(event.logical_key.as_ref(), Key::Character(s) if s.eq_ignore_ascii_case("f")))
}

WindowEvent::KeyboardInput { event, .. } => {
    if is_fullscreen_toggle_key(&event) {
        self.fullscreen = !self.fullscreen;
        // ...
    }
}

```

### Tell me why 🎹
{: .no_toc }

Can you tell me why there are black borders around our universe?

The black frame around our gradient appears because the **window’s aspect ratio** doesn’t match the **texture (buffer) aspect ratio** defined by:

```rust
const WIDTH: u32 = 320;
const HEIGHT: u32 = 240;
```

Our `Pixels` instance creates a fixed-size buffer (320×240) but the window can have any size (for example, 1920×1080). When `pixels.render()` scales our buffer to fit the window, it keeps the correct aspect ratio and it centers the image, filling any "border" in black. This is to prevent distortion.

#### How can I verify it?
{: .no_toc }

We can print both the window and buffer sizes (and their ratios) directly inside the `RedrawRequested` event handler. Find the `WindowEvent::RedrawRequested`, uncomment the code below and re-run the code with `cargo run -p step_02`.

```rust
// -------------------------------------------------------------------------
// Uncomment this block to display buffer/window ratios once per second.
// It helps visualize why black borders appear when aspect ratios differ.
// -------------------------------------------------------------------------
{
    use std::sync::OnceLock;
    use std::time::{Duration, Instant};

    // A static timestamp that persists between redraws (safe & simple)
    static LAST_LOG: OnceLock<std::sync::Mutex<Instant>> = OnceLock::new();

    let now = Instant::now();
    let last_lock = LAST_LOG.get_or_init(|| std::sync::Mutex::new(Instant::now()));
    let mut last = last_lock.lock().unwrap();

    if now.duration_since(*last) >= Duration::from_secs(1) {
        *last = now;

        let window = self.window.unwrap();
        let size = window.inner_size();
        let win_ratio = size.width as f32 / size.height as f32;
        let buf_ratio = WIDTH as f32 / HEIGHT as f32;

        println!(
            "Buffer = {}x{}, Surface = {}x{}, Window ratio = {:.3}, Buffer ratio = {:.3}",
            WIDTH, HEIGHT, size.width, size.height, win_ratio, buf_ratio
        );
    }
}
```
Run the demo code and once the window is on screen, resize it:
* When the two ratios differ you should see black borders.
* Otherwise the gradient fills the entire window.


<div align="center">
<img src="./assets/img13.webp" alt="cargo run -p step_02 logs: buffer 320x240 while the surface and window ratio change on resize, buffer ratio stays 1.333" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


#### How to remove the black borders?
{: .no_toc }

1. **Stretch the image to fill the window:**
This will distort the image

   ```rust
   pixels.set_resize_behavior(pixels::ResizeBehavior::Stretch);
   ```

2. **Resize the buffer itself** when the window changes size:

   ```rust
   let size = window.inner_size();
   let pixels = Pixels::new(size.width, size.height, surface).unwrap();
   ```










<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->


## Step 03 : Resize the Universe I

Here the idea is to and to display more or less cells according to the size of the window on screen.

Try this:

* `cargo run -p step_03`

The dimensions of the cells are fixed (4x4 pixels for example, see `CELL_SIZE`). So when the window is large there are more cells on screen...

<div align="center">
<img src="./assets/img14.webp" alt="Step_03 Resize me window filled with a diagonal pattern of white cells on black"  width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


Than when the window is narrow.

<div align="center">
<img src="./assets/img15.webp" alt="A narrow Step_03 window showing only vertical white stripes"  width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

This is an exercice. Just to make sure when understand really what we are doing.

### Comments
{: .no_toc }

Once again the App structure is adapted to our need. Here, it has fields to keep track of the width, the heigh and it contains a vector of cells.

Now, in addition to the implementation of the `ApplicationHandler` trait for `App`, we also have an implementation for the `App` with only one [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) so far : `recreate_buffer()`.


`recreate_buffer()` is called from `ApplicationHandler::resumed()` and from `ApplicationHandler::window_event()` when handling `WindowEvent::Resized`.

```rust
impl App {
    fn recreate_buffer(&mut self, window_size: PhysicalSize<u32>) {
        // Calculate the size of the buffer according to the size of the window
        // Cells are of dimension CELL_SIZE x CELL_SIZE pixels
        let buffer_width = (window_size.width / CELL_SIZE).max(10);
        let buffer_height = (window_size.height / CELL_SIZE).max(10);

        // Take the &'static Window (not &&Window)
        if let Some(window) = self.window {
            let surface = SurfaceTexture::new(window_size.width, window_size.height, window);
            let pixels = Pixels::new(buffer_width, buffer_height, surface).unwrap();

            self.pixels = Some(pixels);
            self.buffer_width = buffer_width;
            self.buffer_height = buffer_height;

            // Create the universe (grid of cells)
            let total_cells = (buffer_width * buffer_height) as usize;
            self.cells = vec![false; total_cells];

            // Scatter some cells
            for i in 0..total_cells / 10 {
                let idx = (i * 7) % total_cells;
                self.cells[idx] = true;
            }

            println!("Buffer resized: {}x{} cells ({}x{} pixels)", buffer_width, buffer_height, window_size.width, window_size.height);
        }
    }
}

```

One point of **attention** however. Run the code again, do not touch anything. Look the terminal. You should see:

<div align="center">
<img src="./assets/img16.webp" alt="cargo run -p step_03 logs: buffer resized to 200x150 cells, then 475x270, then back to 200x150" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

It seems that even before displaying any content, the `recreate_buffer()` function get called 4 times. Let's keep this in mind.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->


## Step 04 : Resize the Universe II

Here we just draw 4 larger cells (16x16) in each corners of our universe

Try this:

* `cargo run -p step_04`


<div align="center">
<img src="./assets/img17.webp" alt="Step_04 Resize me II window, black with one white cell in each corner" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


### Comments
{: .no_toc }

The code has been refactored. The `App` have `create_buffer()` and `handle_resize()`.
* `create_buffer()` is called once when the application `ApplicationHandler::resumed()`
* `handle_resize()` is called... Yes, you are right, on `WindowEvent::Resized()`

Now we can better understand what's happen at start up. Initially the buffer is created once but the window is resized 3 times before we can see anything.

<div align="center">
<img src="./assets/img18.webp" alt="cargo run -p step_04 logs: buffer created at 50x37 cells, resized to 118x67, then back to 50x37" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

Let's try to fix that.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 05 : Avoid Too Many Redraws at Startup

Here too we draw 4 larger cells (16x16) in the corners of the universe.

Try this:

* `cargo run -p step_05`

However only one draw occurs when the universe starts.

<div align="center">
<img src="./assets/img19.webp" alt="cargo run -p step_05 logs a single Buffer resized: 50x37 cells (800x600 pixels)" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

### Comments
{: .no_toc }

The `App` structure has been extended. It now includes a "cache" (`pending_resize`) with the expected new width and height. I also added the dimensions of the surface texture.

```rust
struct App {
    window: Option<&'static Window>,
    pixels: Option<Pixels<'static>>,
    last_frame: Instant,
    buffer_width: u32,
    buffer_height: u32,
    cells: Vec<bool>, // Grille de cellules (pour Game of Life plus tard)
    full_screen: bool,
    pending_resize: Option<(u32, u32)>,
    surface_width: u32,
    surface_height: u32,
}
```

In the code, both functions `create_buffer()` and `handle_resize()` have been merged into `handle_resize()` because I consider that creating the buffer is like changing it size from nothing to something.

In addition, `handle_resize()` becomes smarter and is able to do nothing if none of the dimensions has changed. In order to detect changes, it stores in the `App` structure the current sizes of the buffer and of the surface texture when they have been modified.

```rust
fn handle_resize(&mut self, w: u32, h: u32) {
    let bw = (w / CELL_SIZE).max(10);
    let bh = (h / CELL_SIZE).max(10);

    // Do nothing if nothing has changed
    if self.surface_width == w && self.surface_height == h && self.buffer_width == bw && self.buffer_height == bh {
        return;
    }

    // Create or resize Pixels buffer
    if let Some(pixels) = &mut self.pixels {
        let _ = pixels.resize_surface(w, h);
        let _ = pixels.resize_buffer(bw, bh);
    } else if let Some(window) = self.window {
        // This only happen on creation when self.pixels is not yet Some()
        let surface = SurfaceTexture::new(w, h, window);
        self.pixels = Some(Pixels::new(bw, bh, surface).expect("pixels"));
    }

    // Update known sizes
    self.surface_width = w;
    self.surface_height = h;
    self.buffer_width = bw;
    self.buffer_height = bh;

    // Create the universe (grid of cells)
    self.cells = vec![false; (bw * bh) as usize];
    self.cells_in_corners();

    println!("Buffer resized: {}x{} cells ({}x{} pixels)", bw, bh, w, h);
}
```
In the rest of the code, the new field `pending_resize` is simply updated on resize.

```rust
WindowEvent::Resized(size) => {
    self.pending_resize = Some((size.width, size.height));
}

WindowEvent::ScaleFactorChanged { .. } => {
    if let Some(w) = self.window {
        let s = w.inner_size();
        self.pending_resize = Some((s.width, s.height));
    }
}

```


Finally in the `about_to_wait()` I check the content of the "cache" `pending_resize`. If it contains something I take it (`pending_resize` is now empty) and I call `handle_resize()`. Otherwise, as before I call `request_redraw()`.

```rust
fn about_to_wait(&mut self, _: &ActiveEventLoop) {
    let now = Instant::now();
    if now - self.last_frame >= FRAME_DURATION {
        self.last_frame = now;
        if let Some((w, h)) = self.pending_resize.take() {
            self.handle_resize(w, h); // create/resize pixels + (re)initialize the cells
        }
        self.window.expect("Bug - Window should exist").request_redraw();
    }
}

```


Ok, I guess we are ready to animate some cells.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 06 : First Living Pattern in the Game of Life

Try this:

* `cargo run -p step_06`

<div align="center">
<img src="./assets/img20.webp" alt="Step_06 First live pattern window: a glider gun emitting gliders toward the bottom right" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


### Comments
{: .no_toc }

The `App` structure has been extended. It now include the current state of the board (`board_current`) and the next one (`board_next`)

```rust
struct App {
    window: Option<&'static Window>,
    pixels: Option<Pixels<'static>>,
    last_frame: Instant,
    buffer_width: u32,
    buffer_height: u32,
    board_current: Vec<bool>, // current grid of cells
    board_next: Vec<bool>,    // next grid of cells
    full_screen: bool,
    pending_resize: Option<(u32, u32)>,
    surface_w: u32, // size
    surface_h: u32,
}
```
There are new functions.
* `read_rle()` reads a file containing a pattern. The format of the file is explained [on this page](https://conwaylife.com/wiki/Run_Length_Encoded). At one point it calls `parse_rle_data()` that parse a string describing the pattern and return a grid as a vector.
* Once the pattern as been read, `place_pattern_centered()` places it at the center of the board.
* Then we come into the "game loop".
    * 60 times per second, `about_to_wait()` request the window to be redrawn.
    * In the `WindowEvent::RedrawRequested` we calculate the content of `board_next` using the content of `board_current`, we swap both boards and display `board_current`.

```rust
WindowEvent::RedrawRequested => {
    // Update the board
    self.step_life();
    std::mem::swap(&mut self.board_current, &mut self.board_next);
    ...
```
* Here is the code of `step_life()`

```rust
pub fn step_life(&mut self) {
    debug_assert_eq!(self.board_current.len(), self.board_next.len());

    let get = |x: isize, y: isize| -> u8 {
        if x < 0 || y < 0 {
            return 0;
        }
        let (x, y) = (x as usize, y as usize);
        if x >= self.buffer_width as usize || y >= self.buffer_height as usize {
            return 0;
        }
        self.board_current[y * self.buffer_width as usize + x] as u8
    };

    for y in 0..self.buffer_height {
        for x in 0..self.buffer_width {
            let xi = x as isize;
            let yi = y as isize;

            let mut n = 0u8;
            n += get(xi - 1, yi - 1);
            n += get(xi, yi - 1);
            n += get(xi + 1, yi - 1);
            n += get(xi - 1, yi);
            n += get(xi + 1, yi);
            n += get(xi - 1, yi + 1);
            n += get(xi, yi + 1);
            n += get(xi + 1, yi + 1);

            let idx: usize = (y * self.buffer_width + x) as usize;
            let alive = self.board_current[idx];

            self.board_next[idx] = match (alive, n) {
                (true, 2) | (_, 3) => true, // survive with 2; birth/survive with 3
                _ => false,
            };
        }
    }
}
```


This is all fine but the code in `main.rs` is monolithic and it is 400 LOC. It is time to split the project into components. I will use the method explained in this [post]({%link docs/06_programmation/rust/013_no_more_mod_rs/no_more_mod_rs.md%}).




















<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

Our universe is alive, but `main.rs` is now a 400-line monolith. In [Episode 02]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_02.md%}) we split it into modules, add tests, load pattern files, handle CLI [arguments]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters), pick a GPU and add logging.
