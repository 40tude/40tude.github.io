---
published: true
lang: en-US
layout: default
title: "Rust wgpu, Winit & Pixels: Pick the iGPU or dGPU - 00"
description: "Which GPU and backend does wgpu pick? With winit and pixels in Rust, choose the iGPU or dGPU, DX12 or Vulkan, and the VSync present mode."
image: docs/06_programmation/rust/017_game_of_life/assets/img00_gpu.webp
parent: Rust
#math: mathjax
nav_order: 425
date               : 2025-11-02 07:00:00
last_modified_date : 2026-12-14 01:51:58
---



# Rust, Winit & Pixels: Understanding GPU Selection and Performance
{: .no_toc }

A beginner-friendly guide to exploring GPU backends in Rust using Pixels, Winit, and wgpu.
{: .lead }




<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is still under construction 🚧</b></span>
</h2> -->




## This is Episode 00
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **2 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/017_game_of_life/gpu.md%}) **(you are here)**: `Pixels::new()` versus `PixelsBuilder`, what `wgpu` and a backend are, the automatic mode, then asking for a high-performance GPU and a presentation mode.
> * [Episode 01]({%link docs/06_programmation/rust/017_game_of_life/gpu_01.md%}): The third level of control (forcing the backend), the resize problem, benchmarks, and which method to use.


## TL;DR
{: .no_toc }

<!-- * For beginners -->
<!-- * GPU, Winit and Pixels -->
* `Pixels::new()` is great for prototypes - it just works
* `PixelsBuilder` gives us power with more responsibility
* Always handle `WindowEvent::Resized` when using `PixelsBuilder`
* Backend choice matters:
    * DX12: Windows-only
    * Vulkan: cross-platform
* GPU selection is a hint, not a command
* Enable logging to debug GPU/backend selection
* The Rust workspace is on [GitHub](https://github.com/40tude/rust_game_of_life)
* I use VSCode + Win11 (not tested elsewhere)

<div align="center">
<img src="./assets/img00_gpu.webp" alt="Poster with the Rust logo and a graphics card, titled GPU Backend Benchmark, with the words pixels, winit, wgpu" width="900" loading="lazy"/><br/>
<span>Rust, Winit & Pixels: Understanding GPU Selection and Performance.</span>
</div>



## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}







<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Introduction
Initially, this post was "Step 11" of the post about [Game of Life, Winit and Pixels]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_00.md%}) but the section became way too long so I made a dedicated post. To give you some context, imagine you're writing a Rust+Winit+Pixels application and you want to better understand what's going on with the GPU.

For example, which board is used? How the selection is made? Can I force one board to be used? What is a backend? What is the `wgpu` crate? What can I expect in terms of performances?

Before we dive into the subject, let's get in sync about **my** configuration because results will be different on yours (you might be running Linux with 3 video boards).
* I use a [laptop]({%link docs/04_windows/007_choix_de_mon_prochain_pc_2023/choix_de_mon_prochain_pc_2023.md%}) with 2 video boards
* To check your hardware config you can `WIN+X` then select `Device manager` then select `Video boards` in the tree:

<div align="center">
<img src="./assets/img26_4.webp" alt="Windows Device Manager, display adapters: Intel Iris Xe Graphics and NVIDIA GeForce RTX 3070 Ti Laptop GPU" width="450" loading="lazy"/><br/>
<!-- <span>cargo run -p step_11 --example demo_00</span> -->
</div>

Now, let's check the status of DirectX. To do so you can use one of the 2 commands below:

```powershell
dxdiag
dxdiag /t "./dxdiag.txt"
```

<div align="center">
<img src="./assets/img36.webp" alt="DirectX Diagnostic Tool on the 5PRO laptop: Windows 11 Pro, i7-12700H, 32 GB RAM, DirectX 12 framed in red" width="450" loading="lazy"/><br/>
<span>dxdiag</span>
</div>

**Don't use** this command:
* `Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\DirectX" | Select-Object Version`
* It reports obsolete information.


It is time to get the project from [GitHub](https://github.com/40tude/rust_game_of_life), open it in VSCode and let's check everything is in place.

To do so, follow me blindly and once in VSCode, open a terminal (CTRL+ù on FR keyboard) then enter the command : `cargo run -p step_11 --example demo_00`

You should see a blue window like the one below and some logging messages in the terminal.

<div align="center">
<img src="./assets/img26_09.webp" alt="Step 11 GPU Version 00 window filled with blue" width="450" loading="lazy"/><br/>
<span><code>cargo run -p step_11 --example demo_00</code></span>
</div>


If it is the case, welcome on board, everything seems to be in place. Now we can talk...

The Rust workspace includes many different packages : `00_winit_029`, `05`, `15`... `99_rle_downloader`
* **Optional:** If you know how to manage a Rust workspace you can delete all the subdirectories except the one named **`11`**. Don't forget to edit the `Cargo.toml` at the root of the directory tree.

Open the directory `11`. It should look like this:

<div align="center">
<img src="./assets/img26_08.webp" alt="Explorer tree of package 11 with examples demo_00.rs to demo_05.rs, shader.wgsl, Cargo.toml and README.md" width="225" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


Since I plan to have more than one test, I use a feature I really like in Rust packages. I put the source code of the different experiments in the `examples/` directory. And look, there is not even a `src/` directory in this package. This also explains why we need the command below to run the experiment:

```powershell
cargo run -p step_11 --example demo_00
```
* `-p`: indicates that we run the code from the package named `step_11`. The directory name is `11` but the name of the package is`step_11`.
* `--example demo_00`: points the source code to build and run


Last point to check before we take off. Open `11/Cargo.toml`. It should look like:

```toml
[package]
name = "step_11"
version = "0.1.0"
edition = "2024"

[dependencies]
env_logger = "0.11.8"
pixels = "0.15"
winit = { version = "0.30", features = ["rwh_06"] }
```

In our experiments we need to see the log messages from the `wgpu` crate so we need to have the `env_logger` crate in `Cargo.toml`.
In addition, as explained in the [initial post]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_00.md%}) I use `Pixels 0.15` and `Winit 0.30` — both in their latest version (in Nov 2025).

OK... Now, having all this in mind let's see what happens on **my** system and don't be surprised if the results differ on yours.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## `demo_00.rs`

* Run, again, the code with this command: `cargo run -p step_11 --example demo_00`
* You can test this command: `$env:RUST_LOG='wgpu_core=trace'; cargo run -p step_11 --example demo_00; Remove-Item env:RUST_LOG`




<div align="center">
<img src="./assets/img26_0.webp" alt="demo_00 blue window, the log shows wgpu picked the Vulkan adapter on the Intel Iris Xe Graphics" width="450" loading="lazy"/><br/>
<span><code>cargo run -p step_11 --example demo_00</code></span>
</div>


Above I moved the window close to the terminal so that we can read a part of the logs. Click on the image above to enlarge it and read the text in the red rectangles.

The code source I use for the experiments is a copy of the first one I had in the [initial post]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_00.md%}) when I started to use `winit 0.30`. It is supposed to be short (less than 70 LOC) and easy to understand. Here it is:

```rust
use pixels::{Pixels, SurfaceTexture};
use winit::{
    application::ApplicationHandler,
    event::WindowEvent,
    event_loop::{ActiveEventLoop, ControlFlow, EventLoop},
    window::Window,
};

const WIDTH: u32 = 200;
const HEIGHT: u32 = 150;

pub type Error = Box<dyn std::error::Error>;
pub type Result<T> = std::result::Result<T, Error>;

#[derive(Default)]
struct App {
    window: Option<&'static Window>,
    pixels: Option<Pixels<'static>>,
}

impl ApplicationHandler for App {
    fn resumed(&mut self, event_loop: &ActiveEventLoop) {
        let window = event_loop.create_window(Window::default_attributes().with_title("Step 11: GPU Version 00")).unwrap();
        let window_ref: &'static Window = Box::leak(Box::new(window));
        let size = window_ref.inner_size();
        let surface = SurfaceTexture::new(size.width, size.height, window_ref);
        let pixels = Pixels::new(WIDTH, HEIGHT, surface).unwrap();
        self.window = Some(window_ref);
        self.pixels = Some(pixels);
    }

    fn window_event(&mut self, event_loop: &ActiveEventLoop, _: winit::window::WindowId, event: WindowEvent) {
        match event {
            WindowEvent::CloseRequested => event_loop.exit(),
            WindowEvent::RedrawRequested => {
                if let Some(pixels) = &mut self.pixels {
                    let frame = pixels.frame_mut();
                    for pixel in frame.chunks_exact_mut(4) {
                        pixel[0] = 0x20; // R
                        pixel[1] = 0x40; // G
                        pixel[2] = 0xFF; // B
                        pixel[3] = 0xFF; // A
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

fn main() -> Result<()> {
    env_logger::Builder::from_env(env_logger::Env::default().default_filter_or("wgpu_core=info,wgpu_hal=warn,wgpu=warn")).init();

    let event_loop = EventLoop::new()?;
    event_loop.set_control_flow(ControlFlow::Poll);

    let mut app = App::default();
    event_loop.run_app(&mut app)?;

    Ok(())
}
```
The explanations are available in this [page]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_00.md%}#step-00-a-gentle-start-ii)

Here, I just add the [call]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) `env_logger::Builder::from_env(...)` at the very beginning of the `main()` [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure).


```rust
fn main() -> Result<()> {
    env_logger::Builder::from_env(env_logger::Env::default().default_filter_or("wgpu_core=info,wgpu_hal=warn,wgpu=warn")).init();

    let event_loop = EventLoop::new()?;
    event_loop.set_control_flow(ControlFlow::Poll);

    let mut app = App::default();
    event_loop.run_app(&mut app)?;

    Ok(())
}
```

If you open the source (`11/examples/demo_00.rs`) don't be surprised if there are many comment lines with no text. This will help us later to compare the different source code.

Below are the messages I can read in the VSCode's terminal.

```powershell
[2025-10-31T16:56:19Z WARN  wgpu_hal::vulkan::instance] InstanceFlags::VALIDATION requested, but unable to find layer: VK_LAYER_KHRONOS_validation
[2025-10-31T16:56:19Z WARN  wgpu_hal::dx12::instance] Unable to enable D3D12 debug interface: 0x887A002D
[2025-10-31T16:56:19Z WARN  wgpu_hal::auxil::dxgi::factory] Unable to enable DXGI debug interface: 0x887A002D
[2025-10-31T16:56:19Z INFO  wgpu_core::instance] Adapter Vulkan AdapterInfo { name: "Intel(R) Iris(R) Xe Graphics", vendor: 32902, device: 18086, device_type: IntegratedGpu, driver: "Intel Corporation", driver_info: "Intel driver", backend: Vulkan }
```

The `WARN`ings from `wgpu` are expected when debug layers are not installed (my case). They indicate that Vulkan or DirectX validation layers are missing, not that something is wrong. By default, `wgpu` selected the integrated Intel GPU ("Intel Iris Xe") as the rendering device. This is normal behavior on systems with multiple GPUs. At the end of the last line we can read that the `backend` used is Vulkan.

OK... My laptop cost 2M$ and I'm not able to use the NVIDIA GPU? Interesting...














<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Defining the words `wgpu` and `backend`

<!-- **Looks like I’m the master of the world… Mwahahaha! I control everything...** OK, calm down and let's look at the MOF (making of). For what I understand, when working with `wgpu` and the `pixels` crates, there are multiple layers of control over which GPU and graphics backend our application uses. It is similar to what I learn a looooong time ago with OpenGL.

So before we can mode on we need to agree on the terms and conditions... -->

Before we can go further, let's define these 2 important words. A `backend` is the native graphics API that `wgpu` uses to communicate with the GPU. The situation looks like:

```
Your Rust code (Rust + wgpu) <-- see wgpu
         ↓
     [Translation]
         ↓
Backend (DX12 or Vulkan) <-- see backend
         ↓
     GPU driver
         ↓
Physical GPU (Intel Iris or NVIDIA)
```

The GPU doesn’t understand Rust nor `wgpu` directly. It understands specific graphics APIs. Choosing a `backend` doesn’t change **which GPU** is used (Intel vs NVIDIA) — it changes **how** `wgpu` communicates with it.

`wgpu` is an **abstraction layer**. Go back to the last logging messages and read again. Do you see `[2025-10-31T16:56:19Z WARN  wgpu_hal::vulkan::instance]` where `wgpu_hal` has nothing to do with "2001: a space odyssey" but stands for "**H**ardware **A**bstraction **L**ayer"

* We write `wgpu` code (identical for all platforms)
* `wgpu` translates it to the chosen `backend` (DX12, Vulkan, Metal, OpenGL…)
* The `backend` talks to the GPU driver
* The driver controls the physical GPU


<div align="center">
<img src="./assets/img26_11.webp" alt="The book OpenGL SuperBible, the complete guide to OpenGL programming for Windows NT and Windows 95, on a desk" width="450" loading="lazy"/><br/>
<span>Do you remember OpenGL?</span>
</div>


### The 2 main `backends` on Windows 11 (my case)

1. **DirectX 12 (DX12)**
   * Developed by Microsoft for Windows
   * Native and optimized for the Windows ecosystem
   * The GPU understands DirectX 12 commands
   * NVIDIA/Intel drivers are heavily tuned for DX12 on Windows

2. **Vulkan**
   * Graphics API from the Khronos Group
   * Open, cross-platform (Windows, Linux, Android)
   * Same code runs on Windows, Linux, Android
   * Potentially offers more control and performance
   * The GPU understands Vulkan commands
   * Requires Vulkan drivers to be installed

### `backends` available on other platforms**

* **Metal** (macOS, iOS) – Apple’s graphics API
* **WebGPU** – for web browsers
* **OpenGL** – old cross-platform standard (available on WIN11)














<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Back to `demo_00.rs`, the first level of control

Here we are in **automatic mode** and in a context where we want to learn more about the GPU, the line of code of interest is this one (check the `resumed()` [method]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure)):

```rust
let pixels = Pixels::new(WIDTH, HEIGHT, surface).unwrap();
```

With this single line:
- `wgpu` automatically selects the "best" backend for our platform
- `wgpu` automatically selects the "best" GPU adapter
- Default presentation mode (Fifo/vsync)
- Automatic surface resize handling (works well in most cases)


**Backend priority on Windows:**
1. Vulkan (if available and working)
2. DX12 (fallback)
3. DX11 (last resort)

**GPU priority:**
- Prefers **integrated GPU** (lower power consumption)
    - `Intel Iris Xe` in my case
    - The `NVIDIA GeForce RTX 3070 Ti` is called the **discrete GPU**

**Pros:**
- Automatic mode, simple, works out of the box
- Less code to write
- Handles resize events automatically with Vulkan

**Cons:**
- No control over which GPU or backend
- Does not use my expensive and high-performance GPU (NVIDIA)












<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## `demo_01.rs`

* Run the experiment with this command: `cargo run -p step_11 --example demo_01`



<div align="center">
<img src="./assets/img26_1.webp" alt="demo_01 blue window, the log now shows the Vulkan adapter on the NVIDIA GeForce RTX 3070 Ti Laptop GPU" width="450" loading="lazy"/><br/>
<span><code>cargo run -p step_11 --example demo_01</code></span>
</div>

Cool, I'm able to select the NVIDIA GPU.

```powershell
[2025-10-31T17:27:53Z WARN  wgpu_hal::vulkan::instance] InstanceFlags::VALIDATION requested, but unable to find layer: VK_LAYER_KHRONOS_validation
[2025-10-31T17:27:53Z WARN  wgpu_hal::dx12::instance] Unable to enable D3D12 debug interface: 0x887A002D
[2025-10-31T17:27:53Z WARN  wgpu_hal::auxil::dxgi::factory] Unable to enable DXGI debug interface: 0x887A002D
[2025-10-31T17:27:54Z INFO  wgpu_core::instance] Adapter Vulkan AdapterInfo { name: "NVIDIA GeForce RTX 3070 Ti Laptop GPU", vendor: 4318, device: 9440, device_type: DiscreteGpu, driver: "NVIDIA", driver_info: "566.14", backend: Vulkan }
```

The last `INFO` line confirms that `wgpu` now chose the `NVIDIA GeForce RTX 3070 Ti` hardware and is using the `Vulkan` backend.




<div align="center">
<img src="./assets/img26_2.webp" alt="demo_01 window after a resize: the blue area no longer fills the window, black bands appear" width="450" loading="lazy"/><br/>
<span>Ooops... I tried to resize the window</span>
</div>

Not so cool... Indeed when I resize the window, the blue background seems to be "freezed in place".


Compared to `demo_00.rs`, I added `use pixels::wgpu;` at the top of the code then all the changes are in the `resumed()` method:

```rust
fn resumed(&mut self, event_loop: &ActiveEventLoop) {
        let window = event_loop.create_window(Window::default_attributes().with_title("Step 11: GPU use request_adapter_options")).unwrap();
        let window_ref: &'static Window = Box::leak(Box::new(window));
        let size = window_ref.inner_size();
        let surface = SurfaceTexture::new(size.width, size.height, window_ref);

        let mut builder = PixelsBuilder::new(WIDTH, HEIGHT, surface);

        // Prefer the high-perf discrete GPU
        builder = builder.request_adapter_options(wgpu::RequestAdapterOptions {
            power_preference: wgpu::PowerPreference::HighPerformance,
            compatible_surface: None,
            force_fallback_adapter: false,
        });

        let mut pixels = builder.build().expect("create pixels");

        pixels.set_present_mode(wgpu::PresentMode::Fifo);

        self.window = Some(window_ref);
        self.pixels = Some(pixels);
    }
```

More specifically the changes are concentrated in these 3 lines of code:

```rust
let mut builder = PixelsBuilder::new(WIDTH, HEIGHT, surface);
builder = builder.request_adapter_options(wgpu::RequestAdapterOptions {
    power_preference: wgpu::PowerPreference::HighPerformance,
    compatible_surface: None,
    force_fallback_adapter: false,
});
let mut pixels = builder.build().expect("create pixels");
```
* With `PixelsBuilder::new()` we instantiate "something" which helps us to create the customized pixel buffer we need.
* Then we set the options we want. One of interest here is `power_preference`. When set to `wgpu::PowerPreference::HighPerformance` the builder will try to use the discrete GPU rather than the integrated one (`wgpu::PowerPreference::LowPower`)
* Once the attributes are set, we ask the factory method to give us the customized pixel we want
* The pixel buffer is then used in the rest of the code as it was in `demo_00.rs`.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Explaining `wgpu::PresentMode`

The penultimate line of the `resume()` method above is new. It is not necessary here because I use the default value (`wgpu::PresentMode::Fifo`). However it is a good opportunity to talk about the different `wgpu::PresentMode` available.

First, find the line in the previous source code.

```rust
pixels.set_present_mode(wgpu::PresentMode::Fifo);
```

When we call `pixels.render()`, `wgpu` sends our image to the GPU, which displays it via the **swap chain**.
The swap chain is a queue of images between the GPU and the screen.
The `wgpu::PresentMode` controls when these images are sent to the screen, and whether to wait for vertical synchronization (vsync).



### Fifo (Default - VSync ON)
{: .no_toc }

Each image is displayed at the screen refresh rate, often 60 Hz.
The GPU renders to a buffer while the screen displays the previous image.
When the screen is ready (new “vertical blank”), the new image is presented.

* Advantages:
    * No tearing (tearing happens when the screen displays two frames partially).
    * Lower power consumption
    * Stable and compatible everywhere (WebGPU requires Fifo at a minimum).
* Disadvantages:
    * FPS is limited to the screen refresh rate (60Hz typically, 100Hz on my system)
    * Low latency (~1 frame).

Ideal for stable “visual” apps, games, and to save GPU power.



### Immediate (VSync OFF)
{: .no_toc }

The GPU displays each frame immediately, without waiting for the next screen refresh.

* Advantages:
    * Allows us to measure the actual performance of the GPU pipeline (maximum frames per second).
    * Reduction in perceived latency (useful for benchmarking or ultra-fast interactive rendering).
* Disadvantages:
    * Risk of tearing.
    * Higher GPU consumption (since it runs without pause).
    * Not always supported depending on the backend or card (`wgpu` then automatically switches to Fifo).

Excellent for benchmarks or performance tests.


Can I use the `Immediate` presentation mode once I called `let pixels = Pixels::new()`, the first automatic and easy way of doing? Yes you can.

* Run the experiment with this command: `cargo run -p step_11 --example demo_00bis`
* Check out the log. You should see : "Present mode: Immediate"




### Mailbox (Triple buffering)
{: .no_toc }

- Low latency with reduced tearing
- Higher GPU usage than Fifo
- Best for competitive games, low-latency apps



### AutoVsync / AutoNoVsync
{: .no_toc }

- Platform-specific automatic selection





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Back to `demo_01.rs`, the second level of control

```rust
let mut builder = PixelsBuilder::new(WIDTH, HEIGHT, surface);
builder = builder.request_adapter_options(wgpu::RequestAdapterOptions {
    power_preference: wgpu::PowerPreference::HighPerformance,
    compatible_surface: None,
    force_fallback_adapter: false,
});
let mut pixels = builder.build().expect("create pixels");
```

Play the game. In VSCode open `demo_00.rs` and `demo_01.rs` side by side and check the modifications.

<div align="center">
<img src="./assets/img26_5.webp" alt="demo_00.rs and demo_01.rs side by side: demo_01 uses PixelsBuilder with request_adapter_options and HighPerformance" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

Alternatively you can right click on `demo_00.rs` and select `Select For Compare`. Then right click on `demo_01.rs` and select `Compare with Selected`. However, in this particular case, I prefer the first method of comparaison.

**What happens:**
- Backend selection is still automatic. Here Vulkan.
- The GPU selection is **influenced** by `power_preference`
  - `HighPerformance` → prefers the discrete GPU (NVIDIA)
  - `LowPower` → prefers the integrated GPU (Intel Iris)

**Important notes:**
- `power_preference` is a **hint**, not a guarantee
- `wgpu` may still choose the integrated GPU if:
  - The discrete GPU driver has issues
  - The backend doesn't support it properly
  - Compatibility requirements override the preference

**Resize behavior:**
- Based on the tests, it seems I need to manually handle `WindowEvent::Resized`
- Indeed, with this combination (Vulkan/NVIDIA) the blue area won't resize


















<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## To Be Continued

We now know how to let `wgpu` decide with `Pixels::new()`, and how to ask `PixelsBuilder` for a high-performance GPU and a presentation mode. In [Episode 01]({%link docs/06_programmation/rust/017_game_of_life/gpu_01.md%}) we take the third level of control, forcing the backend, then we look at the resize problem, run some benchmarks, and decide which method to use.
