---
published: true
author: 40tude
lang: en-US
layout: default
title: "Understanding Gradient Descent in N Dimensions - 00"
description: "Gradient descent in N dimensions: from a laser to a model, the gradient as a vector, N independent dials and the scale problem."
image: docs/09_ml_ai/002_gradient_descent/assets/img00.webp
twitter:
  card: summary_large_image
parent: "ML & AI"
math: mathjax
date:               2025-11-24 16:00:00 +0000
last_modified_date: 2026-12-14 12:48:43
# nav_order: 9
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }

Generalizing to real-world machine learning problems.




## Episode 00
{: .no_toc .fs-5 }


{: .note }
> This post is a series of **2 episodes** on gradient descent in N dimensions. It is also the third and last part of a series on gradient descent that starts with [Part 1]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent.md%}){:target="_blank"}.
>
> * [Episode 00]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_nd.md%}) **(you are here)**: from a laser to a model, the gradient as a vector, N independent dials and the scale problem.
> * [Episode 01]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_nd_01.md%}): feature normalization, a complete Python example, vector notation with one update by hand, and high dimensions.


<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span>
</h2> -->




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* The gradient is a vector pointing "uphill" in N-dimensional space
* Each dimension is updated independently using partial derivatives
* **Important.** Features must be on similar scales or one will dominate
* The math generalizes beautifully: same principle, just more dimensions


<figure style="max-width: 225px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="Retro poster titled Gradient Descent, a skier in red racing down a steep slope"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Gradient Descent in ND.</figcaption>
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

You know what is cool with maths? Sometimes, when you don't understand something in high dimensions, let's say 3 or 4... Just go back to 2 or even 1D. Then, when you feel OK, when you truly understand what is going on, be convinced that you've understood everything. Going from 2D to 42D is just... more of the same.

Have you ever wondered what life would be like in 2D? Watch this:

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    src="https://www.youtube.com/embed/avMX-Zft7K4?start=0"
    loading="lazy"
    title="Flatland The Film: Official HD Version"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Life in a 2D world: a good warm-up before going to N dimensions.
</figcaption>
</figure>

Let's see if we can generalize to N dimensions in this post but first, let's take a step back and look at what we've accomplished so far.


<!-- ###################################################################### -->
### What We've Been Doing Until Now
{: .no_toc }

In [Part 1]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent.md%}){:target="_blank"}, we pointed a laser at a target. We had **one parameter** to adjust: the vertical position $$y\_laser$$. Our goal? Make the error $$error = y\_laser - y\_target$$ equal to zero.




In [Part 2]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_2d.md%}){:target="_blank"}, we controlled the laser in **two dimensions**: both $$x\_laser$$ and $$y\_laser$$. Same principle, just more parameters to adjust.

In both cases, we were **directly adjusting what we wanted to fix**. The laser position was wrong, so we adjusted... the laser position. Simple.


<!-- ###################################################################### -->
### The Shift: From Adjusting Positions to Building Models
{: .no_toc }

But now, we're going to make a quantum leap. We're going to use gradient descent for what it was really designed for: **machine learning**. Here's the key difference:

**Before (laser pointer)**
- We adjusted the **thing itself** (laser position)
- To match a **known target** (bullseye on the wall)
- Direct relationship: move laser → reduce error

**Now (machine learning)**
- We adjust **model parameters** (weights $$w_1, w_2, ..., w_N$$)
- To predict **unknown targets** from **known inputs**
- Indirect relationship: adjust weights ➡️ change predictions ➡️ reduce error

Let's make this concrete with an example. Imagine... Imagine we want to predict a student's final exam score. We don't directly adjust the exam score—that would be cheating. Instead, we build a **model**:

$$predicted\_score = w_1 \times study\_hours + w_2 \times sleep\_hours + w_3 \times classes\_missed + w_4 \times previous\_score$$

The **inputs** (study_hours, sleep_hours, etc.) are what we observe. The **weights** ($$w_1, w_2, w_3, w_4$$) are what we adjust. The **prediction** is what our model outputs.

Now, for a student who studied 10 hours, slept 7 hours, missed 2 classes, and scored 75 on the previous exam, our model might predict 82. But the actual score, the observation, was 85. There's an error: $$error = 82 - 85 = -3$$.

**Here's the magic**: We don't adjust the student's sleep or study hours—those are fixed, observed facts. Instead, we adjust the **weights** of our model to make better predictions next time.

This is what machine learning is: **finding the right weights** so your model makes accurate predictions. More precisely:
* Fix your target in terms of model's performance first
* Get a set of observations (this may involve cleaning, deduplicating, features engineering...)
* Select the number of features. You may keep all the features (large number of dimensions) or keep only the most relevant (study_hours, sleep_hours, etc.)
* Train the model = adjust the weights of each feature to make accurate predictions on 80% of the observations
* Check the behavior of the model on unseen observations (the remaining 20%)


<!-- ###################################################################### -->
### Same Math, Different Interpretation
{: .no_toc }

The beautiful thing? The mathematics we learned in Episodes [1]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent.md%}){:target="_blank"} and [2]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_2d.md%}){:target="_blank"} **apply exactly the same way**:

- In the laser game, we adjusted $$y\_laser$$ to minimize $$(y\_laser - y\_target)^2$$
- In machine learning, we adjust $$w_1, w_2, ..., w_N$$ to minimize $$(prediction - actual)^2$$

Same gradient descent algorithm. Same update rule: $$param\_new = param\_old - \alpha \times gradient$$.

The only difference? Now we have **many parameters** (weights) instead of just one or two positions. And that's exactly what this episode is about: scaling gradient descent to N dimensions.


<!-- ###################################################################### -->
### What We'll Learn
{: .no_toc }

In this third, and last, Episode, we'll cover:

1. How the gradient becomes a **vector** in N-dimensional space
2. Why **feature scaling** is absolutely critical (spoiler: without it, everything breaks)
3. A complete example: predicting student exam scores with real Python code
4. The "zigzag problem" and how normalization solves it
5. Clean vector notation that prepares you for advanced books

By the end, you'll understand how gradient descent powers everything from linear regression to deep neural networks. Same principle, just more dimensions.

<!-- This post will give you the solid foundations you need before diving into more advanced books like Aurélien Géron's "Hands-On Machine Learning with Scikit-Learn, Keras, and TensorFlow." Think of this as your launchpad into real machine learning. -->

Ready? Let's go.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The Pattern We've Learnt

Let's recap the previous Episodes:

**In Episode 1 (1D)**, we had:
- One variable: $$y\_laser$$
- One error: $$error = y\_laser - y\_target$$
- Cost function: $$C = error^2$$
- One gradient: $$\frac{dC}{dy\_laser} = 2 \cdot error$$
- Update rule: $$y\_new = y\_old - \alpha \cdot \text{gradient}$$

**In Episode 2 (2D)**, we had:
- Two independent variables: $$x\_laser$$ and $$y\_laser$$
- Two errors: $$error\_x$$ and $$error\_y$$
- Cost function: $$C = \frac{1}{2}(error\_x^2 + error\_y^2)$$
- Two gradients: $$\frac{\partial C}{\partial error\_x}$$ and $$\frac{\partial C}{\partial error\_y}$$
- Two update rules: one for x, one for y

Do you see the pattern? **Each dimension is independent.** We calculate the gradient for each variable separately, and we update each one using the exact same formula.

In N dimensions? Same thing. Just... more of them but again, trust yourself and don't try to draw a 42D space on a 2D sheet of paper.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## What Really Is a Gradient?

Before we jump to N dimensions, let's clarify this key concept.

In 1D, the gradient was just a number telling us "how steep is the slope?" Positive means the function goes up, negative means it goes down.

In 2D, the gradient became a **vector** with two components:

$$\nabla C = \begin{bmatrix} \frac{\partial C}{\partial x} \\ \frac{\partial C}{\partial y} \end{bmatrix}$$

Don't start to grumble. You already know the word gradient. So now, when you read $$\nabla C$$ you say "gradient of C" or "grad C". And yes, vectors are written vertically. Each line corresponds to one dimension. This vector points in the direction of **steepest ascent**. It's like a compass that always points "uphill". Do you remember the 1D Tilt-O-Meter? Here is an example of a 2D version:

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img34.webp"
    alt="Wyler BlueLEVEL-2D electronic inclinometer measuring tilt along the X and Y axes"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>A 2D version of the Tilt-O-Meter.</figcaption>
</figure>

Since we want to go **downhill** (to minimize the cost function), we move in the **opposite direction**: $$-\nabla C$$.

In N dimensions? The gradient is still a vector but it has N components:

$$\nabla C = \begin{bmatrix} \frac{\partial C}{\partial w_1} \\ \frac{\partial C}{\partial w_2} \\ \vdots \\ \frac{\partial C}{\partial w_N} \end{bmatrix}$$

Where $$w_1, w_2, ..., w_N$$ are our N parameters (weights).

**Key insight**: The gradient is a **direction** in N-dimensional space. It tells us which way to adjust all N parameters simultaneously to reduce the cost most effectively.


Imagine... Imagine you're in the Alps, in Serre Chevalier. The name of the resort is important—otherwise this example doesn't work. You and your snowboard are at the top of the "Cucumelle" slope (a red run). Don't ask me why, but you're looking for the path with the steepest descent. Believe it or not, you're mentally computing the gradient at the spot where you're sitting. You won't traverse the slope from left to right because in that case you'd be almost perpendicular to the fall line and your speed would be limited. No—instead, you plan to point the nose of your board straight downhill, go like that for 200 meters, then carve to the right... You get the idea.

Have you ever watched a drop of water in a sink? It always follows the path where the gradient is strongest. You are doing exactly the same thing but on the snow. Additionally you may visit the local hospital later today but this is a bonus.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img35.webp"
    alt="Les Vallons chairlift arrival at Serre Chevalier, skiers and snowboarders at the foot of a snowy summit"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The start of Cucumelle (on the right) at Serre Chevalier ski resort.</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## N Dimensions = N Independent Dials

Now, imagine you're standing in front of a complex control panel with N dials. Each dial controls one aspect of a machine's output. Your job? Adjust all N dials until the machine produces the perfect output.


<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img31.webp"
    alt="Airliner cockpit instrument panel covered with dials and gauges, like N dials to adjust"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>N independent parameters to optimize.</figcaption>
</figure>

Here's the beautiful part: **each dial is independent**. Turning dial #3 doesn't magically change what dial #7 does. They all contribute to the final output independently.

Mathematically, if we have N parameters $$w_1, w_2, ..., w_N$$, our prediction is:

$$\hat{y} = w_1 \cdot x_1 + w_2 \cdot x_2 + ... + w_N \cdot x_N$$

There is a "hat" and you read "y-hat" to distinguish the prediction ($$\hat{y}$$) from the observation ($$y$$).

In a more compact notation we write:

$$\hat{y} = \sum_{i=1}^{N} w_i \cdot x_i$$

**STOP!** Did you *look at* the previous formula or did you *read it*? Nothing personal but I don't trust you. Could you please do me a favor? Say it loud: "$$y$$ hat, the value predicted by our model, is the sum for $$i$$ equal 1 to $$N$$ of each feature's value $$x_i$$ multiplied by the value of the ith knob $$w_i$$".

The error is now:

$$error = \hat{y} - y\_true$$

And our cost function, using the squared error we already used, becomes:

$$C = \frac{1}{2} \cdot error^2 = \frac{1}{2} \left( \sum_{i=1}^{N} w_i \cdot x_i - y\_true \right)^2$$

Again... Do not start to grumble. Remember the Alamo and remember what we had in 2D. It looked like that:

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img21.webp"
    alt="Hand drawing of the cost C as a vector in the plane of err_x and err_y"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>In 2D, the cost C was built from two errors, err_x and err_y.</figcaption>
</figure>

Then we said that expression of $$C$$ with the square root was too complicated and we wrote: $$C = \frac{1}{2} \cdot ({error\_x}^2 + {error\_y}^2)$$. What you see above is nothing more than the same expression but in N rather than 2 dimensions.

Again, don't look at, read the math formula and say it loud as if you were explaining it to your invisible friend (good luck if your mother or wife rushes into the room and ask you "what's going on here!")

To minimize this cost in N dimensions, we need to compute the gradient with respect to **each** parameter $$w_i$$:

$$\frac{\partial C}{\partial w_i} = error \cdot x_i$$

And then update each parameter:

$$w_i\_new = w_i\_old - \alpha \cdot \frac{\partial C}{\partial w_i}$$

See? It's exactly what we did in 1D and 2D. Just... repeated N times.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The Scale Problem

Now, here's where things get tricky. And this is **crucial** for real-world applications.

Imagine we have these four features:
- Study hours: values between 0 and 20
- Sleep hours: values between 4 and 10
- Classes missed: values between 0 and 15
- Previous exam score: values between 0 and 100

Let's say we are trying to predict a student's final exam score using this equation:

$$\text{exam_score} = w_1 \cdot \text{study} + w_2 \cdot \text{sleep} + w_3 \cdot \text{missed} + w_4 \cdot \text{previous}$$

Now, suppose the student studied 10 hours, slept 7 hours, missed 2 classes, and scored 75 on the previous exam.

If all weights start at 1.0, the prediction is:

$$\hat{y} = 1 \cdot 10 + 1 \cdot 7 + 1 \cdot 2 + 1 \cdot 75 = 94$$

**Do you see the problem?** The "previous exam score" contributes $$\frac{75}{94}$$ to the prediction, while "study hours" only contributes $$\frac{10}{94}$$. The gradient will be dominated by $$w_4$$ because $$x_4$$ is so much larger!

Let's see what happens to the gradients:

$$\frac{\partial C}{\partial w_1} = error \cdot 10$$

$$\frac{\partial C}{\partial w_4} = error \cdot 75$$

The gradient for $$w_4$$ is **7.5 times larger** than for $$w_1$$, not because $$w_4$$ is more important, but simply because the feature values are on **different scales**.

This causes a nasty problem: gradient descent will spend most of its effort adjusting $$w_4$$ and will barely touch $$w_1$$, $$w_2$$, and $$w_3$$.

<!-- <div align="center">
<img src="./assets/img32.webp" alt="Two plots of cost convergence over 1000 iterations: with normalization the cost drops almost instantly, without it slowly" width="600" loading="lazy"/><br/>
<span>Without normalization, one dimension dominates.</span>
</div> -->

Visually, imagine trying to navigate down a long, narrow valley. If the scales are different, gradient descent will "**zigzag**" down the valley instead of taking the direct path. It's inefficient and slow.


<!-- ###################################################################### -->
### Let's Play with Python
{: .no_toc }

<!-- Let me show share another visualization that really drives home why normalization matters. -->

Imagine we have just two features, but one ranges from 0 to 100 and the other from 0 to 10. Our cost function forms a long, narrow valley:



```python
import numpy as np
import matplotlib.pyplot as plt
from matplotlib.patches import Ellipse

# Set random seed for reproducibility
np.random.seed(42)

# Define a simple quadratic cost function with different scales
# C(x, y) = 0.5 * (a*x^2 + b*y^2)
# where a << b creates an elongated valley

def cost_function(x, y, a=1, b=100):
    """
    Cost function with different scales for x and y.

    Args:
        x, y: coordinates
        a, b: scaling factors (b >> a creates elongated valley)

    Returns:
        cost value
    """
    return 0.5 * (a * x**2 + b * y**2)

def gradient(x, y, a=1, b=100):
    """
    Gradient of the cost function.

    Returns:
        (grad_x, grad_y): gradient components
    """
    grad_x = a * x
    grad_y = b * y
    return grad_x, grad_y

def gradient_descent(x_start, y_start, learning_rate, n_iterations, a=1, b=100):
    """
    Perform gradient descent and track the path.

    Args:
        x_start, y_start: starting position
        learning_rate: step size
        n_iterations: number of steps
        a, b: cost function parameters

    Returns:
        x_history, y_history: trajectory of gradient descent
    """
    x = x_start
    y = y_start

    x_history = [x]
    y_history = [y]

    for i in range(n_iterations):
        # Compute gradient
        grad_x, grad_y = gradient(x, y, a, b)

        # Update position
        x = x - learning_rate * grad_x
        y = y - learning_rate * grad_y

        # Store history
        x_history.append(x)
        y_history.append(y)

    return x_history, y_history

# Parameters for unnormalized case (creates zigzag)
a_unnorm = 1     # Small coefficient for x
b_unnorm = 100   # Large coefficient for y (creates elongated valley)

# Starting point
x_start = 8.0
y_start = 0.8

# Gradient descent WITHOUT normalization
learning_rate_unnorm = 0.01  # Small learning rate required
n_iterations = 100

x_unnorm, y_unnorm = gradient_descent(
    x_start, y_start, learning_rate_unnorm, n_iterations, a_unnorm, b_unnorm
)

# Gradient descent WITH normalization (balanced scales)
a_norm = 1
b_norm = 1  # Same scale as a

learning_rate_norm = 0.1  # Can use larger learning rate
x_norm, y_norm = gradient_descent(
    x_start, y_start, learning_rate_norm, n_iterations, a_norm, b_norm
)

# Create visualization
fig = plt.figure(figsize=(16, 6))

# ============================================================================
# Plot 1: WITHOUT normalization (zigzag pattern)
# ============================================================================
ax1 = fig.add_subplot(1, 3, 1)

# Create contour plot
x_range = np.linspace(-10, 10, 400)
y_range = np.linspace(-1.5, 1.5, 400)
X, Y = np.meshgrid(x_range, y_range)
Z_unnorm = cost_function(X, Y, a_unnorm, b_unnorm)

# Plot contours
levels = np.logspace(0, 3, 20)
contour = ax1.contour(X, Y, Z_unnorm, levels=levels, cmap='viridis', alpha=0.6)
ax1.clabel(contour, inline=True, fontsize=8, fmt='%1.0f')

# Plot gradient descent path
ax1.plot(x_unnorm, y_unnorm, 'r-o', linewidth=2, markersize=4,
         label='Gradient descent path', zorder=10)

# Mark start and end
ax1.plot(x_unnorm[0], y_unnorm[0], 'go', markersize=12,
         label='Start', zorder=11)
ax1.plot(x_unnorm[-1], y_unnorm[-1], 'mo', markersize=12,
         label='End', zorder=11)
ax1.plot(0, 0, 'r*', markersize=15, label='Minimum', zorder=11)

# Add arrows to show zigzag pattern
for i in range(0, min(10, len(x_unnorm)-1), 2):
    ax1.annotate('', xy=(x_unnorm[i+1], y_unnorm[i+1]),
                xytext=(x_unnorm[i], y_unnorm[i]),
                arrowprops=dict(arrowstyle='->', color='red', lw=1.5))

ax1.set_xlabel('Feature 1 (range: 0-100)', fontsize=11)
ax1.set_ylabel('Feature 2 (range: 0-10)', fontsize=11)
ax1.set_title('WITHOUT Normalization\n(Zigzag pattern in elongated valley)',
              fontsize=12, fontweight='bold')
ax1.legend(loc='upper right', fontsize=9)
ax1.grid(True, alpha=0.3)
ax1.set_xlim(-10, 10)
ax1.set_ylim(-1.5, 1.5)

# ============================================================================
# Plot 2: WITH normalization (direct path)
# ============================================================================
ax2 = fig.add_subplot(1, 3, 2)

# Create contour plot
Z_norm = cost_function(X, Y, a_norm, b_norm)

# Plot contours
levels = np.logspace(0, 2, 20)
contour = ax2.contour(X, Y, Z_norm, levels=levels, cmap='viridis', alpha=0.6)
ax2.clabel(contour, inline=True, fontsize=8, fmt='%1.0f')

# Plot gradient descent path
ax2.plot(x_norm, y_norm, 'g-o', linewidth=2, markersize=4,
         label='Gradient descent path', zorder=10)

# Mark start and end
ax2.plot(x_norm[0], y_norm[0], 'go', markersize=12,
         label='Start', zorder=11)
ax2.plot(x_norm[-1], y_norm[-1], 'mo', markersize=12,
         label='End', zorder=11)
ax2.plot(0, 0, 'r*', markersize=15, label='Minimum', zorder=11)

# Add arrows to show direct path
for i in range(0, min(5, len(x_norm)-1)):
    ax2.annotate('', xy=(x_norm[i+1], y_norm[i+1]),
                xytext=(x_norm[i], y_norm[i]),
                arrowprops=dict(arrowstyle='->', color='green', lw=1.5))

ax2.set_xlabel('Feature 1 (normalized)', fontsize=11)
ax2.set_ylabel('Feature 2 (normalized)', fontsize=11)
ax2.set_title('WITH Normalization\n(Direct path in circular valley)',
              fontsize=12, fontweight='bold')
ax2.legend(loc='upper right', fontsize=9)
ax2.grid(True, alpha=0.3)
ax2.set_xlim(-10, 10)
ax2.set_ylim(-1.5, 1.5)

# ============================================================================
# Plot 3: Convergence comparison
# ============================================================================
ax3 = fig.add_subplot(1, 3, 3)

# Calculate distance from minimum over iterations
dist_unnorm = [np.sqrt(x**2 + y**2) for x, y in zip(x_unnorm, y_unnorm)]
dist_norm = [np.sqrt(x**2 + y**2) for x, y in zip(x_norm, y_norm)]

# Calculate cost over iterations
cost_unnorm = [cost_function(x, y, a_unnorm, b_unnorm)
               for x, y in zip(x_unnorm, y_unnorm)]
cost_norm = [cost_function(x, y, a_norm, b_norm)
             for x, y in zip(x_norm, y_norm)]

# Plot distance to minimum
iterations = range(len(dist_unnorm))
ax3.semilogy(iterations, dist_unnorm, 'r-o', linewidth=2, markersize=3,
            label='Without normalization', alpha=0.8)
ax3.semilogy(iterations[:len(dist_norm)], dist_norm, 'g-o', linewidth=2,
            markersize=3, label='With normalization', alpha=0.8)

ax3.set_xlabel('Iteration', fontsize=11)
ax3.set_ylabel('Distance to Minimum (log scale)', fontsize=11)
ax3.set_title('Convergence Speed Comparison', fontsize=12, fontweight='bold')
ax3.legend(fontsize=10)
ax3.grid(True, alpha=0.3, which='both')

plt.tight_layout()
plt.show()

# ============================================================================
# Print statistics
# ============================================================================
print("=" * 70)
print("ZIGZAG PROBLEM DEMONSTRATION")
print("=" * 70)
print("\nWITHOUT NORMALIZATION:")
print(f"  Feature scales: x has coefficient {a_unnorm}, y has coefficient {b_unnorm}")
print(f"  Learning rate: {learning_rate_unnorm}")
print(f"  Starting position: ({x_start:.2f}, {y_start:.2f})")
print(f"  Distance traveled: {sum([np.sqrt((x_unnorm[i+1]-x_unnorm[i])**2 + (y_unnorm[i+1]-y_unnorm[i])**2) for i in range(len(x_unnorm)-1)]):.2f}")
print(f"  Final position: ({x_unnorm[-1]:.6f}, {y_unnorm[-1]:.6f})")
print(f"  Final distance to minimum: {dist_unnorm[-1]:.6f}")
print(f"  Iterations to converge: {len(x_unnorm)}")

print("\nWITH NORMALIZATION:")
print(f"  Feature scales: x has coefficient {a_norm}, y has coefficient {b_norm}")
print(f"  Learning rate: {learning_rate_norm}")
print(f"  Starting position: ({x_start:.2f}, {y_start:.2f})")
print(f"  Distance traveled: {sum([np.sqrt((x_norm[i+1]-x_norm[i])**2 + (y_norm[i+1]-y_norm[i])**2) for i in range(len(x_norm)-1)]):.2f}")
print(f"  Final position: ({x_norm[-1]:.6f}, {y_norm[-1]:.6f})")
print(f"  Final distance to minimum: {dist_norm[-1]:.6f}")
print(f"  Iterations to converge: {len(x_norm)}")
```

<figure style="max-width: 800px; margin: auto; text-align: center;">
<img src="./assets/img33.webp"
    alt="Contour plots comparing descent paths without normalization (elongated valley) and with it (direct path), and convergence speed"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Without normalization: zigzag descent. With normalization: straight path.</figcaption>
</figure>


**Without normalization**, gradient descent takes tiny steps along the narrow dimension and huge steps along the wide dimension. It zigzags down the valley, wasting time and iterations.

**With normalization**, the valley becomes circular (or at least more balanced), and gradient descent can take the direct path to the minimum.

<!-- This is exactly what happens in N dimensions—except you can't visualize it anymore! But the math is the same. -->





***OK but what is the solution to the zigzag problem?***
Feature normalization.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## To be continued

We now know *why* gradient descent zigzags when the features live on different scales. In [Episode 01]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_nd_01.md%}), we fix it with feature normalization, run a complete example on student exam scores, then switch to vector notation and compute one update by hand, with real numbers.




----

| Previous episode | Next episode |
|:---|---:|
| | [Episode 01: Normalization and vectors →]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_nd_01.md%}) |
