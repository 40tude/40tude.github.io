---
published: true
author: 40tude
lang: en-US
layout: default
title: "What Is a Power Law? Formula, Log-Log Plots and Examples - 01"
description: "Power law vs exponential: scale invariance, the log-log test, MLE fitting, the Clauset warning, heavy tails, infinite variance and the 2008 crisis."
image: docs/03_maths/021_power_laws/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Maths"
# nav_order: 36
math: mathjax
date:               2026-04-10 15:01:00
# last_modified_date is updated by .git/hooks/pre-commit
last_modified_date: 2026-12-14 10:28:02
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }





<!-- <h2 align="center"><span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span></h2> -->




## Episode 01
{: .no_toc .fs-5 }


{: .note }
> This post is a series of **2 episodes**. It discovers power laws the way scientists did, from raw data, then gives the theory and the tools to tell a real power law from an impostor.
>
> * [Episode 00]({%link docs/03_maths/021_power_laws/power_laws.md%}): Kleiber's law and the Gutenberg-Richter law, step by step from the data, then the general recipe.
> * [Episode 01]({%link docs/03_maths/021_power_laws/power_laws_01.md%}) **(you are here)**: the definition, scale invariance, how to tell a power law from an exponential, rigorous fitting, heavy tails and when to use a power law.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* $$\alpha$$ determines whether a system has a meaningful average or variance. When $$\alpha \leq 2$$, average behavior becomes unstable, making models based on “typical” outcomes unreliable and increasing the risk of catastrophic surprises in areas like policy, infrastructure, and finance.
* **Scale invariance**: doubling $$x$$ always multiplies $$y$$ by the same factor ($$2^{\alpha}$$), no matter where we start. Exponentials don't have this property.
* Power laws appear everywhere: city populations, wealth distribution, word frequencies (Zipf), web links, solar flares, file sizes.
* **Exponential vs power law in one rule**:
    * constant ratio per *multiplicative* step in $$x$$ means power law
    * constant ratio per *additive* step means exponential.
* Power laws emerge from **multiplicative processes without a characteristic scale** ("the rich get richer")
* Exponentials emerge from **constant-rate processes with a characteristic scale** (radioactive decay).
* **Warning (Clauset, 2009)**: "looks linear on log-log" is necessary but not sufficient. Log-normal distributions can fool us. Use Maximum Likelihood Estimation and goodness-of-fit tests before claiming a power law.





<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img08.webp"
    alt="Two panels comparing 2x to the 1.5 and 2e to the 0.15x: straight power law on the log-log plot, straight exponential on the log-linear plot"
    style="max-width: 100%; height: auto;"
/>
<figcaption>The log-log trick: each family becomes a straight line on its own axes</figcaption>
</figure>






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}

- TOC
{:toc}






In the [previous episode]({%link docs/03_maths/021_power_laws/power_laws.md%}), we let the data speak: the metabolic rate of seven animals and the yearly count of California earthquakes. Both curves became straight lines on log-log axes, and we turned that discovery into an eight-step recipe. Now let's give the object a proper definition, see what makes it so different from an exponential, and learn how to test it rigorously.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## So, what is a Power Law?

A power law is a relationship of the form:

$$y = C \cdot x^{\alpha}$$

where $$C$$ is a constant and $$\alpha$$ is the **exponent** (the key parameter). That's it. Deceptively simple.

Compare immediately with an exponential:

$$y = C \cdot e^{\lambda x}$$

The crucial structural difference: in a power law, $$x$$ is the **base**. In an exponential, $$x$$ is the **exponent**. This one difference has enormous consequences.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Starting Simple: Concrete Calculations


<!-- ###################################################################### -->
### Power law examples we already know
{: .no_toc }

**Area of a circle:** $$A = \pi r^2 \rightarrow$$ exponent $$\alpha = 2$$

**Volume of a sphere:** $$V = \frac{4}{3}\pi r^3 \rightarrow$$ exponent $$\alpha = 3$$

**Gravitational force:** $$F = G \frac{m_1 m_2}{r^2} \rightarrow$$ exponent $$\alpha = -2$$ (decreasing)

Now let's feel the difference between power law and exponential growth numerically.

Take $$y = x^2$$ vs $$y = e^x$$, starting at $$x = 1$$:

| x | $$x^2$$ | $$e^x$$ |
|---|-------|--------|
| 1 | 1 | 2.7 |
| 2 | 4 | 7.4 |
| 5 | 25 | 148 |
| 10 | 100 | 22,026 |
| 20 | 400 | 485,165,195 |


```python
import numpy as np
import matplotlib.pyplot as plt

# Comparison: power law vs exponential
x = np.array([1, 2, 5, 10, 20])
power = x ** 2
expo = np.exp(x)

fig, ax = plt.subplots(figsize=(9, 6))
ax.semilogy(x, power, 'o-', markersize=8, color='#2a6496', label='$x^2$ (power law)')
ax.semilogy(x, expo, 's-', markersize=8, color='#cc4444', label='$e^x$ (exponential)')

ax.set_xlabel("x", fontsize=13)
ax.set_ylabel("y  (log scale)", fontsize=13)
ax.set_title("Power Law vs Exponential: the exponential always wins", fontsize=14)
ax.legend(fontsize=12)
ax.grid(True, which="both", alpha=0.3)
fig.tight_layout()
plt.show()
```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img06.webp"
    alt="Semi-log plot comparing x squared and e to the x for x from 1 to 20, the exponential rises as a straight line far above the power law"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The semi-log y-axis makes the contrast dramatic</figcaption>
</figure>

<!-- $$e^x$$ shoots up as a straight line while $$x^2$$ curves upward only very slightly. This clearly shows that exponential functions always outperform power laws when $$x$$ is large. -->

The exponential **annihilates** the power law for large $$x$$. This is the fundamental theorem of comparing these two families: **exponentials always eventually dominate power laws**, no matter how large $$\alpha$$ is.

But for small $$x$$, or when $$\alpha$$ is large, power laws can look like exponentials locally and this is a source of much confusion.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The Signature Property: Scale Invariance

Power laws have a remarkable property that exponentials do **not** share: **scale invariance** (also called self-similarity).

Watch what happens when we multiply $$x$$ by a constant factor $$k$$:

$$y(kx) = C(kx)^{\alpha} = k^{\alpha} \cdot Cx^{\alpha} = k^{\alpha} \cdot y(x)$$

Doubling $$x$$ always multiplies $$y$$ by exactly $$2^{\alpha}$$, **regardless of where we are on the curve**. The ratio depends only on the factor $$k$$, not on the starting value of $$x$$.

With an exponential: $$y(kx) = Ce^{\lambda kx} = e^{\lambda(k-1)x} \cdot Ce^{\lambda x}$$. The multiplier **depends on $$x$$**, it's not constant. Scale invariance is broken.

**Practical meaning:** For a power law with $$\alpha = 2$$, a city 10× bigger than another will always have roughly $$10^2 = 100$$× more of whatever is being measured (road surface, number of gas stations…), regardless of whether we are comparing 10k vs 100k cities, or 100k vs 1M cities. The ratio is always the same.

{% raw %}
```python
import numpy as np
import matplotlib.pyplot as plt

# Scale invariance: power law vs exponential
x = np.linspace(1, 10, 200)
alpha = 2
lam = 0.5

y_power = x ** alpha
y_expo = np.exp(lam * x)

# Pick two starting points, double each
x1, x2 = 2, 5
k = 2

fig, axes = plt.subplots(1, 2, figsize=(14, 6))

# --- Left panel: Power law ---
ax = axes[0]
ax.plot(x, y_power, '-', color='#2a6496', linewidth=2)
for xi in [x1, x2]:
    y_lo = xi ** alpha
    y_hi = (k * xi) ** alpha
    ratio = y_hi / y_lo
    ax.plot([xi, k * xi], [y_lo, y_hi], 'o', markersize=9, color='#cc4444')
    ax.annotate('', xy=(k * xi, y_hi), xytext=(k * xi, y_lo),
                arrowprops=dict(arrowstyle='<->', color='#cc4444', lw=1.5))
    ax.text(k * xi + 0.3, (y_lo + y_hi) / 2, f'×{ratio:.0f}',
            color='#cc4444', fontsize=12, va='center')

ax.set_xlabel('x', fontsize=13)
ax.set_ylabel('y', fontsize=13)
ax.set_title(f'Power law $y = x^{{{alpha}}}$\nDoubling x → always ×{k**alpha}', fontsize=13)
ax.grid(True, alpha=0.3)

# --- Right panel: Exponential ---
ax = axes[1]
ax.plot(x, y_expo, '-', color='#2a6496', linewidth=2)
for xi in [x1, x2]:
    y_lo = np.exp(lam * xi)
    y_hi = np.exp(lam * k * xi)
    ratio = y_hi / y_lo
    ax.plot([xi, k * xi], [y_lo, y_hi], 'o', markersize=9, color='#cc4444')
    ax.annotate('', xy=(k * xi, y_hi), xytext=(k * xi, y_lo),
                arrowprops=dict(arrowstyle='<->', color='#cc4444', lw=1.5))
    ax.text(k * xi + 0.3, (y_lo + y_hi) / 2, f'×{ratio:.1f}',
            color='#cc4444', fontsize=12, va='center')

ax.set_xlabel('x', fontsize=13)
ax.set_ylabel('y', fontsize=13)
ax.set_title(f'Exponential $y = e^{{{lam}x}}$\nDoubling x → ratio depends on x!', fontsize=13)
ax.grid(True, alpha=0.3)

fig.tight_layout()
plt.show()
```
{% endraw %}



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img07.webp"
    alt="Two panels: y equals x squared where doubling x gives times 4 from both starting points, y equals e to the 0.5x where doubling gives times 2.7 or times 12.2"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Scale invariance: same ratio for the power law, ratio that depends on x for the exponential</figcaption>
</figure>

On the left, both red arrows show the same ×4 ratio (since $$2^2 = 4$$) whether we start at $$x=2$$ or $$x=5$$. That's **scale invariance**. On the right, the same doubling produces very different ratios depending on where we start. The exponential breaks scale invariance.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Where Power Laws Appear?


<!-- ###################################################################### -->
### Economics & Society
{: .no_toc }

- **Zipf's law:** The $$n$$-th most common word in any large corpus appears with frequency $$\propto 1/n$$. The most common word ("the") appears roughly twice as often as the second most common, three times the third, etc.
- **City sizes:** In most countries, city population follows $$P(rank) \propto rank^{-1}$$. France is a known exception: metropolitan Paris is about 5× Lyon, far more than the 2× Zipf predicts.
- **Wealth distribution:** Top 20% hold ~80% of wealth (Pareto's 80/20 rule). This is a power law with $$\alpha \approx 1.16$$.
- **Company sizes:** Number of companies with $$n$$ employees $$\propto n^{-\alpha}$$.


<!-- ###################################################################### -->
### Internet & Networks
{: .no_toc }

- **Web links:** Most pages have few inbound links; a tiny number (Google, Wikipedia) have billions. Distribution: $$P(k) \propto k^{-\gamma}$$, with $$\gamma \approx 2.1$$ for the web.
- **Degree distribution** in social networks (Facebook friends, Twitter followers).


<!-- ###################################################################### -->
### Nature & Physics
{: .no_toc }

- **Earthquake magnitudes** (Gutenberg-Richter law): $$\log N = a - b \cdot M$$, i.e., $$N \propto 10^{-bM}$$. The number of earthquakes of magnitude $$\geq M$$ follows a power law in energy.
- **Avalanche sizes, solar flares, forest fire extents.**
- **Metabolic rate vs body mass:** $$B \propto M^{3/4}$$ (Kleiber's law). An elephant uses about $$4\,600$$ times ($$\sim 10^{3.7}$$) more energy than a mouse, yet its mass is $$120\,000$$ times ($$\sim 10^{5.1}$$) greater. The $$3/4$$ exponent reflects fractal-like vascular network efficiency.
- **Coastline length** vs measurement scale (Mandelbrot's fractal work).


<!-- ###################################################################### -->
### Information & Language
{: .no_toc }

- **File size distributions** on the internet.
- **Number of citations** a scientific paper receives.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## How to Distinguish a Power Law from an Exponential?


<!-- ###################################################################### -->
### The log-log trick
{: .no_toc }

Take $$\log$$ of both sides of $$y = Cx^{\alpha}$$:

$$\log y = \log C + \alpha \log x$$

On a **log-log plot**, a power law becomes a **straight line** with slope $$\alpha$$. This is the primary diagnostic tool.

For an exponential $$y = Ce^{\lambda x}$$, take $$\log$$:

$$\log y = \log C + \lambda x$$

On a **log-linear plot** (log $$y$$, linear $$x$$), an exponential is a straight line. On a log-log plot, it curves upward.



```python
import numpy as np
import matplotlib.pyplot as plt

x = np.linspace(1, 50, 200)
y_power = 2 * x ** 1.5          # power law: C=2, alpha=1.5
y_expo = 2 * np.exp(0.15 * x)   # exponential: C=2, lambda=0.15

fig, axes = plt.subplots(1, 2, figsize=(14, 6))

# --- Left: log-log plot ---
ax = axes[0]
ax.loglog(x, y_power, '-', color='#2a6496', linewidth=2, label='Power law $2x^{1.5}$')
ax.loglog(x, y_expo, '-', color='#cc4444', linewidth=2, label='Exponential $2e^{0.15x}$')
ax.set_xlabel('x', fontsize=13)
ax.set_ylabel('y', fontsize=13)
ax.set_title('Log-log plot\nPower law → straight line', fontsize=13)
ax.legend(fontsize=11)
ax.grid(True, which='both', alpha=0.3)

# --- Right: log-linear plot ---
ax = axes[1]
ax.semilogy(x, y_power, '-', color='#2a6496', linewidth=2, label='Power law $2x^{1.5}$')
ax.semilogy(x, y_expo, '-', color='#cc4444', linewidth=2, label='Exponential $2e^{0.15x}$')
ax.set_xlabel('x', fontsize=13)
ax.set_ylabel('y', fontsize=13)
ax.set_title('Log-linear plot\nExponential → straight line', fontsize=13)
ax.legend(fontsize=11)
ax.grid(True, which='both', alpha=0.3)

fig.tight_layout()
plt.show()
```





<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img08.webp"
    alt="Two panels comparing 2x to the 1.5 and 2e to the 0.15x: straight power law on the log-log plot, straight exponential on the log-linear plot"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The log-log trick: each family becomes a straight line on its own axes</figcaption>
</figure>



* Left panel: on a log-log plot the power law is a perfect straight line while the exponential curves upward.
* Right panel: on a log-linear plot the roles swap. The exponential becomes the straight line. That's the diagnostic trick in one glance.


<!-- ###################################################################### -->
### Decision table
{: .no_toc }

| Plot type | Power law | Exponential |
|-----------|-----------|-------------|
| Linear-linear | Curve | Curve |
| **Log-log** | **Straight line**  | Curves |
| **Log-linear** | Curves | **Straight line**  |


<!-- ###################################################################### -->
### Worked example
{: .no_toc }

Suppose we observe this data:

| x | y |
|---|---|
| 1 | 3 |
| 2 | 12 |
| 4 | 48 |
| 8 | 192 |
| 16 | 768 |

```python
import matplotlib.pyplot as plt

x = [1, 2, 4, 8, 16]
y = [3, 12, 48, 192, 768]

fig, ax = plt.subplots(figsize=(9, 6))
ax.plot(x, y, 'o', markersize=8, color='#2a6496')

ax.set_xlabel("x", fontsize=13)
ax.set_ylabel("y", fontsize=13)
ax.set_title("Raw Data", fontsize=14)
ax.grid(True, alpha=0.3)
fig.tight_layout()
plt.show()
```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img09.webp"
    alt="Linear scatter plot of five points, x equals 1, 2, 4, 8, 16 and y from 3 to 768, rising more and more steeply"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Raw data of the worked example, on linear axes</figcaption>
</figure>







Check ratios: when $$x$$ doubles, $$y$$ quadruples. That's consistent every time $$\rightarrow$$ power law candidate with $$\alpha = 2$$.

Check: $$y = 3x^2$$. Indeed $$3(1)^2=3$$, $$3(2)^2=12$$, $$3(4)^2=48$$.

On a log-log plot: $$\log y = \log 3 + 2 \log x$$ $$\rightarrow$$ slope = 2, intercept = $$\log 3 \approx 0.48$$.


```python
import numpy as np
import matplotlib.pyplot as plt

x = np.array([1, 2, 4, 8, 16])
y = np.array([3, 12, 48, 192, 768])

# Linear fit in log-log space
coeffs = np.polyfit(np.log10(x), np.log10(y), 1)
slope, intercept = coeffs

# Fit line
x_fit = np.logspace(0, np.log10(20), 100)
y_fit = 10 ** (slope * np.log10(x_fit) + intercept)

fig, ax = plt.subplots(figsize=(9, 6))
ax.loglog(x, y, 'o', markersize=9, color='#2a6496', zorder=5, label='Data')
ax.loglog(x_fit, y_fit, '--', color='#cc4444', linewidth=1.5,
          label=f'Fit: slope = {slope:.1f}, intercept = {intercept:.2f}')

ax.set_xlabel("x", fontsize=13)
ax.set_ylabel("y", fontsize=13)
ax.set_title("Log-log plot: perfect straight line confirms $y = 3x^2$", fontsize=14)
ax.legend(fontsize=12)
ax.grid(True, which='both', alpha=0.3)
fig.tight_layout()
plt.show()
```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img10.webp"
    alt="Log-log plot of the five data points on a dashed fitted line with slope 2.0 and intercept 0.48, confirming y equals 3x squared"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On log-log axes the slope gives the exponent, the intercept gives the constant</figcaption>
</figure>


Now contrast with exponential data: $$y = 2 \cdot 3^x$$

| x | y |
|---|---|
| 1 | 6 |
| 2 | 18 |
| 3 | 54 |
| 4 | 162 |

Here when $$x$$ **increases by 1** (additive), $$y$$ **multiplies by 3** (constant ratio). For a power law, we need a multiplicative step in $$x$$ to get a constant ratio in $$y$$. That's the operational test.


<!-- ###################################################################### -->
### The "ratio test" in practice
{: .no_toc }

- Power law: $$y(2x)/y(x) =$$ constant (depends only on the factor, not on $$x$$)
- Exponential: $$y(x+1)/y(x) =$$ constant (constant ratio per additive step)




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Fitting: How to Determine That a Phenomenon Follows a Power Law


<!-- ###################################################################### -->
### Step 1: Log-log linearization
{: .no_toc }

Let's plot our data on log-log axes. If it looks linear, we have a candidate.


<!-- ###################################################################### -->
### Step 2: Linear regression on log-transformed data
{: .no_toc }

$$\log y = \alpha \log x + \log C$$

Run ordinary least squares (OLS) on $$(\log x_i, \log y_i)$$ pairs. The slope gives $$\hat{\alpha}$$, the intercept gives $$\log \hat{C}$$.

**Caution:** This minimizes error in log-space, which implicitly assumes multiplicative (relative) errors, not additive ones. Fine for many natural phenomena, but check our assumptions.


<!-- ###################################################################### -->
### Step 3: The Clauset-Shalizi-Newman warning (2009)
{: .no_toc }

A landmark paper showed that **"looks linear on log-log" is necessary but not sufficient**. Many distributions that look like power laws on a log-log plot are actually log-normal or stretched exponential.

More rigorous approach:

1. Estimate $$x_{min}$$ (the lower cutoff, below which the power law doesn't hold)
2. Use **Maximum Likelihood Estimation** to estimate $$\alpha$$:

$$\hat{\alpha} = 1 + n \left[\sum_{i=1}^{n} \ln \frac{x_i}{x_{min}}\right]^{-1}$$

3. Use a **Kolmogorov-Smirnov test** to measure goodness-of-fit
4. Compare with alternative distributions (log-normal, exponential) via likelihood ratio tests

The code below runs this pipeline on two synthetic datasets: one sampled from a true Pareto distribution and one from a log-normal that looks identical on a log-log plot. The KS p-value and the log-likelihood ratio expose the difference.

```python
import numpy as np
import matplotlib.pyplot as plt
from scipy import optimize, stats

rng = np.random.default_rng(42)
xmin = 1.0
n = 2000

# --- Case 1: true power law (Pareto, alpha=2.5) ---
# alpha is the exponent of the density p(x) ~ x^-alpha (CSN convention),
# so the CCDF P(X > x) decays as x^-(alpha-1)
alpha_true = 2.5
u = rng.uniform(0, 1, n)
data_pl = xmin * (1 - u) ** (-1 / (alpha_true - 1))

# --- Case 2: log-normal impostor ---
data_ln = rng.lognormal(mean=0.0, sigma=1.5, size=n)
data_ln = data_ln[data_ln >= xmin]


def mle_alpha(data, xmin):
    """Clauset-Shalizi-Newman MLE for power-law exponent."""
    x = data[data >= xmin]
    return 1 + len(x) / np.sum(np.log(x / xmin))


def ks_pvalue(data, xmin, alpha_hat, n_boot=400):
    """Bootstrap p-value for KS goodness-of-fit."""
    x = np.sort(data[data >= xmin])
    n = len(x)
    ecdf = np.arange(1, n + 1) / n
    tcdf = 1 - (xmin / x) ** (alpha_hat - 1)
    ks_obs = np.max(np.abs(ecdf - tcdf))
    count = 0
    for _ in range(n_boot):
        boot = xmin * rng.uniform(0, 1, n) ** (-1 / (alpha_hat - 1))
        a_b = mle_alpha(boot, xmin)
        xb = np.sort(boot)
        ecdf_b = np.arange(1, n + 1) / n
        tcdf_b = 1 - (xmin / xb) ** (a_b - 1)
        if np.max(np.abs(ecdf_b - tcdf_b)) >= ks_obs:
            count += 1
    return ks_obs, count / n_boot


def loglik_pl(data, xmin, alpha):
    x = data[data >= xmin]
    n = len(x)
    return n * np.log(alpha - 1) - n * np.log(xmin) - alpha * np.sum(np.log(x / xmin))


def loglik_ln(data, xmin):
    """Log-likelihood of a log-normal truncated at xmin, fitted by MLE."""
    x = data[data >= xmin]
    lx = np.log(x)

    def nll(p):
        mu, sigma = p[0], np.exp(p[1])
        logpdf = stats.norm.logpdf(lx, mu, sigma) - lx
        # Renormalize: the fitted density only lives above xmin
        return -(np.sum(logpdf) - len(x) * stats.norm.logsf(np.log(xmin), mu, sigma))

    res = optimize.minimize(nll, [lx.mean(), np.log(lx.std())], method="Nelder-Mead")
    return -res.fun


results = []
for data, label, color in [
    (data_pl, "True power law (Pareto)", "#FF7F0E"),
    (data_ln, "Log-normal impostor",     "#1F77B4"),
]:
    a = mle_alpha(data, xmin)
    ks, p = ks_pvalue(data, xmin, a)
    lr = loglik_pl(data, xmin, a) - loglik_ln(data, xmin)
    results.append((data, label, color, a, ks, p, lr))

fig, axes = plt.subplots(1, 2, figsize=(14, 6))

for ax, (data, label, color, a, ks, p, lr) in zip(axes, results):
    x = np.sort(data[data >= xmin])
    ccdf = 1 - np.arange(1, len(x) + 1) / len(x)
    ax.loglog(x, ccdf + 1e-6, ".", alpha=0.25, markersize=10, color=color)

    x_fit = np.logspace(np.log10(xmin), np.log10(x[-1]), 300)
    ax.loglog(x_fit, (xmin / x_fit) ** (a - 1), "-", linewidth=1,
              color="black", label=f"Power law fit  alpha={a:.2f}")

    verdict  = "CONFIRMED" if p >= 0.1 else "REJECTED"
    # |LR| below ~2: the two models fit equally well
    lr_label = ("PL favored" if lr > 2 else
                "Log-normal favored" if lr < -2 else "inconclusive")
    ax.set_title(
        f"{label}\n"
        f"KS p-value = {p:.2f}  =>  {verdict}\n"
        f"Log-LR = {lr:.1f}  ({lr_label})",
        fontsize=12,
    )
    ax.set_xlabel("x", fontsize=12)
    ax.set_ylabel("P(X > x)", fontsize=12)
    ax.legend(fontsize=11)
    ax.grid(True, alpha=0.3, which="both")

fig.suptitle("CSN Test: Confirming vs. Rejecting a Power Law")
fig.tight_layout()
plt.show()
```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img12.webp"
    alt="Two log-log CCDF plots: Pareto sample follows the fitted line with KS p-value 0.81, log-normal sample bends away with KS p-value 0.00 and a likelihood ratio favoring the log-normal"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>CSN test: confirming vs. rejecting a power law</figcaption>
</figure>

On the right, both tests agree: the KS test rejects the power law and the likelihood ratio clearly favors the log-normal. On the left, the KS test confirms the power law, but the likelihood ratio is close to 0. This is not a bug: a log-normal with a very large $$\sigma$$ looks like a straight line over our range, so the two models fit equally well. Clauset, Shalizi and Newman found the same "inconclusive" verdict on many real datasets. The KS test tells us whether the power law is plausible; the likelihood ratio only tells us which alternative is better when the data can tell them apart.


<!-- ###################################################################### -->
### Step 4: Watch for the heavy tail
{: .no_toc }

Power law distributions with $$\alpha \leq 2$$ have **infinite variance**. With $$\alpha \leq 1$$, even the mean is infinite. This section explains why, step by step and shows the consequences with an example.


<!-- ---------------------------------------------------------------------- -->
#### **The density function**
{: .no_toc }

Throughout this section we use the **CCDF tail exponent**: $$P(X > x) \sim x^{-\alpha}$$. The corresponding probability density is:

$$f(x) = \frac{\alpha}{x_{\min}} \left(\frac{x}{x_{\min}}\right)^{-(\alpha+1)}, \qquad x \geq x_{\min}$$

This is the Pareto distribution. The exponent on the density is $$-(\alpha+1)$$, one unit steeper than the tail, because differentiating $$x^{-\alpha}$$ gives $$\alpha x^{-(\alpha+1)}$$.


<!-- ---------------------------------------------------------------------- -->
#### **Why the mean can be infinite ($$\alpha \leq 1$$)**
{: .no_toc }

By definition, $$\mathbb{E}[X] = \displaystyle\int_{x_{\min}}^{+\infty} x \cdot f(x)\, dx$$. Substituting:

$$\mathbb{E}[X] = \int_{x_{\min}}^{+\infty} x \cdot \frac{\alpha}{x_{\min}^{-\alpha}} \cdot x^{-(\alpha+1)}\, dx = \alpha\, x_{\min}^{\alpha} \int_{x_{\min}}^{+\infty} x^{-\alpha}\, dx$$

The key is the integral $$\displaystyle\int_{x_{\min}}^{+\infty} x^{-\alpha}\, dx$$. Using the power rule for antiderivatives:

$$\int_{x_{\min}}^{A} x^{-\alpha}\, dx = \left[\frac{x^{1-\alpha}}{1-\alpha}\right]_{x_{\min}}^{A} = \frac{A^{1-\alpha} - x_{\min}^{1-\alpha}}{1-\alpha}$$

Now let $$A \to +\infty$$:

- If $$\alpha > 1$$: the exponent $$1 - \alpha < 0$$, so $$A^{1-\alpha} \to 0$$. The integral converges and $$\mathbb{E}[X] = \dfrac{\alpha\, x_{\min}}{\alpha - 1}$$.
- If $$\alpha \leq 1$$: the exponent $$1 - \alpha \geq 0$$, so $$A^{1-\alpha} \to +\infty$$. The integral diverges. **The mean is infinite.**

**What does "infinite mean" feel like in practice?** Draw $$n$$ samples and compute their average. The average does not settle around a fixed value as $$n$$ grows; instead, every now and then, an astronomically large value appears and jerks the average upward. There is no "typical" observation and no reliable center of gravity.


<!-- ---------------------------------------------------------------------- -->
#### **Why the variance can be infinite ($$\alpha \leq 2$$)**
{: .no_toc }


Variance is $$\text{Var}(X) = \mathbb{E}[X^2] - \mathbb{E}[X]^2$$. Even if the mean is finite ($$\alpha > 1$$), the variance is infinite when $$\mathbb{E}[X^2]$$ diverges:

$$\mathbb{E}[X^2] = \alpha\, x_{\min}^{\alpha} \int_{x_{\min}}^{+\infty} x^{1-\alpha}\, dx$$

Same reasoning: this integral converges if and only if $$1 - \alpha < -1$$, i.e., $$\alpha > 2$$.

- If $$\alpha > 2$$: variance is finite.
- If $$1 < \alpha \leq 2$$: mean exists, but variance is **infinite**. The central limit theorem does not apply. Sample averages converge, but agonizingly slowly, and fluctuations remain huge.


<!-- ---------------------------------------------------------------------- -->
#### **Summary table**
{: .no_toc }

| Condition | Mean | Variance |
|-----------|------|----------|
| $$\alpha > 2$$ | finite | finite |
| $$1 < \alpha \leq 2$$ | finite | **infinite** |
| $$\alpha \leq 1$$ | **infinite** | **infinite** |


<!-- ---------------------------------------------------------------------- -->
#### **The 2008 financial crisis: a concrete illustration**
{: .no_toc }

From the 1990s onward, banks managed risk with a tool called **Value at Risk (VaR)**. The idea is simple: "what is the maximum amount we can lose in one day, with 99% confidence?" A 10M$ VaR means that, 99 days out of 100, the daily loss stays below 10M$.

To compute VaR, risk managers modeled daily asset returns as a **Gaussian distribution**. Under a Gaussian, the probability of losing more than 5 standard deviations (a "5-sigma event") is about $$3 \times 10^{-7}$$, or once every 14 000 years. Models said such events were essentially impossible.

The problem: asset return tails are not Gaussian. Empirical studies consistently find they follow a power law with $$\alpha \approx 3$$ (the so-called "cubic law" of returns). With $$\alpha = 3$$:

$$P(|r| > k\,\sigma) \sim k^{-3}$$

A "5-sigma event" has probability $$\sim 5^{-3} = 0.8\%$$, or roughly once every 125 trading days (about six months), not once every 14 000 years. The tails of a power law are incomparably fatter than a Gaussian tail.

Because $$\alpha = 3 > 2$$, variance is technically finite, so the Gaussian models were not obviously wrong in normal times. But the Gaussian drastically underestimated the probability of extreme moves. When the 2007-2008 crisis hit, VaR models said events with probability $$10^{-7}$$ were occurring week after week. They were not outliers, they were business as usual for a power-law distribution. Banks had set aside nowhere near enough capital to cover those losses, and the rest is history.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Can We Convert Between Power Law and Exponential?

<!-- This is a subtle and interesting question. -->


<!-- ###################################################################### -->
### Mathematically: yes, via a change of variable
{: .no_toc }

Start with an exponential: $$y = Ce^{\lambda x}$$. Substitute $$x = \log t$$ (so $$t = e^x$$):

$$y = Ce^{\lambda \log t} = C \cdot t^{\lambda}$$

That's a power law in $$t$$! So: **an exponential in $$x$$ is a power law in $$e^x$$**, and conversely **a power law in $$x$$ is an exponential in $$\log x$$**.

This means log-normal data will appear as a power law if we accidentally plot it on the wrong axes (a very common mistake).


<!-- ###################################################################### -->
### Practically: when does this matter?
{: .no_toc }

In **network growth models**, preferential attachment (new nodes connect to existing nodes proportionally to their degree) generates power-law degree distributions. If instead growth were random (each new node equally likely to connect to any existing node), we would get an exponential distribution. The mechanism determines the law.

In **machine learning**: learning curves often follow a power law in the number of training samples: $$\text{error} \propto n^{-\alpha}$$. This has become crucial for **scaling laws** in large language models (Chinchilla, GPT-4 scaling). The implication is that we can extrapolate performance from small experiments: if the log-log relationship is linear, we can predict what a 10× larger model will do.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## When to Use a Power Law

We can use a power law when:

- **Scale invariance** is physically plausible. There's no natural characteristic scale in the system (vs. radioactive decay, which has a half-life: a characteristic time scale $$\rightarrow$$ exponential)
- We observe **"the rich get richer"** dynamics: multiplicative feedback, preferential attachment, cumulative advantage
- Our data has a **heavy tail** and extreme events are far more common than a Gaussian or exponential would predict
- The phenomenon involves **geometric/fractal self-similarity** (coastlines, vascular networks, drainage basins, pile of sand)
- We are dealing with **rank-frequency** relationships (words, cities, firms)

We should prefer an exponential when:

- There's a **constant per-unit-time probability** of an event (Poisson process $$\rightarrow$$ exponential waiting times)
- There's a **characteristic scale** (half-life, mean free path, time constant)
- The system has a **maximum** or **saturation** (logistic growth, not pure exponential, but related)

The deepest intuition: power laws emerge from **multiplicative processes without a characteristic scale**; exponentials emerge from **additive or constant-rate processes with a characteristic scale**.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

Power laws are not a mathematical curiosity. They are a recurring signature of how complex/scale-invariant/fractals systems actually work: a mouse and an elephant share the same metabolic blueprint scaled by a single exponent. A magnitude-8 earthquake is not a freak accident but the predictable tail of the same distribution that produces magnitude-2 tremors every day.

Three ideas are worth keeping:

1. **The log-log plot is a diagnostic, not a proof**: A straight line on log-log axes is the first clue, but log-normal distributions can produce the same visual. Rigorous confirmation requires MLE, a goodness-of-fit test, and a likelihood comparison against alternatives. This is exactly what Clauset, Shalizi, and Newman showed in 2009.

2. **The exponent $$\alpha$$ carries real stakes**: It is not just a fitting parameter. It determines whether the mean and variance of the phenomenon are mathematically finite. A system with $$\alpha \leq 2$$ has no stable "average" behavior in the sense the central limit theorem requires. Designing policy, infrastructure, or financial models as if the average were representative is how catastrophic surprises happen.

3. **The mechanism matters as much as the fit**: A power law is not just a description. It is evidence of a process, preferential attachment, self-organized criticality, multiplicative growth... Identifying that process tells us how the system will behave as it scales and whether the power law will hold beyond the range of our data.

From Kleiber's metabolic measurements in the 1930s to the scaling laws now used to predict the performance of language models, the same mathematical structure keeps reappearing. Learning to recognize it and to test it honestly is one of the most broadly useful tools in quantitative reasoning.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliography


* [Percentage and exponential growth]({%link docs/03_maths/002_pourcentages/pourcentages.md%}){:target="_blank"}


<!-- * [Link to a web page](https://cleonis.nl/physics/phys256/energy_position_equation.php).
* [Link to a page of the site]({%link docs/03_maths/013_gauss_forme_integrale_differentielle/gauss_forme_integrale_et_differentielle.md%})
-->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/MrsjMiL9W9o"
    title="Krachs Boursiers & Tremblements De Terre"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">Stock market crashes and earthquakes: power laws explained by ScienceEtonnante (in French)</figcaption>
</figure>


<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/HBluLfX2F_k?start=0"
    title="You've (Likely) Been Playing The Game Of Life Wrong"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">Veritasium on power laws, heavy tails and why the average misleads</figcaption>
</figure>




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 00: Discovering power laws]({%link docs/03_maths/021_power_laws/power_laws.md%}) | [Back to episode 00: Discovering power laws ↺]({%link docs/03_maths/021_power_laws/power_laws.md%}) |
