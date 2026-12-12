---
published: true
lang: en-US
layout: default
title: "Rust, Winit & Pixels: Understanding GPU Selection and Performance - 01"
description: "Rust, Winit and Pixels, episode 01: forcing the wgpu backend with PixelsBuilder, the resize problem, backend benchmarks, and which method to use."
image: docs/06_programmation/rust/017_game_of_life/assets/img00_gpu.webp
parent: Rust
#math: mathjax
nav_order: 426
date               : 2025-11-02 07:00:00
last_modified_date : 2026-12-12 22:16:39
---



# Rust, Winit & Pixels: Understanding GPU Selection and Performance
{: .no_toc }

Rust, Winit and Pixels, episode 01: forcing the wgpu backend with PixelsBuilder, the resize problem, backend benchmarks, and which method to use.
{: .lead }



## This is Episode 01
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **2 episodes**.
>
> * [Episode 00]({%link docs/06_programmation/rust/017_game_of_life/gpu.md%}): `Pixels::new()` versus `PixelsBuilder`, what `wgpu` and a backend are, the automatic mode, then asking for a high-performance GPU and a presentation mode.
> * [Episode 01]({%link docs/06_programmation/rust/017_game_of_life/gpu_01.md%}) **(you are here)**: The third level of control (forcing the backend), the resize problem, benchmarks, and which method to use.


## TL;DR
{: .no_toc }

* In [Episode 00]({%link docs/06_programmation/rust/017_game_of_life/gpu.md%}) we let `wgpu` decide with `Pixels::new()`, then asked `PixelsBuilder` for a high-performance GPU and a presentation mode
* Now we force the backend, fix the resize problem, and benchmark the backends
* GPU selection is a hint, not a command
* Always handle `WindowEvent::Resized` when using `PixelsBuilder`
* The Rust workspace is on [GitHub](https://github.com/40tude/rust_game_of_life)

<div align="center">
<img src="./assets/img00_gpu.webp" alt="Poster with the Rust logo and a graphics card, titled GPU Backend Benchmark, with the words pixels, winit, wgpu" width="900" loading="lazy"/><br/>
<span>Rust, Winit & Pixels: Understanding GPU Selection and Performance.</span>
</div>


## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




## `demo_02.rs`, the third level of control
* Run the experiment with this command: `cargo run -p step_11 --example demo_02`

<div align="center">
<img src="./assets/img26_3.webp" alt="demo_02 blue window, the log shows the Dx12 backend on the NVIDIA GeForce RTX 3070 Ti Laptop GPU" width="450" loading="lazy"/><br/>
<span><code>cargo run -p step_11 --example demo_02</code></span>
</div>

I selected the `NVIDIA` board and the `backend`. Now it is `Dx12` while is was `Vulkan` until now. Resizing the window seems to be working.

```powershell
[2025-10-31T17:46:54Z WARN  wgpu_hal::dx12::instance] Unable to enable D3D12 debug interface: 0x887A002D
[2025-10-31T17:46:54Z WARN  wgpu_hal::auxil::dxgi::factory] Unable to enable DXGI debug interface: 0x887A002D
[2025-10-31T17:46:55Z INFO  wgpu_core::instance] Adapter Dx12 AdapterInfo { name: "NVIDIA GeForce RTX 3070 Ti Laptop GPU", vendor: 4318, device: 9440, device_type: DiscreteGpu, driver: "", driver_info: "", backend: Dx12 }
[2025-10-31T17:46:55Z WARN  wgpu_core::instance] Missing downlevel flags: DownlevelFlags(VERTEX_AND_INSTANCE_INDEX_RESPECTS_RESPECTIVE_FIRST_VALUE_IN_INDIRECT_DRAW)
    The underlying API or device in use does not support enough features to be a fully compliant implementation of WebGPU. A subset of the features can still be used. If you are running this program on native and not in a browser and wish to limit the features you use to the supported subset, call Adapter::downlevel_properties or Device::downlevel_properties to get a listing of the features the current platform supports.
[2025-10-31T17:46:55Z WARN  wgpu_core::instance] DownlevelCapabilities {
        flags: DownlevelFlags(
            COMPUTE_SHADERS | FRAGMENT_WRITABLE_STORAGE | INDIRECT_EXECUTION | BASE_VERTEX | READ_ONLY_DEPTH_STENCIL | NON_POWER_OF_TWO_MIPMAPPED_TEXTURES | CUBE_ARRAY_TEXTURES | COMPARISON_SAMPLERS | INDEPENDENT_BLEND | VERTEX_STORAGE | ANISOTROPIC_FILTERING | FRAGMENT_STORAGE | MULTISAMPLED_SHADING | DEPTH_TEXTURE_AND_BUFFER_COPIES | WEBGPU_TEXTURE_FORMAT_SUPPORT | BUFFER_BINDINGS_NOT_16_BYTE_ALIGNED | UNRESTRICTED_INDEX_BUFFER | FULL_DRAW_INDEX_UINT32 | DEPTH_BIAS_CLAMP | VIEW_FORMATS | UNRESTRICTED_EXTERNAL_TEXTURE_COPIES | SURFACE_VIEW_FORMATS | NONBLOCKING_QUERY_RESOLVE,
        ),
        limits: DownlevelLimits,
        shader_model: Sm5,
    }
```


Read the third line. `wgpu` is successfully initialized with the `DirectX 12` backend. The selected adapter is the `NVIDIA GeForce RTX 3070 Ti` (see `DiscreteGpu`). Dx12 debug layers are not installed, which only affects developer diagnostics. "Downlevel" warnings indicate that some optional WebGPU features are not fully supported by the DX12 `backend`, but this does not affect normal rendering or compute shader usage.





In `resumed()`, the line of code of interest are the ones below:

```rust
let mut builder = PixelsBuilder::new(WIDTH, HEIGHT, surface);
builder = builder.request_adapter_options(wgpu::RequestAdapterOptions {
    power_preference: wgpu::PowerPreference::HighPerformance,
    compatible_surface: None,
    force_fallback_adapter: false,
});

builder = builder.wgpu_backend(wgpu::Backends::DX12); // wgpu::Backends::VULKAN

let mut pixels = builder.build().expect("create pixels");
```

Compared to `demo_01.rs` only one line was added :

```rust
builder = builder.wgpu_backend(wgpu::Backends::DX12); // wgpu::Backends::VULKAN
```

**What happens:**
- GPU: still influenced by `power_preference`
- Backend: **explicitly forced** to DX12 (or Vulkan)

















<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## About the Resize Problem
To tell the truth I'm NOT 110% sure...

### Why demo_00 works without resize handling:
{: .no_toc }

```rust
let pixels = Pixels::new(WIDTH, HEIGHT, surface).unwrap();
```

* It uses Vulkan with default configuration
* In this case, it *seems* that the automatic resize handling is enabled







### Why demo_01 require resize handling and NOT demo_02 ?
{: .no_toc }

```rust
let pixels = PixelsBuilder::new(...)
    .request_adapter_options(...) // Custom options
    .build().unwrap();
```
* With Vulkan Custom configuration *seems* to disable some automatic behaviors
* We now must explicitly handle resizes
* With Dx12 it *seems* there is no need to handle the resizes but I recommend to double check if the window content behaves as expected

I would like to propose this **rule of thumb:** If the window can be resized, when we use `PixelsBuilder` with custom options, always handle `WindowEvent::Resized`.


<!-- ##### The solution for all PixelsBuilder cases:
```rust
fn window_event(&mut self, event_loop: &ActiveEventLoop, _: winit::window::WindowId, event: WindowEvent) {
    match event {
        WindowEvent::Resized(new_size) => {
            if let Some(pixels) = &mut self.pixels {
                if new_size.width > 0 && new_size.height > 0 {
                    pixels.resize_surface(new_size.width, new_size.height).unwrap();
                }
            }
        }
        WindowEvent::RedrawRequested => {
            // ... rendering code
        }
        // ...
    }
}
``` -->



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Benchmarks ?

One word of caution. For example with my system I must make sure
* Run the Release version of the code
* To plug the 300W power supply and not the much smaller Ugreen 140W I use to have on the USB PD port
* To check that the PC is not in quiet mode
* For the last benchmark, make sure the pipeline goes directly to the board. See below:

<div align="center">
<img src="./assets/img26_8.webp" alt="NVIDIA Control Panel, Manage display mode: NVIDIA GPU only selected" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

You can learn more about how Optimus works in the video below and [Jarrod'sTech channel](https://www.youtube.com/@JarrodsTech).

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/h73dFLZgfh4?si=8jAs89dxCwvxyQmm" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
    <div style="position: relative; padding-bottom: 56.25%; height: 0;">
        <iframe loading="lazy"
        src="https://www.youtube.com/embed/h73dFLZgfh4"
        title=""
        style="position: absolute; inset: 0; width: 100%; height: 100%;"
        allowfullscreen>
        </iframe>
    </div>
    <figcaption style="text-align: center;"></figcaption>
</figure>




### First attempt
{: .no_toc }

* `cargo run -p step_11 --release --example demo_03`

Here are the log I get

```powershell
cargo run -p step_11 --release --example demo_03
   Compiling step_11 v0.1.0 (C:\Users\phili\OneDrive\Documents\Programmation\rust\14_game_of_life\11)
    Finished `release` profile [optimized] target(s) in 1.03s
     Running `target\release\examples\demo_03.exe`
[2025-11-03T00:30:50Z INFO  wgpu_core::instance] Adapter Dx12 AdapterInfo { name: "NVIDIA GeForce RTX 3070 Ti Laptop GPU", vendor: 4318, device: 9440, device_type: DiscreteGpu, driver: "", driver_info: "", backend: Dx12 }
[2025-11-03T00:30:50Z WARN  wgpu_core::instance] Missing downlevel flags: DownlevelFlags(VERTEX_AND_INSTANCE_INDEX_RESPECTS_RESPECTIVE_FIRST_VALUE_IN_INDIRECT_DRAW)
    The underlying API or device in use does not support enough features to be a fully compliant implementation of WebGPU. A subset of the features can still be used. If you are running this program on native and not in a browser and wish to limit the features you use to the supported subset, call Adapter::downlevel_properties or Device::downlevel_properties to get a listing of the features the current platform supports.
[2025-11-03T00:30:50Z WARN  wgpu_core::instance] DownlevelCapabilities {
        flags: DownlevelFlags(
            COMPUTE_SHADERS | FRAGMENT_WRITABLE_STORAGE | INDIRECT_EXECUTION | BASE_VERTEX | READ_ONLY_DEPTH_STENCIL | NON_POWER_OF_TWO_MIPMAPPED_TEXTURES | CUBE_ARRAY_TEXTURES | COMPARISON_SAMPLERS | INDEPENDENT_BLEND | VERTEX_STORAGE | ANISOTROPIC_FILTERING | FRAGMENT_STORAGE | MULTISAMPLED_SHADING | DEPTH_TEXTURE_AND_BUFFER_COPIES | WEBGPU_TEXTURE_FORMAT_SUPPORT | BUFFER_BINDINGS_NOT_16_BYTE_ALIGNED | UNRESTRICTED_INDEX_BUFFER | FULL_DRAW_INDEX_UINT32 | DEPTH_BIAS_CLAMP | VIEW_FORMATS | UNRESTRICTED_EXTERNAL_TEXTURE_COPIES | SURFACE_VIEW_FORMATS | NONBLOCKING_QUERY_RESOLVE,
        ),
        limits: DownlevelLimits,
        shader_model: Sm5,
    }
FPS (Fifo): 240.1
FPS (Fifo): 222.3
FPS (Fifo): 241.1
FPS (Fifo): 240.1
FPS (Fifo): 222.8
```
This should not be a surprise since my screen frequency is 240Hz. This means that if the code is able to do what it has to do in less than 1/240 second then the maximum FPS will be 240 Hz. Remember here the code is basic: it uses a for loop to fill the background of the window with blue cells. It could be optimized but I want to keep the code of the [initial article]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_00.md%}).

<div align="center">
<img src="./assets/img26_9.webp" alt="Windows advanced display settings: internal display at 2560 x 1600, 240 Hz refresh rate" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

The code is similar to the previous ones but I added FPS counting capabilities and some comments to easily change the GPU, the backend and the presentation mode. In addition, when creating the window, I use `.with_resizable(false)` to make sure the window cannot be resized while the test is running. This will help to compare apples with apples.

The log above can be summarized in one line:

```
NVIDIA   DX12    Immediate   Average FPS = 240
```

Now if I change the presentation mode to immediate I get:

```
cargo run -p step_11 --release --example demo_03
   Compiling step_11 v0.1.0 (C:\Users\phili\OneDrive\Documents\Programmation\rust\14_game_of_life\11)
    Finished `release` profile [optimized] target(s) in 1.27s
     Running `target\release\examples\demo_03.exe`
[2025-11-03T00:27:37Z INFO  wgpu_core::instance] Adapter Dx12 AdapterInfo { name: "NVIDIA GeForce RTX 3070 Ti Laptop GPU", vendor: 4318, device: 9440, device_type: DiscreteGpu, driver: "", driver_info: "", backend: Dx12 }
[2025-11-03T00:27:37Z WARN  wgpu_core::instance] Missing downlevel flags: DownlevelFlags(VERTEX_AND_INSTANCE_INDEX_RESPECTS_RESPECTIVE_FIRST_VALUE_IN_INDIRECT_DRAW)
    The underlying API or device in use does not support enough features to be a fully compliant implementation of WebGPU. A subset of the features can still be used. If you are running this program on native and not in a browser and wish to limit the features you use to the supported subset, call Adapter::downlevel_properties or Device::downlevel_properties to get a listing of the features the current platform supports.
[2025-11-03T00:27:37Z WARN  wgpu_core::instance] DownlevelCapabilities {
        flags: DownlevelFlags(
            COMPUTE_SHADERS | FRAGMENT_WRITABLE_STORAGE | INDIRECT_EXECUTION | BASE_VERTEX | READ_ONLY_DEPTH_STENCIL | NON_POWER_OF_TWO_MIPMAPPED_TEXTURES | CUBE_ARRAY_TEXTURES | COMPARISON_SAMPLERS | INDEPENDENT_BLEND | VERTEX_STORAGE | ANISOTROPIC_FILTERING | FRAGMENT_STORAGE | MULTISAMPLED_SHADING | DEPTH_TEXTURE_AND_BUFFER_COPIES | WEBGPU_TEXTURE_FORMAT_SUPPORT | BUFFER_BINDINGS_NOT_16_BYTE_ALIGNED | UNRESTRICTED_INDEX_BUFFER | FULL_DRAW_INDEX_UINT32 | DEPTH_BIAS_CLAMP | VIEW_FORMATS | UNRESTRICTED_EXTERNAL_TEXTURE_COPIES | SURFACE_VIEW_FORMATS | NONBLOCKING_QUERY_RESOLVE,
        ),
        limits: DownlevelLimits,
        shader_model: Sm5,
    }
FPS (Fifo): 699.1
FPS (Fifo): 2423.8
FPS (Fifo): 3482.3
FPS (Fifo): 3740.3
FPS (Fifo): 3812.9
FPS (Fifo): 3736.0
FPS (Fifo): 3420.1
FPS (Fifo): 3736.8

```

```
NVIDIA   DX12    Immediate   Average FPS = 3700
```

One could argue that the `println!()` in the console "break" the bench. Indeed the print is not asynchronous. This is why I wrote a smarter version of the initial bench but the results, at this point, are not significantly different. To give it a try run the command below:

* `cargo run -p step_11 --release --example demo_03bis`

Here are the results I get when I run `demo_03` then `demo_03bis`

<div align="center">
<img src="./assets/img26_10.webp" alt="demo_03 and demo_03bis on the Intel GPU: about 1200 to 1300 FPS in both Fifo and Immediate modes" width="450" loading="lazy"/><br/>
<span>Asynchronous and synchronous versions of the benchmark compared</span>
</div>

In the code of `demo_03bis.rs` the main changes are:

* Import added: `std::sync::mpsc` and `std::thread`
* New field in `App`. See `log_sender: mpsc::Sender<String>` to send messages
* In the `main()` [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure):
    * A channel is created: `mpsc::channel()`
    * Create a dedicated [thread]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#threads) that receives and displays messages asynchronously
* The `println!()` are replaced with asynchronous sends:
    * See `self.log_sender.send(message)`
    * They are non-blocking for the rendering thread


This said, let's try something more intensive and where we are sure the cache is updated each time.







### Second attempt
{: .no_toc }

* `cargo run -p step_11 --release --example demo_04`

<div align="center">
<img src="./assets/img26_7.webp" alt="demo_04 GPU Benchmark window with a rainbow diagonal pattern, about 97 FPS at 800x600" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

If I select Integrated GPU, Vulkan backend and Fifo presentation mode here is what I get:

```
==================================================
BENCHMARK COMPLETE
==================================================
Total Frames:  1458
Total Time:    15.01s
Average FPS:   97
Frame Time:    10.29ms
```


Now if I select Discrete GPU, Dx12 and Immediate presentation mode, here are the results:

```
==================================================
BENCHMARK COMPLETE
==================================================
Total Frames:  1495
Total Time:    15.01s
Average FPS:   100
Frame Time:    10.04ms
```

What? How is it possible? In fact, as it is, the code only use the CPU except when the texture is sent to the screen. This is confirmed when I look at the ressource manager. There is no activity on the GPU. The main limiting factor here is the processing on the CPU. Check the code, while animating the waves I use `sin()`, `cos()` on `f32` then convert everything as `u8`. To be exact there are 480_000 `sin()` and 480_000 `cos()` calculated per frame...

```rust
// Render complex animation
if let Some(pixels) = &mut self.pixels {
    let frame = pixels.frame_mut();
    let time = self.frame_count as f32 * 0.05;

    // Draw animated pattern
    for (i, pixel) in frame.chunks_exact_mut(4).enumerate() {
        let x = (i % WIDTH as usize) as f32;
        let y = (i / WIDTH as usize) as f32;

        // Animated waves
        let r = ((x / 10.0 + time).sin() * 127.0 + 128.0) as u8;
        let g = ((y / 10.0 + time).cos() * 127.0 + 128.0) as u8;
        let b = ((x / 5.0 + y / 5.0 + time).sin() * 127.0 + 128.0) as u8;

        pixel[0] = r;
        pixel[1] = g;
        pixel[2] = b;
        pixel[3] = 0xFF;
    }

    pixels.render().ok();
}
```



### Third attempt
{: .no_toc }



* `cargo run -p step_11 --release --example demo_05`

<div align="center">
<img src="./assets/img26_6.webp" alt="demo_05 GPU Shader Benchmark window with the same rainbow pattern, about 2600 FPS" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>


In this version of the code, shaders are used. They run on the GPU.
Yes, the code is available. No I will not explain shaders, nor comment the code here because shaders are a complete subject by themselves. I just wanted to show what happen when we really put the GPU at work.




```
==================================================
BENCHMARK COMPLETE
==================================================
Total Frames:  42460
Total Time:    15.03s
Average FPS:   2825
Frame Time:    0.35ms

```



### Conclusion about the benchmarks
{: .no_toc }

As it is, the code of the [Game Of Life]({%link docs/06_programmation/rust/017_game_of_life/game_of_life_00.md%}) does not use shaders. All the processing will be done on the CPU (not the GPU).

We just need to keep this fact in mind. Period.










<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Which Method to Use?

```
Are we building a cross-platform app?
├─ YES → Use Vulkan explicitly + handle resize
│        .wgpu_backend(wgpu::Backends::VULKAN)
│
└─ NO (Windows-only)
   │
   Do I need high-performance GPU?
   ├─ YES → Use PixelsBuilder + HighPerformance
   │        + verify with logs that NVIDIA is selected
   │        + handle WindowEvent::Resized
   │        + learn shaders programming ?
   │
   └─ NO (integrated GPU is fine)
      │
      Just want it to work?
      └─ Use Pixels::new()
```
* In any case, never assume. Double check!
* If needed, write or reuse on of the benches.
* If you don't plan to use shaders, today my belief is that you should start with `Pixels::new()`
* The level of complexity of the code will grow exponentially if we want to use `PixelsBuilder::new()` while detecting and supporting multiple GPU and backend.







<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Summary

| Feature               | `Pixels::new()`      | `PixelsBuilder::new()` + options | `PixelsBuilder::new()` + options + backend |
|-----------------------|----------------------|----------------------------------|--------------------------------------------|
| **Simplicity**        | ⭐⭐⭐              | ⭐⭐                            | ⭐                                         |
| **GPU Control**       | ❌ None, Integrated  | ⚠️ Hint only                    | ⚠️ Hint only                               |
| **Backend Control**   | ❌ None (Vulkan)     | ❌ None (Vulkan)                | ✅ Full                                    |
| **Auto Resize**       | ✅ Yes               | ❌ No                           | ❌ No                                      |
| **Cross-platform**    | ✅ Yes               | ✅ Yes                          | ⚠️ Backend-dependent                       |
| **Best for**          | Prototypes           | Production apps                 | Debugging/Optimization                      |














<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Webliography

`CTRL+click` to open the links in a new tab.

* [wgpu Documentation](https://docs.rs/wgpu)
* [Pixels Documentation](https://docs.rs/pixels)
* [Vulkan vs DirectX Comparison](https://www.khronos.org/vulkan/)
* [WGPU Best Practices](https://github.com/gfx-rs/wgpu/wiki)
* You’re welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions) on GitHub to help improve this article.




