---
published: true
lang: en-US
layout: default
title: "Rust Pixels Crate Tutorial: Game of Life with Winit - 00"
description: "Learn the Rust pixels crate with winit by building Conway's Game of Life: open a window, draw into the frame buffer and run the game loop."
image: docs/06_programmation/rust/017_game_of_life/assets/img00.webp
parent: Rust
#math: mathjax
nav_order: 420
date               : 2025-10-29 07:00:00
last_modified_date : 2026-12-14 01:51:58
---



# Building Conway’s Game of Life in Rust with Pixels and Winit
{: .no_toc }

A beginner-friendly guide to using the Pixels and Winit crates to create a graphical version of Conway’s Game of Life in Rust.
{: .lead }




<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is almost done 🚧</b></span>
</h2> -->




## This is Episode 00
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **5 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_00.md%}) **(you are here)**: Introduction, Step 00 and Step 00 II. A first window with Winit and Pixels, from scratch.
> * [Episode 01]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_01.md%}): Steps 01 to 06. Event loop (winit 0.29 and 0.30), keystrokes, resizing the universe, fewer redraws at startup, first living pattern.
> * [Episode 02]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_02.md%}): Steps 07 to 13. Modularization and tests, pattern files, asynchronous error management, CLI arguments, GPU selection, logging.
> * [Episode 03]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_03.md%}): Steps 14 to 18. Logging to files, more tests, invariants, performance measurements, a window icon.
> * [Episode 04]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_04.md%}): Steps 19 and 20. Zoom, panning, random pattern loading, and the conclusion.



## TL;DR
{: .no_toc }

* For Rust beginners
* Winit, Pixels and wgpu
* Start from scratch (single file, basic window)
* Build incrementally (modularization, [arguments]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters), logging, error management, performance metrics...)
* The Rust workspace is on [GitHub](https://github.com/40tude/rust_game_of_life)
* VSCode + Win11 (not tested elsewhere)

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

## Introduction

This project started with a simple idea: build something fun with a graphical output — starting from scratch (or almost), and improving it step by step without making it unnecessarily complex. Along the way, we’ll modularize the code, add logging, handle errors, write tests, measure progress, and support configuration parameters. In short, we’ll evolve from a quick prototype to something we can show off.

If you’re new to the **Game of Life**, check out [this page](https://conwaylife.com/wiki/Main_Page) (which also includes downloadable patterns that you can use with Step 08 and above), then explore [this one](https://conwaylife.com/) and [this one](https://copy.sh/life/).

The journey will take around 25 steps. At first, I’ll go sloooowly to make sure we’re fully aligned. I’ll take the time to explain what I’ve learned about the **Winit** and **Pixels** crates, and I’ll add plenty of comments in the source code. Later on, we’ll gradually pick up the pace.

This is how the application looks like at the end:

* Zooming, panning, GPU support, full screen, 5000+ patterns available...

<div align="center">
<img src="./assets/img98.webp" alt="The final step_20 application: Game of Life patterns forming a large diamond-shaped ring on a black background" width="900" loading="lazy"/><br/>
<span>Click to zoom in</span>
</div>

<div align="center">
<img src="./assets/img99.webp" alt="The same window panned to the right and zoomed in on white glider and oscillator cells" width="900" loading="lazy"/><br/>
<span>Same as above but I moved to the right and zoomed on the gliders</span>
</div>

<div align="center">
<img src="./assets/img97.webp" alt="A larger pattern loaded and zoomed out so the borders of the universe show around the grid" width="900" loading="lazy"/><br/>
<span>A larger pattern loaded. I zoomed out so that we see the boarders of our universe</span>
</div>

Now then — it’s almost 11 a.m., and the train is waiting on platform 9¾.
Ready to hop on?








<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 00: A Gentle Start

When I discussed the idea with ChatGPT and explained that, for teaching purposes, I wanted to build a Game of Life application in Rust and was looking for a helpful library, it kindly pointed me to the Winit and Pixels crates. I then checked out the links below (this is a lie but this what I should have done):

### winit
{: .no_toc }

* [crate](https://crates.io/crates/winit):
* [doc](https://docs.rs/winit/0.30.12/winit/):
* [examples](https://github.com/rust-windowing/winit/tree/master/winit/examples):

### Pixels
{: .no_toc }

* [crate](https://crates.io/crates/pixels):
* [doc](https://docs.rs/pixels/0.15.0/pixels/):
* [examples](https://github.com/parasyte/pixels/tree/main/examples):


**What I learnt:** Generally speaking, there's quite a bit of documentation, the code is available, but, most of the time, there are no tutorials. Furthermore—and it took me a while to figure this out—if you're looking for an example, you need to go to the GitHub repo and check out the `examples/` directory.

There has been, and this is really great, a huge effort made in terms of documentation. However, I don't understand why, unlike the canonical `README.md` file, there isn't a `PHILOSOPHY.md` or `ETHOS.md` file that would explain the key concepts behind the API, the important points to keep in mind, the mindset needed when approaching the crate... This file would, of course, include diagrams and additional explanations around some of the key sample code available in the `examples/` directory.

Ok, this said:
1. Get the code of this project from [GitHub](https://github.com/40tude/rust_game_of_life)
1. Open the workspace with VSCode
1. Once in VSCode, open a terminal (CTRL + ù on a FR keyboard)
1. `cargo run -p step_00_winit_029`
    * You must use `-p` because I use a Rust's workspace with multiple packages and `step_00_winit_029` is one of them
    * Compare to the other packages (02, 03...) the name of this first package is long because it expresses the fact that it depends on Winit version 0.29.

<div align="center">
<img src="./assets/img01.webp" alt="Step_00_winit_029 window titled First try, filled entirely with blue" width="450" loading="lazy"/><br/>
<span>Blue Screen of Birth: a first window using Rust, Winit and Pixels</span>
</div>

Now, open the package named `step_00_winit_029`. It consists of a `Cargo.toml` and a `main.rs` files

<div align="center">
<img src="./assets/img02.webp" alt="VS Code with the 14_game_of_life workspace packages and main.rs of step_00_winit_029 using pixels and winit" width="450" loading="lazy"/><br/>
<span>The first package in the Rust Workspace</span>
</div>

Here is `Cargo.toml`

```toml
[package]
name = "step_00_winit_029"
version = "0.1.0"
edition = "2024"

[dependencies]
pixels = "0.15.0"
winit = "0.29"
```

The issue I have is that it seems `Pixels` requires `winit` 0.29 but this is not the latest version. See below what I see:

<div align="center">
<img src="./assets/img03.webp" alt="Cargo.toml in VS Code with the Dependi hints: pixels 0.15.0 is up to date, winit 0.29 is not, latest 0.30.12" width="450" loading="lazy"/><br/>
<span><code>Dependi</code> VSCode extension helps to confirm if we use the latest version (or not)</span>
</div>

This is an issue because when you go to [the Winit GitHub page](https://github.com/rust-windowing/winit/tree/master) you must make sure you pick the version 0.29 **before** looking at the source code of the examples.

<div align="center">
<img src="./assets/img04.webp" alt="winit GitHub page with the branch selector open on the v0.29.x branch" width="450" loading="lazy"/><br/>
<span>Make sure to pick the select the correct version of Winit</span>
</div>

Indeed, but I discovered it much later, between 0.29 and 0.30 there are breaking changes in the API. We will address them with the next sample code. For now, let's study the code below:

```rust
use pixels::{Pixels, SurfaceTexture};
use winit::{
    event::{Event, WindowEvent},
    event_loop::{/*ControlFlow,*/ EventLoop},
    window::{Window, WindowBuilder},
};

const WIDTH: u32 = 200;
const HEIGHT: u32 = 150;

type Error = Box<dyn std::error::Error>;
type Result<T> = std::result::Result<T, Error>;

fn main() -> Result<()> {
    let event_loop = EventLoop::new()?;

    let mut window: Option<&'static Window> = None;
    let mut pixels: Option<Pixels> = None;

    event_loop.run(move |event, elwt| {
        match event {
            Event::Resumed => {
                if window.is_none() {
                    // elwt.set_control_flow(ControlFlow::Poll); // Never sleep and call the closure ASAP
                    let built_window = WindowBuilder::new().with_title("Step_00_winit_029: First try").build(elwt).unwrap();

                    let size = built_window.inner_size();
                    let window_ref: &'static Window = Box::leak(Box::new(built_window));
                    let surface = SurfaceTexture::new(size.width, size.height, window_ref);

                    let built_pixels = Pixels::new(WIDTH, HEIGHT, surface).unwrap();

                    window = Some(window_ref);
                    pixels = Some(built_pixels);

                    let scale_factor = window_ref.scale_factor();
                    println!("Scale factor : {}", scale_factor);
                }
            }

            Event::WindowEvent {
                event: WindowEvent::RedrawRequested, ..
            } => {
                if let Some(pixels) = &mut pixels {
                    let frame = pixels.frame_mut();

                    for spot in frame.chunks_exact_mut(4) {
                        spot[0] = 0x20; // R
                        spot[1] = 0x40; // G
                        spot[2] = 0xFF; // B
                        spot[3] = 0xFF; // A
                    }

                    if let Err(err) = pixels.render() {
                        eprintln!("pixels.render() failed: {err}");
                        elwt.exit();
                    }
                }
            }

            Event::AboutToWait => {
                window.expect("Bug - Window should exist").request_redraw();
            }

            Event::WindowEvent {
                event: WindowEvent::CloseRequested, ..
            } => {
                elwt.exit();
            }

            _ => {}
        }
    })?;

    Ok(())
}
```


### Comments
{: .no_toc }

This is **NOT** the code I had at the very beginning but since I try to tell you a "gentle" story I'm lying... In fact, at the beginning, I spent too much time mixing Winit 0.30 with its 0.29 API. Nothing was really working. I did'nt read the documentation nor checked the dependencies... A nightmare...

Anyway... The code above is around 80 lines, it consists of one `main()` [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure), it is partially based on [the code available here](https://github.com/rust-windowing/winit/blob/v0.29.x/examples/window.rs) and it should be working. Right? Do you confirm? Ok, let's move on.


```rust
type Error = Box<dyn std::error::Error>;
type Result<T> = std::result::Result<T, Error>;

fn main() -> Result<()> {
    let event_loop = EventLoop::new()?;
    ...
```
If you don't understand the signature of `main()` this is not a problem. During a rainy day, read this series of post about [errors]({%link docs/06_programmation/rust/016_errors/errors_00.md%}). For the moment keep in mind that `main()` can return errors (do you see `Result` and `Error` type aliases). For example if during the [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) to `EventLoop::new()`, instead of panicking and stop here, the `?` operator returns the error to `main()` which propagates the error message, if any, in the terminal.

Once in the `main()` function, one of the first thing to do is to create an event loop. Then I propose to forget `window` and `pixels` for the moment and reach the `event_loop.run()` function call. This one is interesting. The closure (`|event, elwt|{...}`) is **moved** into the event loop which now, owns it.

Then the event loop will run until `elwt.exit()` (`elwt` stands for Event Loop Window Target). The loop is mostly a `match` [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions) where we respond to the different type of events. In this first try we respond to the events : Resumed, RedrawRequested, AboutToWait, CloseRequested

* **WindowEvent::CloseRequested**: as explained, when this event happens, we call the `.exit()` of the event loop window target. Then Winit closes the window, release the resources, the event loops ends and the `main()` function as well.

* **Event::AboutToWait**: This event is emitted by the winit's event loop just before it goes idle waiting for new events. It says: "I've finished processing all pending events, and I'm about to sleep until something else happens. Is there anything I can do for you before?" ([more info](https://docs.rs/winit/0.29.15/winit/event/enum.Event.html#variant.AboutToWait)). Here I decided to call `window.request_redraw()` to create a continuous rendering loop. This is not smart, this is brutal. Indeed we are constantly asking to redraw the content of the window. There are smarter options but let start with this one because it mimics somehow the behavior of a game loop where we want to draw N frames per second for example.

* **WindowEvent::RedrawRequested**: In response to this event we must redraw the content of the window. However, in the case of a Game of Life (or game, simulation...) what I know is: which cells are dead and which ones are alive. My universe, my world is a grid of cells. I don't know anything about the number of screens, the size of the window, the resolution...This is where Pixels comes into the play providing multiple [levels of indirection]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#indirection) which help me to stay in my universe. We will dig into the details soon but for the moment imagine that our world is a Flatland that we want to paint in blue.

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/avMX-Zft7K4?si=s7n8lhAexcTKtDlG" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
    <div style="position: relative; padding-bottom: 56.25%; height: 0;">
        <iframe loading="lazy"
        src="https://www.youtube.com/embed/avMX-Zft7K4"
        title=""
        style="position: absolute; inset: 0; width: 100%; height: 100%;"
        allowfullscreen>
        </iframe>
    </div>
    <figcaption style="text-align: center;"></figcaption>
</figure>


In order to paint our universe, we start by getting the `pixels` object (no panic, I know I did'nt talk about this guy yet). Then, with `frame`,  we get a mutable byte slice from the pixels object. Then we traverse the content of the frame, 4 bytes at a time since the spots of our universe are RGBA encoded with 3 bytes for Red, Green and Blue components while the last byte is for transparency.

Once all the spots of our universe are repainted in blue, we ask the `pixels` object to draw itself. The key point is that I don't care how this will happen. With the level of indirection provided by Pixes and Winit I can stay focus on my universe. For the rest, Pixels and Winit will discuss between them about the most efficient way to render it on the final screen(s). Not my problem and this is pretty cool. Thanks to them.

* **Event::Resumed**: This event is emitted when the application starts or wake up. It is **important** because this is where the magic happens. IOW, this is where all the pipes are connected... Here is a copy of the code fragment:

    ```rust
    if window.is_none() {
        let built_window = WindowBuilder::new().with_title("Step_00_winit_029: First try").build(elwt).unwrap();

        let size = built_window.inner_size();
        let window_ref: &'static Window = Box::leak(Box::new(built_window));
        let surface = SurfaceTexture::new(size.width, size.height, window_ref);

        let built_pixels = Pixels::new(WIDTH, HEIGHT, surface).unwrap();

        window = Some(window_ref);
        pixels = Some(built_pixels);

        let scale_factor = window_ref.scale_factor();
        println!("Scale factor : {}", scale_factor);
    }
    ```

We first make sure the `window` has not yet been initialized. Do you see the `if window.is_none()`? This also explains why, above, `window` is an `Option<T>`.

Now, focus on the 3 function calls:
* **`WindowBuilder::new()`**
* **`SurfaceTexture::new()`**
* **`Pixels::new()`**

At this point it is important to understand the distinctions between `elwt` and the `window`. `elwt` abstracts platform-specific details (Win64, Wayland, Browser DOM...). `elwt` can create windows (do you see the `.build(elwt)`). `elwt` can control the event loop (do you remember the `elwt.exit()`). On the other hand, `window` is a product that `elwt` creates.

This said, we pass the `elwt` to the Winit `WindowBuilder::new()` factory function and get a `built_window` in return. Then we pass a reference to the `built_window` to the Pixels `SurfaceTexture::new()` factory function and we get a `surface` object in return. Finally we pass the `surface` to the Pixels `Pixels::new()` factory function and we get a Pixels object in return.

I know, this seems over complicated especially if you want to display a blue window... So let's draw how it works:

<div align="center">
<img src="./assets/img05.webp" alt="Diagram of the rendering pipeline: the 400 by 300 board and Pixels RGBA buffer on the CPU, the texture and window on the GPU, then the screen" width="900" loading="lazy"/><br/>
<span>Pixels and winit rendering pipeline</span>
</div>

* In front of our eyes we have a screen where, may be, there is more than one window on the screen. Think about your cell phone with one app at a time on screen or to your 4 screens configuration at home... To fix the idea I suppose we are on a WIN11 configuration with a 800x600 pixels window on screen. The green rectangle above represents the inside of the window and does not include the border nor the title bar. Those are managed by the operating system. We use `WindowBuilder::new()` to create this window.
* Pixels proposes to use a surface texture to fill efficiently the content of the window. The size of the texture are in pixels. The texture may not have the same size than the window. It can be stretched or compressed to fit the content. Applying the texture to the window content is done by the GPU. If the ratio is 1:1 with the inside of the displayed window there is no distorsion otherwise the content may become weird. This is where we use `SurfaceTexture::new()`.
* To link the texture to our universe the Pixels crate proposes to use a Pixels buffer. Its units are the same as our universe. Each spot is encode on 4 bytes (RGBA). In the example above, the Pixels RGBA buffer is 400x300. It is best to ensure that the dimensions of the surface and the RGBA buffer are in a whole number ratio. This is where we use `Pixels::new()`.
* Finally we have to provide our universe. Its dimensions are whatever we want but they should match the one of the Pixels RGBA buffer. In the loop, we get access to the RGBA Pixels buffer with `pixels.frame_mut()` and when it is updated we call `pixels.render()`

Ok... Let's examine the code fragment below and note to following three points:

```rust
event_loop.run(move |event, elwt| {
match event {
    Event::Resumed => {
        if window.is_none() {
            let built_window = WindowBuilder::new().with_title("Step_00_winit_029: First try").build(elwt).unwrap();

            let size = built_window.inner_size();
            let window_ref: &'static Window = Box::leak(Box::new(built_window));
            let surface = SurfaceTexture::new(size.width, size.height, window_ref);

            let built_pixels = Pixels::new(WIDTH, HEIGHT, surface).unwrap();

            window = Some(window_ref);
            pixels = Some(built_pixels);

            let scale_factor = window_ref.scale_factor();
            println!("Scale factor : {}", scale_factor);
        }
    }
...
```

**Point 1**: If you hover `SurfaceTexture::new()` then you can see that it expects a static reference. See below:

<div align="center">
<img src="./assets/img06.webp" alt="Hover on SurfaceTexture::new() showing it expects W = &'static Window" width="450" loading="lazy"/><br/>
<span><code>SurfaceTexture::new()</code> expects a <code>&'static Window</code></span>
</div>

This is where the `Box::leak()` comes into action. It converts a `Box<T>` into a `&'static T` reference intentionally creating a memory leak. It transfers ownership of the heap-allocated value (`Box::new(built_window)`) to "nobody," making it live forever (until the program ends).


**Point2**: When all the function calls are done, at the end of the `Event::Resumed` arm, we update the 2 variables `window` (the reference to the window) and `pixels` (the RGBA buffer) because we need them when we handle the other events. At this point, `built_window` has been moved into `Box`, then leaked. `window_ref` points to heap memory that will never be freed. I know, I'm not very proud...

**Point3**: In addition to all the levels of indirection between screen, buffer, universe... There is a last one. Indeed on high resolution screens (HiDPI) the logical size of the window may be 800x600 while the physical size is 1000x750. For example this is what happens on my system. On WIN11 you can right click on the screen and select `Display settings`. Here is what I can see on my system:

<div align="center">
<img src="./assets/img07.webp" alt="Windows display settings: scale 125 percent and resolution 2560 x 1600" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

Do you see the 125% scale factor. Now, when I run the sample code I read the following in the terminal:

<div align="center">
<img src="./assets/img08.webp" alt="Terminal running step_00_winit_029 which prints Scale factor : 1.25" width="450" loading="lazy"/><br/>
<span>HiDPI Scale Factor</span>
</div>





<!-- More information about the ControlFlow: https://docs.rs/winit/0.29.15/winit/event_loop/enum.ControlFlow.html -->





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Step 00: A Gentle Start II

Here, the end result is the same but we use Winit 0.30.

Try this:

* `cargo run -p step_00_winit_030`

No surprise. Same result:

<div align="center">
<img src="./assets/img09.webp" alt="Step_00_winit_030 window titled First try, filled entirely with blue" width="450" loading="lazy"/><br/>
<span>Blue Screen of Birth: A first window using Rust, Winit and Pixels</span>
</div>

Here is `Cargo.toml`

```toml
[package]
name = "step_00_winit_030"
version = "0.1.0"
edition = "2024"

[dependencies]
pixels = "0.15.0"
winit = { version = "0.30", features = ["rwh_06"] }
```

We are effectively using Winit 0.30 with pixels 0.15. However starting with Winit 0.30 we must specify the feature `rwh`. `rwh` stands for Raw Window Handle. With Winit 0.29 `rwh_05` is activated by default since it does not support `rwh_06`. Since I like to use latest versions I write `rwh_06`.

Here is the code. The components are the same (the end result is the same). However the organization of the code is different.




```rust
use pixels::{Pixels, SurfaceTexture};
use winit::{
    application::ApplicationHandler,
    event::WindowEvent,
    event_loop::{ActiveEventLoop, /*ControlFlow,*/ EventLoop},
    window::Window,
};

const WIDTH: u32 = 200;
const HEIGHT: u32 = 150;

type Error = Box<dyn std::error::Error>;
type Result<T> = std::result::Result<T, Error>;

#[derive(Default)]
struct App {
    window: Option<&'static Window>,
    pixels: Option<Pixels<'static>>,
}

fn main() -> Result<()> {
    let event_loop = EventLoop::new()?;
    let mut app = App::default();
    event_loop.run_app(&mut app)?;

    Ok(())
}

impl ApplicationHandler for App {
    fn resumed(&mut self, event_loop: &ActiveEventLoop) {

        let window = event_loop.create_window(Window::default_attributes().with_title("Step_00_winit_030: First try")).unwrap();

        let size = window.inner_size();
        let window_ref: &'static Window = Box::leak(Box::new(window));
        let surface = SurfaceTexture::new(size.width, size.height, window_ref);

        let pixels = Pixels::new(WIDTH, HEIGHT, surface).unwrap();

        self.window = Some(window_ref);
        self.pixels = Some(pixels);

        let scale_factor = window_ref.scale_factor();
        println!("Scale factor : {}", scale_factor);
    }

    fn window_event(&mut self, event_loop: &ActiveEventLoop, _: winit::window::WindowId, event: WindowEvent) {
        match event {
            WindowEvent::CloseRequested => {
                event_loop.exit();
            }

            WindowEvent::RedrawRequested => {
                if let Some(pixels) = &mut self.pixels {
                    let frame = pixels.frame_mut();

                    // Remplir tout en bleu
                    for spot in frame.chunks_exact_mut(4) {
                        spot[0] = 0x20; // R
                        spot[1] = 0x40; // G
                        spot[2] = 0xFF; // B
                        spot[3] = 0xFF; // A
                    }

                    pixels.render().unwrap();
                }

                if let Some(window) = &self.window {
                    window.request_redraw();
                }
            }

            _ => {}
        }
    }

    fn about_to_wait(&mut self, _: &ActiveEventLoop) {
        self.window.expect("Bug - Window should exist").request_redraw();
    }
}
```

### Comments
{: .no_toc }

With 0.30, Winit provides an `ApplicationHandler` trait that we implement. [As explained here](https://docs.rs/winit/latest/winit/application/trait.ApplicationHandler.html), it requires 2 [methods]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) : `resumed` and `window_event`.

Having this in mind, commenting the code is easy because we just need to move around all the pieces we already explained in the previous sample code. At the beginning we define our App as a struct which host the `window` and `pixels` fields. Then in the `main()` function once the `event_loop` is created and the `app` is defaulted, we run the application with the event loop (do you see the line `event_loop.run_app(&mut app)`?)

In the implementation of the trait `ApplicationHandler` for our `App` we respond to the events of interest (as we did before).

One point of **attention**. Make sure to understand that in `resumed()`, when we call `event_loop.create_window()`, this creates the window that we see on screen but its initial dimensions are not `WIDTH x HEIGHT`. If needed, do not hesitate to review the previous pipeline.

I really prefer this way of writing the code and starting with `Step_02` I will use Winit 0.30 most of the time.

Before that, let's see how we can "animate" the content of our universe with both versions of Winit (`winit 0.29` and `winit 0.30`).











<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

We have a window, a universe, and a first image on screen. In [Episode 01]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_01.md%}) we bring it to life: event loop, keystrokes, resizing, and the first living pattern.
