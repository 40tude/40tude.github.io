---
published: true
author: 40tude
lang: en-US
layout: default
title: "From Derivatives to Action: How Physics Describes Change - 02"
description: "Stationary action at high school level: a free particle, a particle in gravity, where the word action comes from, and why L = T - V."
image: docs/03_maths/020_equa_diff_in_physics/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Maths"
# nav_order: 36
math: mathjax
date:               2026-03-20 08:02:00
last_modified_date: 2026-12-14 10:17:04
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Episode 02
{: .no_toc .fs-5 }


{: .note }
> This post is a series of **5 episodes**. A late-night question on a highway, why does physics speak in derivatives, leads all the way to the principle of stationary action, from Newton to Maxwell and Feynman.
>
> * [Episode 00]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics.md%}): why derivatives appear in physics, first and second order, local laws and the heat equation.
> * [Episode 01]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_01.md%}): why heat, waves and quantum mechanics share the Laplacian, then variational principles and the principle of stationary action.
> * [Episode 02]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_02.md%}) **(you are here)**: two high school examples of stationary action, where the word action comes from, and why $$L = T - V$$.
> * [Episode 03]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_03.md%}): Newton's second law recovered from the action, then the harmonic oscillator and a ball in free fall.
> * [Episode 04]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_04.md%}): Maxwell's equations from a variational principle, Feynman path integrals, conclusion and webliography.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Action $$S = \int_{t_1}^{t_2} L(x,\dot x,t)\,dt$$ is a score given to each possible path
* Lagrangian $$L = T - V$$ (kinetic minus potential energy)
* The real trajectory is the one that makes $$\delta S = 0$$
* Free particle: $$\delta S = 0$$ gives $$\ddot{x} = 0$$, a straight line at constant speed. In gravity, it gives $$\ddot{x} = -g$$
* The word "action" comes from Maupertuis, and $$T - V$$ (not $$T + V$$) is the combination that reproduces Newton's laws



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




In the [previous episode]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_01.md%}), we saw that heat, waves and the Schrödinger equation share the same structure, then we met variational principles and the principle of stationary action. Time to get our hands dirty with two worked examples, then two questions that always come up: why "action", and why $$L = T - V$$?



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## I'm in high school, could you show me an example I can understand?

Alright, let’s tackle this carefully and make it *actually understandable* at a high school level. We’ll go step by step, with one classic example of stationary action: A particle moving in a straight line (free particle). I’ll explain both the idea and the calculations, without skipping the important reasoning.


<!-- ###################################################################### -->
### First: Again... What does "stationary action" mean?
{: .no_toc }

Remember, we defined something called the action as:

$$
S = \int_{t_1}^{t_2} L \, dt
$$

* $$ S $$: the action, the score
* $$ L $$: the Lagrangian (usually $$ L = T - V $$)
* $$ T $$: kinetic energy
* $$ V $$: potential energy

The principle says:

> *The real motion of a system is the one that makes the action stationary (usually a minimum).*

"Stationary" means:

* Not necessarily the smallest,
* But small variations don’t change it at first order. Think of a marble at the bottom of a bowl. If we do not push too far, the marble remains at the bottom.


<!-- ###################################################################### -->
### Key idea (super important)
{: .no_toc }

We imagine a small change in the path:

$$
x(t) \rightarrow x(t) + \varepsilon \eta(t)
$$

* $$ \varepsilon $$: is a very small number
* $$ \eta(t) $$: arbitrary small function (but zero at the endpoints)

We then ask "How does the action change?". If $$ \delta S = 0 $$ then the path is the physical path that we are looking for.


<!-- ###################################################################### -->
### The example of the free particle in detail
{: .no_toc }


<!-- <figure style="max-width: 600px; margin: auto; text-align: center;">
<img
    src="./assets/img05.webp"
    alt="A glowing particle travels along a straight rail inside a futuristic space observatory labeled stationary action experiment, free particle."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Studying a free particle in space with the principle of least action</figcaption>
</figure> -->


<!-- ---------------------------------------------------------------------- -->
#### **Step 1: Define the system**
{: .no_toc }

A particle of mass $$ m $$, moving freely. No forces means no potential energy and so:

$$
L = T = \frac{1}{2} m v^2
$$

and since $$ v = \dot{x} $$:

$$
L = \frac{1}{2} m \dot{x}^2
$$


<!-- ---------------------------------------------------------------------- -->
#### **Step 2: Write the action**
{: .no_toc }

$$
S = \int_{t_1}^{t_2} \frac{1}{2} m \dot{x}^2 \, dt
$$


<!-- ---------------------------------------------------------------------- -->
#### **Step 3: Vary the path**
{: .no_toc }

We replace:

$$
x(t) \rightarrow x(t) + \varepsilon \eta(t)
$$

Then:

$$
\dot{x} \rightarrow \dot{x} + \varepsilon \dot{\eta}
$$


<!-- ---------------------------------------------------------------------- -->
#### **Step 4: Plug into the action**
{: .no_toc }

$$
S(\varepsilon) = \int \frac{1}{2} m (\dot{x} + \varepsilon \dot{\eta})^2 dt
$$

Expand:

$$
S(\varepsilon) = \int \frac{1}{2} m \left( \dot{x}^2 + 2\varepsilon \dot{x}\dot{\eta} + \varepsilon^2 \dot{\eta}^2 \right) dt
$$


<!-- ---------------------------------------------------------------------- -->
#### **Step 5: Keep only first order terms**
{: .no_toc }

We can ignore $$ \varepsilon^2 $$. Too small, remember $$0.1 \times 0.1=0.01$$:

$$
S(\varepsilon) \approx \int_{t_1}^{t_2} \frac{1}{2} m \dot{x}^2 \, dt + \varepsilon \int m \dot{x}\dot{\eta} \, dt
$$


$$
S(\varepsilon) \approx S(0) + \varepsilon \int m \dot{x}\dot{\eta} \, dt
$$

Now bear with me. By definition, if $$\varepsilon$$ is small, we have:

$$
\delta S = S(\varepsilon) - S(0)
$$

So, in first approximation, we can write:

$$
\delta S = S(0) + \varepsilon \int m \dot{x}\dot{\eta} \, dt - S(0)
$$


$$
\delta S = \varepsilon \int m \dot{x}\dot{\eta} \, dt
$$

$$
\delta S = \varepsilon m \int \dot{x}\dot{\eta} \, dt
$$


<!-- ---------------------------------------------------------------------- -->
#### **Step 6: Integration by parts**
{: .no_toc }

We transform:

$$
\int \dot{x}\dot{\eta} \, dt
$$

Using integration by parts:

$$
= [\dot{x}\eta]_{t_1}^{t_2} - \int \ddot{x} \eta \, dt
$$

But, by definition we have $$ \eta(t_1) = \eta(t_2) = 0 $$

So it comes:

$$
\delta S = -\varepsilon m \int \ddot{x} \eta \, dt
$$


<!-- ---------------------------------------------------------------------- -->
#### **Step 7: Key conclusion: Tadaa!**
{: .no_toc }

For this $$\delta S$$ to be zero for any function $$ \eta $$ we must have:

$$
\ddot{x} = 0
$$


Integrating twice, this means:

$$
x(t) = vt + x_0
$$

Straight-line motion at constant speed. That is exactly Newton’s first law.


<!-- ---------------------------------------------------------------------- -->
#### **Side Note with Python**
{: .no_toc }

The following script generates several candidate paths between the same two endpoints and computes the action for each. The physical path (straight line, $$a = 0$$) is the one with the minimum action.

Copy the code below into a [Jupyter Notebook](https://jupyter.org/try-jupyter/lab/){:target="_blank"}.

```python
import numpy as np
import matplotlib.pyplot as plt

# Free particle: from x=0 at t=0 to x=1 at t=1
# Physical path: straight line x(t) = t
# Perturbed paths: x(t) = t + a * sin(pi * t)

m = 1.0
t = np.linspace(0, 1, 500)
dt = t[1] - t[0]

amplitudes = [-0.4, -0.2, 0.0, 0.2, 0.4]
actions = []

fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12, 5))

for a in amplitudes:
    x = t + a * np.sin(np.pi * t)
    v = np.gradient(x, dt)
    S = np.trapz(0.5 * m * v**2, t)
    actions.append(S)
    ax1.plot(t, x, label=f"a = {a:.1f}   S = {S:.3f}")

ax1.set_title("Candidate paths (free particle)")
ax1.set_xlabel("time t")
ax1.set_ylabel("position x(t)")
ax1.legend()

colors = ["tab:blue" if a == 0.0 else "tab:gray" for a in amplitudes]
ax2.bar([f"a={a:.1f}" for a in amplitudes], actions, color=colors)
ax2.set_title("Action S for each path\n(blue = physical path)")
ax2.set_xlabel("path")
ax2.set_ylabel("action S")

plt.tight_layout()
plt.show()
```

You should see

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img
    src="./assets/img20.webp"
    alt="Left, five candidate paths from (0,0) to (1,1) for a free particle; right, a bar chart of their actions where the straight path, a = 0, has the lowest value."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Among all candidate paths, the physical straight-line path has the minimum action</figcaption>
</figure>

* The left plot shows 5 paths all going from $$(0,0)$$ to $$(1,1)$$: the physical straight line and 4 curved alternatives
* The right plot shows the action computed for each: the physical path (blue) has the lowest value
* This is the variational principle made visible: nature selects the path that minimizes the action


<!-- ---------------------------------------------------------------------- -->
#### **Side Note about Integration by Parts**
{: .no_toc }

Let’s start from something we definitely "should" know: $$\frac{d}{dt}(uv) = u'v + uv' $$. This is the product rule for derivatives. If you don't remember, find a bridge and jump. I can't do anything for you. You are lost for the cause.

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/owfbV6-euBE"
    title="Dérivée de la somme et du produit de fonctions (1/2)"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    A refresher (in French) on the derivative of a product, the starting point of integration by parts.
</figcaption>
</figure>

Let's turn this into something useful and we’re going to reverse the logic. If:

$$
\frac{d}{dt}(uv) = u'v + uv'
$$

Then integrating both sides gives:

$$
\int \frac{d}{dt}(uv) \, dt = \int u'v \, dt + \int uv' \, dt
$$

Let's simplify. The left side is easy:

$$
\int \frac{d}{dt}(uv) \, dt = uv
$$

So we get:

$$
uv = \int u'v \, dt + \int uv' \, dt
$$

Let's clean up our bedroom. It comes:


$$
\int uv' \, dt = uv - \int u'v \, dt
$$

This is integration by parts. Now, just for the fun and to make sure we are on the same page, let's apply it, again, to our case. We want to transform:

$$
\int \dot{x}\dot{\eta} \, dt
$$

We match it with:
* If $$ u = \dot{x} $$ then $$ u' = \ddot{x} $$
* If $$ v' = \dot{\eta} $$ then $$ v = \eta $$

Let's apply the formula

$$
\int \dot{x}\dot{\eta} \, dt
= \dot{x}\eta - \int \ddot{x}\eta \, dt
$$

Since we’re working between two times $$ t_1 $$ and $$ t_2 $$, we write:

$$
= [\dot{x}\eta]_{t_1}^{t_2} - \int \ddot{x}\eta \, dt
$$


The first term disappears because, remember, we chose:

$$
\eta(t_1) = \eta(t_2) = 0
$$

So:

$$
[\dot{x}\eta]_{t_1}^{t_2} = 0
$$

So we’re left with:

$$
\int \dot{x}\dot{\eta} \, dt = - \int \ddot{x}\eta \, dt
$$

And that’s exactly what we needed.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## I'm still in high school, can you show me another example?


<!-- ###################################################################### -->
### Let's look at a particle in gravity
{: .no_toc }

Because now it gets more interesting.


<figure style="max-width: 600px; margin: auto; text-align: center;">
<img
    src="./assets/img06.webp"
    alt="The same space observatory, where the particle now bends around a massive object, with an inset comparing a straight trajectory and a parabolic one."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Studying a particle in gravity with the principle of least action</figcaption>
</figure>


<!-- ---------------------------------------------------------------------- -->
#### **Step 1: Define energies**
{: .no_toc }

* Kinetic energy:

$$
T = \frac{1}{2} m \dot{x}^2
$$

* Potential energy (gravity):

$$
V = mgx
$$

So:

$$
L = \frac{1}{2} m \dot{x}^2 - mgx
$$


<!-- ---------------------------------------------------------------------- -->
#### **Step 2: Action**
{: .no_toc }

$$
S = \int \left( \frac{1}{2} m \dot{x}^2 - mgx \right) dt
$$


<!-- ---------------------------------------------------------------------- -->
#### **Step 3: Vary the path**
{: .no_toc }

Same idea:

$$
x \rightarrow x + \varepsilon \eta
$$

And so:

$$ \dot{x} \rightarrow \dot{x} + \varepsilon \dot{\eta} $$

<!-- $$ x \rightarrow x + \varepsilon \eta $$ -->


<!-- ---------------------------------------------------------------------- -->
#### **Step 4: Plug in**
{: .no_toc }

$$
S(\varepsilon) = \int \left( \frac{1}{2} m (\dot{x} + \varepsilon \dot{\eta})^2 - mg(x + \varepsilon \eta) \right) dt
$$

Expand:

$$
= S(0) + \varepsilon \int \left( m \dot{x}\dot{\eta} - mg\eta \right) dt
$$


<!-- ---------------------------------------------------------------------- -->
#### **Step 5: Compute variation**
{: .no_toc }

$$
\delta S = \varepsilon \int \left( m \dot{x}\dot{\eta} - mg\eta \right) dt
$$


<!-- ---------------------------------------------------------------------- -->
#### **Step 6: Integration by parts again**
{: .no_toc }


<!--
$$
\int m \dot{x}\dot{\eta} dt = -\int m \ddot{x} \eta dt
$$

So:

$$
\delta S = \varepsilon \int \left( -m \ddot{x} - mg \right)\eta \, dt
$$
 -->









We start from:

$$
\int m \dot{x}\dot{\eta} \, dt
$$

Apply integration by parts:

$$
= m [\dot{x} \eta]_{t_1}^{t_2} - \int m \ddot{x} \eta \, dt
$$

But since we impose that the variation vanishes at the endpoints:

$$
\eta(t_1) = \eta(t_2) = 0
$$

the boundary term disappears:

$$
[\dot{x} \eta]_{t_1}^{t_2} = 0
$$

So we are left with:

$$
\int m \dot{x}\dot{\eta} \, dt = - \int m \ddot{x} \eta \, dt
$$

Now substitute back into the variation:

$$
\delta S = \varepsilon \int \left( -m \ddot{x} - mg \right)\eta \, dt
$$


<!-- ---------------------------------------------------------------------- -->
#### **Step 7: Final condition**
{: .no_toc }

For all $$ \eta $$ we want $$\delta S = 0$$ so:

$$
-m \ddot{x} - mg = 0
$$


<!-- ---------------------------------------------------------------------- -->
#### **Final result: Tadaa!**
{: .no_toc }

$$
m \ddot{x} = -mg
$$

Since $$m$$ is not 0, it comes:

$$
\ddot{x} = -g
$$

That’s exactly the equation of a falling object.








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
## Why do we call it Action in Physics?

This is a good question, Marty, and this actually goes straight into the history and philosophy of physics.


<!-- ###################################################################### -->
### 1. Where the word "action" comes from?
{: .no_toc }

The term "action" was introduced in the 18th century, mainly by Pierre-Louis Moreau de Maupertuis (~1744).

He proposed an early version of a least-action principle and used the word *action* to describe a quantity that measures the "effort" or "activity" of nature along a path.

At the time, physics was still heavily influenced by philosophical ideas like:

* Nature acts in the most efficient way
* God or nature minimizes effort or "expenditure"

So "action" was meant to sound like:

> *How much "doing" or "effort" happens during a motion.*


<!-- ###################################################################### -->
### 2. What Maupertuis meant by "action"?
{: .no_toc }

His original definition wasn’t exactly $$ \int (T - V) \, dt$$.
He defined action roughly as:

$$
\text{action} \sim \int p \, dq
$$

* $$ p $$ = momentum
* $$q $$ = position

So already, action was something that:

* Depends on the whole path
* Accumulates along motion
* Measures something like "quantity of motion × distance"


<!-- ###################################################################### -->
### 3. Who formalized it?
{: .no_toc }

The modern definition came later with:

* Joseph-Louis Lagrange (~1760)
* William Rowan Hamilton (~1830)

Hamilton is the one who really established:

$$
S = \int (T - V) \, dt
$$

and turned "action" into a central, precise mathematical object.


<!-- ###################################################################### -->
### 4. Why the name stuck?
{: .no_toc }

The name "action" survived even though the meaning became more abstract, for a few reasons:

* It still represents something accumulated over motion
* It connects to energy and dynamics
* It has the flavor of a global measure of what happens along a trajectory

Even today, physicists sometimes loosely interpret action as:

* "How much dynamical activity happens along a path"
* or "The cost of a trajectory"


<!-- ###################################################################### -->
### 5. A deeper modern perspective
{: .no_toc }

In modern physics, "action" is less about "effort" and more about:

* A functional that encodes the entire dynamics of a system
* The central object from which all equations of motion can be derived

And in quantum mechanics (as we noticed with Feynman), it becomes even more fundamental:

* Every path is weighted by $$e^{iS/\hbar}$$

So "action" is really:

> *The quantity that controls how nature evolves, both classically and quantum mechanically.*


<!-- ###################################################################### -->
### 6. Summary
{: .no_toc }

* The word "action" was introduced by Maupertuis in the 18th century
* It originally meant something like "effort" or "amount of motion"
* It was later formalized by Lagrange and Hamilton into $$S = \int (T - V) \, dt$$
* The name stuck even as the concept became more abstract and central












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
## Why $$L = T - V$$?

It has been stated that the Lagrangian $$L = T - V$$, where $$T$$ is kinetic energy and $$V$$ is potential energy. Why? Why do we minimize the difference rather than the sum? Why do we minimize the difference between the values rather than the difference between their squares?

Can we revisit the origins of the definition of what is known as the action in physics?


<!-- ###################################################################### -->
### 1. Why not use the total energy?
{: .no_toc }

We are usually taught to work with total energy, $$E = T + V$$, which is a conserved quantity over time.

<!-- However, the Lagrangian ($L$) focuses on the dynamics, the "trade-off" during the journey. We might legitimately wonder: why subtract potential energy?  -->

Now, imagine a ball thrown upward: it loses kinetic energy $$ T $$ to gain potential energy $$ V $$. If we used $$T + V$$, the sum would remain constant regardless of the path taken, which doesn't help us distinguish the "real" trajectory from the "fake" ones.

By using $$L = T - V $$, we are essentially measuring the "balance" between motion and position at every instant. The Principle of Least Action looks for the path that minimizes this cumulative imbalance over the entire trip.

It’s as if nature seeks the ultimate economy, ensuring that kinetic energy isn't spent unless it’s "justified" by a corresponding change in potential energy.


<!-- ###################################################################### -->
### 2. What the action is?
{: .no_toc }

In classical mechanics, we want to understand how an object moves from point A to point B. Instead of looking only at its position at a given instant, we can look at the entire path it takes.

This is where the action, denoted $$S$$, comes in. It is a kind of "score" we compute for each possible path and personally I really like this idea of "score". This said, for every trajectory the object could follow between $$t_1$$ and $$t_2$$, we assign a number $$S$$ that summarizes "how much energy it expends to move".

To compute this score we use the Lagrangian, denoted $$L$$:

$$
L = T - V
$$

* $$T$$ is the kinetic energy: the energy due to motion, which depends on speed.
* $$V$$ is the potential energy: the energy due to forces that "push or pull" the object (such as gravity or a spring).

We then integrate $$L$$ over time between $$t_1$$ and $$t_2$$:

$$
S = \int_{t_1}^{t_2} L \, dt = \int_{t_1}^{t_2} (T - V) \,dt
$$

This integral yields a single number for each path (again, think of it as a score, a global grade). The principle of least action says that the path the object actually takes is the one that makes this number "stationary" (often a minimum) compared to all other possible paths.

So, instead of following the forces at each instant as with $$F = ma$$, we can think in terms of the global path, and the object "chooses" the trajectory that makes the action special.




More precisely, in classical mechanics, the action $$S$$ is a functional, a quantity that depends on the whole path a system takes between two times:

$$
S[q(t)] = \int_{t_1}^{t_2} L(q, \dot{q}, t) \, dt
$$

where $$L = T - V$$ is the Lagrangian, $$T$$ is kinetic energy, $$V$$ is potential energy, and $$q(t)$$ describes the configuration of the system over time.

The principle of least action (more accurately, principle of stationary action) states that the physical path a system follows makes $$S$$ stationary (usually a minimum) compared to nearby paths:

$$
\delta S = 0
$$

This yields Euler–Lagrange equations, which are exactly Newton’s laws in disguise.


<!-- ###################################################################### -->
### 3. Why $$L = T - V$$ and not $$T + V$$?
{: .no_toc }

Historically, this comes from Hamilton’s reformulation of mechanics:

* Kinetic energy $$T$$ represents motion.
* Potential energy $$V$$ represents "stored" energy due to forces.
* The Lagrangian $$L = T - V$$ turns out to encode the dynamics correctly: when we apply $$\delta S = 0$$, the resulting equations of motion reproduce Newton’s second law $$F = ma$$.

If we tried $$T + V$$, the Euler–Lagrange equations would lead to completely wrong dynamics. Mathematically, $$T - V$$ naturally appears when we try to generalize d’Alembert’s principle, which itself expresses that the difference between applied forces and inertial forces "vanishes" along the physical path.

So it’s not arbitrary. It’s derived to make Newton’s laws emerge from a variational principle.


<!-- ###################################################################### -->
### 4. Why minimize (or make stationary) instead of maximize?
{: .no_toc }

* In many cases, the action is actually minimized, like in free particle motion or harmonic oscillators.
* More generally, the principle is "stationary action," meaning $$\delta S = 0$$. This includes minima, maxima, and saddle points. The key is that the first variation vanishes, we don’t always strictly minimize in a global sense.

So the focus is on "stationary" not strictly "minimum" or "least".


<!-- ###################################################################### -->
### 5. Why not the difference of squares or other functions?
{: .no_toc }

* The Lagrangian is chosen to be linear in energies $$T - V$$ because it matches Newtonian dynamics.
* Using $$T + V$$ or $$(T - V)^2$$ gives different Euler–Lagrange equations that do not reproduce physical trajectories.
* It turns out that $$T - V$$ is the simplest combination leading to second-order differential equations in time, which is what we observe for real motion.


<!-- ###################################################################### -->
### 6. Historical genesis
{: .no_toc }

* Maupertuis (~1744) first proposed a kind of "least action" principle: the integral of momentum along the path is minimized.
* Euler and Lagrange formalized it, showing $$S = \int L \, dt$$ gives Newton’s equations.
* Hamilton gave the modern formulation with $$L = T - V$$ in 1834.
* So the action $$S$$ is not just "something we made up"; it arises naturally from trying to express mechanics in terms of variational principles, which is elegant and generalizable (to fields, quantum mechanics, relativity...).


<!-- ###################################################################### -->
### 7. Summary
{: .no_toc }

1. Action $$S = \int (T - V) \, dt$$ because this combination reproduces Newtonian dynamics via a variational principle.
2. We look for stationary points of $$S$$, not strictly minima, because the actual physical path makes $$\delta S = 0$$.
3. Other choices like $$ T + V $$ or $$ T^2 - V^2 $$ fail to give the correct equations of motion.
4. Historically, it comes from the effort to express mechanics as a global extremum principle, starting with Maupertuis and culminating in Hamilton’s formulation.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## To be continued

In [Episode 03]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_03.md%}), we derive $$F = ma$$ itself from the principle of stationary action, then reuse the exact same recipe on a mass-spring system and on a ball in free fall.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 01: Same equations everywhere]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_01.md%}) | [Episode 03: Newton from the action →]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_03.md%}) |
