---
published: true
author: 40tude
lang: en-US
layout: default
title: "Running Local LLMs on Windows 11: From Ollama Setup to Gemma 4 and Context Tuning"
description: "Running local LLMs on Windows 11 with Ollama: Gemma 4 vs Qwen, and how to work around real-world limits like context size in a dev workflow."
image: docs/09_ml_ai/005_ollama/assets/img00.webp
twitter:
  card: summary_large_image
parent: "ML & AI"
# nav_order: 36
math: mathjax
date:               2026-04-10 15:00:00
# last_modified_date is updated by .git/hooks/pre-commit
last_modified_date: 2026-12-09 22:54:57
---

<!--
1. Le test de Gemma 4 n'est pas équitable. Il a tourné avec le contexte par défaut de 4k, et le texte conclut « Not yet usable ». Or la section suivante montre que le vrai coupable était le contexte, pas le modèle. Le prompt système de Claude Code avec ses outils dépasse à lui seul largement 4k tokens. Deux options : relancer gemma4:e4b en 64k avant de conclure, ou au moins nuancer la phrase en disant que le problème venait probablement du contexte.

2. Le titre promet plus que le contenu. Le titre dit « From Ollama Setup to Gemma 4 and Context Tuning », mais c'est Qwen 3.5 qui réussit, et le réglage du contexte n'est jamais appliqué à Gemma 4.

3. « I'm not sure to understand the context length » : c'est le moment d'expliquer. La valeur affichée par ollama show est le maximum que le modèle supporte. Celle d'Ollama (num_ctx) est ce qu'il alloue réellement. Les versions récentes d'Ollama choisissent cette valeur selon la VRAM disponible, d'où les 4096. Je te conseille de vérifier ce point dans la doc d'Ollama avant de l'écrire. Ça mérite un encadré {: .note }.

4. Il existe des alternatives au Modelfile qu'il serait utile de citer :
* /set parameter num_ctx 65536 dans la session interactive ;
* la variable $env:OLLAMA_CONTEXT_LENGTH ;
* le réglage de contexte dans l'app Windows.

5. Des données que tu as mais que tu n'exploites pas. Le passage à 64k fait monter la mémoire de 8.9 GB à 12 GB, et la répartition CPU/GPU passe de 28/72 à 36/64. C'est le coût du KV cache, et ça mérite une phrase d'explication. De même, aucune mesure de vitesse n'apparaît (tokens/s via ollama run --verbose), alors que c'est central pour une boucle qui doit tourner toute la nuit.

7. Le choix du modèle n'est pas justifié. Claude recommande 26B A4B, et tu choisis e4b « après discussion avec ChatGPT » sans dire pourquoi.

8. Il manque une phrase sur le mécanisme. Le lecteur ne sait pas comment Claude Code parle à Ollama (via une API compatible Anthropic).

9. Le conseil Ethernet est étrange s'il reste seul. Il suffit de préciser qu'il s'agit d'un téléchargement d'environ 10 GB.

-->




# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }





<h2 align="center"><span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span></h2>






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!--
## TL;DR
{: .no_toc }

* Point 1
* Point 2
 -->


<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="Under Windows 11, use Ollama to install and run LLM locally"
    style="width: 100%; height: auto;"
/>
<figcaption>Under Windows 11, use Ollama to install and run LLM locally</figcaption>
</figure>










<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc} -->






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
    alt="Visit ollama.com"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Visit ollama.com</figcaption>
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
    alt="Install and Run Qwen in Ollama"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Install and Run Qwen in Ollama</figcaption>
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
    alt="First prompt within Ollama"
    style="width: 100%; height: auto;"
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
    alt="List of Ollama's slash commands"
    style="width: 100%; height: auto;"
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
    alt="Getting Help from Ollama"
    style="width: 100%; height: auto;"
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
    alt="Getting information about Qwen"
    style="width: 100%; height: auto;"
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
    alt="Ollama: checking where the models are stored locally"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Ollama: checking where the models are stored locally</figcaption>
</figure>

Models are stored in the `blobs` subfolder.

<figure style="max-width: 225px; margin: auto; text-align: center;">
<img
    src="./assets/img20.webp"
    alt="With Ollama, the models are stored in the blobs/ folder"
    style="width: 100%; height: auto;"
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
    style="width: 100%; height: auto;"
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
    style="width: 100%; height: auto;"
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
    alt="Claude recommends 26B A4B (MoE, Mixture of Experts)"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Claude recommends 26B A4B (MoE, Mixture of Experts)</figcaption>
</figure>


After discussing with ChatGPT and double-checking [this page](https://ollama.com/library/gemma4){:target="_blank"}, I decided to give `gemma4:e4b` a try.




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
    alt="Ollama downloads gemma4:e4b"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Ollama downloads gemma4:e4b</figcaption>
</figure>


Once the model is successfully downloaded, let's try a prompt:

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img10.webp"
    alt="Second prompt with gemma4:e4b"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Second prompt with gemma4:e4b</figcaption>
</figure>


Let's check the state of the GPU while the model is working. I tried different options but I was not able to display Compute/CUDA on the discrete GPU using task manager (CTRL+SHIFT+ESC). So I propose to open a second terminal and run this command:

```powershell
nvidia-smi --query-gpu=utilization.gpu --format=csv -l 1
```

Below we can see that `ollama.exe` uses the GPU. Then the monitoring shows what happens when I run a prompt in another terminal (the activity jumps from 0% to 40%).

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img11.webp"
    alt="The GPU is working"
    style="width: 100%; height: auto;"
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
    alt="Using the gemma4:e4b model in the Ollama Windows app"
    style="width: 100%; height: auto;"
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
    alt="ollama launch"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>ollama launch</figcaption>
</figure>


Select `Claude Code`, then press the ➡️ (**right arrow**) key to open the list of models. At the bottom of the list, select `gemma4:e4b`.


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img14.webp"
    alt="Selecting the gemma4:e4b model for Claude Code in ollama launch"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Selecting the gemma4:e4b model for Claude Code</figcaption>
</figure>


Once in Claude Code, my status line shows the model, the directory... We are all set:

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img15.webp"
    alt="gemma4:e4b used by Claude Code in VSCode"
    style="width: 100%; height: auto;"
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
    alt="Answer from the model"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Answer from the model</figcaption>
</figure>









Then I use this prompt:

```text
Can you save the script in the current directory in odd.py
```

Then things get weird and **not usable**. Indeed, as far as I understand, the context of Claude Code (system prompt, tools...) is too large and the context of the model is too small. The model doesn't even remember the code it generated a few seconds before. It doesn't know how to save a file, it does not use the Claude Code tools to save it...

I also did some tests with `gemma4:26b`. Same kind of problems/bugs... Not yet usable from my point of view.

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
    alt="Let's use a smaller model with an extended context"
    style="width: 100%; height: auto;"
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
## Using our 64k context model with Claude in VSCode


* I stay in the same directory
* Open VSCode (`code .`)
* Open a terminal in VSCode (``Ctrl+` `` on a US keyboard, `Ctrl+ù` on a French one) and run this command:

```powershell
ollama launch claude --model qwen3.5-9b-64k
```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img18.webp"
    alt="Claude Code with Qwen 3.5 9B and a 64k context"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Claude Code with Qwen 3.5 9B and a 64k context</figcaption>
</figure>



Now I use this prompt: `In the current directory, create a Python script odd.py which print the 10 first odd numbers`

Once this is done, since I want to see if the model follows the instructions of my `CLAUDE.md` I ask it to run the script with this prompt: `Can you run it?`. See below:

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img19.webp"
    alt="The model runs the Python script using uv"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The model runs the Python script using uv</figcaption>
</figure>

Cool... It seems that with a 64k context, the model is able to save the file, it remembers what it did (in the second prompt I just said "can you run it" without mentioning the script whatsoever) and it follows the instructions of my `CLAUDE.md` (it uses `uv` to run the script). So it seems context length is something we should keep an eye on.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

We learned a lot, and at the end of the day we have a setup we can improve. Remember, I wanted to run a model in a loop all night. I needed the ability to:

* generate code
* save it
* run it (`uv` or `cargo run`)
* read some results (for example, execution time)
* decide whether the latest version of the code is better or not
* repeat the loop

We will see how it goes but the next step should be to check the context of `gemma4:26b`, extend it if needed and work on the loop. Stay tuned!



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliography

* [Unsloth: gemma4](https://unsloth.ai/docs/models/gemma-4){:target="_blank"}
* [Ollama: Claude Code integration](https://docs.ollama.com/integrations/claude-code){:target="_blank"}
* [Ollama: gemma4 models](https://ollama.com/library/gemma4){:target="_blank"}
* [Ollama: context length](https://docs.ollama.com/context-length){:target="_blank"}
* [Ollama FAQ: how to specify the context window size](https://docs.ollama.com/faq){:target="_blank"}


