---
published: true
author: 40tude
# lang: fr
lang: en-US
layout: default
title: "An Overnight Loop with Gemma 4 - 00"
description: "A Python loop asks Gemma 4, running locally with Ollama, to improve a Traveling Salesman solver: safe evaluation, prompt, test runs and a checklist."
image: docs/09_ml_ai/010_ollama_overnight_tsp/assets/img00.webp
twitter:
  card: summary_large_image
parent: "ML & AI"
# nav_order: 36
# It is better to not include mathjax by default
math: mathjax
date:               2026-12-10 08:26:10
# last_modified_date is updated by tools/hooks/pre-commit
# last_modified_at (Google "dateModified") is copied from it at build time by _plugins/last_modified_at.rb: do not add it here
last_modified_date: 2026-12-11 08:08:57
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


## This is Episode 00
{: .no_toc .fs-5 }



{: .note }
> This post is a series in **2 episodes**, the sequel of [Running Local LLMs on Windows 11]({%link docs/09_ml_ai/005_ollama/ollama.md%}).
>
> * [Episode 00]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_00.md%}) **(you are here)**: The problem, the loop, the safe evaluation, the prompt, the test runs, and a step-by-step checklist to run it at home.
> * [Episode 01]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_01.md%}): The long run, what went wrong (luck, dead code, obsession), version 2 of the loop, and the night.



<!-- <h2 align="center"><span style="color:#F87115"><b> 🚧 This post is under construction 🚧</b></span></h2> -->






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* This is the sequel of [Running Local LLMs on Windows 11]({%link docs/09_ml_ai/005_ollama/ollama.md%}). The goal stays the same: let a local model iterate on code all night, without burning a Claude Pro quota.
* The problem: the **Traveling Salesman Problem** (TSP) on 500 fixed cities. The model writes a `solve(cities)` function, a script measures the length of the tour. Shorter is better.
* No Claude Code this time. A 300-line Python script talks to the **Ollama API** directly: it builds a short prompt, gets the code back, runs it in a separate process with a timeout, keeps it if it is better, and starts again. Each iteration starts from a fresh prompt, so the context never fills up.
* In the test runs, `gemma4:e4b` went from 265,437 to 17,072 in 10 iterations (-93.6%), but half of its first attempts were too slow. The prompt had to be fixed three times, and each fix teaches something about small models.
* At the end, a step-by-step checklist to run the loop on your own PC. The long run, and what it taught us, are in [Episode 01]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_01.md%}).


<!-- The first img is NOT lazy (otherwise see the `fig` code snippet) -->
<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img00.webp"
    alt="Overnight code loop: a PC shows a TSP tour and a length curve from 265,437 to 17,072 while its owner sleeps, prompt, generate, evaluate, measure"
    style="max-width: 100%; height: auto;"
/>
<figcaption>While I sleep, Gemma 4 improves a Traveling Salesman solver</figcaption>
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

In the [first part]({%link docs/09_ml_ai/005_ollama/ollama.md%}), we installed Ollama, ran Gemma 4 and Qwen 3.5 on a laptop with 8 GB of VRAM, and discovered why Claude Code driven by a local model failed: the **context**. Once extended to 64k tokens, it worked. But the conclusion left us with a problem: Claude Code sends 26.6k tokens before we even type a prompt, and after two trivial prompts, the context was almost full.

Remember the initial goal. I wanted a local model to work on some code all night:

* generate code
* save it
* run it
* read some results
* decide whether the latest version is better or not
* repeat the loop

In this episode, we build this loop for real and test it on short runs. At the end, a checklist lets you run it at home. The long run, and what it taught us, are in [Episode 01]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_01.md%}). Along the way, we will need to:

* pick a problem where "better" can be measured by a script, without a human,
* run code written by a model without putting the PC at risk,
* talk to a local model from Python,
* write a prompt that a small model can actually follow, which turned out to be the most interesting part.

I am not the first one to have this idea. In May 2025, Google DeepMind presented [AlphaEvolve](https://deepmind.google/blog/alphaevolve-a-gemini-powered-coding-agent-for-designing-advanced-algorithms/){:target="_blank"}, a system where Gemini models propose changes to a program, automated evaluators score them, and the best programs are used to generate the next ones. In March 2026, Andrej Karpathy published [autoresearch](https://github.com/karpathy/autoresearch){:target="_blank"}, where an agent modifies a training script, runs a 5-minute experiment, looks at the result, and starts again, all night long on a single GPU. Our version is much more modest: one laptop, one small model, one problem a high school student can understand. But the principle is the same: **the model proposes, a script measures, the script decides**.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Prerequisites

* Having read the [first part]({%link docs/09_ml_ai/005_ollama/ollama.md%}) helps, but is not mandatory. We only need Ollama installed and the `gemma4:e4b` model downloaded (about 10 GB):

```powershell
ollama pull gemma4:e4b
```

* `uv`, to run Python scripts without installing anything by hand (see the note below). If it is not installed yet:

```powershell
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

{: .note }
> **What does `uv run` do, exactly?** If you are used to `python -m venv`, `pip install` and `requirements.txt`, the commands of this article may look like magic: no virtual environment, no installation, and yet everything runs. Here is what happens when we type `uv run loop.py`:
>
> 1. **uv looks for a project.** It searches for a `pyproject.toml` in the current folder and its parents. Our scripts have none: uv switches to *script mode*. No `.venv` folder is created next to the scripts.
> 2. **uv reads the header of the script.** Since 2024, Python has a standard (PEP 723) to write the needs of a script in a comment block at its top. The scripts of this article start with:
>
>    ```python
>    # /// script
>    # requires-python = ">=3.12"
>    # ///
>    ```
>
>    `plot.py` also declares `dependencies = ["matplotlib"]`.
> 3. **uv finds a matching Python.** One it installed earlier, or one already on the PC. If none is recent enough, it downloads one (in a few seconds, once and for all). You do not need to install Python yourself.
> 4. **uv installs the dependencies, if any.** For `plot.py`, it creates an environment with matplotlib in its own cache (`%LOCALAPPDATA%\uv\cache`), not in our folder. The next time, it reuses it. The other scripts use the standard library only: nothing to install.
> 5. **uv runs the script** with this Python.
>
> Without uv, it works too: install Python 3.12 or newer, run `pip install matplotlib` (for `plot.py` only), and replace `uv run` with `python` in all the commands. Python 3.12 is a real requirement: version 2 of the loop uses `sys.monitoring`, which appeared in this version.

* An NVIDIA GPU is better (mine is an RTX 3070 Ti Laptop GPU with 8 GB of VRAM). Without one, the loop still works, but the model runs on the CPU and each iteration takes much longer.
* Some Python: lists, functions, `for` loops. Everything else is explained on the way.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The problem: the Traveling Salesman

### What is it?
{: .no_toc }

A salesman must visit 500 cities, each one exactly once, and come back to his starting point. In which order should he visit them so that the total distance is as short as possible?

That's it. This is the **Traveling Salesman Problem**, or TSP. In our version, the cities are points in a 1000 x 1000 square, and the distance between two cities is the straight-line (Euclidean) distance:

$$d(A, B) = \sqrt{(x_B - x_A)^2 + (y_B - y_A)^2}$$

A solution, called a **tour**, is simply a list of the city numbers in the order of the visit, for example `[0, 17, 3, 42, ...]`. Its length is the sum of the distances between consecutive cities, plus the distance from the last city back to the first one.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img01.webp"
    alt="Left: 500 random cities in a square. Right: the tour visiting them in file order, a tangle of long red lines of total length 265,437"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Our 500 cities, and the tour that visits them in file order (length 265,437)</figcaption>
</figure>

On the right, the tour visits the cities in the order of the file: city 0, then city 1, then city 2... Since the cities were placed at random, each step jumps across the square. The length is 265,437. This is our starting point. We will see that a good tour is about 15 times shorter.

### Why is it hard?
{: .no_toc }

Why not try all the possible orders and keep the best one? Let's count. With $$n$$ cities, we can start from city 0 (the starting point does not matter on a closed loop), then choose the second city among $$n-1$$, the third among $$n-2$$, and so on. Since going around the loop in one direction or the other gives the same length, we divide by 2:

$$\text{number of tours} = \frac{(n-1)!}{2}$$

For 10 cities, this gives 181,440 tours: a computer checks them in a blink. For 500 cities, this gives about $$10^{1131}$$ tours. For comparison, the number of atoms in the observable universe is estimated around $$10^{80}$$. Even checking a billion tours per second since the Big Bang would not even scratch the surface.

So, nobody tries all the tours. Instead, we use **heuristics**: methods that find a *good* tour quickly, without any guarantee that it is the *best* one.

### How good is good?
{: .no_toc }

Since we will never know the shortest tour of our 500 cities, how will we know if a result is good? Mathematicians have a rule of thumb for random cities in a square: the shortest tour is close to

$$L^* \approx 0.7124 \sqrt{n \cdot A}$$

where $$n$$ is the number of cities and $$A$$ the area of the square. With $$n = 500$$ and $$A = 1000 \times 1000$$, this gives about **15,900**. For only 500 cities, the real value is a little higher, because the cities near the borders have fewer neighbors. Let's keep in mind that anything around 16,000-17,000 is very good, and that we cannot go much below 16,000.

### The classic ideas
{: .no_toc }

We will not code these heuristics ourselves: this is the job of the model. But we must understand them to follow what it does during the night.

**Nearest neighbor.** Start from a city, go to the closest city not yet visited, and repeat. It is the first idea that comes to mind, and it is not bad at all: on random cities, the tour is typically about 25% longer than the best one. Its flaw: at the end, the remaining cities are scattered, and the last steps are long jumps.

```python
import math

def nearest_neighbor(cities):
    """Build a tour by always going to the closest city not yet visited."""
    unvisited = set(range(1, len(cities)))  # every city except the start (city 0)
    tour = [0]                              # we start from city 0
    while unvisited:                        # as long as some cities are left
        x, y = cities[tour[-1]]             # coordinates of the current city
        # min() with a key: the unvisited city whose distance to (x, y) is the smallest
        nearest = min(unvisited, key=lambda c: math.hypot(cities[c][0] - x, cities[c][1] - y))
        tour.append(nearest)                # go there...
        unvisited.remove(nearest)           # ...and never come back
    return tour
```

**2-opt.** Look again at the tour in file order, on the right of the figure with the 500 cities: it is full of crossings. Now, a tour with two edges that cross can always be shortened. In the figure below, the tour on the left has a single crossing, between the edges A-D and B-E. If we replace them with A-B and D-E, the crossing disappears and the tour gets shorter (in a triangle, one side is always shorter than the sum of the other two). In practice, this means reversing the order of the cities between the two edges.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img02.webp"
    alt="A 2-opt move on 8 points: the crossing edges A-D and B-E are replaced by A-B and D-E, and the segment between them is reversed"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>A 2-opt move: remove two edges, reconnect the other way, the crossing disappears</figcaption>
</figure>

The 2-opt algorithm tests all the pairs of edges, applies the moves that shorten the tour, and starts again until no move helps anymore. The tour is then a **local optimum**: no single 2-opt move can improve it, even if a better tour exists elsewhere.

To decide if a move is worth it, there is no need to recompute the whole tour: only 4 edges change. If `a`, `b` are the two ends of the first edge and `c`, `d` those of the second:

```python
def dist(p, q):
    return math.hypot(q[0] - p[0], q[1] - p[1])

# The move replaces the edges a-b and c-d with a-c and b-d.
# It is worth it if the 2 new edges are shorter than the 2 old ones.
gain = dist(a, b) + dist(c, d) - dist(a, c) - dist(b, d)
if gain > 0:
    ...  # reverse the cities between b and c
```

**Escaping a local optimum.** Once 2-opt is stuck, other ideas exist: restart from several different tours and keep the best (**multi-start**), shake the tour a little and run 2-opt again (**iterated local search**), or accept some bad moves from time to time, less and less often as time goes by (**simulated annealing**, named after the way metals are cooled slowly so that their atoms settle in a stable arrangement). Keep these names in mind: the model will mention all of them during the night.

### Why the TSP for this experiment?
{: .no_toc }

I wanted a problem with five properties:

1. **An objective score, computed by a script.** The length of a tour is a number. No human is needed to say if version 42 is better than version 41.
2. **A correctness check.** A tour is valid if each city appears exactly once. A script can check it in a few lines.
3. **A lot of room for improvement.** From the file order to nearest neighbor, then 2-opt, then the escape strategies, then their tuning... There is enough to keep a model busy all night.
4. **Short code.** A good solver fits in 100-200 lines of Python: small enough to fit in the prompt, and to be read by a human in the morning.
5. **Visual results.** We can draw the tour at the beginning, in the middle and at the end of the night.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Why not Claude Code?

In the first part, the plan was to use Claude Code with `gemma4-e4b-64k`, and to start a fresh session at each iteration. When I thought about it more, I realized that we do not need an agent at all.

What does an agent do? It reads files, writes files, runs commands, reads their output, and decides what to do next. To do that, Claude Code sends the model a long system prompt and the description of its tools: these are the 26.6k tokens we measured in part 1. This is the **price of the agent**, not the price of our problem.

In our loop, the steps are always the same, in the same order. A Python script can do them itself: save the code, run it, measure the tour, compare it with the best one. The model only has one job left: **write the next version of the code**. And for that, it only needs a short prompt: the problem, the current best code, its score, and what happened in the last attempts. About 2,000 tokens instead of 26,600.

Here is the loop:

```text
            +---------------------------------------------------------+
            |                                                         |
            v                                                         |
  1. build the prompt              problem + best code + its score    |
     (fresh at each iteration)     + the last 8 attempts              |
            |                                                         |
            v                                                         |
  2. ask Gemma 4                   HTTP request to Ollama             |
            |                      -> an idea + a Python file         |
            v                                                         |
  3. save and run the code         separate process, killed after     |
            |                      40 s, tour checked and measured    |
            v                                                         |
  4. decide                        valid and shorter? -> new best     |
            |                      otherwise -> rejected              |
            v                                                         |
  5. log one line                  + GPU power, for the cost          |
            |                                                         |
            +---------------------------------------------------------+
```

Bonus: since each iteration starts from a fresh prompt, there is nothing to compact and no context to saturate. The 64k context of part 1 is not even needed: 16k is plenty.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The building blocks

All the code is in the [`assets/tsp/`](https://github.com/40tude/40tude.github.io/tree/master/docs/09_ml_ai/010_ollama_overnight_tsp/assets/tsp){:target="_blank"} folder of this article. Everything uses the Python standard library only, except the plots (matplotlib). Below are the important parts, simplified and commented. The files themselves are commented too. They are now in version 2: same structure, plus three additions explained in [Episode 01]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_01.md%}). The excerpts below show version 1, which is simpler to read.

| File               | Role                                                               |
|--------------------|--------------------------------------------------------------------|
| `make_cities.py`   | creates `cities.json`, the 500 cities, once and for all            |
| `tsp_common.py`    | loads the cities, checks a tour, computes its length               |
| `seed_solver.py`   | the starting point: visit the cities in file order                 |
| `runner.py`        | runs one attempt, in a separate process                            |
| `evaluate.py`      | launches `runner.py` with a timeout and checks the result          |
| `test_evaluate.py` | checks that `evaluate.py` resists all kinds of broken code         |
| `loop.py`          | the loop itself: prompt, Ollama, evaluation, decision, logs        |
| `plot.py`          | the figures of the morning                                         |

### The cities
{: .no_toc }

The cities must be the same for the whole night, otherwise comparing two lengths would make no sense. They are drawn at random once, with a fixed **seed**: a random generator started with the same seed always produces the same numbers. So you get exactly my 500 cities if you run the script with seed 42.

```python
import random

rng = random.Random(42)  # fixed seed: the same "random" cities every time
# 500 points (x, y), each coordinate between 0 and 1000, rounded to 0.1
cities = [[round(rng.uniform(0, 1000), 1), round(rng.uniform(0, 1000), 1)] for _ in range(500)]
```

The result is saved in `cities.json`, which is already in the folder: you do not need to run `make_cities.py`.

### Measuring a tour
{: .no_toc }

Two functions do all the scoring. The first one computes the length of a closed tour:

```python
import math

def tour_length(cities, tour):
    """Length of the closed tour (back to the first city at the end)."""
    total = 0.0
    for i in range(len(tour)):
        # For i = 0, tour[i - 1] is tour[-1], the LAST city:
        # this adds the edge that closes the loop, for free.
        x1, y1 = cities[tour[i - 1]]
        x2, y2 = cities[tour[i]]
        total += math.hypot(x2 - x1, y2 - y1)  # hypot(dx, dy) = sqrt(dx**2 + dy**2)
    return total
```

The second one checks that a tour is valid. This is crucial: a model could return a list with only 499 cities, or the same city twice, and the "tour" would be shorter than any real one. Without this check, the loop would happily accept these cheats as new records.

```python
def check_tour(tour, n):
    """Return None if the tour visits each of the n cities exactly once, else the reason."""
    if not isinstance(tour, list):
        return f"solve() must return a list, got {type(tour).__name__}"
    if len(tour) != n:
        return f"tour has {len(tour)} entries, expected {n} (each city exactly once)"
    # bool is a subclass of int in Python (True == 1): reject it explicitly
    bad = [c for c in tour if not isinstance(c, int) or isinstance(c, bool)]
    if bad:
        return f"tour must contain int indices, found {type(bad[0]).__name__}"
    if any(c < 0 or c >= n for c in tour):
        return f"index out of range 0..{n - 1}"
    if len(set(tour)) != n:  # a set keeps each value once: duplicates make it smaller
        return "duplicated indices"
    return None              # None means "no problem"
```

Notice that the messages explain *what to fix*, not just what is wrong. This is on purpose: they are sent back to the model in the next prompt.

The length is always recomputed by our script, from the tour returned by the model's code. We never trust a length computed by the model's code itself.

### The starting point
{: .no_toc }

The night starts from the dumbest possible solver, so that the curve shows the whole journey:

```python
def solve(cities):
    # Starting point of the night: visit the cities in file order.
    return list(range(len(cities)))
```

### Running code written by a model, safely
{: .no_toc }

This is the delicate part. We are going to execute, hundreds of times, code that nobody has read. What can go wrong?

* the code crashes (syntax error, division by zero...),
* it never ends (an infinite loop),
* it ends, but too late,
* it calls `sys.exit()`, which would stop our loop if the code ran inside it,
* it prints thousands of lines,
* it returns something that is not a tour.

The answer is to run each attempt in a **separate process**: another Python, launched by our script, with its own memory. If it crashes or loops forever, our loop is not affected: it just kills the process after a while. This is what the `subprocess` module of the standard library does:

```python
import subprocess
import sys
import tempfile

TIME_LIMIT = 30.0  # seconds allowed to solve(), as announced in the prompt
GRACE = 10.0       # extra seconds before killing (Python start-up, imports...)

# A throwaway folder in %TEMP%, deleted automatically at the end of the "with" block:
# if the model's code writes files, they land there and disappear.
with tempfile.TemporaryDirectory(prefix="tsp_eval_") as work:
    cmd = [sys.executable,   # the same Python as the one running this script
           "-I",             # isolated mode: no user packages, current folder not in the path
           "-B",             # do not write __pycache__ folders
           "runner.py", "attempts/0042.py", "cities.json", f"{work}/result.json"]
    try:
        subprocess.run(cmd, cwd=work,                 # run inside the throwaway folder
                       stdout=subprocess.DEVNULL,     # throw away what the code prints
                       timeout=TIME_LIMIT + GRACE)    # wait at most 40 s
    except subprocess.TimeoutExpired:
        # subprocess.run() has already killed the process for us
        print("timeout: solve() never returned")
```

On the other side, `runner.py` loads the attempt, calls `solve()`, measures the time, and writes the result in `result.json`. Why a file rather than printing the result? Because the model's code is free to print whatever it wants: we would have to find our result in the middle of its messages. A file is cleaner.

```python
import importlib.util, json, sys, time, traceback

candidate, cities_file, result_file = sys.argv[1:4]  # the 3 arguments given by evaluate.py
try:
    cities = [tuple(c) for c in json.load(open(cities_file))["cities"]]
    # Load the attempt as a module, from its path
    spec = importlib.util.spec_from_file_location("candidate", candidate)
    module = importlib.util.module_from_spec(spec)
    t0 = time.perf_counter()               # start the stopwatch
    spec.loader.exec_module(module)        # run the file (imports, definitions)
    tour = module.solve(list(cities))      # call solve() on a COPY of the cities
    result = {"status": "returned", "tour": tour, "seconds": time.perf_counter() - t0}
except BaseException:
    # BaseException also catches sys.exit() and Ctrl+C, not only the usual errors.
    # Keep the last lines of the traceback: the model needs the error, not 40 frames.
    lines = traceback.format_exc().strip().splitlines()
    result = {"status": "error", "error": "\n".join(lines[-6:])}
json.dump(result, open(result_file, "w"))
```

`evaluate.py` then reads `result.json`, rejects the tour if `solve()` took more than 30 s, checks it with `check_tour()`, and computes its length with `tour_length()`. In the end, each attempt gets one of four verdicts: `ok`, `invalid`, `error` or `timeout`.

{: .warning }
> A separate process with a timeout is **not a sandbox**. The model's code could still read or delete our files: nothing prevents it technically. Here, the risk is low: the model is local, the task is pure computation, and nothing in the prompt asks it to touch the disk or the network. All the attempts are saved, so we can read them in the morning. But if you adapt this loop to another problem, keep this in mind. For real isolation, we would run the attempts in a container or a virtual machine.

### Testing the evaluator
{: .no_toc }

The loop runs alone all night. If the evaluator accepts a fake tour or crashes on a strange answer, the night is wasted. So before anything else, `test_evaluate.py` throws 19 small broken solvers at it: a tuple instead of a list, 499 cities, a duplicate, floats, `True` (remember, `True == 1` in Python), an infinite loop, `sys.exit()`, `os._exit()` (which kills the process without any message), an `import numpy`, a solver that prints 100,000 lines...

```powershell
uv run test_evaluate.py
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img03.webp"
    alt="PowerShell running test_evaluate.py: 19 broken solvers, each rejected with the expected status (invalid, error, timeout) and message, 19/19 passed"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The 19 test cases pass: each broken solver gets the expected verdict</figcaption>
</figure>

Each case gets the expected verdict. The infinite loop takes 12 s (a 2-second limit is used for the test, plus the 10 s of grace), the others a fraction of a second.

### Talking to Ollama
{: .no_toc }

In part 1, we called the Ollama API from PowerShell. From Python, the standard library is enough: `urllib` sends the request, `json` converts in both directions.

```python
import json
import urllib.request

# 127.0.0.1 and not localhost: under Windows, localhost is first resolved
# as ::1 (IPv6), Ollama only listens on IPv4, and each request loses 2 s.
OLLAMA = "http://127.0.0.1:11434"

def ask_ollama(model, system, prompt, options):
    body = {
        "model": model,            # "gemma4:e4b"
        "system": system,          # who the model is supposed to be
        "prompt": prompt,          # what we ask, rebuilt at each iteration
        "stream": False,           # one complete JSON answer at the end
        "keep_alive": "30m",       # keep the model in VRAM between two iterations
        "options": options,        # see below
    }
    req = urllib.request.Request(f"{OLLAMA}/api/generate",
                                 data=json.dumps(body).encode("utf-8"),  # dict -> JSON -> bytes
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=900) as resp:   # wait up to 15 min
        return json.loads(resp.read().decode("utf-8"))       # bytes -> JSON -> dict
```

The options are:

* `num_ctx: 16384`: the context. Remember part 1: Ollama allocates only 4k by default on my GPU. Our prompt is about 2,000 tokens, plus the answer: 4k would be too tight. No need for a Modelfile: the context can be set in each request.
* `num_predict: 6000`: the maximum number of tokens the model may generate, thinking included. A safety net: if the model starts rambling, the answer is cut after about one minute.
* `temperature: 0.8`: a bit of randomness, so that two calls with the same prompt do not give exactly the same code.

The answer is a dictionary. `response` contains the text, `thinking` the reasoning of the model (Gemma 4 thinks a little before answering), `eval_count` the number of tokens generated.

### Extracting the code from the answer
{: .no_toc }

The model answers with a sentence or two describing its idea, then the code in a Markdown block (three backticks followed by `python`). We need to extract that block. A **regular expression** does it: a pattern describing the text we are looking for.

```python
import re

# ``` then optionally "python" or "py", then the end of the line,
# then (.*?) = any text, as short as possible, until the closing ```.
# re.DOTALL lets the dot match the newlines too (the code spans many lines).
CODE_BLOCK = re.compile(r"```(?:python|py)?[ \t]*\r?\n(.*?)```", re.DOTALL)

def extract_code(text):
    # Keep the blocks that define solve(): the model sometimes adds a usage example
    blocks = [b for b in CODE_BLOCK.findall(text) if "def solve" in b]
    # The idea = the text before the first block, kept for the log
    idea = text.split("```", 1)[0].strip()
    return (blocks[-1] if blocks else None), idea
```

The idea is precious: it goes in the log, and in the history shown to the model in the following prompts. In the morning, it tells us what the model *wanted* to do at each iteration.

### The prompt
{: .no_toc }

Here is the template, with `{...}` replaced by real values at each iteration:

~~~text
## Problem
Write `solve(cities)` in Python. `cities` is a list of 500 (x, y) float tuples in a 1000 x 1000 square.
Return the visiting order: a list of 500 int indices, each city exactly once. The tour is closed
(it goes back to the first city). Goal: the shortest total Euclidean length.

## Rules
- Python standard library only (no numpy, no scipy).
- solve() must return within 30 seconds, otherwise the attempt is rejected.
  Record t0 = time.perf_counter() at the start of solve(). Every loop that can run long
  (restarts, improvement passes, annealing steps) must check the elapsed time and return
  the best tour found so far once it exceeds 25 seconds. Checking only the outer loop
  is not enough: one local search pass can take 10 s or more in pure Python, so pass the
  deadline to helper functions and check it inside their loops too.
- No file, network or subprocess access. No need to print anything.
- Return the complete file (imports, helpers and solve), not a diff.

## Current best: length {best_length}, solve() took {best_seconds} s
```python
{best_code}
```

## Last attempts (oldest first)
{history}

## Task
Improve the current best. The current best already uses {best_seconds} s of the 30 s:
anything you add must fit in the remaining time. Do not resubmit an idea that failed above
unless you fix the cause of the failure. Explain your idea in one or two sentences,
then give the complete file.
~~~

And here is what the `{history}` part looks like after a few iterations (real excerpt):

```text
- #3: length 17,559.9 in 11.9 s, accepted, new best. Idea: I will use a two-phase approach: first, constructing a strong initial tour using the Nearest Neighbor heuristic, and second, iteratively improving thi
- #5: timeout: solve() never returned and was killed after 40 s: a long loop does not check time.perf_counter(). Idea: I will improve the solver by implementing Multi-Start Local Search (MSLS), running the existing Nearest Neighbor initialization followed by 2-opt refi
```

The ideas are cut after 150 characters: enough to recognize an idea, short enough to keep the prompt small.

The rules section looks heavy-handed. It is. Each sentence of it is the answer to a failure we will see in the test runs below.

### The loop
{: .no_toc }

With all these pieces, the loop itself is short. Here is its skeleton (the real `loop.py` adds the logs, the GPU power, Ctrl+C handling, and the ability to resume an interrupted run):

```python
best_code = open("seed_solver.py").read()       # start from the file order...
best_length = evaluate("seed_solver.py")["length"]  # ...265,437
history = []                                     # what happened in the last attempts

for iteration in range(1, max_iterations + 1):
    # 1. a fresh prompt: problem + best code + its score + the last 8 attempts
    prompt = PROMPT_TEMPLATE.format(best_code=best_code, best_length=best_length,
                                    history=format_history(history[-8:]), ...)
    # 2. ask the model, extract the code
    answer = ask_ollama("gemma4:e4b", SYSTEM_PROMPT, prompt, options)
    code, idea = extract_code(answer["response"])
    # 3. save the attempt and run it (separate process, timeout)
    path = f"attempts/{iteration:04d}.py"         # 0001.py, 0002.py...
    open(path, "w").write(code)
    r = evaluate(path)                            # {"status": "ok", "length": ...} or an error
    # 4. decide: valid AND strictly shorter, otherwise rejected
    accepted = r["status"] == "ok" and r["length"] < best_length
    if accepted:
        best_code, best_length = code, r["length"]
    # 5. remember it, for the log and for the next prompts
    history.append({"iter": iteration, "idea": idea, "accepted": accepted, **r})
```

Note that the model never sees its own previous *answers*, only a summary of what happened. It does not "remember" anything: the script does it for it.

### Logs and GPU power
{: .no_toc }

Each iteration writes one human-readable line in `log.txt`:

```text
09:04:14 | iter 007 | length 17,072 | best 17,072 (-93.6% vs start) | NEW BEST | gen 29 s, 2380 tok, prompt 2182 tok
```

We can read it as: at 09:04:14, iteration 7 produced a tour of length 17,072, which became the new best (-93.6% compared to the file order). The model took 29 s to generate 2,380 tokens, from a prompt of 2,182 tokens.

The same information goes in `log.jsonl`, one JSON object per line, for the plots. Both files are written and flushed at each iteration: if the PC crashes at 4 am, we do not lose the night.

In parallel, a **thread** (a second task running inside the same program) asks the GPU its power every 5 seconds and writes it in `power.csv`:

```powershell
nvidia-smi --query-gpu=power.draw --format=csv,noheader,nounits
```

The energy is the power multiplied by the time. With one sample every $$\Delta t = 5$$ s, the energy of the night is approximately:

$$E \approx \sum_i P_i \, \Delta t$$

The script uses the trapezoidal rule (the average of two consecutive samples times the time between them), which is the same idea, slightly more accurate. It gives joules, divided by 3,600 to get watt-hours.

{: .note }
> Only the GPU is measured. The CPU, the screen and the disk also consume power, so the real cost of the night is higher. Consider the energy numbers as a lower bound.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The test runs: what the model taught us

Before letting the loop run all night, I ran it four times for 10 iterations (about 10 minutes each). It was a good idea: the first version of the prompt did not work.

### Run 1: the model ignores the clock
{: .no_toc }

```text
08:30:39 | iter 001 | timeout | ... | gen 35 s, 2161 tok
08:31:40 | iter 002 | timeout | ...
08:32:11 | iter 003 | length 17,350 | best 17,350 (-93.5% vs start) | NEW BEST
08:32:38 | iter 004 | error | ... | ValueError: empty range in randint(500, 499)
08:33:44 | iter 005 | timeout | ...
08:34:04 | iter 006 | length 20,286 | ... | rejected: worse
08:35:11 | iter 007 | timeout | ...
08:36:22 | iter 008 | timeout | ...
08:37:24 | iter 009 | timeout | ...
08:38:38 | iter 010 | timeout | ...
```

The good news first: at iteration 3, the model wrote a nearest neighbor followed by a 2-opt, and the length dropped from 265,437 to 17,350. In one shot, we are within about 10% of the theoretical estimate.

The bad news: **7 timeouts out of 10**. The first version of the prompt only said "use `time.perf_counter()` and stop improving at about 25 seconds". The model never did it. Worse, the history said "killed after 40 s" without explaining why, and the model proposed the same idea five times in a row: run the 2-opt from 20 different starting cities and keep the best one (multi-start). But one 2-opt already took 9.9 s: 20 of them would need more than 3 minutes.

Fixes: the timeout message now says *what to change* ("a long loop does not check `time.perf_counter()`"), the prompt explains how to measure the time, and the task reminds the model how much of the 30 s the current best already uses.

### Run 2: the model checks the clock, but at the wrong place
{: .no_toc }

Still 5 timeouts out of 10. This time, the model did add a time check... in the main loop only. Here is the `solve()` of attempt 5, shortened (the comments marked `# <--` are mine):

```python
def solve(cities):
    start_time = time.perf_counter()
    current_best_tour = nearest_neighbor_initialization(cities)
    temp_tour, initial_length = two_opt_search(cities, current_best_tour)   # <-- about 10 s
    best_tour, best_length = temp_tour, initial_length

    while time.perf_counter() - start_time < 25.0:                          # <-- checked here...
        perturbed_tour = perturb_tour(best_tour)          # shake the best tour a little
        new_tour, new_length = two_opt_search(cities, perturbed_tour)       # <-- ...not in there
        if new_length < best_length:
            best_length, best_tour = new_length, new_tour
    return best_tour
```

Can you see the problem? If the check happens at 24 s, it says "go on", and the 2-opt that follows ends around 34 s. Too late. The function `two_opt_search()` itself must know the deadline and stop in the middle of its work. Oops.

Fix: one more sentence in the rules, "Checking only the outer loop is not enough [...] pass the deadline to helper functions and check it inside their loops too".

### Run 3: the change that changes nothing
{: .no_toc }

Only 1 timeout this time. But a new pattern appeared: four attempts in a row gave **exactly** 17,560.0, the length of the best. The model was adding an "iterated local search" phase after a multi-start phase... which already used the 25 seconds. The new phase never had the time to run. And the history said "rejected: not shorter than the best", which gave the model no clue.

Fix: when the length is exactly the same as the best, the history now says "the change had no effect (did the new part get any time to run?)".

### Run 4: it works
{: .no_toc }

```text
09:00:19 | iter 003 | length 17,560 | best 17,560 (-93.4% vs start) | NEW BEST
09:00:52 | iter 004 | length 17,350 | best 17,350 (-93.5% vs start) | NEW BEST
09:02:10 | iter 005 | timeout | ...
09:03:19 | iter 006 | timeout | ...
09:04:14 | iter 007 | length 17,072 | best 17,072 (-93.6% vs start) | NEW BEST
09:05:16 | iter 008 | length 17,601 | ... | rejected: worse
```

3 timeouts and 1 error out of 10, 3 improvements, and the plateau of 17,350 is broken: the model switched from "first improvement" to "best improvement" in the 2-opt (apply the best move found in a full pass rather than the first one), then to a multi-start from random cities. Good enough for the night.

### What do we learn?
{: .no_toc }

* **A small model is a good coder and a poor planner.** Gemma 4 E4B writes a correct nearest neighbor + 2-opt in seconds. But it does not *estimate* how long its code will take, even when we tell it that the current version already takes 10 s.
* **Feedback must say what to fix.** "killed after 40 s" is a fact. "a long loop does not check `time.perf_counter()`" is a clue. Small models need clues.
* **The prompt is part of the program.** Each rule of the final prompt is the answer to an observed failure. Exactly like the tests of a program, it grew with the bugs.
* **Measure before the night.** Four runs of 10 minutes cost 40 minutes and about 20 Wh. A night with the first prompt would have produced mostly timeouts.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Your turn: run the loop on your PC, step by step

Everything below is done in a PowerShell terminal. Take the steps in order: each one checks something the next one needs. Count about 30 minutes for steps 1 to 7 (without the download of the model), then one night for step 8.

### 1. Check the GPU
{: .no_toc }

```powershell
nvidia-smi
```

You should see the name of your NVIDIA card, its driver version and its memory (8 GB or more is comfortable for `gemma4:e4b`). If the command is not found, either there is no NVIDIA GPU, or its driver is missing. The loop still works without it, but the model runs on the CPU: count several minutes per iteration instead of about 45 seconds, and the GPU power is not measured.

### 2. Install Ollama and the model
{: .no_toc }

If it is not done yet, install Ollama as explained in the [first part]({%link docs/09_ml_ai/005_ollama/ollama.md%}), then download the model (about 10 GB):

```powershell
ollama pull gemma4:e4b
```

Check that the server answers:

```powershell
Invoke-RestMethod http://127.0.0.1:11434/api/version
```

You should get a version number, like `0.40.21`. If you get an error, start the Ollama application and try again.

### 3. Install uv
{: .no_toc }

```powershell
uv --version
```

If the command is not found:

```powershell
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

Close and reopen the terminal, then check again. `uv` downloads the right version of Python by itself the first time: you do not need to install Python (how it works is explained in the note of the [Prerequisites](#prerequisites)).

### 4. Download the scripts
{: .no_toc }

In a folder of your choice. For a first try, the temporary folder of Windows (`$env:TEMP`) is fine, but it may be cleaned up some day: move the run folders you want to keep. Avoid a folder synced by OneDrive: it tends to sync files while they are being written, and a run writes files all night long (see [OneDrive and Dev Projects]({%link docs/04_windows/030_onedrive_and_dev_projects/onedrive_and_dev_projects.md%}) for the details).

```powershell
Set-Location $env:TEMP                  # or any folder of your choice
$base = "https://raw.githubusercontent.com/40tude/40tude.github.io/master/docs/09_ml_ai/010_ollama_overnight_tsp/assets/tsp"
New-Item -ItemType Directory tsp | Out-Null
Set-Location tsp
"cities.json", "evaluate.py", "loop.py", "make_cities.py", "plot.py", "runner.py",
"seed_solver.py", "test_evaluate.py", "tsp_common.py" |
    ForEach-Object { Invoke-WebRequest "$base/$_" -OutFile $_ }
Get-ChildItem
```

You should see the 9 files. `cities.json` contains my 500 cities: keep it, so that your lengths can be compared with mine.

{: .note }
> These files are **version 2** of the loop. Same structure as what we saw above, plus three additions that came out of the first long run: each candidate is run 3 times, the code that never ran is reported to the model, and a warning is added when the model goes in circles. Everything is explained in [Episode 01]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_01.md%}).

### 5. Test the evaluator
{: .no_toc }

```powershell
uv run test_evaluate.py
```

It takes less than a minute. The last line must be `27/27 passed`: the 19 broken solvers we saw above, plus 8 checks of version 2. If a case fails, do not go further: the loop would run on a faulty judge.

### 6. A short run
{: .no_toc }

```powershell
uv run loop.py --iterations 10
```

About 10 minutes. The first line gives the run folder (`runs\<date_time>`), then one line per iteration:

```text
17:59:25 | iter 003 | length 19,741 +/- 0 (1 statement never ran in any run) | best 19,741 (-92.6% vs start) | NEW BEST | gen 10 s, 1572 tok, prompt 623 tok
```

What to check:

* **At least one `NEW BEST`.** The length should drop from 265,437 to about 18,000 to 21,000.
* **Timeouts are normal at the beginning.** In my runs, the first iterations often produce several of them: the model learns the time budget from the history. If *all* 10 iterations are timeouts, look at one attempt in `runs\<date_time>\attempts\`.
* **The generation time (`gen`).** With my GPU, 10 to 40 s. If it is several minutes, the model probably runs on the CPU (step 1), or does not fit in the VRAM: close the other applications that use the GPU.
* **No `API error`.** Otherwise, Ollama stopped: back to step 2.

### 7. Prepare the PC for the night
{: .no_toc }

The loop is ready. The PC must be ready too:

* **Plug in the right power supply.** On a laptop, this matters a lot: with a 130 W USB-C charger instead of its 300 W power brick, my GPU was twice as slow (the story is in Episode 01).
* **Disable sleep.** I use the Awake utility of [PowerToys](https://learn.microsoft.com/en-us/windows/powertoys/awake){:target="_blank"} ("Keep awake indefinitely"). Changing the power settings of Windows works too.
* **Pause Windows Update** (Settings > Windows Update > Pause updates), so that no restart happens at 3 am.
* **Close what uses the GPU**: games, video, a browser with many tabs.
* **Use a standalone terminal** (Windows Terminal), not the one inside VS Code: if VS Code closes or updates, the loop stops with it.

### 8. The night
{: .no_toc }

```powershell
uv run loop.py --hours 8
```

Note the run folder name. The loop stops by itself after 8 hours and prints a summary. If it is stopped before (Ctrl+C, power cut, reboot...), nothing is lost: everything is written at each iteration, and the run can continue where it stopped:

```powershell
uv run loop.py --resume runs\<date_time> --hours 4
```

### 9. In the morning
{: .no_toc }

```powershell
uv run plot.py runs\<date_time> --at 02:00 --price 0.20
```

`--at` chooses the time of the middle snapshot of the tours, `--price` the price of a kWh in your contract. The figures (`length.webp`, `length_zoom.webp`, `tours.webp`) and `summary.txt` go in `runs\<date_time>\plots\`.

Then, before celebrating, read `best.py`. Episode 01 explains why.

### If something goes wrong
{: .no_toc }

| Symptom                                           | Probable cause and fix                                                                 |
|---------------------------------------------------|----------------------------------------------------------------------------------------|
| `API error ... (retry in 30 s)` in a loop         | Ollama is not running: start it. The loop retries by itself.                           |
| `WARNING: the prompt nearly fills num_ctx`        | The best code became very long. Restart with `--resume ... --num-ctx 32768` if your VRAM allows it. |
| Every iteration takes several minutes             | The model runs on the CPU, or another application uses the GPU.                        |
| `GPU energy` missing in the summary               | `nvidia-smi` was not found: no NVIDIA GPU, or no driver. The loop works anyway.        |
| `test_evaluate.py` fails on the timeout cases     | The PC is very busy: close the heavy applications and run it again.                    |

Other options of `loop.py`: `--model` to try another model, `--temperature`, `--history` (number of attempts shown in the prompt), `--evals` (runs per candidate, 1 to get the behavior of version 1). If you try it with another model or another GPU, I would be glad to see your curves.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

We started part 1 with a question: can a local model iterate on code all night? We now have the tool to answer it. The agent (Claude Code) turned out to be useless here: a 300-line Python script does its job, with a prompt 13 times shorter, and without any context problem. **The model proposes, a script measures, the script decides.**

The test runs already taught us a lot. The model writes correct algorithms easily, but it does not plan: it does not estimate how long its code will take, and it repeats an idea that just failed. Each sentence added to the prompt to compensate is a small lesson on how to work with small models: feedback must say what to fix, not only what went wrong.

After 10 minutes, the best tour was at 17,072, within 8% of the theoretical estimate. So what happens after hours? I expected a slow but steady descent. That's not what happened. The loop found a record that was mostly luck, a solver whose best half never ran, and a model that proposed the same idea 90 times in a row. All of this, and the version 2 of the loop that came out of it, is in [Episode 01]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_01.md%}).





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliography

* [Part 1: Running Local LLMs on Windows 11]({%link docs/09_ml_ai/005_ollama/ollama.md%})
* [Episode 01: the long run and version 2 of the loop]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_01.md%})
* [PowerToys Awake](https://learn.microsoft.com/en-us/windows/powertoys/awake){:target="_blank"}
* [The scripts of this article on GitHub](https://github.com/40tude/40tude.github.io/tree/master/docs/09_ml_ai/010_ollama_overnight_tsp/assets/tsp){:target="_blank"}
* [Ollama: API reference](https://docs.ollama.com/api){:target="_blank"}
* [Google DeepMind: AlphaEvolve](https://deepmind.google/blog/alphaevolve-a-gemini-powered-coding-agent-for-designing-advanced-algorithms/){:target="_blank"}
* [Andrej Karpathy: autoresearch](https://github.com/karpathy/autoresearch){:target="_blank"}
* [Wikipedia: Travelling salesman problem](https://en.wikipedia.org/wiki/Travelling_salesman_problem){:target="_blank"}
* [Wikipedia: 2-opt](https://en.wikipedia.org/wiki/2-opt){:target="_blank"}
* [Python documentation: subprocess](https://docs.python.org/3/library/subprocess.html){:target="_blank"}
