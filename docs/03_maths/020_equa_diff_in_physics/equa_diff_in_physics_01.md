---
published: true
author: 40tude
lang: en-US
layout: default
title: "From Derivatives to Action: How Physics Describes Change - 01"
description: "Why the heat, wave and Schrödinger equations share the Laplacian, and how variational principles describe physics globally."
image: docs/03_maths/020_equa_diff_in_physics/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Maths"
# nav_order: 36
math: mathjax
date:               2026-03-20 08:01:00
last_modified_date: 2026-12-14 10:17:04
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Episode 01
{: .no_toc .fs-5 }


{: .note }
> This post is a series of **5 episodes**. A late-night question on a highway, why does physics speak in derivatives, leads all the way to the principle of stationary action, from Newton to Maxwell and Feynman.
>
> * [Episode 00]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics.md%}): why derivatives appear in physics, first and second order, local laws and the heat equation.
> * [Episode 01]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_01.md%}) **(you are here)**: why heat, waves and quantum mechanics share the Laplacian, then variational principles and the principle of stationary action.
> * [Episode 02]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_02.md%}): two high school examples of stationary action, where the word action comes from, and why $$L = T - V$$.
> * [Episode 03]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_03.md%}): Newton's second law recovered from the action, then the harmonic oscillator and a ball in free fall.
> * [Episode 04]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_04.md%}): Maxwell's equations from a variational principle, Feynman path integrals, conclusion and webliography.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Heat, waves, and quantum mechanics all share the structure: time evolution = spatial curvature
* The Laplacian $$\nabla^2$$ measures how a point differs from its neighbors
* Locality + symmetry + conservation laws always produce the same mathematical ingredients
* Differential equations describe physics locally (step by step in time), variational principles describe it globally (the entire trajectory at once): two languages for the same physics
* Noether's theorem: every symmetry of the action gives a conservation law (time $$\rightarrow$$ energy, space $$\rightarrow$$ momentum, rotation $$\rightarrow$$ angular momentum)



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




In the [previous episode]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics.md%}), we saw why derivatives show up everywhere in physics: first-order derivatives for flows, second-order ones for inertia, and local laws that lead to the heat equation and its Laplacian. Now let's see why the same Laplacian appears in waves and in quantum mechanics, then take a turn toward a global way of describing motion.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Why the heat equation, the wave equation and the Schrödinger equation look so similar?

Let's go step by step.


<!-- ###################################################################### -->
### 1. The common mathematical structure
{: .no_toc }

Many physical phenomena involve a quantity that depends on space and time:

$$
u(x,t)
$$

Examples:

* Temperature $$T(x,t)$$
* Displacement of a string $$y(x,t)$$
* Quantum wavefunction $$\psi(x,t)$$

In all three cases, the evolution of the system takes the form: $$ \text{time change} = \text{spatial variation} $$

The spatial variation is usually measured by the Laplacian $$ \nabla^2 $$, which is essentially the second derivative in space. Why the second derivative? Because it measures *curvature*.

To see this, imagine the graph of the function:
* If the function is a straight line, its slope is constant, and the second derivative is zero $$\rightarrow$$ no curvature.
* If the function bends upward (like a bowl), the second derivative is positive.
* If it bends downward (like an upside-down bowl), the second derivative is negative.

In other words, the second derivative tells us how much the quantity at a point differs from its surroundings. This is exactly what drives many physical processes:
* Heat flows from hot regions to colder ones.
* A stretched string accelerates toward its equilibrium shape.

In both cases, it’s the local curvature that determines how the system evolves.


<!-- ###################################################################### -->
### 2. The physical meaning of the second spatial derivative
{: .no_toc }

Imagine a function $$u(x)$$.

The second derivative tells us whether the value at a point is:

* Higher than its neighbors
* Lower than its neighbors

Graphically:

* $$u'' > 0$$ implies valley
* $$u'' < 0$$ implies hill

So the second derivative tells us how different a point is from its surroundings. And many physical processes try to reduce those differences or react to them. That’s why the Laplacian appears everywhere.


<!-- ---------------------------------------------------------------------- -->
#### **Side Note with Python**
{: .no_toc }

Copy the code below into a [Jupyter Notebook](https://jupyter.org/try-jupyter/lab/){:target="_blank"}.

```python
import numpy as np
import matplotlib.pyplot as plt

# Create x values
x = np.linspace(-5, 5, 400)

# Define a function u(x)
u = np.sin(x)

# Compute second derivative numerically
dx = x[1] - x[0]
u_second = np.gradient(np.gradient(u, dx), dx)

# Plot the function
plt.figure(figsize=(8, 5))
plt.plot(x, u, label="u(x) = sin(x)")

# Highlight regions
plt.fill_between(x, u, where=(u_second > 0), alpha=0.3, label="u'' > 0 (valley)")
plt.fill_between(x, u, where=(u_second < 0), alpha=0.3, label="u'' < 0 (hill)")

# Decorations
plt.axhline(0)
plt.title("Second derivative indicates hills and valleys")
plt.legend()
plt.xlabel("x")
plt.ylabel("u(x)")

plt.show()

```
You should see

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img
    src="./assets/img08.webp"
    alt="Plot of u(x) = sin(x) between -5 and 5, with hills shaded orange where u'' is negative and valleys shaded blue where u'' is positive."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Second derivative indicates hills and valleys</figcaption>
</figure>


<!-- ###################################################################### -->
### 3. Example 1: heat diffusion
{: .no_toc }

The heat equation is

$$
\frac{\partial T}{\partial t} = \kappa \nabla^2 T
$$

Interpretation:

* If a point is hotter than its neighbors, heat flows away
* If a point is colder than neighbors, heat flows in

So temperature differences smooth out over time. The Laplacian measures exactly that difference. Result, the system diffuses.


<!-- ###################################################################### -->
### 4. Example 2: waves
{: .no_toc }

The wave equation is:

$$
\frac{\partial^2 u}{\partial t^2} = c^2 \nabla^2 u
$$

Don't trust me. Read this [page]({%link docs/03_maths/006_equation_onde_1d/equation_onde_1d.md%}){:target="_blank"} to see how to derive the previous formula.

In the case of a vibrating string, the interpretation is different. If a point on the string is curved, tension pulls it back toward equilibrium. More curvature means stronger restoring force. That force produces acceleration, which is why the time derivative is second order.

In other words:
* Curvature means force
* Force means acceleration

Thus:

$$
\text{acceleration} \propto \text{curvature}
$$

This produces waves instead of diffusion.


<!-- ###################################################################### -->
### 5. Example 3: quantum mechanics
{: .no_toc }

The Schrödinger equation is

$$
i\hbar \frac{\partial \psi}{\partial t} =
-\frac{\hbar^2}{2m} \nabla^2 \psi + V\psi
$$

This also contains the Laplacian. Why? Because the Laplacian corresponds to kinetic energy. In fact, the kinetic energy operator is:

$$
-\frac{\hbar^2}{2m}\nabla^2
$$

So again, the spatial curvature determines how the wave function evolves. The mathematics ends up looking surprisingly similar to diffusion or waves.


<!-- ###################################################################### -->
### 6. The deep unifying idea
{: .no_toc }

In many physical systems:

$$
\text{time evolution} = \text{spatial curvature}
$$

The curvature represents how different a point is from nearby points.

Depending on the physics:

| System  | Equation                                        | Behavior          |
| ------- | ----------------------------------------------- | ----------------- |
| Heat    | $$ \partial_t T = \kappa \nabla^2 T $$          | Diffusion         |
| Waves   | $$ \partial_t^2 u = c^2 \nabla^2 u $$           | Oscillations      |
| Quantum | $$ i\partial_t \psi = -\nabla^2 \psi + V\psi $$ | Probability waves |

Same mathematical ingredient, different physics.


<!-- ###################################################################### -->
### 7. Why nature loves local curvature laws?
{: .no_toc }

There are several deep reasons.


<!-- ---------------------------------------------------------------------- -->
#### **1. Local interactions**
{: .no_toc }

Atoms only interact with nearby atoms. So the state at a point depends on neighbors, not the whole universe. The Laplacian is precisely the operator that compares a point to its neighbors.


<!-- ---------------------------------------------------------------------- -->
#### **2. Symmetry**
{: .no_toc }

Physical laws must be invariant under:
* Translations
* Rotations

The simplest operator with those symmetries is the Laplacian.


<!-- ---------------------------------------------------------------------- -->
#### **3. Energy minimization**
{: .no_toc }

Many systems evolve to minimize energy. Energy often contains terms like $$ (\nabla u)^2 $$. When we minimize such an energy functional, the resulting equation contains $$ \nabla^2 u $$. So the Laplacian appears naturally from variational principles.


<!-- ###################################################################### -->
### 8. A powerful intuition
{: .no_toc }

We can think of the Laplacian as:

> *Difference between a point and the average of its neighbors.*

In fact, on a discrete grid, remember the second sample code in Python with the 3x3 grid:

$$
\nabla^2 u(x)
\approx
u_{\text{neighbors}} - u(x)
$$

So the equations basically say:
* Heat: move toward neighbor average
* Waves: accelerate toward neighbor average
* Quantum: evolve based on neighbor difference


<!-- ###################################################################### -->
### 9. Why physics equations look "simple"?
{: .no_toc }

In fact, the real world equations are often the simplest possible ones.

Physicists usually assume:

1. locality
2. symmetry
3. smoothness
4. conservation laws

When we write the simplest equation compatible with these principles, we often end up with:

* First or second derivatives
* Laplacians
* Linear terms

Which explains why the same equations appear everywhere.


<!-- ###################################################################### -->
### 10. Summary
{: .no_toc }

Derivatives appear in physics because:

* Physics describes change
* Laws are local
* Systems react to differences with neighbors
* Curvature (second derivative) measures those differences

That’s why the same structures appear in:

* Heat
* Waves
* Quantum mechanics
* Electromagnetism
* Fluid dynamics



















<!-- <figure style="max-width: 600px; margin: auto; text-align: center;">
<img
    src="./assets/img02.webp"
    alt="A planet circled by an ideal orbit with variation vectors and several perturbed paths, around the formula of the action S and its variation tending to 0."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>From differential equations to the variational principle.</figcaption>
</figure> -->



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
## A deeper modern perspective


<!-- ###################################################################### -->
### From differential equations to the variational principle
{: .no_toc }

Up to this point, we have described physical systems using derivatives: velocity as a first derivative, acceleration as a second derivative, and more generally differential equations that relate these quantities. This approach is local in nature: it tells us how the system evolves step by step, at each instant of time.

However, this is not the only way to describe motion. Instead of focusing on what happens at each instant, we can ask a different question: *among all possible trajectories connecting two points, why does the system follow this particular one?*

This leads us to a more global perspective, where the entire trajectory is considered at once. Rather than expressing laws as differential equations, we look for a quantity, called the action, whose value depends on the whole path, and we postulate that the actual motion makes this quantity stationary.

The remarkable fact is that these two approaches, local differential equations and global optimization, are not in contradiction. They are in fact equivalent descriptions of the same physical laws.


Quick heads-up before we dive in: don't make the same mistake I did. It’s easy to get hyper-focused on the Principle of Least Action, but just remember it’s actually just one specific 'flavor' of a much bigger mathematical concept called the variational principle. Keep that in the back of your mind as we go, it’ll make everything else click way faster. Ok, let’s break it down.


<!-- ###################################################################### -->
### 1. What is a variational principle (in general)?
{: .no_toc }

A variational principle is any statement of the form:

> *The physical solution is the one that makes a certain quantity stationary (usually an extremum, meaning a minimum or a maximum).*

Mathematically:

$$
\delta \mathcal{F} = 0
$$

where $$\mathcal{F}$$ is some functional (a function of functions).

So the structure is:

* We define a quantity depending on a function (trajectory, field, shape...)
* We require that small variations do not change it at first order

This idea exists far beyond physics.


<!-- ###################################################################### -->
### 2. Why extremize anything?
{: .no_toc }

At this point, a natural question arises:

> *Why should a physical system be described by an extremum of some quantity?*

At first sight, this may feel artificial. In Newtonian mechanics, we are used to local laws such as:

* "Force equals mass times acceleration"
* Equations that tell us how motion evolves step by step in time

A variational principle looks very different. It is a global statement: instead of describing what happens at each instant, it compares entire possible trajectories and selects one special path.

So why does this work? The key idea is that extremizing a functional is not a completely new kind of law. It is actually another way of encoding differential equations.

When we impose $$ \delta \mathcal{F} = 0$$, we are requiring that small changes of the function do not affect the quantity at first order. This constraint turns out to be strong enough to produce local equations of motion (through the Euler–Lagrange equations).

In other words:

> *A variational principle is a compact, global way of writing the same physics that can also be expressed with differential equations.*

This is why the principle of least action is so powerful: it does not replace Newton’s laws. It reformulates them in a way that reveals deeper structure (symmetries, conservation laws, and generalizations to fields).


<!-- ###################################################################### -->
### 3. Why extremize anything? Extended Cut.
{: .no_toc }

There isn’t a single definitive answer, but we can look at it from several complementary angles. Each one sheds light on a different aspect of the idea.


<!-- ---------------------------------------------------------------------- -->
#### **1. Historical and intuitive perspective: from optics to mechanics**
{: .no_toc }

The first known variational principle did not come from mechanics, but from optics with Pierre de Fermat (~1650):

> *Light follows the path that makes the travel time stationary.*

Why? Fermat was looking for a unifying principle to explain both reflection and refraction.
In a uniform medium, the shortest path is a straight line. But in a medium with varying refractive index, it’s no longer the geometric distance that matters, it’s the *time*.

When Pierre-Louis Moreau de Maupertuis, Leonhard Euler, and Joseph-Louis Lagrange searched for a similar principle in mechanics, they were guided by this idea: nature behaves in an "economical" way.

* A free particle moves in a straight line.
* A projectile follows a curved path.

But what is being minimized (or made stationary)? Not distance, not time, but the integral of $$ T - V $$, the difference between kinetic and potential energy.

Why this specific form $$ L = T - V $$? It wasn’t guessed from first principles. It was discovered by trial and error. The goal was to find a quantity whose extremization reproduces Newton’s laws.

Lagrange showed that if we impose

$$ \delta \int L \, dt = 0 \quad \text{with} \quad L = T - V$$

Then we recover

$$m\ddot{x} = -\nabla V$$

So this is not a new physical law. It’s a powerful reformulation of existing ones.


<!-- ---------------------------------------------------------------------- -->
#### **2. Mathematical perspective: a compact way to encode local laws**
{: .no_toc }

Why require an integral to be stationary instead of directly writing differential equations?

Suppose we start with an equation of motion like $$\ddot{x} = f(x)$$.

We can ask: does there exist a function $$ L(x,\dot{x}) $$ such that solutions of this equation are exactly the critical points of $$\int L \,dt$$?

Under certain conditions (for example, when forces come from a potential), the answer is yes.

More importantly: extremizing an integral is a compact, global way to encode second-order differential equations together with boundary conditions.

For a functional

$$
S[q] = \int_{t_1}^{t_2} L(q,\dot{q},t) \, dt
$$

The condition $$ \delta S = 0 $$, for variations vanishing at the endpoints, leads *locally* to the Euler–Lagrange equations:

$$
\frac{d}{dt}\left(\frac{\partial L}{\partial \dot{q}}\right) - \frac{\partial L}{\partial q} = 0.
$$

So the variational principle is not something foreign to differential equations. It’s another, more global way of expressing them.


<!-- ---------------------------------------------------------------------- -->
#### **3. Physical/philosophical perspective: why an extremum?**
{: .no_toc }

This question has puzzled thinkers from Gottfried Wilhelm Leibniz to Richard Feynman. Here are a few ways to think about it.

**The quantum mechanics viewpoint (Feynman):**

In quantum mechanics, a particle does not follow a single path. It explores all possible paths, each contributing an amplitude proportional to $$e^{iS/\hbar}$$.

The observed behavior comes from summing over all these paths.

When $$ \hbar $$ is very small (the classical limit), most contributions cancel out due to destructive interference. The only paths that survive are those where $$ S $$ is stationary because the phase varies the least there.

So the classical principle of least action emerges from quantum interference. There’s no "decision" by nature, just constructive interference near the classical path.


**Economy of description:**

A variational principle is a global statement:

* Instead of saying: "at every instant, acceleration equals force divided by mass,"
* We say: "among all possible paths, the real one makes a certain quantity stationary."

This formulation is especially powerful for:

* Symmetries (via Noether’s theorem $$\rightarrow$$ conservation laws),
* Constrained systems,
* Field theories (where partial differential equations come from a Lagrangian density).

So we use it because it is conceptually powerful and unifying, not because nature "prefers" extrema.


**A geometric analogy:**

In differential geometry, geodesics are curves that extremize distance.

* In flat space $$\rightarrow$$ straight lines
* In curved space $$\rightarrow$$ curved paths

In mechanics, we can reformulate motion as a geodesic problem in a more abstract "configuration space," where the metric is related to kinetic energy.

From this viewpoint, extremizing the action generalizes the idea of a "straight line" to more complex spaces.


<!-- ---------------------------------------------------------------------- -->
#### **4. Summary**
{: .no_toc }

* **Mathematically**: extremizing an integral is equivalent to enforcing differential equations with boundary conditions. This is a more global formulation.
* **Physically**: the principle of least action is not more fundamental than Newton’s laws, but it reveals structure, symmetry, and unity.
* **Quantum mechanically**: the classical path is the one that survives interference: it’s where the action is stationary.


<!-- ###################################################################### -->
### 4. The principle of least action = a specific variational principle
{: .no_toc }

The principle of least action is the case where:

$$
\mathcal{F} = S = \int L\,dt
$$

And where we want:

$$
\delta S = 0
$$

This gives:
* Newton’s laws
* Maxwell’s equations
* Schrödinger equation
* General relativity

It’s extremely powerful but conceptually, it’s just one member of a larger family.

Historically, it was developed by people like Pierre-Louis Maupertuis and later formalized by William Rowan Hamilton.


<!-- ###################################################################### -->
### 5. Other variational principles in physics
{: .no_toc }

There are many important examples that are not phrased as "action minimization", even though some can be reformulated that way.


<!-- ---------------------------------------------------------------------- -->
#### **1. Fermat’s principle (optics)**
{: .no_toc }

Associated with Pierre de Fermat (1660+)

$$
\delta \int n(s)\,ds = 0
$$

Interpretation:

> *Light follows the path that extremizes travel time.*

This explains:

* Refraction
* Reflection

This is actually an action principle for light, but historically it came first and looks different.


<!-- ---------------------------------------------------------------------- -->
#### **2. Principle of minimum potential energy**
{: .no_toc }

In statics:

> *A system at equilibrium minimizes its potential energy.*

$$
\delta U = 0
$$

Examples:

* A hanging chain
* Elastic structures
* Equilibrium configurations

No time involved, this is not an "action over time", just a spatial variational principle.


<!-- ---------------------------------------------------------------------- -->
#### **3. Principle of virtual work**
{: .no_toc }

Used in mechanics and engineering:

$$
\sum F_i \cdot \delta x_i = 0
$$

Interpretation:

> *For equilibrium, virtual displacements produce no net work.*

This is another variational formulation of mechanics.


<!-- ---------------------------------------------------------------------- -->
#### **4. Least dissipation / entropy principles**
{: .no_toc }

In thermodynamics and statistical physics:

* Minimum entropy production (near equilibrium)
* Onsager’s principle

These are variational principles involving irreversible processes, not classical action.


<!-- ---------------------------------------------------------------------- -->
#### **5. Rayleigh–Ritz method**
{: .no_toc }

Used in quantum mechanics and engineering:

$$
E[\psi] = \frac{\langle \psi | H | \psi \rangle}{\langle \psi|\psi\rangle}
$$

Minimizing this gives approximations of energy levels.

This is a variational method, not a fundamental law, but it uses the same idea.


<!-- ###################################################################### -->
### 6. So what makes the action so special?
{: .no_toc }

This is a good question because, in effect, not all variational principles are equal. The action principle is special because:


<!-- ---------------------------------------------------------------------- -->
#### **1. It applies to dynamics (evolution in time)**
{: .no_toc }

Many variational principles describe equilibrium. The action principle describes how systems evolve in time.


<!-- ---------------------------------------------------------------------- -->
#### **2. It is extremely general**
{: .no_toc }

It works for:

* Particles
* Fields
* Relativity
* Quantum theory


<!-- ---------------------------------------------------------------------- -->
#### **3. It encodes symmetries**
{: .no_toc }

Through Emmy Noether’s theorem (~1915):

> *Every symmetry of the action corresponds to a conservation law.*

Examples:

* Time invariance leads to energy conservation
* Space invariance leads to momentum conservation
* Rotation invariance leads to angular momentum

This is a deep structural reason physicists love the action.


<!-- ###################################################################### -->
### 7. Modern viewpoint
{: .no_toc }

In modern physics, the hierarchy is roughly:

* Variational principles (very general idea)

  * Action principle (central, universal in fundamental physics)

    * Specific Lagrangians for specific theories

So yes, the principle of least action is a particular realization of a much broader conceptual framework.


<!-- ###################################################################### -->
### 8. A deeper intuition
{: .no_toc }

Why do variational principles appear at all?

One way to think about it is that instead of describing physics as:

> *Local cause leads to local effect.*

We describe it as:

> *Global constraint on all possible histories.*

Then the real trajectory is the one that satisfies that constraint.

It’s a very different viewpoint:

* Newton/Leibniz: local differential equation
* Lagrange/Hamilton: global optimization over paths

Yet they give the same results.


<!-- ###################################################################### -->
### 9. Subtle but important point
{: .no_toc }

"Least action" is slightly misleading. In reality $$ \delta S = 0 $$ means:

* Minimum
* Maximum
* Or saddle point

So the correct name is: principle of *stationary action*


<!-- ###################################################################### -->
### 10. Big picture
{: .no_toc }

We can think of it like this:

* Differential equations for local description
* Variational principles for global description

They are two equivalent ways of encoding the same physics.

Final takeaway:

* Variational principles are a general mathematical framework
* The principle of least action is one specific (and extremely powerful) example
* Many other principles (optics, statics, thermodynamics) fit into the same pattern
* Modern physics is largely built on the action because of its universality and symmetry properties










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

In [Episode 02]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_02.md%}), we stop talking and start computing: a free particle, then a particle in gravity, worked step by step at high school level. Along the way, we'll find out why it is called "action" and why the Lagrangian is $$T - V$$ and not $$T + V$$.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 00: Why derivatives]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics.md%}) | [Episode 02: First stationary action examples →]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_02.md%}) |
