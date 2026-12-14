---
published: true
author: 40tude
# lang: fr
lang: en-US
layout: default
title: "An Overnight Loop with Gemma 4 - 01"
description: "4.5 hours of loop: a record that was luck, 100 lines of dead code, one idea tried 90 times. Version 2 of the loop fixes all three, then runs all night."
image: docs/09_ml_ai/010_ollama_overnight_tsp/assets/img00.webp
twitter:
  card: summary_large_image
parent: "ML & AI"
# nav_order: 36
# It is better to not include mathjax by default
math: mathjax
date:               2026-12-10 19:00:00
# last_modified_date is updated by tools/hooks/pre-commit
# last_modified_at (Google "dateModified") is copied from it at build time by _plugins/last_modified_at.rb: do not add it here
last_modified_date: 2026-12-14 12:39:04
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


## This is Episode 01
{: .no_toc .fs-5 }



{: .note }
> This post is a series in **2 episodes**, the sequel of [Running Local LLMs on Windows 11]({%link docs/09_ml_ai/005_ollama/ollama.md%}).
>
> * [Episode 00]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_00.md%}): The problem, the loop, the safe evaluation, the prompt, the test runs, and a step-by-step checklist to run it at home.
> * [Episode 01]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_01.md%}) **(you are here)**: The long run, what went wrong (luck, dead code, obsession), version 2 of the loop, and the night.



<!-- <h2 align="center"><span style="color:#F87115"><b> 🚧 This post is under construction 🚧</b></span></h2> -->






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* In [Episode 00]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_00.md%}), we built a loop where `gemma4:e4b`, running locally with Ollama, improves a Traveling Salesman solver, one attempt at a time. A 10-minute test run went from 265,437 to 17,072.
* The long run: 347 iterations in 4.5 hours, from 265,437 to 17,831, for 257 Wh of GPU energy (about 0.05 EUR). Worse than the 10-minute test run: the model got stuck on the same idea for 110 iterations, then on another one for 200.
* Side lesson: on a laptop, the power supply matters. With the 300 W brick instead of a 130 W USB-C charger, the GPU generates twice as many tokens per second.
* Reading the best code: 100 lines that never ran, and a record that was mostly luck (17,831 once, 18,239 on average over 10 reruns).
* Version 2 of the loop: each candidate runs 3 times, the model is told which lines of its code never ran, and gets a warning when it goes in circles.
* The night: 680 iterations in 8 hours, 459 Wh. The real result, 17,350, was reached after 5 minutes. The rest of the night only found lucky draws of the same solver (17,210 in the log, 17,350 on average over 10 reruns).
* What version 2 fixed: the dead code is gone and luck is smaller. What it did not: the alarm went off 216 times and broke each series, not the obsession. And the best solver runs a simulated annealing that does nothing.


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

In [Episode 00]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_00.md%}), we built the loop: a Python script asks `gemma4:e4b` for a better `solve(cities)` function, runs it in a separate process, checks and measures the tour, keeps it if it is shorter, and starts again with a fresh prompt. Four test runs of 10 minutes taught us how to write a prompt that a small model can follow, and the best tour dropped from 265,437 to 17,072.

The plan was simple: launch it for a whole night, and look at the curves in the morning. In this episode, we see what happened during the first long run, why it went less well than a 10-minute test, what the code of the "best" solver really does, and how the loop was improved before the real night.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The long run

### Launch
{: .no_toc }

I really wanted to run the loop at night, as planned. But after four successful test runs, I was too impatient to wait until the evening. And I had appointments from 10 am to 3 pm: the PC had nothing better to do. So I launched a 4.5-hour run just before leaving. Same rules as for a night:

* the laptop is on AC power,
* sleep is disabled (I use the Awake utility of PowerToys; changing the power settings of Windows works too),
* Ollama is running.

```powershell
cd docs/09_ml_ai/010_ollama_overnight_tsp/assets/tsp
uv run loop.py --hours 4.5
```

(This run used version 1 of the loop, the one described in Episode 00.)

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img04.webp"
    alt="Windows Terminal running loop.py for 4.5 hours: the seed solver at 265,437, then three new bests at 21,078, 19,771 and 19,713, and a timeout at iteration 4"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The loop is running: three new bests in three minutes, then the first timeout</figcaption>
</figure>

The beginning looks like the test runs: the first answer already divides the length by 12.6, the next two improve it a little, then comes the first timeout.

### An unplanned experiment: the power supply
{: .no_toc }

A few minutes after the launch, I opened a monitoring tool to look at the GPU.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img04a.webp"
    alt="Task manager showing the NVIDIA GeForce RTX 3070 Ti Laptop GPU at 100% utilization, 5.0 GB of 7.8 GB of dedicated memory used, power draw 49.4 W"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The GPU at work: 100% busy, 5 GB of VRAM, about 50 W</figcaption>
</figure>

The GPU is 100% busy while the model generates, the model and its context use 5 GB of the 8 GB of VRAM, and the GPU draws about 50 W. Then, around iteration 26, I realized that the laptop was plugged into a 130 W USB-C charger, not into its own 300 W power brick. I swapped them without stopping the loop. The logs tell the rest of the story:

| | Before (iterations 1 to 26) | After (iterations 27 to 347) |
|---|---|---|
| Power supply | USB-C, 130 W | Lenovo brick, 300 W |
| GPU power, average | 34.6 W | 60.3 W |
| GPU power, peak | 55 W | 161 W |
| Generation speed | 85 tokens/s | 173 tokens/s |
| Generation time per answer | 36 s | 21 s |
| Iterations per hour | 58 | 79 |

With the 130 W charger, the laptop has to share a small power budget between the CPU, the GPU and the battery, so it throttles the GPU. With the right power supply, the GPU is twice as fast. And since the 30 seconds of evaluation do not change, the whole loop only gains 36%.

Interesting detail: the energy per token went *down*, from $$34.6 / 85 \approx 0.41$$ J to $$60.3 / 173 \approx 0.35$$ J. Going faster did not cost more energy per token, because the fixed part (memory, fans...) is shared by more tokens.

Lesson for laptop owners: before a long run, check the power supply. On a desktop PC, this section does not apply.

### The results
{: .no_toc }

At 2:30 pm, the loop stopped by itself:

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img04b.webp"
    alt="End of the run in Windows Terminal: iterations 330 to 346 all rejected as worse, iteration 347 rejected with ValueError: empty range in randint(592, 499), then the summary: 347 model calls in 4.51 h, 7 improvements, best 17,831.4, GPU energy 257 Wh"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The end of the run: a long series of "rejected: worse" and the summary</figcaption>
</figure>

Then `plot.py` builds the figures and the summary:

```powershell
uv run plot.py ../../raw_assets/tsp_runs/20261210_095936 --at 11:00
```

```text
run            20261210_095936
duration       4.51 h, 347 model calls (77/h)
statuses       ok 304, timeout 23, error 18, invalid 2
improvements   7
length         265,436.7 -> 17,831.4 (-93.3%)
tokens         1,229,179 generated
GPU energy     257 Wh, 0.051 EUR at 0.2 EUR/kWh (GPU only: a lower bound for the laptop)
```

The rules of the prompt did their job: only 43 attempts out of 347 (12%) were rejected because of a timeout, an error or an invalid tour, against 50 to 80% during the first test runs. The 304 others were valid tours. Among them, only 7 were better than the best.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img05.webp"
    alt="Tour length versus iteration over 347 iterations, log scale: a vertical drop from 265,437 to about 20,000 at the first iteration, then a nearly flat best-so-far line; gray dots are the valid attempts, a few of them far above, up to 370,000"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The length of the tour during the run, log scale</figcaption>
</figure>

The first good idea divides the length by 12.6, so on this curve the rest of the run looks flat. Let's zoom in:

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img06.webp"
    alt="Zoom on the tour length between 17,500 and 22,000: small steps down to 19,443 at iteration 19, a plateau until iteration 130, a drop to 17,831, then attempts spread between 17,900 and 21,300 that never beat it"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The same curve, zoomed: two plateaus and one big step at iteration 130</figcaption>
</figure>

Three phases appear:

1. **Iterations 1 to 19: quick progress.** According to the ideas written by the model: nearest neighbor + 2-opt (21,078), then multi-start (19,771), iterated local search (19,713), simulated annealing (19,648), "best improvement" 2-opt (19,499), more diverse perturbations (19,443). The textbook path, in 20 minutes.
2. **Iterations 20 to 129: the first plateau.** 110 iterations, almost 2 hours, without any progress.
3. **Iteration 130: the big step, then the second plateau.** 19,443 drops to 17,831 (-8.3%). Then 217 iterations, almost 3 hours, without any progress.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img07.webp"
    alt="Three tours of the 500 cities side by side: the file order at 09:59 (265,437, a mess of crossing lines), the best at 11:00 (iteration 19, 19,443, with a few long edges crossing the map) and the best at 14:29 (iteration 130, 17,831, a clean loop without crossings)"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The best tour at the start, at 11:00 and at the end</figcaption>
</figure>

Look at the middle tour: a few long edges cross the map, and some of them cross each other. Yet the whole point of 2-opt is to remove crossings. This is the clue to what happened during the first plateau.

### Stuck on one idea
{: .no_toc }

Here are the ideas of the plateau, taken from `log.jsonl` (the beginning of each one):

```text
22 ok  19,774  I will replace the Best Improvement 2-opt local search with a First Improvement 2-opt search...
23 ok  19,648  I will replace the Best Improvement 2-opt local search with a First Improvement 2-opt search...
24 ok  19,648  I will replace the Best Improvement 2-opt search with a First Improvement 2-opt search...
...
127 ok 19,921  The primary bottleneck is the $O(N^2)$ Best Improvement (BI) local search...
128 ok 19,975  The primary bottleneck in the existing solver is the Best Improvement (BI) local search...
129 ok 19,771  I will refactor the `two_opt_optimization` function from Best Improvement (BI) to First Improvement (FI)...
130 ok 17,831  The primary bottleneck is the Best Improvement (BI) local search... I will refactor `two_opt_optimization` to use a First Improvement (FI) strategy...
```

Between iterations 20 and 130, the model proposed **the same idea 90 times**: go back from "best improvement" to "first improvement" in the 2-opt. Ironically, it is the exact opposite of the change it made at iteration 13. And this despite the rule "Do not resubmit an idea that failed above unless you fix the cause", and although the history showed 8 failures of this very idea every time.

The idea was *right*, though. In the best improvement version, the 2-opt scans the $$500 \times 499 / 2 \approx 125{,}000$$ pairs of edges to apply **one** single move, then starts the scan again. Starting from a nearest neighbor tour, hundreds of moves are needed: in 25 seconds of Python, the 2-opt never finishes, and the tour keeps its crossings (the middle tour above).

So why did the right idea fail 89 times? Let's compare a failed version (iteration 67) with the winner (iteration 130). Here is what they do when they find a good move:

```python
# Iteration 67 (rejected)
if delta > 0:
    # First Improvement: Apply the swap immediately and restart the search
    current_tour = two_opt_swap(current_tour, i, j)
    ...
    break               # leave the j loop...
if improvement_found:
    break               # ...and the i loop: next scan starts again from i = 0

# Iteration 130 (new best)
if delta > 1e-9:
    # First Improvement: Apply and break immediately
    current_tour = two_opt_swap(current_tour, i, j)
    ...
    break               # leave the j loop only: the scan goes on with i + 1
```

The failed version is the textbook first improvement: after each move, it starts scanning from the first city again, so it checks the beginning of the tour over and over. The winner leaves only the inner loop and goes on with the next `i`: a single scan can apply up to 499 moves. Its comment says "break immediately", its code does something else, and something better. Was it a deliberate choice or a happy accident? We will never know: the model rewrote the whole function at each iteration, and one of these 90 rewrites happened to be the fast one. With a temperature of 0.8, a good idea also needs a bit of luck.

The second plateau is the same story, with a new obsession. From iteration 210 or so, almost every idea starts with "I will replace the weak Nearest Neighbor initialization heuristic with the Farthest Insertion heuristic" (127 ideas mention the nearest neighbor after iteration 130). Some versions got close (17,903 at iteration 263, 17,961 at iteration 311), none was better.

{: .important }
> The 4.5-hour run (17,831) did **worse** than the 10-minute test run 4 of Episode 00 (17,072). A long run is not a better run: a small model with a short memory explores a narrow path and can stay stuck on it for hours.

### The best code
{: .no_toc }

The winner of iteration 130 is 277 lines long. According to its docstring and comments, its `solve()` works in two phases:

1. **Multi-start**: 30 nearest neighbor tours from random cities, each one improved by a first improvement 2-opt, keep the best one.
2. **Iterated local search**: shake the best tour (reverse a random segment, a long one 20% of the time), run a short 2-opt on it, keep it if it is better, until 25 s.

The code is readable and commented. That's what it *says*. To know what it *does*, I wrapped its functions to count the calls and time them during one run:

```text
nearest_neighbor_initialization: 1 call
two_opt_optimization:            2 calls, the first one returns at 25.0 s
```

One single start instead of 30, and the first 2-opt never stops before the deadline. Yet, given 120 seconds instead of 25, it returns exactly the same length: the 2-opt reached its local optimum long before 25 s, and then... it keeps turning. Here is why. When `i = 0` and `j = 499`, the two "edges" of the move are actually the same edge, the one that closes the tour:

```python
prev_i_idx = (i - 1 + N) % N      # i = 0   -> 499, that is j
next_j_idx = (j + 1) % N          # j = 499 -> 0,   that is i

old_dist = distance(cities[cpi], cities[ci]) + distance(cities[cj], cities[cnj])   # 2 x the closing edge
new_dist = distance(cities[cpi], cities[cj]) + distance(cities[ci], cities[cnj])   # 0 + 0
delta = old_dist - new_dist                                                        # > 0: "improvement"!
```

The code sees a gain, reverses the whole tour (which does not change its length), starts again, finds the same fake gain... until the deadline. So the multi-start, the iterated local search and the simulated annealing never run. They are 100 lines of dead code. The real solver of iteration 130 is: **one nearest neighbor from a random city, then a 2-opt**. That's all.

There is more. The iterated local search, which never runs, contains this:

```python
# Large jump perturbation (20% of the time)
min_segment_size = max(3, N // 3)                    # 166 for 500 cities
i = random.randint(0, N - 1)                         # i can be 400...
j = random.randint(i + min_segment_size, N - 1)      # ...then randint(566, 499): ValueError
```

This is exactly the error of iteration 347 (`empty range in randint(592, 499)`), and of the very first test run. If the 2-opt bug were fixed, the ILS would run, and would crash from time to time. Two bugs that cancel each other out.

{: .warning }
> The loop only checks *what the code returns*, not *how* it gets there. A solver full of dead code, which would crash if one bug were fixed, can still be the best. The comments and the "idea" written by the model describe its *intentions*, not what the code does. If we want to learn something from the best code, we must read it, and measure it.

### A word of caution about luck
{: .no_toc }

Most solvers of the run use randomness (random starting cities, random perturbations). Run the same code twice, and you get two different lengths. Since each attempt is evaluated only once, an attempt can be accepted because it was lucky, not because it is better.

So I ran the best code of the run 10 more times, with the same 500 cities:

```text
18,177.7   18,159.4   18,106.1   18,262.9   18,245.1
18,243.7   18,361.1   18,354.3   18,318.6   18,159.9

mean 18,238.9, standard deviation 87.7, min 18,106.1, max 18,361.1
```

Not once did it find 17,831 again. Not even close: the best of the 10 runs is 275 above. Now that we know what the solver really does, this is no surprise. Its only random choice is the starting city of the nearest neighbor. Some starting cities lead, after the 2-opt, to a better local optimum than others, and iteration 130 drew a very good one. 17,831 is 4.6 standard deviations below the mean: a big stroke of luck.

This changes the reading of the zoomed curve. The step at iteration 130 is real (first improvement against best improvement: about 18,200 against 19,443), but its height is partly luck. And during the 217 following iterations, the model was not competing against a solver that makes 18,200, but against a lucky draw of 17,831. Several good ideas may have been rejected this way, and the second plateau is partly an artifact of our evaluation.

The fix is simple: evaluate each candidate several times and compare averages. This is the first fix of version 2, below.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## How much did it cost?

The GPU used 257 Wh in 4.5 hours, 57 W on average. At 0.20 EUR per kWh, that is about **0.05 EUR**. Only the GPU is measured: the CPU, which runs the evaluations, and the screen add some more. Even if we double the number, the run costs about a dime. Over a full 8-hour night with the right power supply, expect about 500 Wh of GPU energy, 0.10 EUR.

For this price, the GPU generated 1.2 million tokens and tested 347 solvers.

The comparison with a subscription is not entirely fair: a frontier model would probably have found a better tour in a handful of iterations, and would not have proposed the same idea 90 times. But that's not the point. The point is that the loop can run every night, on any problem with a score, for the price of a few cents of electricity, and without touching the quota I keep for my daytime work.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Version 2 of the loop

Let's sum up what went wrong during the long run. Not on the model's side: on ours. The loop measured one thing, the length of one run, and it gave the model no way to discover three problems:

1. **Luck.** A record of 17,831 that the same code reaches once in a blue moon, and that blocked every honest attempt for 3 hours.
2. **Dead code.** 100 lines that never ran, and nobody knew.
3. **Obsession.** The same idea 90 times in a row, despite a rule that forbids it.

Could we fix the model's code by hand? Sure, but that would miss the point: the goal is a loop that runs alone. So the three fixes are in the loop, and none of them is specific to the TSP. The [code is on GitHub](https://github.com/40tude/40tude.github.io/tree/master/docs/09_ml_ai/010_ollama_overnight_tsp/assets/tsp){:target="_blank"}, and every change is marked `Version 2` in the comments, with the reason why.

### Fix 1: three runs per candidate
{: .no_toc }

Each candidate now runs 3 times, and the loop compares the **mean** lengths. One run takes up to 30 seconds, so three runs in a row would triple the time of an iteration. But the solvers are single-threaded Python, and my laptop has 20 logical cores: the three runs go side by side, in parallel.

```python
from concurrent.futures import ThreadPoolExecutor

def evaluate_many(candidate, runs=3):
    # Three threads, each one launches its own Python process and waits for it:
    # the three runs happen at the same time.
    with ThreadPoolExecutor(max_workers=runs) as pool:
        results = list(pool.map(lambda _: evaluate(candidate), range(runs)))

    failed = [r for r in results if r["status"] != "ok"]
    if failed:
        # One failure out of three is enough to reject the candidate:
        # we want code that works every time, not once.
        ...
    lengths = [r["length"] for r in results]
    return {"status": "ok",
            "length": statistics.mean(lengths),      # the score
            "spread": statistics.stdev(lengths),     # how much it varies
            ...}
```

I checked that the parallel runs do not slow each other down too much: a pure Python benchmark takes 2.2 s alone, and 2.1 to 2.5 s when three of them run together.

The prompt now shows the spread too: "length 18,029 +/- 177". A model that reads this can understand that a difference of 50 means nothing.

Is it enough? The mean of 3 runs still varies, but its spread is about $$\sqrt{3} \approx 1.7$$ times smaller than the spread of one run: about $$88 / 1.7 \approx 51$$ for the best solver of the long run. To reach a mean of 17,831, the three runs would have to be lucky together, 8 standard deviations below the average. That does not happen, even in 600 iterations.

### Fix 2: report the code that never ran
{: .no_toc }

This is the one I like best. When it runs a candidate, `runner.py` now records which lines are executed. Python 3.12 brought a tool made for this: `sys.monitoring`. We ask it to call a small function each time a line runs, and this function answers `DISABLE`: "thanks, do not call me again for this line".

```python
import sys

def start_coverage(filename):
    executed = set()                       # the line numbers that ran
    mon = sys.monitoring

    def on_line(code, line):
        if code.co_filename == filename:   # only the lines of the candidate, not of Python itself
            executed.add(line)
        return mon.DISABLE                 # each line reports itself ONCE

    mon.use_tool_id(mon.COVERAGE_ID, "tsp-coverage")
    mon.register_callback(mon.COVERAGE_ID, mon.events.LINE, on_line)
    mon.set_events(mon.COVERAGE_ID, mon.events.LINE)
    return executed
```

Why this detail matters: a classic profiler slows the code down, sometimes by 2. For a solver that stops at a deadline, slower code means a different run: fewer iterations, maybe a phase that does not start. Here, each line costs one call the first time it runs, then nothing. The measure does not change what it measures.

After the run, the lines that could run (Python knows them, it compiled the file) minus the lines that did run gives the dead code. `evaluate.py` groups them into blocks, and writes a sentence the model can use. On the best solver of the long run, it gives:

```text
Coverage of the current best in 3 run(s): 61 statements never ran in any run: lines 217-275
(31 statements, starting with `if N < 4:`); lines 89-130 (28 statements, starting with
`if use_first_improvement:`); line 81 (1 statement, ...), and 1 smaller block.
Code that never runs is useless: make it run (does an earlier loop use all the time,
or never end?) or remove it.
```

Two details. The model does not see line numbers in the prompt, so each block comes with its first line of code: `if N < 4:` speaks to it, "line 217" does not. And a line is reported only if it ran in **none** of the 3 runs: a branch that depends on chance may run in one run and not in another.

### Fix 3: a warning when the model goes in circles
{: .no_toc }

"Do not resubmit an idea that failed above" was in the prompt from the start, and the model ignored it 90 times. A general rule does not work: we need a specific alarm.

To detect that two ideas are the same, I use a very simple measure: the **Jaccard index** of their words. Take the set of words of each idea (4 letters or more, without "will", "this", "improve"...), and divide the number of shared words by the number of words in total:

$$J(A, B) = \frac{|A \cap B|}{|A \cup B|}$$

Two rephrasings of the same idea ("refactor two_opt_optimization from Best Improvement to First Improvement") score about 0.4. Two different ideas, below 0.1. Above 0.3, we consider them similar. When the latest idea looks like at least 4 of the last 8, the prompt gets this paragraph:

```text
## Warning: you are going in circles
Your recent ideas are variations of this one: "The primary bottleneck in the existing solver is
the Best Improvement (BI) local search, ... I will refactor `two_opt_optimization` to use First Improv"
Since the last improvement, it was tried 47 times and never beat the best. Do NOT propose it again.
Choose a clearly different direction, and say in your first sentence how it differs from this idea.
```

This is what it would have said at iteration 129 of the long run (the measure is crude: it recognizes 47 of the 90 rephrasings, enough to raise the alarm). Two more things for this call only:

* the model must say *how* its new idea differs: a small model follows a concrete instruction better than a general rule,
* the **temperature** goes from 0.8 to 1.1. The temperature controls how much the model dares to pick less likely words. Higher, it is more "creative", and more likely to leave its favorite idea.

### Testing version 2
{: .no_toc }

`test_evaluate.py` gets 8 new checks: the mean and the spread of 3 runs of a random solver, a solver whose code all ran, a solver with a function never called and a phase that never starts, three infinite loops in parallel (the story of this one is below), a solver that crashes in exactly one of its three runs, and three tests of the repetition detection (two rephrasings are similar, two different ideas are not, and no false alarm). 27/27.

Then a 10-minute run:

```text
17:57:55 | iter 001 | timeout | ... | rejected: solve() took 34.1 s, limit is 30 s: stop the search earlier
17:58:46 | iter 002 | timeout | ...
17:59:25 | iter 003 | length 19,741 +/- 0 (1 statement never ran in any run) | best 19,741 | NEW BEST
18:00:20 | iter 004 | timeout | ...
...
18:03:42 | iter 009 | error | ...
18:04:24 | iter 010 | length 18,202 +/- 141 (3 statements never ran in any run) | best 18,202 | NEW BEST | REPEAT x5, T=1.1
```

* The first attempt took 26.6 s when I ran it alone, but 34 s in 2 of its 3 runs: its time checks are too far apart, and three runs give three chances to go over. Rejected, rightly so: it would have been accepted by version 1.
* Iterations 4 to 9: six times "Multi-Start Local Search", six failures. At iteration 10, the alarm goes off ("REPEAT x5"), the model switches to simulated annealing... and finds the new best. The fix worked on its first occasion.
* 7 timeouts out of 10 is a lot. Like in the first test runs, the model learns the time budget from the history. The night will tell if it learns it for good.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The night, at last

### False start
{: .no_toc }

At 11:36 pm, I launched the night. At 11:39 pm, the loop crashed at iteration 4, with a `PermissionError`: impossible to delete a `stderr.txt` file in the throwaway folder, "used by another process".

The culprit was a change made a few hours earlier. To make sure that `uv` picks Python 3.12 or newer, I had added a PEP 723 header to the scripts. With this header, `uv` runs the script in a temporary virtual environment, and on Windows, the `python.exe` of a virtual environment is only a **launcher**: it starts the real interpreter as a second process. Iteration 4 contained an infinite loop. At the timeout, the evaluator killed the launcher... and the real interpreter, stuck in the loop, kept running, with its files open.

The fix is two lines: run the candidates with the real interpreter (`sys._base_executable`), and let the cleanup of the throwaway folder ignore a locked file instead of crashing. Plus a regression test: three infinite loops in parallel. A good reminder that the 10-minute test run is not optional, even for a "harmless" change. Then I launched the night again.

### The results
{: .no_toc }

At 11:47 pm, the second launch, with the same command as before and 8 hours this time:

```powershell
uv run loop.py --hours 8
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img08.webp"
    alt="Windows Terminal running loop.py for 8 hours: seed solver at 265,437, new bests at 20,286, 17,622, 17,404 and 17,350 in the first five minutes, each line showing the mean length, its spread and the number of statements that never ran, and the first REPEAT x4, T=1.1 at iteration 17"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The night begins: four new bests in five minutes, and the first warning at iteration 17</figcaption>
</figure>

The lines are longer than in version 1: each one now shows the mean of the 3 runs, its spread ("+/- 90"), the number of statements that never ran, and, when the alarm goes off, "REPEAT x4, T=1.1". At 7:47 am, the loop stopped by itself:

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img09.webp"
    alt="End of the night in Windows Terminal: iterations 655 to 680, all rejected, many with REPEAT warnings counting up to x146, then the summary: 680 model calls in 8.00 h, 7 improvements, best 17,209.8, GPU energy 459 Wh"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>7:47 am: 680 model calls, 7 improvements, best 17,210, 459 Wh</figcaption>
</figure>

```powershell
uv run plot.py ../../raw_assets/tsp_runs/20261210_234659 --at 03:00
```

```text
run            20261210_234659
duration       8.00 h, 680 model calls (85/h)
statuses       ok 607, error 49, timeout 16, invalid 8
improvements   7
length         265,436.7 -> 17,209.8 (-93.5%)
tokens         2,016,507 generated
GPU energy     459 Wh, 0.092 EUR at 0.2 EUR/kWh (GPU only: a lower bound for the laptop)
```

Side by side with the long run of version 1:

| | Long run (version 1) | Night (version 2) |
|---|---|---|
| Duration | 4.5 h | 8 h |
| Model calls | 347 (77 per hour) | 680 (85 per hour) |
| Timeouts | 23 (6.6%) | 16 (2.4%) |
| Errors and invalid tours | 20 (5.8%) | 57 (8.4%) |
| New bests | 7 | 7 |
| Best length | 17,831 (one run) | 17,210 (mean of 3 runs) |
| GPU energy | 257 Wh | 459 Wh |

Fewer timeouts, even though each candidate now has 3 chances to go over the limit. The model did learn the time budget from the history, as hoped after the 10-minute test. More errors, though: 18 of them are the same bug (`UnboundLocalError: cannot access local variable 'T'`), in 18 rewrites of the same simulated annealing, from iteration 364 to iteration 675. The history shows the error every time, the model makes it again.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img10.webp"
    alt="Tour length versus iteration over 680 iterations, log scale: a vertical drop from 265,437 to about 17,400 in the first iterations, then a flat best-so-far line; gray dots are the valid attempts, most of them just above the line, a few up to 370,000"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The length of the tour during the night, log scale</figcaption>
</figure>

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img11.webp"
    alt="Zoom on the tour length between 17,000 and 21,500: a drop to 17,350 at iteration 8, a plateau until iteration 295, three small steps down to 17,210 at iteration 346, then attempts between 17,200 and 21,500 that never beat it"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The same curve, zoomed: a fast start, three small steps around iteration 300, and two long plateaus</figcaption>
</figure>

The shape is the same as during the long run, with different numbers:

1. **Iterations 1 to 8: the textbook path, in 5 minutes.** Nearest neighbor + 2-opt (20,286), iterated local search (17,622), best improvement 2-opt (17,404), segment reversal as perturbation (17,350). At 11:52 pm, the night is already better than the 4.5 hours of the long run.
2. **Iterations 9 to 294: the first plateau.** 286 iterations, 3 hours and 20 minutes, without any progress.
3. **Iterations 295 to 346: three small steps in 36 minutes.** Multi-start (17,278), simulated annealing (17,245), distance matrix (17,210). That is 0.8% better than at 11:52 pm. Or is it? Keep these three steps in mind, we come back to them with the luck test.
4. **Iterations 347 to 680: the second plateau.** 334 iterations, 4 hours, without any progress.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img12.webp"
    alt="Three tours of the 500 cities side by side: the file order at 23:47 (265,437, a mess of crossing lines), the best at 03:00 (iteration 8, 17,350) and the best at 07:47 (iteration 346, 17,210); the last two are clean loops without crossings and look almost the same"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The best tour at the start, at 3:00 am and at the end: the last two are hard to tell apart</figcaption>
</figure>

### Did the alarm work?
{: .no_toc }

The alarm went off **216 times**, at about one call out of three. The first time at iteration 17, the last time at iteration 680.

Does the model obey? For one call, yes. Without a warning, the new idea looks like the previous one (Jaccard index above 0.3) 23% of the time. Right after a warning, only 6% of the time (12 out of 216). The model reads "Do NOT propose it again", and does something else.

But only for one call. At the next one, the warning is gone from the prompt, and the favorite idea comes back. Over the whole night, 70 to 80% of the ideas talk about "first improvement" or "best improvement", the obsession of the long run. The counter of the warning shows it: x10 at iteration 339, x41 at iteration 656, x146 at iteration 670. The alarm breaks a series, not a habit.

And the calls with a warning are not better ones. With a temperature of 1.1, the model dares more, and misses more: the median length of their valid tours is 18,412, against 17,587 for the other calls. Out of 216 warned calls, a single one was accepted as a new best (iteration 339, the switch to simulated annealing). Out of 464 normal calls, 6 were.

{: .note }
> The detection works. The cure is too weak: a warning that lasts one call is a slap on the wrist. A next version could keep a list of banned ideas in the prompt for, say, the next 20 calls. But let's not fool ourselves: an 8-attempt history is a very short memory, and a small model comes back to what it knows best.

### Dead code, almost gone
{: .no_toc }

Here, the fix did its job. The best of the long run carried 61 statements that never ran. During the night, the median valid attempt has 2, and the best has 2 as well:

```text
2 statements never ran in any run: lines 210-211 (2 statements, starting with `best_length_global = current_length`)
```

Here they are, in the branch of the simulated annealing that accepts a *worse* tour:

```python
else:
    # Accept worse solution probabilistically
    probability = math.exp(-delta_L / T)
    if random.random() < probability:
        current_length = optimized_length
        current_tour = optimized_tour

        # Update global best only if the new state is globally better
        if current_length < best_length_global:     # a worse tour cannot be the best
            best_length_global = current_length     # line 210: never runs, and never will
            best_tour_global = optimized_tour       # line 211
```

These two lines are harmless: they can't run by construction. The coverage says *that* a line never ran, not *why*. Sometimes it points at a bug, as in the long run. Sometimes it points at a useless line, as here.

### What the best code really does
{: .no_toc }

Its idea says "pre-calculate a distance matrix". Its docstring says "Simulated Annealing over Local Search (SA-LS)". The coverage says that nearly all the code runs. So everything is fine? Let's measure, as in the long run. I counted the turns of the main loop and recorded the change of length at each one (the variable `delta_L`):

```text
iterations of the annealing loop: 347 in 25 s
first one ends at 2.7 s: delta_L = -3,544
then: 345 times delta_L = 0, once delta_L = -18
```

The beginning is good: nearest neighbor from a random city, then a best improvement 2-opt that reaches its local optimum in 2.7 seconds (with the distance matrix, the scan of the 125,000 pairs of edges is a table lookup instead of two square roots).

And then, nothing happens for 22 seconds. Here is why. At each turn, the "perturbation" reverses a random segment of the tour. But reversing a segment is *exactly* one 2-opt move. So the 2-opt that follows looks for the best move... and finds the one that reverses the segment back. The tour comes back to the same local optimum, `delta_L` is 0, the annealing accepts it ($$e^{0} = 1$$), and the next turn starts again from the same place. 345 times.

So the real solver of the night is: **one nearest neighbor from a random city, then a 2-opt**. Exactly like the best code of the long run, except that this time the 2-opt is correct. The simulated annealing is a placebo, and the coverage can't see it: its lines *do* run, they just don't change anything.

The placebo is older than the annealing. The solver of iteration 8 (17,350, at 11:52 pm) already had the same "perturbation", undone at each turn by the same 2-opt. The only difference: its nearest neighbor always starts from city 0. Same code, same cities, same tour: this is why its 3 runs gave exactly 17,350 (spread 0 in the log).

{: .note }
> This is a classic of the textbooks, by the way: the standard perturbation of an iterated local search is the "double bridge", which cuts the tour in 4 pieces and swaps two of them. A 2-opt cannot undo it in one move. A segment reversal, it undoes right away.

### The luck test
{: .no_toc }

Same test as for the long run: the best code of the night, 10 more runs, same 500 cities.

```text
17,277.0   17,739.3   17,522.0   17,388.8   17,072.1
17,202.5   17,387.4   17,365.8   17,217.1   17,328.7

mean 17,350.1, standard deviation 184.6, min 17,072.1, max 17,739.3
```

Mean: **17,350**. The exact score of iteration 8, the deterministic solver of 11:52 pm.

Now everything falls into place. The solver of iteration 8 starts from city 0, which happens to be an average starting city. The later solvers start from a random city, which gives 17,350 *on average*, sometimes 17,072, sometimes 17,739. Then, among the hundreds of candidates of the night that boil down to "nearest neighbor + 2-opt", some drew three good starting cities at once. Iteration 346 got 17,283, 17,072 and 17,275: mean 17,210, accepted.

So the three small steps of iterations 295 to 346 are not progress. They are luck again, only less luck than during the long run. A mean of 3 runs varies $$\sqrt{3}$$ times less than one run, here $$185 / \sqrt{3} \approx 107$$. 17,210 is 1.3 of these standard deviations below the true level: a draw that happens about one time in ten. With hundreds of candidates of the same kind, it was bound to happen. The record of the long run was 4.6 standard deviations below its level: version 2 turned a big stroke of luck into a small one. It did not remove luck.

The real result of the night is therefore: **17,350, reached at iteration 8, after 5 minutes.** The 7 hours and 55 minutes that followed did not improve the solver.

{: .warning }
> Comparing means is not enough when we compare hundreds of candidates. The best of many means is still the luckiest one. A stricter loop would ask for a margin (accept only if the mean is better by, say, 2 standard deviations of the mean), or would run a candidate that looks like a winner 10 more times before accepting it.

### Version 1 against version 2
{: .no_toc }

Is version 2 better? Here is what we can say, and what we can't.

* **The score.** The true level of the best solver went from 18,239 (long run) to 17,350 (night), 4.9% shorter. But the night got there in 5 minutes, at iteration 8. One run of each is not a comparison: another run of version 1 could have found the same solver just as fast. Why does "nearest neighbor + 2-opt" give 17,350 here and 18,239 in the long run? Not the same 2-opt (best improvement here, first improvement there), not the same starting cities: I did not dig further.
* **Luck.** Reduced, not removed. The numbers in the log are closer to the truth (17,210 against 17,350, instead of 17,831 against 18,239), but the loop still accepted lucky draws.
* **Dead code.** Fixed: 2 statements instead of 61, and they are harmless. But the coverage cannot see code that runs for nothing, like the placebo annealing.
* **Obsession.** Detected 216 times, cured for one call each time. Not fixed.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Cleaning up

Once the experiments are over, the lab of [Part 1]({%link docs/09_ml_ai/005_ollama/ollama_01.md%}#reproduce-the-benchmark-on-your-pc){:target="_blank"} can go. `Remove-OllamaLab.ps1` removes only what `Install-OllamaLab.ps1` added: the models it downloaded, and Ollama itself if the script installed it. Start with `-WhatIf` to see what would be removed. The run folders of the loop (`runs`, next to `loop.py`) are not touched: delete them by hand if you no longer need them.

```powershell
.\Remove-OllamaLab.ps1 -WhatIf
.\Remove-OllamaLab.ps1
```




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

The loop works: more than 1,000 solvers written, tested and measured in two long runs, unattended, for about 15 cents of GPU energy. But the night did not bring what I hoped for. Its real result was there after 5 minutes, and the 8 hours only polished the luck of the draw.

Both long runs showed the same limits, and they are on *our* side as much as on the model's. Measuring one number, once, is not enough. A record can be luck, and even a mean of 3 runs can be lucky when we compare hundreds of candidates. A solver can carry 100 lines that never run, or run a loop that changes nothing. And a small model, left alone with a short memory, comes back to its favorite idea, even when we tell it 216 times to stop.

None of the three fixes of version 2 is specific to the TSP: run each candidate several times, tell the model which parts of its code never ran, and raise an alarm when it goes in circles. Two of them did their job, the third one only half of it. The lesson of Episode 00 still holds: feedback must say what to fix. And a new one: the loop only learns what we measure. We measured the length and the coverage, so the model was free to write a placebo annealing that looked good on both.

Next steps:

* Accept a candidate only if it beats the best by a margin, or confirm it with 10 more runs before accepting it.
* Keep a list of banned ideas in the prompt for 20 calls, instead of a warning that lasts one call.
* Give `gemma4:26b` a chance: slower, it does not fit in 8 GB of VRAM, but maybe it plans better.
* Compare with the Claude Code version of the loop (`ollama launch claude --model gemma4-e4b-64k --yes -- -p "..."`) to measure the price of the agent.
* Apply the loop to another problem with a score: the code changes, the loop does not.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliography

* [Part 1: Running Local LLMs on Windows 11]({%link docs/09_ml_ai/005_ollama/ollama.md%})
* [Episode 00: building the loop, test runs and checklist]({%link docs/09_ml_ai/010_ollama_overnight_tsp/ollama_overnight_tsp_00.md%})
* [Python documentation: sys.monitoring](https://docs.python.org/3/library/sys.monitoring.html){:target="_blank"}
* [Wikipedia: Jaccard index](https://en.wikipedia.org/wiki/Jaccard_index){:target="_blank"}
* [The scripts of this article on GitHub](https://github.com/40tude/40tude.github.io/tree/master/docs/09_ml_ai/010_ollama_overnight_tsp/assets/tsp){:target="_blank"}
* [Ollama: API reference](https://docs.ollama.com/api){:target="_blank"}
* [Google DeepMind: AlphaEvolve](https://deepmind.google/blog/alphaevolve-a-gemini-powered-coding-agent-for-designing-advanced-algorithms/){:target="_blank"}
* [Andrej Karpathy: autoresearch](https://github.com/karpathy/autoresearch){:target="_blank"}
* [Wikipedia: Travelling salesman problem](https://en.wikipedia.org/wiki/Travelling_salesman_problem){:target="_blank"}
* [Wikipedia: 2-opt](https://en.wikipedia.org/wiki/2-opt){:target="_blank"}
* [Python documentation: subprocess](https://docs.python.org/3/library/subprocess.html){:target="_blank"}
