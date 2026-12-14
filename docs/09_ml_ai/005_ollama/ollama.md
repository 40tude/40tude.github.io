---
published: true
author: 40tude
lang: en-US
layout: default
title: "Running Local LLMs on Windows 11: From Ollama Setup to Gemma 4 and Context Tuning"
description: "Run local LLMs on Windows 11 with Ollama and use them in Claude Code: VRAM, context length, and a Gemma 4 vs Qwen 3.5 benchmark."
image: docs/09_ml_ai/005_ollama/assets/img00.webp
twitter:
  card: summary_large_image
parent: "ML & AI"
# nav_order: 36
math: mathjax
date:               2026-04-10 15:00:00
# last_modified_date is updated by .git/hooks/pre-commit
last_modified_date: 2026-12-14 12:19:15
---





# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Ollama makes running LLMs locally on Windows 11 almost trivial: one command to install it, one command to download and run a model.
* What matters is the **dedicated VRAM** reported by `nvidia-smi` (8 GB here), not the "Display Memory" reported by dxdiag.
* By default, Ollama allocates a **4k context** on GPUs with less than 24 GB of VRAM. This is far too small for Claude Code, whose system prompt and tools alone take about 26k tokens.
* With a Modelfile (`PARAMETER num_ctx 65536`), we create 64k variants of the models. Then Claude Code driven by a local model can write a file, remember it and run it.
* On my RTX 3070 Ti Laptop GPU, `gemma4:e4b` with a 64k context fits in VRAM and generates about 86 tokens/s, 6 times faster than `qwen3.5:9b`, which also thinks for minutes before answering.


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

The `show` command provides detailed information about the model. I'm not sure I understand the `context length` parameter (more information below).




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

Here, the RTX has 8 GB of VRAM (`8192MiB` in the `Memory-Usage` column). Keep this number in mind: a model larger than 8 GB will not fit entirely on the GPU, and we will see the consequences later with `ollama ps`.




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
* Claude announces about 3-4 GB of VRAM for E4B, but we will see that `ollama list` reports 9.6 GB. Don't panic: this is the size of the files on disk. The "E" stands for "effective": about 4B parameters are active during the computation, but the full model (embeddings, vision and audio parts...) is larger. Once loaded, `gemma4:e4b` uses about 5 GB of VRAM and runs 100% on the GPU (see the benchmark at the end of the article).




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

I also did some tests with `gemma4:26b`. Same kind of problems/bugs... Not usable from my point of view, at least in this configuration. Keep Gemma 4 in mind, we will give it a second chance later.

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
## A New Hope: smaller model & extended context

<figure style="max-width: 225px; margin: auto; text-align: center;">
<img
    src="./assets/img21.webp"
    alt="Star Wars: A New Hope poster, Luke Skywalker raising a lightsaber under the helmet of Darth Vader"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Let's use a smaller model with an extended context</figcaption>
</figure>



In one terminal I run this command:

```powershell
ollama run qwen3.5:9b
```

Then, in a second terminal I run this one:

```powershell
ollama ps
NAME          ID              SIZE      PROCESSOR          CONTEXT    UNTIL
qwen3.5:9b    6488c96fa5fa    8.9 GB    28%/72% CPU/GPU    4096       4 minutes from now
```

{: .note }
> The measurements of this section were taken in April 2026. Since then, `qwen3.5:9b` has been updated (new ID, 5.6 GB, 100% on the GPU with a 4k context). See the benchmark at the end of the article for up-to-date numbers.

We can see that the context is "only" `4k`. Do you remember the output of the `ollama show qwen2.5:3b` showing a `context length` of `32k`? Now you understand why I said I was confused.

{: .note }
> Two different numbers hide behind the word "context":
> * The `context length` displayed by `ollama show` is the **maximum** context the model was trained to handle (`32k` for `qwen2.5:3b`).
> * The `CONTEXT` column displayed by `ollama ps` is the context Ollama **actually allocates** when it loads the model (parameter `num_ctx`).
>
> By default, Ollama picks the allocated context according to the VRAM of the GPU: `4k` under 24 GB, `32k` between 24 and 48 GB, `256k` above. With the 8 GB of my RTX, I get `4k`. This is way too small for a coding agent: the Ollama documentation recommends at least `64k` for "agents, and coding tools". The catch is that a larger context requires more memory, which is why the model will spill over to the CPU even more.

Ok... I stay in the current folder (`$env:tmp/delete_me` in my case) and I run the following commands:

```powershell
# create Modelfile
@"
FROM qwen3.5:9b
PARAMETER num_ctx 65536
"@ | Set-Content -Path Modelfile -Encoding UTF8


# use Modelfile to create a "new" model
ollama create qwen3.5-9b-64k -f Modelfile
```

Now we should have a `qwen3.5:9b` model with a `64k` context rather than the default `4k`. Let's check that:

```powershell
ollama list

NAME                     ID              SIZE      MODIFIED
qwen3.5-9b-64k:latest    b7b9afeaf023    6.6 GB    2 minutes ago
qwen3.5:9b               6488c96fa5fa    6.6 GB    14 minutes ago
gemma4:26b               5571076f3d70    17 GB     4 hours ago
gemma4:e4b               c6eb396dbd59    9.6 GB    8 hours ago
qwen2.5:3b               357c53fb659c    1.9 GB    2 days ago
```

Let's double-check. In terminal 1 I run:

```powershell
ollama run qwen3.5-9b-64k
```

In terminal 2 I run:

```powershell
ollama ps
NAME                     ID              SIZE     PROCESSOR          CONTEXT    UNTIL
qwen3.5-9b-64k:latest    b7b9afeaf023    12 GB    36%/64% CPU/GPU    65536      3 minutes from now
```
We are good to go because the context seems to be effectively 64k. Let's see if this helps.

Note the cost of the extra context: the model goes from 8.9 GB to 12 GB, and the part running on the CPU from 28% to 36%. Indeed, Ollama has to reserve memory for the **KV cache**, where the model keeps track of every token of the context. The larger the context, the larger the cache, and the less room is left for the model on the GPU.

{: .note }
> The Modelfile is not the only way to change the context. Ollama offers several options:
> * **In an interactive session** (`ollama run`), type `/set parameter num_ctx 65536`. This only lasts for the current session.
> * **For all the models**, set the environment variable `OLLAMA_CONTEXT_LENGTH` (for example to `65536`) in the Windows settings, then quit and restart Ollama.
> * **In the Ollama app**, use the context length slider in the settings.
> * **Through the API**, pass `"options": { "num_ctx": 65536 }` in the request.
>
> I chose the Modelfile because it creates a model with its own name. This is convenient with `ollama launch`: we just select `qwen3.5-9b-64k` and the 64k context comes with it, without changing anything for the other models.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Using our 64k context model with Claude Code in VSCode


* I stay in the same directory
* Open VSCode (`code .`)
* Open a terminal in VSCode (``Ctrl+` `` on a US keyboard, `Ctrl+ù` on a French one) and run this command:

```powershell
ollama launch claude --model qwen3.5-9b-64k
```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img18.webp"
    alt="ollama launch claude --model qwen3.5-9b-64k starts Claude Code, prompted to create odd.py printing the first 10 odd numbers"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Claude Code with Qwen 3.5 9B and a 64k context</figcaption>
</figure>



Now I use this prompt: `In the current directory, create a Python script odd.py which print the 10 first odd numbers`

Once this is done, since I want to see if the model follows the instructions of my `CLAUDE.md`, I ask it to run the script with this prompt: `Can you run it?`. See below:

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img19.webp"
    alt="Claude Code with qwen3.5-9b-64k writes odd.py, then runs it with uv run python odd.py and prints the odd numbers from 1 to 19"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The model runs the Python script using uv</figcaption>
</figure>

Cool... It seems that with a 64k context, the model is able to save the file, it remembers what it did (in the second prompt I just said "can you run it" without mentioning the script whatsoever) and it follows the instructions of my `CLAUDE.md` (it uses `uv` to run the script). So it seems context length is something we should keep an eye on.

So what about Gemma 4? Now that we know the culprit, let's give it a second chance.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Back to Gemma 4, with a 64k context

Same recipe as for Qwen: a Modelfile, a new model, and we launch Claude Code with it.

```powershell
@"
FROM gemma4:e4b
PARAMETER num_ctx 65536
"@ | Set-Content -Path Modelfile -Encoding UTF8

ollama create gemma4-e4b-64k -f Modelfile
ollama launch claude --model gemma4-e4b-64k
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img24.webp"
    alt="Claude Code v2.1.330 welcome screen running the gemma4-e4b-64k model, status line at 0 in / 0 out"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Claude Code started with the gemma4-e4b-64k model</figcaption>
</figure>

I use this first prompt:

```text
Write a Python function that returns the first 10 odd numbers. Answer with the code only.
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img25.webp"
    alt="The prompt Write a Python function that returns the first 10 odd numbers, sent to gemma4-e4b-64k, the model at work"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>First prompt sent to gemma4-e4b-64k in Claude Code</figcaption>
</figure>

After about 30 seconds, here is the answer:

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img26.webp"
    alt="gemma4-e4b-64k answers with a Python function, the status line shows 26.6k input tokens"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The answer, and 26.6k tokens already consumed</figcaption>
</figure>

The code is correct, but look at the status line at the bottom: `26.6k in`. For a one-line prompt! This is the system prompt and the description of the tools Claude Code sends with every request. Now we have the explanation of the failure with the default context: 26.6k tokens is more than 6 times the 4k Ollama allocates by default. With 4k, the model could not even read its instructions, let alone remember what it did a few seconds before.

Then, as with Qwen, I simply ask:

```text
Can you run it?
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img27.webp"
    alt="gemma4-e4b-64k saves the function in a temp directory before running it"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The model saves the function in a file before running it</figcaption>
</figure>

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img28.webp"
    alt="gemma4-e4b-64k runs the script with uv and displays the first 10 odd numbers"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The script runs with uv and displays the first 10 odd numbers</figcaption>
</figure>

It works! The model remembers the function, saves it in a file, runs it with `uv` and displays `[1, 3, 5, 7, 9, 11, 13, 15, 17, 19]`. It took 2 min 36 s, and 2 of the 3 shell commands failed before the model found the right one. But it recovered by itself, which is reassuring for a loop that must run without me.

Even better, it follows the instructions of my global `CLAUDE.md`. At that time, the file said that scratch files go in a `temp/` folder at the root of the current project. The model was working in a subfolder of my blog repository, so it created a `temp/` folder at the root of the repository:

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img29.webp"
    alt="The temp folder created by the model at the root of the repository"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The temp/ folder created by the model, as instructed by my CLAUDE.md</figcaption>
</figure>

The model followed the rule to the letter, but it forgot the next one: "delete what you created once the task is done". The file is still there. Since then, I changed my `CLAUDE.md`: scratch files now go in `$env:TEMP`, so that no model clutters my projects with `temp/` folders I may never see.

One last thing. Look at the bottom right of the previous screenshots: "11% until auto-compact". After two trivial prompts, the 64k context is almost full, and Claude Code will soon have to summarize (compact) the conversation. This is something to keep in mind for a loop that must run all night.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Qwen 3.5 vs Gemma 4: an automated benchmark

So far, we have tried the models one prompt at a time. To compare Qwen 3.5 and Gemma 4 on the same basis, let's send them the same prompt, with the default context (4k) and with a 64k context, and measure what happens.


<!-- ###################################################################### -->
### By hand
{: .no_toc }

The `--verbose` flag makes Ollama display statistics at the end of the answer, including the generation speed (`eval rate`):

```powershell
ollama run gemma4-e4b-64k --verbose "Write a Python function that returns the first 10 odd numbers. Answer with the code only."
```

Right after the answer, while the model is still loaded, we note the output of `ollama ps` (CPU/GPU split, context) and the VRAM used:

```powershell
ollama ps
nvidia-smi --query-gpu=memory.used --format=csv
```

This works, but it is tedious. Four models, and for each one: unload the previous model so that each test starts with an empty GPU, run the prompt, wait (minutes for Qwen), copy the numbers, start again. And if we want to replay the test tomorrow, on another PC, or with another prompt, we have to do it all over again. Time to automate.


<!-- ###################################################################### -->
### Automating the benchmark
{: .no_toc }

I wrote a PowerShell 7 script, `Install-OllamaLab.ps1`, which does everything from scratch:

1. it checks the free disk space and looks for an NVIDIA GPU,
2. it installs Ollama if it is missing,
3. it downloads `qwen3.5:9b` and `gemma4:e4b`,
4. it creates their 64k variants with a Modelfile, exactly as we did by hand,
5. it sends the same prompt to the four models and saves the results in a log file and a CSV file.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img30.webp"
    alt="Output of Install-OllamaLab.ps1: RTX 3070 Ti with 8192 MiB found, 728 GB free, Ollama 0.40.21 installed, models downloading at 118 MB/s"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Install-OllamaLab.ps1 checks the PC, installs Ollama and downloads the models</figcaption>
</figure>

With a good connection (118 MB/s here, Ethernet cable plugged in), the whole thing takes about 6 minutes, most of them spent downloading the models and waiting for Qwen to think.

Rather than reading the output of `ollama run`, the script talks to the **Ollama API**, the same one Claude Code uses. Here is the idea, in a few lines we can try in a terminal:

```powershell
$body = @{
    model  = "gemma4-e4b-64k"
    prompt = "Write a Python function that returns the first 10 odd numbers. Answer with the code only."
    stream = $false
} | ConvertTo-Json
$r = Invoke-RestMethod -Method Post http://127.0.0.1:11434/api/generate -Body $body -ContentType "application/json"
$r.response                                   # the answer
$r.eval_count                                 # number of tokens generated (thinking included)
$r.eval_count / ($r.eval_duration / 1e9)      # tokens per second (durations are in nanoseconds)
$r.thinking.Length                            # length of the thinking, in characters
```

Then `/api/ps` describes the loaded model. Its `size_vram` field divided by `size` gives the part of the model on the GPU, and `context_length` the allocated context:

```powershell
(Invoke-RestMethod http://127.0.0.1:11434/api/ps).models | Select-Object name, size, size_vram, context_length
```

The API has three advantages over the command line: the numbers are exact (no text to parse), the thinking is separated from the answer, and we can unload a model on demand (a request with `keep_alive = 0`) so that each test starts with an empty GPU.

{: .note }
> Notice the `127.0.0.1` rather than `localhost`. Under Windows, `localhost` is first resolved as `::1` (IPv6), but Ollama only listens on IPv4. Each request then loses 2 seconds before falling back to IPv4. I learned it the hard way: the first version of the script waited for the server with a 2-second timeout... and never saw it.


<!-- ###################################################################### -->
### Results
{: .no_toc }

At the end, the script displays a summary:

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img31.webp"
    alt="Summary displayed by Install-OllamaLab.ps1: context, CPU/GPU split, VRAM, speed and tokens generated by the four models"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The summary displayed by the script</figcaption>
</figure>

I ran the benchmark twice, the first time by hand on December 9, the second time with the script on December 10 (Ollama 0.40.21, RTX 3070 Ti Laptop GPU with 8 GB of VRAM). Here are the two runs side by side:

| Model            | Context | PROCESSOR       | VRAM used | Speed (tok/s) <br> run 1 / run 2 | Tokens generated <br> run 1 / run 2 | Generation time <br> run 1 / run 2 |
|------------------|--------:|-----------------|----------:|------------------:|---------------------:|------------------------:|
| `qwen3.5:9b`     | 4k      | 100% GPU        | 6.5 GB    | 15.0 / 14.6       | 2,580 / 2,748        | 2 min 52 s / 3 min 08 s |
| `qwen3.5-9b-64k` | 64k     | 36%/64% CPU/GPU | 6.6 GB    | 14.1 / 14.4       | 3,862 / 1,571        | 4 min 34 s / 1 min 49 s |
| `gemma4:e4b`     | 4k      | 100% GPU        | 4.8 GB    | 89.4 / 90.8       | 57 / 51              | 0.6 s / 0.6 s           |
| `gemma4-e4b-64k` | 64k     | 100% GPU        | 5.9 GB    | 85.9 / 104.4      | 275 / 72             | 3.2 s / 0.7 s           |

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img22.webp"
    alt="Task manager showing the RTX 3070 Ti Laptop GPU at 42% with 6.4 GB of dedicated memory used during the benchmark"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The GPU during the benchmark</figcaption>
</figure>


<!-- ###################################################################### -->
### What do we learn?
{: .no_toc }

* **Gemma 4 E4B fits in the GPU, even with a 64k context.** The 64k context only costs about 1 GB of extra VRAM. For Qwen, the same context costs about 3 GB (5.6 GB vs 8.7 GB in `ollama ps`) and pushes part of the model to the CPU.
* **Spilling over to the CPU costs less than expected.** Qwen keeps about 14-15 tokens/s with or without the 64k context.
* **Gemma 4 is about 6 times faster** per token on my laptop (90-104 tokens/s vs 14-15).
* **The real cost of Qwen 3.5 is its thinking.** It produces 1,500 to 3,900 tokens of "Thinking..." to write a 2-line function, that is 2 to 4.5 minutes per answer. Gemma 4 answers in a few seconds. For a loop that runs all night, this makes a huge difference.
* **The speed is stable, the thinking is not.** From one run to the next, the speed in tokens/s barely moves. But on the same prompt, `qwen3.5-9b-64k` thought 2.5 times less on the second run, and its generation time dropped from 4 min 34 s to 1 min 49 s. Lesson: to compare models, look at the tokens/s, and never trust the duration of a single run.

{: .warning }
> For `gemma4:e4b`, the `SIZE` column of `ollama ps` (and the `size` field of the API) displays about 400 MB, which is obviously wrong. Trust `nvidia-smi` instead. This is why the VRAM column of the table above comes from `nvidia-smi`.


<!-- ###################################################################### -->
### Reproduce the benchmark on your PC
{: .no_toc }

The scripts are available on [GitHub](https://github.com/40tude/40tude.github.io/tree/master/docs/09_ml_ai/005_ollama/assets/scripts){:target="_blank"}:

* `Install-OllamaLab.ps1` does everything described above. It accepts other models (`-Models`), another context size (`-ContextSize`) or another prompt (`-Prompt`), and `-BenchOnly` replays the benchmark without installing anything.
* `Remove-OllamaLab.ps1` removes what the first script added, and only that. Indeed, `Install-OllamaLab.ps1` records in a small JSON file whether it installed Ollama and which models it downloaded or created. If Ollama and some models were already on your PC, they are kept.

The README of the folder is a step-by-step checklist: download the scripts, run them, play with the models, clean up. You do not even need to have read this article to follow it. If you do try it, I would be glad to see your numbers, especially on another GPU.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

We learned a lot. Installing Ollama and running a model takes a few minutes, but making the model *useful* in a dev workflow requires understanding two numbers: the dedicated VRAM of the GPU and the context length allocated by Ollama. With 8 GB of VRAM, Ollama allocates a 4k context by default, while Claude Code needs more than 26k tokens before we even type a prompt. Once the context is extended to 64k with a Modelfile, everything changes.

Remember, I wanted to run a model in a loop all night. I needed the ability to:

* generate code
* save it
* run it (`uv` or `cargo run`)
* read some results (for example, execution time)
* decide whether the latest version of the code is better or not
* repeat the loop

With `gemma4:e4b` and a 64k context, the first three items work, and the model is fast enough to iterate. The next steps:

* Deal with the context, which fills up quickly. Rather than a single endless conversation, each iteration of the loop could start a fresh, non-interactive Claude Code session (`ollama launch claude --model gemma4-e4b-64k --yes -- -p "..."`).
* Give `gemma4:26b` a second chance with a 64k context. It does not fit in 8 GB of VRAM, but as a MoE model, only 4B parameters work for each token.
* Write the loop itself.

{: .new }
> The loop is written, and it ran all night. See [An Overnight Loop with Gemma 4 - 00]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_00.md%}){:target="_blank"} (the loop, the test runs and a step-by-step checklist) and [Episode 01]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_01.md%}){:target="_blank"} (the long run, version 2 of the loop and the night).




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliography

* [An Overnight Loop with Gemma 4 - 00]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_00.md%}){:target="_blank"}
* [An Overnight Loop with Gemma 4 - 01]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_01.md%}){:target="_blank"}
* [Unsloth: gemma4](https://unsloth.ai/docs/models/gemma-4){:target="_blank"}
* [Ollama: Claude Code integration](https://docs.ollama.com/integrations/claude-code){:target="_blank"}
* [Ollama: gemma4 models](https://ollama.com/library/gemma4){:target="_blank"}
* [Ollama: context length](https://docs.ollama.com/context-length){:target="_blank"}
* [Ollama FAQ: how to specify the context window size](https://docs.ollama.com/faq){:target="_blank"}


