---
published: true
author: 40tude
lang: en-US
layout: default
title: "From Derivatives to Action: How Physics Describes Change - 00"
description: "Why physics speaks in first and second derivatives: change, locality, inertia, and the heat equation built step by step."
image: docs/03_maths/020_equa_diff_in_physics/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Maths"
# nav_order: 36
math: mathjax
date:               2026-03-20 08:00:00
last_modified_date: 2026-12-13 17:23:30
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Episode 00
{: .no_toc .fs-5 }


{: .note }
> This post is a series of **5 episodes**. A late-night question on a highway, why does physics speak in derivatives, leads all the way to the principle of stationary action, from Newton to Maxwell and Feynman.
>
> * [Episode 00]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics.md%}) **(you are here)**: why derivatives appear in physics, first and second order, local laws and the heat equation.
> * [Episode 01]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_01.md%}): why heat, waves and quantum mechanics share the Laplacian, then variational principles and the principle of stationary action.
> * [Episode 02]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_02.md%}): two high school examples of stationary action, where the word action comes from, and why $$L = T - V$$.
> * [Episode 03]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_03.md%}): Newton's second law recovered from the action, then the harmonic oscillator and a ball in free fall.
> * [Episode 04]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_04.md%}): Maxwell's equations from a variational principle, Feynman path integrals, conclusion and webliography.




<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span>
</h2> -->




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

A <a href="{%link docs/03_maths/020_equa_diff_in_physics/docs/index.html%}" target="_blank">slide deck</a> is available.

**Why derivatives and differential equations?**
* First-order derivatives represent "state change" (velocity/flow)
* Second-order derivatives represent "interaction/response" (acceleration/force/curvature)
* Physics laws are local: what happens here depends on nearby values. This leads naturally to derivatives
* Most fundamental laws are second-order because systems have inertia (they "remember" their velocity)




<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img00.webp"
    alt="A spaceship flies along a glowing golden trajectory through deep space, among many faint curved paths swirling around it."
    style="max-width: 100%; height: auto;"
/>
<figcaption>Among infinitely many possible trajectories, nature selects the one that extremizes the action.</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}

- TOC
{:toc}









> *Space: the final frontier.*
>
> *These are the voyages of a curious mind, on a lifelong quest to decode the deep architecture of reality.*
>
> *Its ongoing mission: to explore why the laws of physics are written in the language of change... to uncover how motion itself is governed by the beauty of variation... and to trace the hidden principle that dictates every path through the cosmos.*
>
> *To look beyond equations as mere symbols, to see in them the signature of a deeper order... where, among all possible worlds, nature chooses the one that speaks of balance.*

<figure style="max-width: 450px; margin-left: auto; margin-right: 0; text-align: center;">
<img
    src="./assets/img04.webp"
    alt="The starship Enterprise glows in the dark of space, its saucer section marked NCC-1701."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Space: the final frontier.</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Introduction

March 2026. We’re driving back from a ski trip. It’s past midnight. The highway is almost empty. Everyone else in the car is asleep. It's like when you try to meditate and think about nothing... And your brain does the exact opposite (it is not the first time [it happens]({%link docs/03_maths/000_chainette/000_chainette.md%}){:target="_blank"}). Mine starts wandering. From one idea to another, without any clear direction... until it lands on a surprisingly stubborn question:

> *Why does physics use so many first- and second-order derivatives?*

Don’t ask me how I got there. But once the question is in your head, it doesn’t really leave. We read things like $$ \frac{dx}{dt}, \quad \frac{d^2x}{dt^2} $$ all the time. Velocity, acceleration, waves, heat, electromagnetism... it’s everywhere. And sure, I "know" (more or less) what these formulas really mean... But a different question starts to emerge:

> *Why does nature seem to "think" in derivatives?*
> *Why first order here, second order there... and almost never more?*

There must be a reason... So in this post, I propose we take a step back and try to build some intuition. We’ll start with what we already know:

* What first and second derivatives really represent,
* Why differential equations naturally appear in physics,
* And why second-order equations are so common.

Then we’ll take a turn. Instead of describing motion step by step, we’ll discover a completely different perspective: variational principles.

And in particular, one idea that sits at the heart of modern physics:

> *Among all possible paths, nature selects the one that makes something... stationary.*

This is the principle of stationary action (aka principle of least action).

It might sound abstract at first, but it turns out to be one of the most powerful ways to describe our world. From classical mechanics to quantum physics, it’s the same underlying idea showing up again and again.

This post is written with high school seniors (though some sections may still be challenging) and first-year university students in mind.
- Whenever necessary, we’ll slow down and revisit key tools (e.g., integration by parts) or add some "Side Note".
- There are a few Python code snippets you can copy-paste and run to build intuition visually.
- And yes, some ideas are revisited and explored from different angles. This is intentional. Indeed, I’m convinced it helps the concepts really click.
- And at the end, there is a [webliography]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_04.md%}#webliography) with books, videos, and related articles if you want to go further (including deeper dives into derivatives, differentials, and Maxwell’s equations).

The tone here is conversational and as usual there are no stupid questions, only good ones that haven’t been explored yet.

Alright, let’s get started!




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Why derivatives and differential equations in physics?

Can we take the time to explain why we so often encounter first- or second-order differential equations, as well as derivatives, in physics formulas? I "understand"
$$F = ma$$, but I don’t understand how it was derived, where it comes from... Same thing for the wave equation or heat propagation equation, etc.

Great question, Marty! The short answer is: derivatives appear in physics because nature evolves continuously in time and space, and differential equations express how a system changes locally. But it's worth unpacking this slowly from first principles.


<!-- ###################################################################### -->
### 1. In Physics we try to describe how things change
{: .no_toc }

Most physical phenomena involve change:

* Position changes with time
* Temperature changes in space
* Velocity changes due to forces
* Electric fields vary in space and time

Mathematically, the cleanest way to describe change is with a derivative.

For a quantity $$x(t)$$, which expresses where we are as a function of time:

* Velocity: $$v = \frac{dx}{dt}$$
* Acceleration: $$a = \frac{d^2x}{dt^2}$$

So the moment we want to describe motion, derivatives appear naturally.


<!-- ---------------------------------------------------------------------- -->
#### **Side Note**
{: .no_toc }

I hope this is clear and that you can picture what is going on, because this matters for what follows. Imagine you are walking along a straight, flat road. You take one step of 1 m every second (you are taller than me). So if I take a photo every second, I will see you moving to the right, say. From the starting point you will pass through positions 1 m, 2 m, and so on. In that context, this is exactly what $$x(t)$$ means. Clear? Good. Now, what is your speed? If you are not sure, remember that on highways we drive at 130 km/h. Speed is a distance divided by a time: it is the change in your position $$x$$ over a time interval, the ratio $$\frac{dx}{dt}$$ (where $$dx$$ and $$dt$$ stand for "change in $$x$$" and "change in $$t$$" respectively). Finally, acceleration is the change in speed over a time interval. That is what pushes you back into your car seat when you accelerate. But speed is already the change in $$x$$ over a time interval, so acceleration is the ratio $$\frac{d^2x}{dt^2}$$.

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img
    src="./assets/img21.webp"
    alt="Three-panel infographic: a person walking 1 m per second along a road, a position versus time line whose slope is the velocity, and a driver pushed back into the seat."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Position, speed and acceleration of a walker, step by step</figcaption>
</figure>


<!-- ###################################################################### -->
### 2. Why equations are often first or second order?
{: .no_toc }

In physics, most fundamental laws are expressed as differential equations of the first or second order because they describe how a system's state evolves based on its current configuration.

**First-order equations** typically govern "flow" processes or systems where the rate of change depends directly on the current value. A classic example is radioactive decay or heat transfer (Newton’s Law of Cooling), where the rate of change in temperature is proportional to the temperature difference itself. In these cases, the universe is interested in how the "now" dictates the "next moment."


<!-- ---------------------------------------------------------------------- -->
#### **Side Note**
{: .no_toc }

You believe these examples are artificial? Ok... What about [percentages?]({%link docs/03_maths/002_pourcentages/pourcentages.md%}){:target="_blank"} Think of the money your beloved grandmother put in an account with 1.5% interest. When we say:

> *We add x% to a sum, and that added amount depends on the current sum*

That’s exactly the idea of "rate of change depends on the current value".

* If you have \$100 and gain 5%, you add \$5
* If you have \$200 and gain 5%, you add \$10

So the change depends on the current amount. Ok... Now, let's follow the white rabbit and let's write this as a differential equation (just to make sure we are in sync). Let’s call:

* $$ S(t) $$: the amount of money at time $$ t $$
* $$ r $$: the growth rate (for example, 5% = 0.05)

The key idea becomes:

> *The rate at which the money changes is proportional to how much money we already have*

Mathematically:
$$
\frac{dS}{dt} = r \cdot S
$$

Can you believe it? There is a first-order differential equation hidden behind a percentage. Ok... What happens when we solve it? Can we "see" the future?

In fact if we solve:
$$
\frac{dS}{dt} = rS
$$

We get:
$$
S(t) = S_0 e^{rt}
$$

Where:
* $$ S_0 $$: the initial amount (\$100)
* $$ e^{rt} $$: continuous growth

This is what we call "continuous compounding" and this explains why your banker has a Lamborghini while you own a bicycle.

In high school, we usually see something like: $$S_n = S_0 (1 + r)^n $$

That’s discrete compounding (step by step). The differential equation version is an extreme version where we say:

> *What if compounding happens all the time, not just once per year?*








**Second-order equations**, however, are the backbone of classical mechanics and wave theory. This is largely due to Newton’s Second Law, $$F = ma$$. This equality explains how the Force (do you hear John Williams's music?) changes the *rate of change* of the position. Say it again. The Force changes the rate of change of the position.

Since acceleration is the second derivative of position ($$a = \frac{d^2x}{dt^2}$$), any law involving force (from gravity to electromagnetism) is naturally second-order.

Furthermore, second-order derivatives account for curvature and restoring forces. In wave equations, the second derivative describes how a disturbance "snaps back" toward equilibrium, allowing energy to propagate through space.

Going beyond the second order is rare in fundamental physics because it would imply that a system's "acceleration" depends on its "jerk" (the rate of change of acceleration), which doesn't typically align with our observations of how energy and momentum are conserved in nature.


<!-- ---------------------------------------------------------------------- -->
#### **First derivative $$ \rightarrow $$ flow / transport**
{: .no_toc }

If a phenomenon depends only on the rate of change, we get first-order equations.

Example: radioactive decay

* Experimentation: We **measure** that the speed at which nuclei disappear is proportional to how many remain.
* Interpretation:
    - "Speed" means $$\frac{dN}{dt}$$
    - "is proportional" means $$\lambda$$
    - "how many remain" means $$N$$
    - "disappear" means $$-$$

Tadaa!

$$\frac{dN}{dt} = -\lambda N$$

This law is local and simple. More atoms means more decay events per second. The formula leads to an exponential decay.


<!-- ---------------------------------------------------------------------- -->
#### **Side Note with Python**
{: .no_toc }

Copy the code below into a [Jupyter Notebook](https://jupyter.org/try-jupyter/lab/){:target="_blank"}.


```python
import numpy as np
import matplotlib.pyplot as plt

# Parameters
lambda_ = 0.5   # decay constant
N0 = 10         # initial quantity

# Time array
t = np.linspace(0, 10, 200)

# Exponential decay solution
N = N0 * np.exp(-lambda_ * t)

# Numerical derivative dN/dt
dt = t[1] - t[0]
dN_dt = np.gradient(N, dt)

# Plot
plt.figure(figsize=(8, 5))

plt.plot(t, N, label="N(t) (quantity)")
plt.plot(t, dN_dt, linestyle="--", label="dN/dt (rate of change)")

# Decorations
plt.axhline(0)
plt.title("First derivative as rate of change (exponential decay)")
plt.xlabel("Time")
plt.ylabel("Value")
plt.legend()

plt.show()
```
You should see

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img
    src="./assets/img09.webp"
    alt="Plot of N(t) decaying exponentially from 10 toward 0, with its derivative dN/dt rising from -5 toward 0 as a dashed curve."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>First derivative as rate of change (exponential decay)</figcaption>
</figure>


<!-- ---------------------------------------------------------------------- -->
#### **Second derivative $$ \rightarrow $$ dynamics / inertia**
{: .no_toc }


In physics, second-order derivatives are the language of dynamics and they appear when acceleration matters. While a first-order equation describes a system that "drifts" according to its current state (like a leaf in a stream), a second-order equation describes a system with inertia.

**The Physics of "Memory":** The appearance of the second derivative is fundamentally linked to Newton’s Second Law. When we say $$F = ma$$, as already mentioned, we are stating that a force doesn't change a position directly, it changes the *rate of change* of the position.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img
    src="./assets/img07.webp"
    alt="Sketch of Newton's second law: one person pulling a cart of mass m gives a, two people give 2a, and a doubled mass gives a/2."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Newton’s second law: double the force, double the acceleration; double the mass, half the acceleration</figcaption>
</figure>

<!-- Since acceleration $$a$$ is the derivative of velocity $$v$$, and velocity is the derivative of position $$x$$, we arrive at a second-order differential equation:

$$F = m \frac{dv}{dt} = m \frac{d^2x}{dt^2}$$

This mathematical structure implies that a physical body possesses a "memory" of its own motion. Because the governing equation is second-order, the "state" of the system at any given moment $$t$$ is not defined by its location alone.

To predict the future state at $$t + \Delta t$$, the laws of physics require two distinct data points. You can think of this as the system needing to know both its current address and its recent history:

1.  Where the object is (Position: $$x$$): The instantaneous spatial coordinate.
2.  How it got there (Velocity: $$\dot{x}$$): The "memory" of its previous motion, which dictates its momentum.

Here is a rewritten version of your text. It maintains a professional yet accessible tone, designed to bridge the gap between abstract math and physical intuition for a high school student. -->

Since acceleration $$a$$ is the derivative of velocity $$v$$, and velocity is the derivative of position $$x$$, we arrive at a second-order differential equation:

$$F = m \frac{dv}{dt} = m \frac{d^2x}{dt^2}$$

This mathematical structure implies that a physical body possesses a "memory" of its own motion. In a first-order system, an object would stop moving the instant a force is removed. However, because our universe is governed by second-order equations, the "state" of a system at any given moment $$t$$ is not defined by its location alone.

To predict the future state at $$t + \Delta t$$, the laws of physics require two distinct pieces of information. You can think of this as the system needing to know both its **current address** and its **momentum from the past**:

1.  **Where the object is (Position: $$x$$):** The instantaneous spatial coordinate. This tells the system where to start.
2.  **How it was already moving (Velocity: $$\dot{x}$$):** This is the "memory" of the system. This value carries the cumulative effect of all forces that acted on the object leading up to this moment.

Because of this second-order relationship, an object "remembers" its velocity even after a force changes or disappears. This "memory" is what we physically experience as **inertia**: the tendency of an object to keep doing what it was doing. To solve the equation and find the future, you must provide both the current position and this "historical record" of motion.










**The Contrast: Memory vs. Instantaneous Systems:** To visualize this, imagine a light switch versus a coasting car.

* No Memory (First-Order): A light switch. The moment you stop applying force, the state is fixed. It doesn't "remember" how fast you flipped it. It is either *on* or *off*.
* With Memory (Second-Order): A car traveling at 60 km/h. If you take your foot off the gas (zero force), the car doesn't stop instantly. It "remembers" its velocity and continues to move forward. This "stored" information is what we mathematically represent as the second-order derivative.







**Why Two Initial Conditions?:** From a calculus perspective, solving a second-order equation requires integrating twice. Each integration introduces a constant ($$C_1$$ and $$C_2$$). Physically, these constants correspond to the initial position and initial velocity.


Again, if the universe were governed by first-order equations ($$F = mv$$), inertia wouldn't exist. The moment you stopped applying a force, an object would instantly stop moving. Because our universe is second-order, objects "remember" their velocity, requiring a counter-force to bring them to rest. This is why second-order equations are essential for describing anything that oscillates, orbits, or survives an impact.


<!-- ###################################################################### -->
### 3. But how did Newton discover $$F = ma$$?
{: .no_toc }

Important point: Newton (1687, publication in Principia Mathematica) did not guess the equation randomly. It emerged from experiments plus symmetry principles.


<!-- ---------------------------------------------------------------------- -->
#### **Observations known before Newton**
{: .no_toc }

Galileo (in 1589+, 100 years before Newton, 100 years!) had already measured that:

* Objects fall with constant acceleration
* Motion without forces means constant velocity

Believe it or not, Galileo was the first to measure it experimentally. Launching watermelons from the top of the Pisa tower is certainly a legend. He more certainly used inclined planes (to slow down the falls). Thanks to Aristotle (-350), until then (so, realize it took almost 2_000 years), people assumed the speed of falling bodies was proportional to their weight.

Galileo's experiments imply:

$$a = \text{constant when force is constant}$$

Then experiments showed:

* Double the force $$ \rightarrow $$ double the acceleration
* Double the mass $$ \rightarrow $$ half the acceleration

So empirically:

$$a \propto \frac{F}{m}$$

Where the symbol $$\propto$$ means proportional. In the end, they came up with:

$$F = ma$$

So it is really an empirical law extracted from experiments.


<!-- ###################################################################### -->
### 4. Why physics prefers local laws?
{: .no_toc }

Most physical laws describe local behavior:

Instead of saying

> *The temperature everywhere depends on the whole system.*

Nature usually says something like:

> *What happens here depends on what is happening just next to it.*

This locality leads directly to derivatives.


<!-- ---------------------------------------------------------------------- -->
#### **Example: Heat Flow and Temperature**
{: .no_toc }

Consider a temperature field: $$ T(x, t) $$.

Don't start grumbling. A temperature field $$ T(x, y, t) $$ is just the ceramic hob you turned on and then turned off. Over time, the temperatures are going to change (go down), and they won't all be the same. The temperatures at the edge of the burner might cool down faster than the rest. Anyway, the temperature $$T$$ depends on both time and position. Here I used a field $$(x,y)$$, while in the example we only have $$T(x, t)$$. Life is simple!

The heat flowing through a point depends on how temperature changes in space. More precisely, it depends on the temperature gradient:

$$
\text{Heat flow} \propto - \nabla T
$$

The symbol $$ \nabla $$ is called nabla (it can be named "del" also).

One way to understand the "gradient" is through intuition: imagine standing on a snowboard on a mountain. You are trying to find the direction of the steepest slope. That direction is exactly what the gradient represents.

* In **3D**, the gradient tells us the direction and strength of the steepest increase.
* In **1D**, this reduces to something familiar:
  $$
  f(x) = x^2 \quad \rightarrow \quad \nabla f = \frac{df}{dx}
  $$
  So in one dimension, nabla is just the usual derivative.


<!-- ---------------------------------------------------------------------- -->
#### **Side Note on the Nabla Operator**
{: .no_toc }

The symbol $$ \nabla $$ (or sometimes written $$ \vec{\nabla} $$) is a vector differential operator, which means that it behaves like a vector whose components are derivatives.

In 3D, it is defined as:
$$
\nabla = \hat{i} \frac{\partial}{\partial x} + \hat{j} \frac{\partial}{\partial y} + \hat{k} \frac{\partial}{\partial z}
$$

You can also write it in vector form:
$$
\nabla =
\begin{pmatrix}
\frac{\partial}{\partial x}
\\ \frac{\partial}{\partial y}
\\ \frac{\partial}{\partial z}
\end{pmatrix}
$$





At first, this may feel abstract because:

* We don’t yet see what the operator is applied to
* We don’t know how to "compute" with it

The key idea is that everything depends on two things:

1. What we apply $$ \nabla $$ to: a scalar field like the temperatures on the previous ceramic hob or a vector field like the vectors representing the wind forces and directions on a 2D map.
2. What operation we use. Remember nabla is a vector so we can compute dot product, cross product...


**Main Operations with Nabla**

The table below summarizes the most important operations.

| Operation         | 1D Version              | 3D Expression               | Name       | Result                                                                                                                                                                                                                                  |
| :---------------- | :---------------------- | :-------------------------- | :--------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Dot product       | $$ \frac{dE}{dx} $$     | $$ \nabla \cdot \vec{E} $$  | Divergence | $$ \frac{\partial E_x}{\partial x} + \frac{\partial E_y}{\partial y} + \frac{\partial E_z}{\partial z} $$                                                                                                                               |
| Cross product     | — (not defined in 1D)   | $$ \nabla \times \vec{E} $$ | Curl       | $$ \begin{pmatrix} \frac{\partial E_z}{\partial y}-\frac{\partial E_y}{\partial z} \\ \frac{\partial E_x}{\partial z}-\frac{\partial E_z}{\partial x} \\ \frac{\partial E_y}{\partial x}-\frac{\partial E_x}{\partial y} \end{pmatrix} $$ |
| Applied to scalar | $$ \frac{d\phi}{dx} $$  | $$ \nabla \phi $$           | Gradient   | $$ \begin{pmatrix} \frac{\partial \phi}{\partial x} \\ \frac{\partial \phi}{\partial y} \\ \frac{\partial \phi}{\partial z} \end{pmatrix} $$                                                                                              |


**Summary about $$ \vec{\nabla} $$**

* In 1D, everything reduces to ordinary derivatives.
* In higher dimensions, $$ \nabla $$ lets us generalize derivatives in a compact way.
* The different operations (gradient, divergence, curl) describe different physical behaviors:
  * Gradient $$ \rightarrow $$ direction of change
  * Divergence $$ \rightarrow $$ sources and sinks
  * Curl $$ \rightarrow $$ rotation


<!-- ###################################################################### -->
### 5. Example: heat equation
{: .no_toc }

The heat equation is

$$\frac{\partial T}{\partial t} = \kappa \nabla^2 T$$

This looks complicated but comes from two physical statements.


<!-- ---------------------------------------------------------------------- -->
#### **1 Heat flows from hot to cold**
{: .no_toc }

This is the Fourier law:

$$q = -k \nabla T$$

$$q$$, the heat flux (energy per unit area per unit time) depends on temperature gradient. $$q$$ is not a "temperature flux" but a heat flux.

Do not hesitate to think in 1D where $$q = -k \frac{dT}{dx}$$

* $$q$$, Heat Flux: This represents the flow of thermal energy (Joules) passing through a unit area ($$m^2$$) per second ($$s$$). Its unit is $$W/m^2$$.
* $$k$$, Thermal Conductivity: This is a material property. A high $$k$$ (like copper) means the material conducts heat easily. A low $$k$$ (like fiberglass) means it is an insulator.
* $$\frac{dT}{dx}$$, Temperature Gradient: This is the change in temperature over a specific distance.

Why is there a negative sign? The negative sign is the mathematical way of saying "heat flows from hot to cold."


<!-- ---------------------------------------------------------------------- -->
#### **2 Energy is conserved**
{: .no_toc }

Change of temperature = heat entering − heat leaving.

Mathematically this gives:

$$\frac{\partial T}{\partial t} = - \nabla \cdot q$$

Again, interpretation in 1D might be easier. It comes:

$$\frac{\partial T}{\partial t} = - \frac{\partial q}{\partial x}$$

It tells us that the temperature at a specific point changes over time ($$t$$) based on whether heat is "piling up" or "draining away" at that location.



* $$\frac{\partial T}{\partial t}$$, rate of change: This represents how fast the temperature is rising or falling at a single point $$x$$.
* $$- \frac{\partial q}{\partial x}$$, negative flux gradient: This term describes the "net" heat flow.
    * If more heat enters a small segment than leaves it, the gradient $$\frac{\partial q}{\partial x}$$ is negative.
    * The double negative ($$-\frac{\partial q}{\partial x}$$) turns this into a positive temperature increase.




Once this is understood in 1D, substitute $$q$$ in the second equation and it comes:

$$\frac{\partial T}{\partial t} = \kappa \nabla^2 T$$

So the second derivative appears because:

* Heat flow depends on gradient
* Conservation introduces divergence

Divergence of gradient, this is the Laplacian ($$ \nabla^2 $$)


<!-- ---------------------------------------------------------------------- -->
#### **Side Note on the Laplacian**
{: .no_toc }

The symbol $$ \nabla^2 $$ is called the Laplacian. It looks mysterious, but it is actually a way to say "divergence of the gradient". In other words:

$$ \nabla^2 T = \nabla \cdot (\nabla T) $$


**What does it do?**

* You start with a scalar field (like temperature $$T$$)
* You apply the Laplacian
* You get... another scalar

So
* Input: scalar
* Output: scalar


**In 1D (simplest case)**

In one dimension, everything reduces to ordinary derivatives:

$$
\nabla^2 T = \frac{d^2 T}{dx^2}
$$

So the Laplacian is just the second derivative. This tells us how the slope itself is changing (remember acceleration vs speed).


**In 3D (more general case)**

In three dimensions, the Laplacian becomes:

$$
\nabla^2 T =
\frac{\partial^2 T}{\partial x^2}
+
\frac{\partial^2 T}{\partial y^2}
+
\frac{\partial^2 T}{\partial z^2}
$$

It is the sum of second derivatives in each direction.


**Physical intuition**

The Laplacian measures how a quantity compares to its surroundings.

* If $$ \nabla^2 T < 0 $$: the point is hotter than its neighbors $$ \rightarrow $$ heat flows out
* If $$ \nabla^2 T > 0 $$: the point is colder than its neighbors $$ \rightarrow $$ heat flows in

So it captures how things spread out or smooth out over time.


<!-- ---------------------------------------------------------------------- -->
#### **Side Note with Python**
{: .no_toc }

Copy the code below into a [Jupyter Notebook](https://jupyter.org/try-jupyter/lab/){:target="_blank"}.

In the code below we use $$\nabla^2 T \approx T_{\text{up}} + T_{\text{down}} + T_{\text{left}} + T_{\text{right}} - 4 T_{\text{center}}$$ because we don't have a continuous function but a set of discrete values.

```python
# Compute the Laplacian at the center of a 3x3 grid
def laplacian_center(grid):
    # Extract neighbors and center value
    up = grid[0][1]
    down = grid[2][1]
    left = grid[1][0]
    right = grid[1][2]
    center = grid[1][1]

    # Finite difference Laplacian
    return up + down + left + right - 4 * center


# Case 1: center = 100, others = 0
grid1 = [
    [0, 0, 0],
    [0, 100, 0],
    [0, 0, 0]
]

result1 = laplacian_center(grid1)
print("Case 1 Laplacian:", result1)


# Case 2: center = 50, others = 100
grid2 = [
    [100, 100, 100],
    [100, 50, 100],
    [100, 100, 100]
]

result2 = laplacian_center(grid2)
print("Case 2 Laplacian:", result2)
```
Expected results

```text
Case 1 Laplacian: -400
Case 2 Laplacian: 200
```

Comments

* Case 1 (hot center, cold surroundings):
  $$
  0 + 0 + 0 + 0 - 4 \times 100 = -400
  $$

  $$\rightarrow$$ Negative Laplacian $$\rightarrow$$ heat flows outward

* Case 2 (cold center, hot surroundings):
  $$
  100 + 100 + 100 + 100 - 4 \times 50 = 200
  $$

  $$\rightarrow$$ Positive Laplacian $$\rightarrow$$ heat flows inward









**Why it appears in the heat equation?**

* The gradient tells us how temperature changes $$ \rightarrow $$ gives heat flow
* The divergence tells us how heat accumulates or leaves

Putting both together naturally gives the Laplacian $$\nabla^2 T$$


**Summary about $$ \nabla^2 $$**
* Laplacian = $$ \nabla^2 $$
* In 1D: Laplacian = second derivative
* In 3D: sum of second derivatives
* It takes a scalar $$ \rightarrow $$ scalar
* It describes diffusion/spreading


<!-- ---------------------------------------------------------------------- -->
#### **Side Note with Python**
{: .no_toc }

Copy the code below into a [Jupyter Notebook](https://jupyter.org/try-jupyter/lab/){:target="_blank"}.

This time the function is continuous.

```python
import numpy as np
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D

# Create a 2D grid
x = np.linspace(-3, 3, 100)
y = np.linspace(-3, 3, 100)
X, Y = np.meshgrid(x, y)

# Define a scalar field T(x, y)
T = np.exp(-(X**2 + Y**2))  # a smooth "hot bump"

# Compute Laplacian numerically
dx = x[1] - x[0]
dy = y[1] - y[0]

d2T_dx2 = np.gradient(np.gradient(T, dx, axis=1), dx, axis=1)
d2T_dy2 = np.gradient(np.gradient(T, dy, axis=0), dy, axis=0)

laplacian_T = d2T_dx2 + d2T_dy2

# Plot
fig = plt.figure(figsize=(12, 5))

# --- Surface: T(x, y)
ax1 = fig.add_subplot(121, projection='3d')
ax1.plot_surface(X, Y, T)
ax1.set_title("Scalar field T(x, y)")
ax1.set_xlabel("x")
ax1.set_ylabel("y")

# --- Surface: Laplacian of T
ax2 = fig.add_subplot(122, projection='3d')
ax2.plot_surface(X, Y, laplacian_T)
ax2.set_title("Laplacian ∇²T")
ax2.set_xlabel("x")
ax2.set_ylabel("y")

plt.tight_layout()
plt.show()
```
You should see

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img
    src="./assets/img10.webp"
    alt="Two 3D surface plots: a hot bump T(x, y) on the left, and its Laplacian on the right, a deep negative well ringed by a slightly positive rim."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The Laplacian measures how a quantity compares to its surroundings</figcaption>
</figure>


* The left plot is our scalar field $$ T(x,y) $$: a "hot bump"
* The right plot is $$ \nabla^2 T $$
* At the top of the bump $$\rightarrow$$ Laplacian is negative $$\rightarrow$$ hotter than surroundings $$\rightarrow$$ heat flows out
* Around the edges $$\rightarrow$$ Laplacian becomes **positive** $$\rightarrow$$ colder than surroundings $$\rightarrow$$ heat flows in
* Again, the Laplacian measures how a quantity compares to its surroundings


<!-- ###################################################################### -->
### 6. Why differential equations appear everywhere?
{: .no_toc }

Almost every physical theory has three ingredients:


<!-- ---------------------------------------------------------------------- -->
#### **1. Locality**
{: .no_toc }

What happens here depends on nearby values. This translates into derivatives in space.


<!-- ---------------------------------------------------------------------- -->
#### **2. Continuous time evolution**
{: .no_toc }

Future depends on current rate of change. This translates into derivatives in time.


<!-- ---------------------------------------------------------------------- -->
#### **3. Conservation laws**
{: .no_toc }

Energy, momentum, charge, mass...

These are expressed mathematically using divergences and derivatives.


<!-- ###################################################################### -->
### 7. Why second order is extremely common?
{: .no_toc }

Most fundamental laws in physics are second order because:

* Systems have inertia
* Energy depends on velocity squared
* Conservation of momentum naturally leads to acceleration

Examples:
* Newtonian mechanics
* Wave equation
* Schrödinger equation (first order in time but second in space)
* Maxwell equations (effectively second order)


<!-- ###################################################################### -->
### 8. Summary
{: .no_toc }

We see derivatives everywhere because physics tries to answer:

> *How does the state of the system change locally?*

Derivatives are the mathematical language of change.

And differential equations express:

> *The rate of change of something depends on the current state of the system.*



A good mental model is:

Physics laws are like rules of evolution.

They don't tell us the whole trajectory.

They only say:

> If the system is like this right now, then it will start changing like that.

That is exactly what a differential equation describes.



















<!-- ########################################### -->
<!-- ########################################### -->
<!-- ########################################### -->
<!-- ########################################### -->
<!-- ########################################### -->
<!-- ########################################### -->
<!-- ########################################### -->
<!-- ########################################### -->
<!-- ########################################### -->
<!-- ########################################### -->
<!-- ########################################### -->
<!-- ########################################### -->
<!-- ########################################### -->
<!-- ########################################### -->
<!-- ########################################### -->



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## To be continued

In [Episode 01]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_01.md%}), we'll see why the heat equation, the wave equation and the Schrödinger equation look so similar. Then we'll change perspective entirely: instead of following motion step by step, we'll look at the whole trajectory at once.




----

| Previous episode | Next episode |
|:---|---:|
|  | [Episode 01: Same equations everywhere →]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_01.md%}) |
