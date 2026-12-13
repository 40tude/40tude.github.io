---
published: true
author: 40tude
lang: en-US
layout: default
title: "What Is a Power Law? Formula, Log-Log Plots and Examples - 00"
description: "Discover power laws from raw data: Kleiber's law from mouse to elephant, earthquake magnitudes, and the log-log plot that reveals the exponent."
image: docs/03_maths/021_power_laws/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Maths"
# nav_order: 36
math: mathjax
date:               2026-04-10 15:00:00
# last_modified_date is updated by .git/hooks/pre-commit
last_modified_date: 2026-12-14 00:34:22
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }





<!-- <h2 align="center"><span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span></h2> -->




## Episode 00
{: .no_toc .fs-5 }


{: .note }
> This post is a series of **2 episodes**. It discovers power laws the way scientists did, from raw data, then gives the theory and the tools to tell a real power law from an impostor.
>
> * [Episode 00]({%link docs/03_maths/021_power_laws/power_laws.md%}) **(you are here)**: Kleiber's law and the Gutenberg-Richter law, step by step from the data, then the general recipe.
> * [Episode 01]({%link docs/03_maths/021_power_laws/power_laws_01.md%}): the definition, scale invariance, how to tell a power law from an exponential, rigorous fitting, heavy tails and when to use a power law.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* A **power law** looks like $$y = C \cdot x^{\alpha}$$.
* **The log-log diagnostic**: plot $$\log y$$ vs $$\log x$$. A straight line means power law. The slope is the exponent $$\alpha$$.
* **Kleiber's law**: from mouse to elephant, the metabolic rate grows as $$M^{3/4}$$, not as $$M$$. The log-log plot showed it decades before a theory explained it.
* **Gutenberg-Richter law**: earthquake counts look exponential in magnitude, but magnitude is already a logarithm. In energy, it is a power law.
* **Heavy tail**: the probability of extreme events decays much slower than an exponential. Catastrophic earthquakes, financial crashes and viral content are all far more likely than a Gaussian or exponential model would predict.



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="A bald villain in a grey suit strokes a hairless cat in a pink lair, flanked by armed women in pink dresses and henchmen in sunglasses"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Muahaha… I don’t rule the world. I just control the tail.</figcaption>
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
<!-- ## Introduction

Lorem... -->




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Example 1: Kleiber's Law (Metabolic Rate vs Body Mass)


<!-- ###################################################################### -->
### The Setup
{: .no_toc }

In the 1930s, [Max Kleiber](https://en.wikipedia.org/wiki/Max_Kleiber){:target="_blank"} was measuring how much oxygen different animals consume per day (from mice to cows). He had a simple, practical question: **if I double an animal's body mass, how much more food does it need?**

The naive hypothesis, the "obvious" one, was linear: twice the mass $$\rightarrow$$ twice the energy. Some biologists argued for a $$2/3$$ exponent, based on surface-area reasoning (heat loss scales with surface, surface scales as $$M^{2/3}$$).

Like Galileo before him, Kleiber just… measured things.


<!-- ###################################################################### -->
### The Raw Data
{: .no_toc }

| Animal | Body mass $$M$$ (kg) | Metabolic rate $$B$$ (watts) |
|--------|-------------------|---------------------------|
| Mouse | 0.025 | 0.24 |
| Rat | 0.3 | 1.45 |
| Cat | 3 | 8.0 |
| Dog | 11 | 22.7 |
| Human | 70 | 82 |
| Cow | 400 | 270 |
| Elephant | 3000 | 1100 |


<!-- ###################################################################### -->
### Step 1: Plot linearly. It's a mess.
{: .no_toc }

On linear axes, the elephant dominates everything and we can't see structure in the small animals at all. We notice it's "some kind of curve" but can't say more.


<!-- ---------------------------------------------------------------------- -->
#### **Side Note**
{: .no_toc }

* Feel free to copy and paste the code of this article, online, in a [Jupyter Notebook](https://jupyter.org/){:target="_blank"}
* Otherwise you can download a notebook [here](assets/power_laws.ipynb){:target="_blank"}. It contains all the sample code.


```python
import matplotlib.pyplot as plt

# Data: Kleiber's metabolic scaling
animals = ["Mouse", "Rat", "Cat", "Dog", "Human", "Cow", "Elephant"]
M = [0.025, 0.3, 3, 11, 70, 400, 3000]       # body mass (kg)
B = [0.24, 1.45, 8.0, 22.7, 82, 270, 1100]    # metabolic rate (W)

fig, ax = plt.subplots(figsize=(9, 6))
ax.plot(M, B, 'o', markersize=8, color='#2a6496')

for name, m, b in zip(animals, M, B):
    ax.annotate(name, (m, b), textcoords="offset points", xytext=(8, 8), fontsize=10)

ax.set_xlabel("Body mass M (kg)", fontsize=13)
ax.set_ylabel("Metabolic rate B (W)", fontsize=13)
ax.set_title("Metabolic Rate vs Body Mass", fontsize=14)
ax.grid(True, alpha=0.3)
fig.tight_layout()
plt.show()
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img01.webp"
    alt="Linear scatter plot of metabolic rate versus body mass: mouse, rat, cat and dog crushed into the bottom-left corner, elephant far top right"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On linear axes, the elephant dominates and the small animals vanish in a corner</figcaption>
</figure>


With the help of the graph, we immediately *see* the problem: data for small animals are packed into the bottom-left corner while the elephant is on the other side of the scale. We can't zoom on small animals without "losing" larger ones. That's exactly the visual motivation for switching to another scaling.


<!-- ###################################################################### -->
### Step 2: Try log-linear. Does it straighten?
{: .no_toc }

Let's plot $$\log B$$ vs $$M$$. Still curved. Not exponential.

```python
import numpy as np
import matplotlib.pyplot as plt

# Data: Kleiber's metabolic scaling
animals = ["Mouse", "Rat", "Cat", "Dog", "Human", "Cow", "Elephant"]
M = np.array([0.025, 0.3, 3, 11, 70, 400, 3000])       # body mass (kg)
B = np.array([0.24, 1.45, 8.0, 22.7, 82, 270, 1100])    # metabolic rate (W)

fig, ax = plt.subplots(figsize=(9, 6))
ax.plot(M, np.log10(B), 'o', markersize=8, color='#2a6496')

for name, m, b in zip(animals, M, B):
    ax.annotate(name, (m, np.log10(b)), textcoords="offset points", xytext=(8, 8), fontsize=10)

ax.set_xlabel("Body mass M (kg)", fontsize=13)
ax.set_ylabel("log₁₀(B)  [B in watts]", fontsize=13)
ax.set_title("log(Metabolic Rate) vs Body Mass: semi-log", fontsize=14)
ax.grid(True, alpha=0.3)
fig.tight_layout()
plt.show()
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img02.webp"
    alt="Semi-log plot of log10 of metabolic rate versus body mass, the seven animals follow a curve, not a straight line"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On a semi-log plot the points still curve: not an exponential</figcaption>
</figure>


The small animals are more visible now, but the points still curve. This confirms this isn't an exponential relationship (which would appear as a straight line here).


<!-- ###################################################################### -->
### Step 3: Try log-log.
{: .no_toc }

Let's plot $$\log B$$ vs $$\log M$$:

| $$\log_{10} M$$ | $$\log_{10} B$$ |
|---------------|---------------|
| -1.60 | -0.62 |
| -0.52 | 0.16 |
| 0.48 | 0.90 |
| 1.04 | 1.36 |
| 1.85 | 1.91 |
| 2.60 | 2.43 |
| 3.48 | 3.04 |



{% raw %}
```python
import numpy as np
import matplotlib.pyplot as plt

# Data: Kleiber's metabolic scaling
animals = ["Mouse", "Rat", "Cat", "Dog", "Human", "Cow", "Elephant"]
M = np.array([0.025, 0.3, 3, 11, 70, 400, 3000])       # body mass (kg)
B = np.array([0.24, 1.45, 8.0, 22.7, 82, 270, 1100])    # metabolic rate (W)

# Log-log linear fit: log(B) = a * log(M) + b
coeffs = np.polyfit(np.log10(M), np.log10(B), 1)
exponent, log_prefactor = coeffs
prefactor = 10 ** log_prefactor

# Fit line over a smooth range
M_fit = np.logspace(np.log10(M.min()) - 0.3, np.log10(M.max()) + 0.3, 200)
B_fit = prefactor * M_fit ** exponent

# Plot
fig, ax = plt.subplots(figsize=(9, 6))
ax.loglog(M, B, 'o', markersize=9, color='#2a6496', zorder=5)
ax.loglog(M_fit, B_fit, '--', color='#cc4444', linewidth=1.5,
          label = "Fit: $B = %.2f \\, M^{%.2f}$" % (prefactor, exponent))

# Annotate each animal
offsets = {
    "Mouse": (10, 8), "Rat": (10, -12), "Cat": (10, 8),
    "Dog": (-15, -18), "Human": (10, 8), "Cow": (-15, -18), "Elephant": (10, 8),
}
for name, m, b in zip(animals, M, B):
    dx, dy = offsets[name]
    ax.annotate(name, (m, b), textcoords="offset points", xytext=(dx, dy), fontsize=10)

ax.set_xlabel("Body mass $M$ (kg)", fontsize=13)
ax.set_ylabel("Metabolic rate $B$ (W)", fontsize=13)
ax.set_title("Kleiber's Law: Metabolic Scaling", fontsize=14)
ax.legend(fontsize=12)
ax.grid(True, which="both", alpha=0.3)
fig.tight_layout()
plt.show()
```
{% endraw %}


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img03.webp"
    alt="Log-log plot of metabolic rate versus body mass, the seven animals from mouse to elephant aligned on a dashed fitted line"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Aha moment: on log-log axes the points fall on a straight line</figcaption>
</figure>

Now the points fall on a straight line. This is our moment of discovery.


<!-- ###################################################################### -->
### Step 4: Read off the slope
{: .no_toc }

<!-- From mouse to elephant: $$\Delta \log M = 3.48 - (-1.60) = 5.08$$, $$\Delta \log B = 3.04 - (-0.62) = 3.66$$.

$$\hat{\alpha} = \frac{3.66}{5.08} \approx 0.72$$

Linear regression on all 7 log-log points gives $$\hat{\alpha} \approx 0.74$$, intercept $$\approx -0.10$$, so:

$$\boxed{B \approx 0.8 \cdot M^{3/4}}$$ -->


<!-- ---------------------------------------------------------------------- -->
#### **Step 4.1: A quick estimate of the slope**
{: .no_toc }

We can get a rough idea by using just the two extreme points (mouse and elephant):

$$\hat{\alpha}_{\text{rough}} = \frac{\Delta \log B}{\Delta \log M} = \frac{\log(1100) - \log(0.24)}{\log(3000) - \log(0.025)} = \frac{3.04 - (-0.62)}{3.48 - (-1.60)} = \frac{3.66}{5.08} \approx 0.72$$

This tells us the slope is *somewhere around* 0.72 but we only used 2 points out of 7, so it's a rough estimate.


<!-- ---------------------------------------------------------------------- -->
#### **Step 4.2: A better estimate using all the data**
{: .no_toc }

A linear regression on all 7 log-log points uses every animal, not just the extremes, so it's more reliable. It gives:

$$\hat{\alpha} = 0.72, \qquad \hat{b} = 0.56$$

where the fitted line is $$\log B = \hat{b} + \hat{\alpha} \cdot \log M$$, i.e. $$\log B = 0.56 + 0.72 \cdot \log M$$. This is the dashed line of the log-log figure above: $$10^{0.56} \approx 3.6$$, hence $$B = 3.60 \, M^{0.72}$$ in its legend.


<!-- ---------------------------------------------------------------------- -->
#### **Step 4.3: Why do we write $$3/4$$ instead of $$0.72$$?**
{: .no_toc }

Both 0.72 (rough) and 0.72 (regression) are *empirical estimates*. They come from a small, noisy dataset and carry some uncertainty. The true slope could reasonably be anything between about 0.70 and 0.78.

The fraction $$3/4 = 0.75$$ sits right in the middle of that range. Physicists and biologists prefer it because:

- it's within the measurement uncertainty of both estimates,
- a clean fraction suggests there may be a deeper structural explanation (and indeed, the West-Brown-Enquist model from 1997 derives $$3/4$$ from theoretical principles about fractal vascular networks).

So $$3/4$$ is not a third, different value, it's the theoretical "round number" that our noisy estimates are consistent with.


<!-- ---------------------------------------------------------------------- -->
#### **Step 4.4: From the intercept to the prefactor 3.4**
{: .no_toc }

Once the slope is set to $$3/4$$, the intercept must be recomputed: the best line of slope $$3/4$$ through our 7 points passes through their center of gravity $$(\overline{\log M}, \overline{\log B})$$, which gives $$\overline{\log B} - \frac{3}{4}\overline{\log M} \approx 0.53$$. The equation in log-space is:

$$\log B = 0.53 + \frac{3}{4}\log M$$

We need to convert this back to an ordinary equation $$B = C \cdot M^{3/4}$$. Taking the log of both sides of that ordinary equation gives $$\log B = \log C + \frac{3}{4}\log M$$, so by comparison:

$$\log C = 0.53$$

To find $$C$$, we "undo" the logarithm (base 10):

$$C = 10^{0.53} \approx 3.39 \approx 3.4$$

We can check on a calculator: $$10^{0.53} = 3.388...$$


<!-- ---------------------------------------------------------------------- -->
#### **Step 4.5: Final result**
{: .no_toc }

$$\boxed{B \approx 3.4 \cdot M^{3/4}}$$

where $$B$$ is in watts, $$M$$ is in kilograms, and $$3.4$$ is not a mysterious constant, it's simply $$10^{\text{intercept}} = 10^{0.53}$$. Quick check for a 70 kg human: $$3.4 \cdot 70^{3/4} \approx 82$$ W, exactly the value of the table.


<!-- ###################################################################### -->
### Step 5: Testing the three hypotheses against the data
{: .no_toc }

<!--
| Hypothesis | Exponent | Prediction for elephant vs mouse ratio | Observed |
|------------|----------|----------------------------------------|----------|
| Linear | 1.0 | $$(3000/0.025)^{1.0} = 120\,000\times$$ | — |
| Surface area | 0.67 | $$(120\,000)^{0.67} = 3\,800\times$$ | — |
| **Kleiber** | **0.75** | $$(120\,000)^{0.75} = 18\,600\times$$ | **$$1100/0.24 \approx 4\,600\times$$** |

None is perfect (real biology is noisy), but $$3/4$$ fits dramatically better than $$1$$ or $$2/3$$, and it holds across **27 orders of magnitude** of body mass when we include bacteria and whales. That robustness is the signature that we've found something real.
 -->


We have a mouse (0.025 kg, 0.24 W) and an elephant (3000 kg, 1100 W). The mass ratio between them is:

$$\frac{M_{\text{elephant}}}{M_{\text{mouse}}} = \frac{3000}{0.025} = 120\,000$$

The **observed** metabolic rate ratio is:

$$\frac{B_{\text{elephant}}}{B_{\text{mouse}}} = \frac{1100}{0.24} \approx 4\,580$$

So the elephant is 120 000 times heavier, but only about 4 600 times more "energy-hungry." The question is: which model predicts this correctly?

If $$B = C \cdot M^{\alpha}$$, then the ratio of metabolic rates is:

$$\frac{B_{\text{elephant}}}{B_{\text{mouse}}} = \left(\frac{M_{\text{elephant}}}{M_{\text{mouse}}}\right)^{\alpha} = 120\,000^{\,\alpha}$$

Let's compute this for each hypothesis:

| Hypothesis | Exponent $$\alpha$$ | Predicted ratio $$120\,000^{\,\alpha}$$ | Observed ratio | How far off? |
|---|---|---|---|---|
| Linear ("metabolism proportional to mass") | 1.0 | $$120\,000^{1.0} = 120\,000$$ | 4,580 | **26× too high** |
| Surface area (Rubner's law) | 2/3 | $$120\,000^{2/3} \approx 2\,430$$ | 4,580 | **1.9× too low** |
| **Kleiber's law** | **0.75** | $$120\,000^{0.75} \approx 6\,450$$ | **4,580** | **1.4× too high** |

How to read this table: if the elephant-to-mouse metabolic ratio is really about 4 580, then:

- The **linear** model ($$\alpha = 1$$) predicts 120 000. It overshoots by a factor of 26. It's wildly wrong because it assumes a big animal is just a "scaled-up small animal" with no efficiency gain.
- The **surface area** model ($$\alpha = 2/3$$) predicts 2 430. It undershoots by almost half. It's in the right ballpark but systematically too low.
- **Kleiber's** model ($$\alpha = 3/4$$) predicts 6 450. It overshoots by only about 40%. With just two noisy data points, that's remarkably close.

None of the three is exact, which is normal: real biological data is noisy, and the mouse and elephant don't sit perfectly on any theoretical line. But $$\alpha = 3/4$$ is clearly the best of the three.

**Why this is convincing beyond just two animals:** When biologists extend this analysis from bacteria ($$10^{-13}$$ W) to blue whales ($$10^{4}$$ W), spanning roughly **27 orders of magnitude** in body mass, the $$3/4$$ exponent continues to hold. A pattern that survives across such an enormous range is very unlikely to be a coincidence; it points to a universal structural constraint on how organisms distribute energy.


<!-- ###################################################################### -->
### Why 3/4 and not 2/3? The physical story came *long after* the data.
{: .no_toc }

The $$\frac{3}{4}$$ exponent was a mystery for 60 years. In 1997, West, Brown & Enquist showed it emerges from the **fractal geometry of vascular networks**: the network must fill a 3D volume but itself has fractal dimension and the math forces $$\alpha = \frac{3}{4}$$. The law was discovered empirically decades before it was understood theoretically. **Data first, theory second.**




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Example 2: Gutenberg-Richter Law (Earthquake Magnitudes)


<!-- ###################################################################### -->
### The Setup
{: .no_toc }

In the 1940s, Beno Gutenberg and Charles Richter were cataloguing California earthquakes. They had counts of earthquakes per year at each magnitude level. The question: **is there a pattern in how often large vs small quakes occur?**

The engineering hope was that large earthquakes were rare "anomalies", exponentially rare, like failures in most engineered systems, so we could define a "maximum credible earthquake." Spoiler alert: that hope was wrong.


<!-- ###################################################################### -->
### The Raw Data (simplified, order-of-magnitude realistic)
{: .no_toc }

| Magnitude $$M$$ | Quakes/year in California |
|---------------|--------------------------|
| 2 | ~1000 |
| 3 | ~300 |
| 4 | ~100 |
| 5 | ~30 |
| 6 | ~10 |
| 7 | ~3 |
| 8 | ~1 |


```python
import matplotlib.pyplot as plt

# Gutenberg-Richter: earthquake frequency in California
magnitude = [2, 3, 4, 5, 6, 7, 8]
quakes_per_year = [1000, 300, 100, 30, 10, 3, 1]

fig, ax = plt.subplots(figsize=(9, 6))
ax.plot(magnitude, quakes_per_year, 'o', markersize=8, color='#2a6496')

ax.set_xlabel("Magnitude M", fontsize=13)
ax.set_ylabel("Earthquakes per year", fontsize=13)
ax.set_title("Earthquake Frequency vs Magnitude (California)", fontsize=14)
ax.grid(True, alpha=0.3)
fig.tight_layout()
plt.show()
```




<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img04.webp"
    alt="Linear scatter plot of earthquakes per year versus magnitude 2 to 8, counts drop from 1000 to near zero"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Same story as the metabolic data: on linear axes the small magnitudes crush everything else</figcaption>
</figure>


<!-- ###################################################################### -->
### Step 1: First look: is it exponential?
{: .no_toc }

Let's plot $$\log N$$ vs $$M$$ (log-linear):

| $$M$$ | $$\log_{10} N$$ |
|-----|---------------|
| 2 | 3.0 |
| 3 | 2.5 |
| 4 | 2.0 |
| 5 | 1.5 |
| 6 | 1.0 |
| 7 | 0.5 |
| 8 | 0.0 |



```python
import numpy as np
import matplotlib.pyplot as plt

# Gutenberg-Richter: earthquake frequency in California
magnitude = np.array([2, 3, 4, 5, 6, 7, 8])
quakes_per_year = np.array([1000, 300, 100, 30, 10, 3, 1])

fig, ax = plt.subplots(figsize=(9, 6))
ax.plot(magnitude, np.log10(quakes_per_year), 'o', markersize=8, color='#2a6496')

ax.set_xlabel("Magnitude M", fontsize=13)
ax.set_ylabel("log₁₀(N)", fontsize=13)
ax.set_title("log₁₀(Earthquakes per year) vs Magnitude", fontsize=14)
ax.grid(True, alpha=0.3)
fig.tight_layout()
plt.show()
```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img05.webp"
    alt="Semi-log plot of log10 of earthquakes per year versus magnitude, seven points on a straight descending line"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On a semi-log plot the points fall on a perfect straight line</figcaption>
</figure>




**This is a perfect straight line.** Slope = $$-0.5$$ per unit magnitude. So:

$$\log_{10} N = 3 - 0.5 \cdot M \implies N = 10^{3 - 0.5M} = 10^3 \cdot 10^{-0.5M}$$

Wait, that looks like an **exponential in $$M$$**, not a power law! Case closed?


<!-- ###################################################################### -->
### Step 2: The key insight: magnitude is already a log scale
{: .no_toc }

Richter magnitude is defined as:

$$M = \log_{10}\left(\frac{E}{E_0}\right) \cdot \frac{2}{3} \quad \text{(approximately)}$$

So $$M \propto \log E$$, meaning **energy $$E \propto 10^{1.5M}$$**.

Substitute $$M = \frac{2}{3}\log_{10}(E/E_0)$$ into the Gutenberg-Richter relation:

$$\log_{10} N = a - b \cdot M = a - b \cdot \frac{2}{3}\log_{10} E + \text{const}$$

$$\log_{10} N = \text{const} - \frac{2b}{3} \log_{10} E$$

$$\boxed{N(E) \propto E^{-2b/3}}$$

**It's a power law in energy**, with exponent $$-2b/3$$. In our table the count drops by a factor $$10^{0.5} \approx 3$$ per unit of magnitude, so $$b = 0.5$$ and the exponent is $$-2b/3 = -1/3$$.


<!-- ###################################################################### -->
### Step 3: What this means concretely
{: .no_toc }

$$N(>E) \propto E^{-1/3}$$

A quake releasing $$1000\times$$ more energy is only $$10\times$$ rarer (since $$1000^{1/3} = 10$$). A quake releasing $$10^6\times$$ more energy is only $$100\times$$ rarer. **There is no characteristic earthquake size.** The ratio is always the same. That's **scale invariance** in action.

Real earthquake catalogs give $$b \approx 1$$, hence $$N \propto E^{-2/3}$$: our simplified table exaggerates the tail, but the structure is exactly the same.

The exponential-in-magnitude formula and the power-law-in-energy formula are the **same statement**, just in different variables. The discovery was realizing that magnitude was already a compressed (logarithmic) representation, and that uncompressing it reveals the true power law structure.


<!-- ---------------------------------------------------------------------- -->
#### **Side Note**
{: .no_toc }

**"Heavy tail"** is a precise mathematical concept: it means the tail of the distribution decays slower than any exponential. Formally, for a heavy-tailed distribution, $$\lim_{x \to \infty} e^{\lambda x} \cdot P(X > x) = \infty$$ for all $$\lambda > 0$$. Power laws satisfy this. The tail is "heavy" because it carries more probability mass than we'd expect: extreme events are rare but not *as* rare as an exponential would predict.


<!-- ###################################################################### -->
### The engineering consequence
{: .no_toc }

If seismic energy followed a true exponential distribution (with a characteristic scale), there would be a natural maximum earthquake and risk would be bounded. The power law means **there is no such maximum**. The distribution has a **heavy tail**. Every time we think we've seen the biggest possible earthquake, the math says there's a finite probability of something larger. This fundamentally changed how nuclear plants, dams, and bridges are designed.




```python
import numpy as np
import matplotlib.pyplot as plt

# -----------------------------
# Parameters
# -----------------------------
alpha = 2.5          # Pareto tail exponent
lam_exp = 1.0        # Exponential decay rate
lam_test = 0.3       # Lambda used in the heavy-tail definition

x = np.linspace(1, 40, 1000)

# -----------------------------
# Survival functions P(X>x)
# -----------------------------
# Exponential tail
S_exp = np.exp(-lam_exp * x)

# Pareto tail (power law)
S_par = x**(-alpha)

# -----------------------------
# Plot 1: Tail probabilities
# -----------------------------
plt.figure(figsize=(10,6))
plt.semilogy(x, S_exp, label='Exponential tail', linewidth=3)
plt.semilogy(x, S_par, label='Power-law tail (heavy tail)', linewidth=3)

plt.title("Tail Probability P(X>x): Exponential vs Heavy Tail")
plt.xlabel("Event size x")
plt.ylabel("Survival probability (log scale)")
plt.legend()
plt.grid(True)
plt.show()


# -----------------------------
# Plot 2: Log-log reveals power law
# -----------------------------
plt.figure(figsize=(10,6))
plt.loglog(x, S_exp, label='Exponential', linewidth=3)
plt.loglog(x, S_par, label='Power law', linewidth=3)

plt.title("Log-Log View (Power law becomes a straight line)")
plt.xlabel("Event size x")
plt.ylabel("P(X>x)")
plt.legend()
plt.grid(True)
plt.show()


# -----------------------------
# Illustration of heavy-tail definition:
# exp(lambda x) * P(X>x)
# -----------------------------
test_exp = np.exp(lam_test*x) * S_exp
test_par = np.exp(lam_test*x) * S_par

plt.figure(figsize=(10,6))
plt.yscale('log')
plt.plot(x, test_exp, label=r'$e^{\lambda x} P(X>x)$ exponential', linewidth=3)
plt.plot(x, test_par, label=r'$e^{\lambda x} P(X>x)$ Pareto', linewidth=3)

plt.title("Mathematical Heavy-Tail Test")
plt.xlabel("x")
plt.ylabel(r'$e^{\lambda x} P(X>x)$')
plt.legend()
plt.grid(True)
plt.show()


# -----------------------------
# Extreme-event comparison
# -----------------------------
thresholds = [5, 10, 20]

print("\nProbability of very large events:")
for t in thresholds:
    p_exp = np.exp(-lam_exp*t)
    p_par = t**(-alpha)

    print(f"\nThreshold x > {t}")
    print(f"Exponential : {p_exp:.3e}")
    print(f"Power law   : {p_par:.3e}")
    print(f"Power-law is {p_par/p_exp:.1f} times larger")


# -----------------------------
# Optional: earthquake interpretation
# -----------------------------
print("\nInterpretation:")
print("In a heavy-tailed model, catastrophic earthquakes remain much")
print("more probable than an exponential model would suggest.")
print("That is the sense in which the tail is 'heavy'.")
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img11.webp"
    alt="Semi-log plot of tail probability versus event size, the exponential tail drops as a straight line while the power-law tail stays far above"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The heavy tail stays orders of magnitude above the exponential one</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The General Recipe

Both previous examples follow the same narrative, the same story:

1. **Measure without assumptions**. Just collect $$(x_i, y_i)$$ pairs (usually, harder than anticipated)
2. **Plot linearly**. See a curve, gain intuition about scale
3. **Try log-linear**. Test the exponential hypothesis explicitly
4. **Try log-log**. If this straightens, we have a power law candidate
5. **Fit the slope**. Get $$\hat{\alpha}$$ with error bars
6. **Check competing models**. Don't just confirm, try to falsify
7. **Ask what the exponent means**. The number $$\alpha$$ often encodes deep geometry or mechanism
8. **Watch for hidden variables**. Like Richter's magnitude being already logarithmic

The moment of discovery is always **step 4**. The log-log plot snapping into a straight line when everything else was a curve. That's the "aha" moment we will remember.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## To be continued

Two examples, one recipe, and the same straight line on log-log axes each time. In [Episode 01]({%link docs/03_maths/021_power_laws/power_laws_01.md%}), we step back to define what a power law really is, see why scale invariance sets it apart from an exponential, and learn how to test a power law honestly before trusting it with earthquakes or a financial crash.



----

| Previous episode | Next episode |
|:---|---:|
| | [Episode 01: Theory and tests →]({%link docs/03_maths/021_power_laws/power_laws_01.md%}) |
