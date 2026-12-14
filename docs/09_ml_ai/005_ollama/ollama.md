---
published: true
author: 40tude
lang: en-US
layout: default
title: "Running Local LLMs on Windows 11: From Ollama Setup to Gemma 4 and Context Tuning - 00"
description: "Install Ollama on Windows 11, run Qwen and Gemma 4 locally, check the real VRAM, then drive Claude Code with a local model. First try, first failure."
image: docs/09_ml_ai/005_ollama/assets/img00.webp
twitter:
  card: summary_large_image
parent: "ML & AI"
# nav_order: 36
math: mathjax
date:               2026-04-10 15:00:00
# last_modified_date is updated by .git/hooks/pre-commit
last_modified_date: 2026-12-14 12:21:11
---





# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Episode 00
{: .no_toc .fs-5 }



{: .note }
> This post is a series of **2 episodes**. We run LLMs locally on Windows 11 with Ollama, then make them usable from Claude Code.
>
> * [Episode 00]({%link docs/09_ml_ai/005_ollama/ollama.md%}) **(you are here)**: install Ollama, run Qwen and Gemma 4, check the real VRAM, and a first failed attempt with Claude Code.
> * [Episode 01]({%link docs/09_ml_ai/005_ollama/ollama_01.md%}): extend the context to 64k, Claude Code finally works, and an automated Gemma 4 vs Qwen 3.5 benchmark.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Ollama makes running LLMs locally on Windows 11 almost trivial: one command to install it, one command to download and run a model.
* What matters is the **dedicated VRAM** reported by `nvidia-smi` (8 GB here), not the "Display Memory" reported by dxdiag.
* Ollama exposes an Anthropic-compatible API: with `ollama launch`, Claude Code can be driven by a local model such as `gemma4:e4b`.
* First attempt with Claude Code: the model answers, but it cannot save a file nor remember the code it wrote a few seconds before.


<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="Poster titled Local Intelligence: a developer at a Windows 11 PC running Gemma 4 through Ollama, with a cut network cable meaning offline"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Under Windows 11, use Ollama to install and run LLMs locally</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}

- TOC
{:toc}




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Introduction

Running large language models locally under Windows 11 is easier than ever. Tools like Ollama make installation almost trivial: as we will see, you can download a model and start prompting in just a few minutes.

But getting something to run is not the same as making it *useful*.

My initial goal was simple: run a local model overnight to iterate on code. Generate it, execute it, measure results, improve it, and repeat, all without relying on cloud APIs or subscription limits. In theory, this should be possible with modern open models.

In practice, things get more complicated.

Very quickly, the choice of model becomes critical. Smaller models run fast but struggle with reasoning or memory. Larger ones promise better results but introduce hardware constraints. And then there’s a less obvious limitation that turns out to be a dealbreaker for real workflows: **context length**.

In this article, I’ll walk through a hands-on exploration of running local LLMs on Windows 11. We’ll start with Ollama as a convenient entry point, then move beyond simple setup to:

* test different models like Qwen and Gemma 4
* understand how hardware impacts what you can realistically run
* and experiment with extending context size to unlock more reliable behavior

The goal isn’t just to “run a model locally,” but to better understand what it takes to build a setup that can actually support real development tasks.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Install Ollama

Visit [ollama.com](https://ollama.com/){:target="_blank"}.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img
    src="./assets/img06.webp"
    alt="The ollama.com home page with the llama mascot and the PowerShell install command irm https://ollama.com/install.ps1 | iex"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The install command is on the ollama.com home page</figcaption>
</figure>


Open a terminal and copy the line below (no need to be admin):

```powershell
irm https://ollama.com/install.ps1 | iex
```




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Install and Run Qwen

Qwen 2.5 3B is a "small" model (about 2 GB). It is perfect to check our setup. In the same terminal, paste the command below:

```powershell
ollama run qwen2.5:3b
```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img01.webp"
    alt="PowerShell running ollama run qwen2.5:3b: Ollama pulls the 1.9 GB model, verifies it and opens the interactive prompt"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>One command downloads Qwen 2.5 3B and starts a chat</figcaption>
</figure>

Ollama downloads and runs the model in an interactive session.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## First prompt

Once you see the `>>>`, you can try your first prompt. See an example below:

```text
# prompt:
Write a Rust function that reverses a string safely

# Explain what Rust ownership is in simple terms
# ...

# /exit or CTRL+D to exit
```

Here is the answer:

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img02.webp"
    alt="Qwen 2.5 3B answers with a Rust function reverse_safely based on chars().rev(), an explanation and the expected output"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>First prompt within Ollama</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Getting Help and Information

Like Claude Code, Ollama has a set of slash commands, but the list is much shorter:

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img
    src="./assets/img16.webp"
    alt="Output of /? in an Ollama session: /set, /show, /load, /save, /clear, /bye and the help commands"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>List of Ollama's slash commands</figcaption>
</figure>



- Exit Ollama (`/exit`, `/bye` or `CTRL+D`)
- In the terminal, type:


```powershell
ollama --help
```


<figure style="max-width: 600px; margin: auto; text-align: center;">
<img
    src="./assets/img03.webp"
    alt="Output of ollama --help: commands serve, create, show, run, stop, pull, list, ps, rm, launch and flags such as --verbose"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Getting Help from Ollama</figcaption>
</figure>


- Let's try `ollama list` to see the list of models available locally:

```powershell
ollama list
ollama show qwen2.5:3b
```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img04.webp"
    alt="ollama list shows qwen2.5:3b (1.9 GB), then ollama show gives 3.1B parameters, a context length of 32768 and Q4_K_M quantization"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Getting information about Qwen</figcaption>
</figure>

The `show` command provides detailed information about the model. I'm not sure I understand the `context length` parameter (more information in [Episode 01]({%link docs/09_ml_ai/005_ollama/ollama_01.md%})).




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Checking where the models are stored

Under Windows, Ollama stores the models in `$env:USERPROFILE/.ollama`. This is good news because this folder is NOT synchronized by OneDrive. If needed, one can read this [page](https://docs.ollama.com/windows#changing-model-location){:target="_blank"} and change the default value of `OLLAMA_MODELS`.

```powershell
Get-ChildItem $env:USERPROFILE/.ollama/models -Recurse
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img05.webp"
    alt="Get-ChildItem listing of the .ollama/models folder: a blobs folder of sha256 files, the largest 1.9 GB, and a manifests folder"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Ollama: checking where the models are stored locally</figcaption>
</figure>

Models are stored in the `blobs` subfolder.

<figure style="max-width: 225px; margin: auto; text-align: center;">
<img
    src="./assets/img20.webp"
    alt="DVD cover of the 1958 movie The Blob with Steve McQueen, a red mass swallowing a fleeing crowd"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>With Ollama, the models are stored in the blobs/ folder</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Know your hardware configuration

Under Windows 11, you can try the commands below to get information about RAM, VRAM...

```powershell
Start-Process dxdiag -ArgumentList '/t', "$env:TEMP\dxdiag.txt" -Wait
Select-String "Display Memory|Card name" "$env:TEMP\dxdiag.txt"
Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed
Get-CimInstance Win32_PhysicalMemory | Select-Object Manufacturer, Capacity, Speed, MemoryType
(Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img07.webp"
    alt="PowerShell output of dxdiag and Get-CimInstance: Intel Iris Xe and NVIDIA RTX 3070 Ti Laptop GPU, i7-12700H with 14 cores, 2 x 16 GB of RAM"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Hardware configuration reported by dxdiag and Get-CimInstance</figcaption>
</figure>

So my laptop has an Intel i7-12700H (14 cores, 20 threads), 32 GB of RAM and two GPUs: the integrated Intel Iris Xe and a discrete NVIDIA GeForce RTX 3070 Ti Laptop GPU. The latter is the one Ollama uses.

{: .warning }
> dxdiag reports 24 GB of "Display Memory" for the RTX. Don't be fooled: this is the dedicated VRAM **plus** the system RAM Windows can share with the GPU. What matters for Ollama is the **dedicated VRAM**, because a model that does not fit in it is partly offloaded to the CPU, and runs slower.

To get the real amount of VRAM, use `nvidia-smi`:

```powershell
nvidia-smi
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img07a.webp"
    alt="nvidia-smi output: NVIDIA GeForce RTX 3070 Ti Laptop GPU with 8192 MiB of dedicated memory, no running process"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>nvidia-smi shows the dedicated VRAM: 8 GB</figcaption>
</figure>

Here, the RTX has 8 GB of VRAM (`8192MiB` in the `Memory-Usage` column). Keep this number in mind: a model larger than 8 GB will not fit entirely on the GPU, and we will see the consequences in [Episode 01]({%link docs/09_ml_ai/005_ollama/ollama_01.md%}) with `ollama ps`.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Selecting gemma4

Select the output in the terminal, paste it into ChatGPT, Claude or any other friend, then add this prompt:

```text
Given the hardware configuration described above, which gemma4 model would you recommend for my Windows 11 PC?
```



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img08.webp"
    alt="Claude's table of Gemma 4 models against 8 GB of VRAM: E2B, E4B, 26B A4B MoE recommended with a GPU/CPU split, 31B Dense too large"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Claude recommends 26B A4B (MoE, Mixture of Experts)</figcaption>
</figure>


After discussing with ChatGPT and double-checking [this page](https://ollama.com/library/gemma4){:target="_blank"}, I decided to give `gemma4:e4b` a try: as Claude says at the bottom of its answer, it should fit in the VRAM and run fast, which is what I want for a first test.

Double-checking was not a luxury:
* The command suggested by Claude (`ollama run gemma4:27b-instruct-q4_K_M`) does not work: there is no such tag in the Ollama library. The tag of the 26B A4B model is `gemma4:26b`.
* Claude announces about 3-4 GB of VRAM for E4B, but we will see that `ollama list` reports 9.6 GB. Don't panic: this is the size of the files on disk. The "E" stands for "effective": about 4B parameters are active during the computation, but the full model (embeddings, vision and audio parts...) is larger. Once loaded, `gemma4:e4b` uses about 5 GB of VRAM and runs 100% on the GPU (see the benchmark at the end of [Episode 01]({%link docs/09_ml_ai/005_ollama/ollama_01.md%})).




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Using gemma4 in the terminal

⚠️ The model weighs almost 10 GB: make sure to plug in an Ethernet cable rather than using Wi-Fi, then use the following command to download and run `gemma4:e4b`.

```powershell
ollama run gemma4:e4b
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img09.webp"
    alt="Ollama pulling gemma4:e4b in PowerShell: 1.1 GB of 9.6 GB downloaded at 118 MB/s"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Ollama downloads gemma4:e4b</figcaption>
</figure>


Once the model is successfully downloaded, let's try a prompt:

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img10.webp"
    alt="gemma4:e4b finishes downloading, then displays its thinking while answering Explain what Rust ownership is in simple terms"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Second prompt with gemma4:e4b</figcaption>
</figure>


Let's check the state of the GPU while the model is working. I tried different options, but I was not able to display Compute/CUDA on the discrete GPU using task manager (CTRL+SHIFT+ESC). So I propose to open a second terminal and run this command:

```powershell
nvidia-smi --query-gpu=utilization.gpu --format=csv -l 1
```

Below we can see that `ollama.exe` uses the GPU. Then the monitoring shows what happens when I run a prompt in another terminal (the activity jumps from 0% to 40%).

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img11.webp"
    alt="nvidia-smi lists ollama.exe on the RTX 3070 Ti, then GPU utilization sampled every second jumps from 0% to 90% and stays near 40%"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The GPU is working</figcaption>
</figure>


**Side Note**
- `$env:LOCALAPPDATA\Ollama` contains the logs
- `$env:LOCALAPPDATA\Programs\Ollama` contains the app and the libraries




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Using gemma4 in the Ollama Windows app

Launch the Ollama app and select the `gemma4:e4b` model in the drop-down list (bottom right). Then type a third prompt (we could also paste an image).

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img12.webp"
    alt="The Ollama Windows app with gemma4:e4b selected, answering a request about Syracuse (Collatz) values in Python with a formula and code"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Using the gemma4:e4b model in the Ollama Windows app</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Using gemma4 with Claude Code

How can Claude Code, which normally talks to Anthropic's servers, use a model running on our PC? The trick is that Ollama exposes an **Anthropic-compatible API** (`/v1/messages`) on `http://localhost:11434`. Claude Code only needs to send its requests there instead of to Anthropic. The command `ollama launch` takes care of the plumbing for us.

{: .note }
> If we want to do it by hand, we can set the environment variables ourselves, then start Claude Code with the model of our choice (the token is required but ignored by the local server):
> ```powershell
> $env:ANTHROPIC_AUTH_TOKEN = "ollama"
> $env:ANTHROPIC_API_KEY = ""
> $env:ANTHROPIC_BASE_URL = "http://localhost:11434"
> claude --model gemma4:e4b
> ```
> See the [Ollama documentation](https://docs.ollama.com/integrations/claude-code){:target="_blank"} for more details.

* Open VSCode in an empty directory
* Open a terminal and run:

```powershell
ollama launch
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img13.webp"
    alt="ollama launch menu in the VS Code terminal: chat with a model, launch OpenClaw, Claude Code or OpenCode, more integrations"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The ollama launch menu</figcaption>
</figure>


Select `Claude Code`, then press the ➡️ (**right arrow**) key to open the list of models. At the bottom of the list, select `gemma4:e4b`.


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img14.webp"
    alt="Model list for Claude Code in ollama launch: recommended gemma4, qwen3.5 and cloud models, then the local gemma4:e4b and qwen2.5:3b"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Selecting the gemma4:e4b model for Claude Code</figcaption>
</figure>


Once in Claude Code, my status line shows the model, the directory... We are all set:

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img15.webp"
    alt="Claude Code v2.1.104 welcome screen in the VS Code terminal, running gemma4:e4b, status line at 0 in / 0 out"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>gemma4:e4b used by Claude Code in VSCode</figcaption>
</figure>

Then I use this prompt:

```text
show me how to print the 10 first odd numbers in Python
```

I get this answer:


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img17.webp"
    alt="gemma4:e4b answer in Claude Code: explanation of odd numbers and a Python list comprehension, after 1 min 6 s of thinking"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The answer of gemma4:e4b, after more than a minute</figcaption>
</figure>









Then I use this prompt:

```text
Can you save the script in the current directory in odd.py
```

Then things get weird and **not usable**. Indeed, as far as I understand, the context of Claude Code (system prompt, tools...) is too large and the context of the model is too small. The model doesn't even remember the code it generated a few seconds before. It doesn't know how to save a file, it does not use the Claude Code tools to save it...

I also did some tests with `gemma4:26b`. Same kind of problems/bugs... Not usable from my point of view, at least in this configuration. Keep Gemma 4 in mind, we will give it a second chance in [Episode 01]({%link docs/09_ml_ai/005_ollama/ollama_01.md%}).

This is unfortunate because I wanted to run the model all night to improve some code. To do that, I would need the ability to:

* generate code
* save it
* run it
* read some results (for example, execution time)
* decide whether the latest version of the code is better or not
* repeat the loop

I can’t do this kind of experiment with my “limited” Claude Pro subscription. That’s why I wanted to run everything locally, even if it meant it would be slow. Time wasn’t the issue for this experiment.







<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## To be continued

So the model answers, but it forgets everything and cannot use a single tool of Claude Code. In [Episode 01]({%link docs/09_ml_ai/005_ollama/ollama_01.md%}), we find the culprit, hiding behind a number Ollama has shown us from the start, we give the models a 64k context, and Claude Code finally writes, remembers and runs its own code.



----

| Previous episode | Next episode |
|:---|---:|
| | [Episode 01: Context, Claude Code and benchmark →]({%link docs/09_ml_ai/005_ollama/ollama_01.md%}) |
