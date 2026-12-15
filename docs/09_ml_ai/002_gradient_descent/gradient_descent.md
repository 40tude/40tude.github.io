---
published: true
author: 40tude
lang: en-US
layout: default
title: "Understanding Gradient Descent"
description: "Understanding gradient descent with a 1D model: a laser pointer game, learning from the slope, and stepping toward the target."
image: docs/09_ml_ai/002_gradient_descent/assets/img00.webp
twitter:
  card: summary_large_image
parent: "ML & AI"
math: mathjax
date:               2025-11-20 15:00:00 +0000
last_modified_date: 2026-12-15 11:32:41
# nav_order: 9
---




# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }

An introduction with a 1D model.



<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span>
</h2> -->




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* a variable $$y$$
* error between $$y$$ and $$y\_target$$
* the cost function is NOT the error (it is a function of the error: $$cost(error)$$)
* slope, gradient, derivative of the cost function with respect to the variable $$y$$
* learning rate ($$\alpha$$, it sets the size of the step we take along the x-axis)
* error ➡️ cost(error) ➡️ derivative ➡️ $$y\_new = y\_old - \alpha \cdot \text{grad}$$
* Gradient descent = Taking a step towards the target (where the cost=0)



<figure style="max-width: 225px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="Retro poster titled Gradient Descent, a skier in red racing down a steep slope"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Gradient Descent in 1D.</figcaption>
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

I just finished [this book](https://www.amazon.fr/Anyone-Builds-Everyone-Dies-Superhuman/dp/0316595640){:target="_blank"}:

<figure style="max-width: 225px; margin: auto; text-align: center;">
<img src="./assets/img02.webp"
    alt="Cover of If Anyone Builds It, Everyone Dies by Eliezer Yudkowsky and Nate Soares"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>If Anyone Builds It, Everyone Dies.</figcaption>
</figure>

And I realized that the authors were using the term “gradient descent” as if it were self-explanatory. There is a brief explanation at one point, but still... From their perspective, the term is as commonplace as "hot", "high", or "low". And they're right. In the age of AI, the term gradient descent is ubiquitous, and we'd rather have strong foundations and a deep understanding of what it means.

Therefore, I think it is important to clarify our ideas on the subject so that we know exactly what we are talking about.

Don't panic: as usual, I will start very slowly, assuming little or nothing about your level of mathematics.

I'll also take the time to review key terms, make summaries, etc. You'll see, it'll be fine...




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Configure a Laser Pointer Game

Imagine that you are holding a laser pointer, pointed at a white sheet hanging in front of you. Behind that sheet, there's a target at a specific height - but you can't see it.

Your friend standing behind the sheet can see both your laser dot and the target, and they shout feedback: "3 centimeters too high!" or "5 centimeters below!". Hmm... Just to make sure... You confirm that you use the metric system, like 95% of humanity, and NOT... *That Which Must Not Be Named*. Right?

Your goal? Adjust the angle of your laser until it hits the target perfectly. No, you can’t change anything else yet—only the height of the dot.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img01.webp"
    alt="Two people in a dark room in front of a white sheet with a target, one aiming a laser and the other giving feedback"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>One aims the laser, the other sees the target and gives feedback.</figcaption>
</figure>



Let's translate this with equations. Say you're standing a few meters away from the wall, and your laser starts at chest height (let's call that 0 centimeters for simplicity).

The laser beam follows a straight line that we can describe mathematically as:

$$y = a × x + b$$

Where:
- $$x$$ is the horizontal distance
- $$y$$ is the height where the laser hits
- $$a$$ is the angle (technically the slope/tangent of the angle)
- $$b$$ is your starting height (0 cm in our case)

Since you're holding the laser steady at chest height, $$b = 0$$, and you can only adjust the angle $$a$$. So our equation simplifies to:

$$y = a × x$$

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img03.webp"
    alt="Diagram of the laser setup: the beam crosses the white sheet 3 cm above the target, the friend says 3cm too high"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The distance d is unknown, the only feedback is the error.</figcaption>
</figure>

The **key point** here is: you **don't know the distance** between you and the target. Otherwise the "problem" is solved in one step once your friend tells you the error.

<!-- $$\alpha = arctan(frac{}{distance})$$ -->




Now, let's define our "mistake" mathematically. Let’s call the vertical position of the target $$y\_target$$. The current vertical position of your laser dot is $$y\_laser$$.

The $$\text{error}$$ is the difference between where you are and where you want to be: $$\text{error} = y\_laser - y\_target$$

Your friend's shout, "3 cm too high," means the error is `+3 cm`. If they shout "5 cm below," the error is `-5 cm`. But a negative error for "below" can be a little confusing. A more common way is to define a **cost function** (this term is important).

Let's square the error. This does two great things:
1.  It makes all errors positive (`(3)² = 9` and `(-5)² = 25`).
2.  It penalizes larger errors more severely.

Our **cost function**, let's call it $$J$$, becomes:
$$J = (y\_laser - y\_target)^2$$

Now, our goal is no longer just to minimize the **error**, but to minimize this **cost**. The point where the cost is zero is the bullseye!

***Yes, but no... I understand "error" but I do not understand why you introduce the "cost" and, in addition, I do not understand why you decided to square the error. Can you come back to this point?***

That's a totally fair question. Let me explain why we do this and, trust me, it's **NOT** just to make math more complicated. It is to solve two specific problems.

**Problem #1:** The "Which Way is Up?" problem

Think about our "3 cm too high" error. The error is `+3`. Easy. Now, imagine you're "5 cm too low". What's the error? It's `-5`.

See the issue? We have positive and negative errors. If we just used the raw error `(y_laser - y_target)` to guide us, a positive error would tell us to go down, but a negative error would tell us to go... up? Well, actually, yes. But for an algorithm, having a clear, consistent signal is super helpful. We want a function that is *always* positive, so we know that our only goal is to make it go down to zero. It gives us a single, unified direction: **downhill**.

What's more, I'm a bit stuck here because I only have one dimension, but imagine that you can point your laser both up and across.
* If it's 3 cm too high and 3 cm too far to the left, what's the error? 3 + 3 = 6?
* If it's 3 cm too high and 3 cm too far to the right, what's the error? 3 + (-3) = 0?

To prevent sign errors from canceling each other out, with more than one dimension, we make them all positive and we sum them up. An easy way to make them positive is to square them. We could also decide to raise them to the power of 4, the power of 6... Or to add up their absolute values.

Do you get why we talk about an error and a cost function? Right — on one side we have a value, the error. On the other, we apply a function to that value, and we call it the cost function because it basically tells us that larger errors 'cost' more.

**Problem #2:** The "How Wrong Am I, Really?" Problem

This is the bigger reason. Let's play this out. You take two shots:

*   **Shot A:** You're 1 cm off.
*   **Shot B:** You're 10 cm off.

If we just used the raw error, Shot B is only 10 times worse than Shot A (`10` vs. `1`). But intuitively, being 10 cm off isn't just a little worse—it's a *catastrophe* compared to being 1 cm off. You'd want to make a much bigger correction for Shot B.

The raw error doesn't capture this "punish big mistakes more" idea.

**The "Squaring" Genius Move**

Now, watch what happens when we square the error to get our cost ($$J = error^2$$).

*   **Shot A (1 cm off):** $$\text{cost} = 1^2 = 1$$
*   **Shot B (10 cm off):** $$\text{cost} = 10^2 = 100$$

Boom! Now, Shot B isn't just 10 times worse; it's **100 times worse** in terms of its cost. This is a much better reflection of how "bad" the miss is.

So, by squaring the error:
1.  We solve the positive/negative problem. The cost is always positive, so our goal is crystal clear: **minimize the cost**.
2.  We "amplify" large errors. The algorithm becomes *desperate* to fix big mistakes first, which usually helps it find the target much faster.

**The Car Analogy:**

Think of it like driving. Here I imagine that, like [2/3 of the planet](https://en.wikipedia.org/wiki/Left-_and_right-hand_traffic){:target="_blank"}, you drive in right-hand traffic. The raw error is your distance from the center of your lane. The cost is like your stress level.
*   If you're 1 cm out of your lane, you're a little stressed (`cost = 1`).
*   If you're 100 cm to the left of the center of your lane and heading into oncoming traffic, you're *panicked* (`cost = 100`).

You don't just correct your steering proportionally to the distance; you correct it more aggressively when you're in real danger. The squared cost makes our laser pointer algorithm do the same thing.

So, the **cost function** is **NOT** just a fancy name for error. It's our carefully designed measure of "wrongness" that is perfectly tailored for an algorithm to efficiently minimize it. It's the mathematical version of your friend not just saying "you're off," but screaming "YOU'RE REALLY, *REALLY* OFF, DUDE!" when you are.

Oh, by the way, if you want to impress your grandmother at Thanksgiving dinner, you can add that it was Gauss and Legendre who came up with all this more than 200 years ago.

OK? Let's move on...




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The Core Idea: Learning from the Slope

You take your first shot. Your laser dot appears at some random height $$y$$. Your friend shouts: "error = 3 cm" (too high).

What does this tell you? You need to aim **lower**. The feedback not only tells you that you're wrong, but also **in which direction** you are wrong. This "direction" is the **slope** or the **gradient**.

In this 1-dimensional case (only moving up and down), the gradient is just the derivative of the cost function with respect to your laser's position, $$y\_laser$$.



***The what? The derivative of the... No way I’m going any further. I didn’t catch jack of what you just said.***


Ok, you're right... Let's talk about the slope, our mathematical "Tilt-O-Meter".

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img05.webp"
    alt="A Tilt-O-Meter inclinometer showing degrees and percent grade, a ball on its curved scale"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Tilt-O-Meter</figcaption>
</figure>

So, we have our cost function, $$J = (y\_laser - y\_target)^2$$. Imagine we graph this. Since the only thing changing is `y_laser`, we get a simple U-shaped curve because $$J = (y\_laser - y\_target)^2 \approx (x - k)^2 \approx x^2$$. This is nothing other than a parabola where the bottom of the "U" is right where `y_laser` equals `y_target` — that's our bullseye, where the cost is zero.


<!-- ###################################################################### -->
### Let's play with Python
{: .no_toc }

Paste the code below in [JupyterLab](https://jupyter.org/try-jupyter/lab/){:target="_blank"}.

```python
import numpy as np
import matplotlib.pyplot as plt

# Configuration
plt.style.use('default')
plt.rcParams['figure.figsize'] = (10, 6)

# Define the target
y_target = 100

# Create an array of values for y_laser
y_laser = np.linspace(70, 130, 100)  # from 70cm to 130cm

# Calculate the cost function J = (y_laser - y_target)²
J = (y_laser - y_target)**2

# Create graph
plt.figure(figsize=(10, 6))
plt.plot(y_laser, J, 'b-', linewidth=2, label='Cost $J = (y_{laser} - y_{target})^2$')
plt.axvline(x=y_target, color='red', linestyle='--', alpha=0.7, label=f'Target ($y_{{target}} = {y_target}$ cm)')

# Spot the minimum
min_index = np.argmin(J)
plt.plot(y_laser[min_index], J[min_index], 'ro', markersize=8, label='Minimum (cost = 0)')

# Customize the graph
plt.xlabel('Laser Position $y_{laser}$ (cm)', fontsize=12)
plt.ylabel('Cost $J$', fontsize=12)
plt.title('Cost Function: Squared Error', fontsize=14)
plt.grid(True, alpha=0.3)
plt.legend(fontsize=11)

# Add a few annotations
plt.annotate('High cost = large value', xy=(115, 200), xytext=(110, 400),
            arrowprops=dict(arrowstyle='->', color='gray'), fontsize=10)

plt.annotate('Low cost = small value', xy=(95, 25), xytext=(85, 150),
            arrowprops=dict(arrowstyle='->', color='gray'), fontsize=10)

plt.tight_layout()
plt.show()

```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img04.webp"
    alt="Plot of the squared error cost function, a parabola with its minimum at the 100 cm target"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Drawing the cost function.</figcaption>
</figure>

Now, put one of your fingers on the horizontal axis (`Laser position ylaser`) and move it slowly from left to right. Reach the point $$y\_laser=80$$, go up vertically and, when your finger meets the curve, say it out loud: "when `y_laser` is 80 centimeters, the cost is 400". Continue and reach the point where $$y\_laser=100$$ on the x-axis and say it out loud: "when `y_laser` is 100 centimeters, the cost is 0". One more time, just to make sure... Put your finger on point $$y\_laser=110$$ and say it out loud: "when `y_laser` is 110 centimeters, the cost is 100".

It is important to realize and understand that positioning the laser at 80 cm is just as wrong as positioning it at 120 cm. In both cases, the cost is the same (400).

That said, picture yourself standing on the left-hand side of this curve, like you're on a snowboard in a half-pipe. Your position on the x-axis is your current `y_laser` guess, and the height of the curve beneath you is your current cost $$J$$.

Your goal is to get to the bottom of the half-pipe.

**Here's the crucial question: How do you know which way to go?**

You feel it with your feet. If the ground is tilting down to the right, you go right. If it's tilting down to the left, you go left. The **steepness of the tilt** tells you *how urgently* you need to move.

This "tilt" is what mathematicians call the **slope** or the **gradient**. In our one-dimensional case, it's the derivative of the cost function.

*   When the slope is **positive** (ground tilting upwards to the right), you are to the **right** of the target. To go downhill, you need to move **left**... which, on our `y_laser` axis, means you need to **decrease** your `y_laser` value (from 130 to 110 cm for example).
*   When the slope is **negative** (ground tilting downwards to the right), you are to the **left** of the target. To go downhill, you need to move **right**, which means you need to **increase** your `y_laser` value (from 80 to 90 cm for example).




The slope gives us both the **direction** to move and the **intensity** of the correction needed. A steep slope means we're far from the bottom and should take a big step. A gentle slope means we're close and should make a fine adjustment.

Ok, now let's calculate this all-important slope. We find the derivative of our cost function $$J$$ with respect to our laser's position, `y_laser`.



$$J = (y\_laser - y\_target)^2$$

The derivative, $$\frac{\mathrm{d}J}{\mathrm{d}y\_laser}$$, tells us the slope of the cost function at our current position.

$$\frac{\mathrm{d}J}{\mathrm{d}y\_laser} = 2 \cdot (y\_laser - y\_target)$$


**Side Note:** If you get lost, rewrite $$J$$ this way:

$$\begin{aligned}
J & = (y\_laser - y\_target)^2 \\
y & = (x - k)^2 \\
y & = x^2 -2 \cdot k \cdot x + k^2 \\
y^{\prime} & = 2 \cdot x - 2 \cdot k \\
y^{\prime} & = 2 \cdot (x - k) \\
y^{\prime} & = 2 \cdot (y\_laser - y\_target)
\end{aligned}
$$


Notice that $$(y\_laser - y\_target)$$ is just our original $$error$$. So here: $$\text{gradient} = 2 \cdot \text{error}$$

This gradient is our mathematical "friend's shout." It gives us both the **direction** and the **magnitude** of our error.
*   **Sign:** A positive gradient (e.g., `+3`) means you're too high, so you need to aim lower (move *down* the slope).
*   **Magnitude:** A larger absolute value means you're further from the target, so you need a bigger adjustment.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## The Descent: Taking a Step Towards the Target

Now, how much should you adjust your aim? If you move your wrist too much, you might overshoot the target and oscillate around it forever. If you move it too little, it will take forever to get there.

The amount you adjust is controlled by a crucial parameter: the **Learning Rate**. Let's call it $$\alpha$$ (the Greek letter alpha). It's like the "sensitivity" of your wrist movement.

The update rule, the very heart of gradient descent, is this:

$$y\_laser\_new = y\_laser\_old - \alpha \cdot \text{gradient}$$

Let's break this down:
*   $$y\_laser\_old$$: Your current (wrong) aim position.
*   $$\alpha$$: The learning rate (a small, positive number, e.g., `0.1`).
*   $$\text{gradient}$$ : $$2 \cdot (y\_laser\_old - y\_target)$$
*   $$y\_laser\_new$$: Your new, improved aim position.


***Where does the previous formula come from?***

You're talking about this one, right? $$y\_laser\_new = y\_laser\_old - \alpha \cdot \text{gradient}$$

OK, let me simplify the notation and "redraw" the previous parabola. You were snowboarding on the left part of the curve so let me sketch the situation as below:

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img07.webp"
    alt="Hand drawing of a descending curve with its tangent, moving from one point to a lower one"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Following the tangent to reach a lower point.</figcaption>
</figure>

You are on the upper point and you want to reach the second, lower point. One "good" approximation (and trust me, the closer the 2 points, the better the approximation) is to use the yellow line. The yellow line is the tangent at the first point.

Let's zoom in:


<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img08a.webp"
    alt="Hand drawing of a right triangle from y1 to y2 along the tangent, the step between x1 and x2 labeled alpha times the absolute value of the gradient"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Zoom on the step between the two points.</figcaption>
</figure>

Before going any further, let's be clear about what the axes are. Horizontally, we have the **position** of the laser. Vertically, we have the **cost**. So:
* $$x_1$$ is $$y\_laser\_old$$ (where you are) and $$y_1$$ is the cost you pay there
* $$x_2$$ is $$y\_laser\_new$$ (where you want to go) and $$y_2$$ is the cost you will pay there

What you control is the position of the laser, not the cost. So the question is: how do we choose $$x_2$$ so that $$y_2$$ is smaller than $$y_1$$? With the information available on the "fantastic" figure above, what would you do? What do you know? Do not overthink. Make it simple...

Yes! From kindergarten, you remember that the slope of a line is: $$\frac{\Delta{y}}{\Delta{x}}$$.

Now, let's keep in mind that the slope of the tangent is the gradient. Since the tangent stays close to the curve, as long as the 2 points are close to each other, we can write:

$$\begin{aligned}
\text{gradient} & \approx \frac{\Delta{y}}{\Delta{x}} \\
\text{gradient} & \approx \frac{y_2 - y_1}{x_2 - x_1} \\
y_2 - y_1 & \approx \text{gradient} \cdot (x_2 - x_1)
\end{aligned}
$$

Read the last line again. On the left, we have the change in cost, and we want it to be **negative**. On the right, we have the gradient, which we know, and the step $$x_2 - x_1$$, which we are free to choose. To get a negative product, the step and the gradient must have **opposite signs**. The simplest choice is a step proportional to the gradient, with a minus sign in front of it:

$$x_2 - x_1 = - \alpha \cdot \text{gradient}$$

Here, $$\alpha$$ is the learning rate, a small positive number. On the sketch, the blue arrow is the length of the step: $$\alpha$$ times the absolute value of the gradient. Let's check what happens to the cost:

$$\begin{aligned}
y_2 - y_1 & \approx \text{gradient} \cdot (- \alpha \cdot \text{gradient}) \\
y_2 - y_1 & \approx - \alpha \cdot \text{gradient}^2
\end{aligned}
$$

A square is never negative and $$\alpha$$ is positive, so the cost goes down, whichever side of the parabola you are on. All that remains is to move $$x_1$$ to the other side:

$$\begin{aligned}
x_2 & = x_1 - \alpha \cdot \text{gradient} \\
y\_laser\_new & = y\_laser\_old - \alpha \cdot \text{gradient}
\end{aligned}
$$

And this is our formula.

Let's check with the snowboarder on the left part of the curve. With $$y\_laser\_old = 80$$ and $$\alpha = 0.1$$, the gradient is $$2 \cdot (80 - 100) = -40$$. It is negative, so the minus sign turns it into a step to the right: $$y\_laser\_new = 80 - 0.1 \cdot (-40) = 84$$. And the cost drops from 400 to $$(84 - 100)^2 = 256$$.

Note that all this only works if $$\alpha$$ is small enough. If the step is too long, the tangent is no longer a good approximation of the curve, and you may land on the other side of the parabola, higher than where you started.


<!-- ###################################################################### -->
### Let's Run the Simulation by hand
{: .no_toc }

Let's say:
*   The target is at $$y\_target = 100$$ cm
*   Your first guess is $$y\_laser = 103$$ cm
*   We choose a learning rate $$\alpha = 0.1$$.

**Step 1:**
*   error = 103 - 100 = 3 cm (you're 3 cm too high).
*   gradient = 2 * error = 2 * 3 = 6
*   Update: $$y\_laser\_new = y\_laser\_old - \alpha \cdot \text{gradient} = 103 - 0.1 \cdot 6 = 103 - 0.6 = 102.4$$ cm
*   Your friend shouts: "Still too high, but better! error is now +2.4 cm."

**Step 2:**
*   error = 102.4 - 100 = 2.4 cm
*   gradient = 2 * error = 2 * (2.4) = 4.8
*   Update: $$y\_laser\_new = y\_laser\_old - \alpha \cdot \text{gradient} = 102.4 - 0.1 \cdot 4.8 = 102.4 - 0.48 = 101.92$$ cm
*   Shout: "Getting closer! error = +1.92 cm."

**Step 3:**
*   error = 101.92 - 100 = 1.92 cm
*   gradient = 2 * error = 2 * 1.92 = 3.84
*   Update: $$y\_laser\_new = y\_laser\_old - \alpha \cdot \text{gradient} = 101.92 - 0.1 \cdot 3.84 = 101.92 - 0.384 = 101.536$$ cm

If we continue this process:
*   **Step 4:** $$y\_laser\_new \approx 101.23$$ cm
*   **Step 10:** $$y\_laser\_new \approx 100.32$$ cm
*   ...
*   **Step 15:** $$y\_laser\_new \approx 100.11$$ cm

You can see how each step gets you closer and closer to the target of 100 cm. The adjustments become smaller as the error gets smaller, allowing you to smoothly converge on the bullseye without overshooting.


<!-- ###################################################################### -->
### Let's play with Python
{: .no_toc }

```python
import numpy as np
import matplotlib.pyplot as plt

# Gradient Descent Visualization for Laser Pointer Problem

# Define target and initial guess
y_target = 100
y_laser_initial = 103  # Starting 3cm too high
learning_rate = 0.1

# Cost function J = (y_laser - y_target)^2
def cost_function(y_laser, y_target):
    return (y_laser - y_target)**2

# Gradient of cost function: dJ/dy_laser = 2*(y_laser - y_target)
def gradient(y_laser, y_target):
    return 2 * (y_laser - y_target)

# Prepare for gradient descent
current_y = y_laser_initial
steps = 15  # Number of iterations to perform
history_y = [current_y]  # Store all y_laser values
history_cost = [cost_function(current_y, y_target)]  # Store all cost values
history_gradient = [gradient(current_y, y_target)]  # Store all gradient values

# print("=== Gradient Descent Steps ===")
# print(f"Target: y_target = {y_target} cm")
# print(f"Initial: y_laser = {y_laser_initial} cm")
# print(f"Learning rate: α = {learning_rate}")
# print()

# Perform gradient descent
for step in range(steps):
    # Calculate current error and gradient
    current_error = current_y - y_target
    current_gradient = gradient(current_y, y_target)

    # Update position: y_new = y_old - α * gradient
    new_y = current_y - learning_rate * current_gradient
    new_cost = cost_function(new_y, y_target)

    # Store history
    history_y.append(new_y)
    history_cost.append(new_cost)
    history_gradient.append(current_gradient)

    # Print progress
    # print(f"Step {step+1}:")
    # print(f"  y_laser = {current_y:.3f} cm")
    # print(f"  Error = {current_error:+.3f} cm")
    # print(f"  Gradient = {current_gradient:+.3f}")
    # print(f"  Update: {current_y:.3f} - {learning_rate} × {current_gradient:.3f} = {new_y:.3f} cm")
    # print(f"  New Cost J = {new_cost:.6f}")
    # print()

    # Update for next iteration
    current_y = new_y

# Create the visualization
plt.figure(figsize=(15, 5))

# Plot 1: Cost function with descent path
plt.subplot(1, 3, 1)
y_range = np.linspace(95, 105, 100)
cost_range = cost_function(y_range, y_target)

plt.plot(y_range, cost_range, 'b-', linewidth=2, label='Cost Function $J = (y_{laser} - y_{target})^2$')
plt.plot(history_y, history_cost, 'ro-', linewidth=1.5, markersize=4, label='Gradient Descent Path')
plt.axvline(x=y_target, color='green', linestyle='--', alpha=0.7, label='Target (100 cm)')

# Annotate some key steps
for i, (y, cost) in enumerate(zip(history_y[:4], history_cost[:4])):
    plt.annotate(f'Step {i}', (y, cost), textcoords="offset points", xytext=(0,10), ha='center', fontsize=8)

plt.xlabel('Laser Position $y_{laser}$ (cm)')
plt.ylabel('Cost $J$')
plt.title('Gradient Descent on Cost Function')
plt.grid(True, alpha=0.3)
plt.legend()

# Plot 2: Laser position convergence
plt.subplot(1, 3, 2)
steps_range = list(range(len(history_y)))
plt.plot(steps_range, history_y, 'go-', linewidth=2, markersize=6, label='$y_{laser}$')
plt.axhline(y=y_target, color='green', linestyle='--', alpha=0.7, label='Target')

plt.xlabel('Iteration Step')
plt.ylabel('Laser Position (cm)')
plt.title('Convergence to Target')
plt.grid(True, alpha=0.3)
plt.legend()

# Plot 3: Error reduction over time
plt.subplot(1, 3, 3)
errors = [y - y_target for y in history_y]
plt.semilogy(steps_range, np.abs(errors), 'mo-', linewidth=2, markersize=4, label='Absolute Error')
plt.axhline(y=0.01, color='red', linestyle=':', alpha=0.5, label='0.1 mm error threshold')

plt.xlabel('Iteration Step')
plt.ylabel('Absolute Error |y - target| (cm)')
plt.title('Error Reduction (Log Scale)')
plt.grid(True, alpha=0.3)
plt.legend()

plt.tight_layout()
plt.show()

# Print final results
print("=== Final Results ===")
print(f"Initial position: {y_laser_initial} cm")
print(f"Final position: {history_y[-1]:.6f} cm")
print(f"Final error: {history_y[-1] - y_target:.6f} cm")
print(f"Target: {y_target} cm")
print(f"Number of steps to converge: {steps}")
```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img06.webp"
    alt="Three plots: gradient descent path on the cost parabola, laser position converging from 103 to 100 cm, error decreasing on a log scale"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Drawing the gradient descent.</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Summary

* **Laser Dot Position** ($$y\_laser\_new$$) is the **parameter** the model is trying to optimize => 1D
* **Your Friend's Shout** is the **gradient** of the cost function
* **The "3 cm" part of the shout** gives the **magnitude** of the gradient ($$2 \cdot 3 = 6$$)
* **How much you move your wrist** is the **learning rate** ($$\alpha$$)
* **The process of adjusting your aim** is the **gradient descent algorithm**




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Q&A - Checking for understanding

* Why doesn't the cost function raise the error to the power of 3?

  <details markdown="1">
  <summary>Answer</summary>

  Because a cube keeps the sign of the error: $$3^3 = 27$$ but $$(-5)^3 = -125$$. The cost would be negative when the laser is below the target, and the lower the laser, the lower the cost. There is no bottom of the half-pipe anymore: the algorithm would send the laser down forever, without stopping at the target. With an even power (2, 4, 6...), the cost is never negative and its minimum, 0, is right on the target.

  </details>

* Why is a cost function that raises the error to the power of 2 said to punish large errors more than a cost function that uses the absolute value of the error?

  <details markdown="1">
  <summary>Answer</summary>

  Compare an error of 1 cm and an error of 10 cm:
  * With the absolute value, the cost goes from 1 to 10. It is 10 times larger.
  * With the square, the cost goes from 1 to 100. It is 100 times larger.

  The slope tells the same story. With the absolute value, it is always $$+1$$ or $$-1$$, however far we are from the target. With the square, it is $$2 \cdot \text{error}$$: the larger the error, the stronger the correction.

  </details>

* What happens if the learning rate is 10 times smaller?

  <details markdown="1">
  <summary>Answer</summary>

  With $$\alpha = 0.01$$ we still converge, but much more slowly. Each step removes 2% of the error instead of 20%. The first step takes us from 103 cm to 102.94 cm (instead of 102.4 cm). After 15 steps we are at about 102.22 cm (instead of 100.11 cm), and we need about 165 steps to do as well as the 15 steps of the simulation.

  </details>

* If you start with y_laser = 97 cm (below the target at 100 cm), will the gradient be positive or negative? In which direction will the laser move after the update?

  <details markdown="1">
  <summary>Answer</summary>

  The gradient is negative: $$2 \cdot (97 - 100) = -6$$. The minus sign of the update rule turns it into a move upward. With $$\alpha = 0.1$$: $$y\_laser\_new = 97 - 0.1 \cdot (-6) = 97.6$$ cm. The laser goes up, toward the target.

  </details>

* What happens if the learning rate $$\alpha$$ is too large (for example $$\alpha$$ = 1.5)? Will the system still converge to the target?

  <details markdown="1">
  <summary>Answer</summary>

  No, it diverges. Let's put the gradient in the update rule and look at the error:

  $$\text{new error} = \text{error} - \alpha \cdot 2 \cdot \text{error} = (1 - 2 \cdot \alpha) \cdot \text{error}$$

  With $$\alpha = 1.5$$, the error is multiplied by $$-2$$ at each step. The laser jumps to the other side of the target and lands twice as far: 103, 94, 112, 76, 148...

  In our game, the laser converges when $$\alpha$$ is between 0 and 1 (both excluded). With $$\alpha = 1$$ exactly, it bounces between 103 and 97 forever.

  </details>

* Why is the gradient multiplied by 2 in the derivative formula (gradient = 2 × error)? Does this factor of 2 fundamentally change the behavior of the algorithm?

  <details markdown="1">
  <summary>Answer</summary>

  The 2 comes from the derivative of the square: the derivative of $$x^2$$ is $$2 \cdot x$$.

  And no, it does not fundamentally change the behavior of the algorithm. It is a positive constant, so the direction stays the same. Only the size of the step changes, and the learning rate can absorb it: $$\alpha = 0.1$$ with the factor 2 gives exactly the same steps as $$\alpha = 0.2$$ without it. This is why you will often see a cost function written $$\frac{1}{2} \cdot \text{error}^2$$: the $$\frac{1}{2}$$ cancels the 2, and the gradient is simply the error.

  </details>





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## What is Next?

* [Part 1]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent.md%}){:target="_blank"}: where we discuss the gradient descent in 1D
* [Part 2]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_2d.md%}){:target="_blank"}: where we discuss the gradient descent in 2D
* [Part 3]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_nd.md%}){:target="_blank"}: where we generalize the gradient descent to N dimensions


In the meantime, you can read [this book](https://www.amazon.fr/dp/1786494337){:target="_blank"}. It mentions "stochastic gradient descent" in chapter one, if I remember correctly.

<figure style="max-width: 225px; margin: auto; text-align: center;">
<img src="./assets/img09.webp"
    alt="Cover of The Alignment Problem by Brian Christian, a woman and a robot sitting side by side at a table"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The Alignment Problem</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliography

* [JupyterLab](https://jupyter.org/try-jupyter/lab/){:target="_blank"}. Where you can paste the scripts above.
* [Yet Another Intro to Linear Regression and R²]({%link docs/09_ml_ai/000_r_squared/000_r_sqared.md%}){:target="_blank"} where squaring the errors is used, again.
* [If Anyone Builds It, Everyone Dies.](https://www.amazon.fr/Anyone-Builds-Everyone-Dies-Superhuman/dp/0316595640){:target="_blank"}
* [The Alignment Problem](https://www.amazon.fr/dp/1786494337){:target="_blank"}
* You’re welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions){:target="_blank"} on GitHub to help improve this article.
