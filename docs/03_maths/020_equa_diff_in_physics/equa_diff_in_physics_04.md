---
published: true
author: 40tude
lang: en-US
layout: default
title: "From Derivatives to Action: How Physics Describes Change - 04"
description: "Maxwell's equations from a variational principle, the link with Feynman path integrals, and the conclusion of the series."
image: docs/03_maths/020_equa_diff_in_physics/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Maths"
# nav_order: 36
math: mathjax
date:               2026-03-20 08:04:00
last_modified_date: 2026-12-14 10:28:02
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Episode 04
{: .no_toc .fs-5 }


{: .note }
> This post is a series of **5 episodes**. A late-night question on a highway, why does physics speak in derivatives, leads all the way to the principle of stationary action, from Newton to Maxwell and Feynman.
>
> * [Episode 00]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics.md%}): why derivatives appear in physics, first and second order, local laws and the heat equation.
> * [Episode 01]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_01.md%}): why heat, waves and quantum mechanics share the Laplacian, then variational principles and the principle of stationary action.
> * [Episode 02]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_02.md%}): two high school examples of stationary action, where the word action comes from, and why $$L = T - V$$.
> * [Episode 03]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_03.md%}): Newton's second law recovered from the action, then the harmonic oscillator and a ball in free fall.
> * [Episode 04]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_04.md%}) **(you are here)**: Maxwell's equations from a variational principle, Feynman path integrals, conclusion and webliography.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Maxwell's equations come from one action, written with the potentials $$\phi$$ and $$\mathbf{A}$$
* Varying $$\phi$$ gives Gauss's law, varying $$\mathbf{A}$$ gives the Ampère-Maxwell law. The two others are built into the potentials
* From this single principle we get: Newton's laws, Maxwell's equations, quantum mechanics, general relativity
* In quantum mechanics, a particle explores all possible paths. Each path contributes with amplitude $$e^{iS/\hbar}$$
* The classical trajectory is the one where paths interfere constructively: the action is stationary



<figure style="max-width: 600px; margin: auto; text-align: center;">
<img
    src="./assets/img18.webp"
    alt="A field observatory in space showing intertwined red and blue E and B waves, with panels contrasting a chaotic field configuration and a stable one."
    style="max-width: 100%; height: auto;"
/>
<figcaption>From paths to fields: the same variational principle gives Maxwell's equations</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}

- TOC
{:toc}




In the [previous episode]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_03.md%}), we recovered Newton's second law from the principle of stationary action, then the harmonic oscillator and free fall. Now comes the big jump, from particles to fields: Maxwell's equations out of a variational principle, the connection with Feynman's path integrals, and the conclusion of the series.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## How Maxwell's equations can be derived from a variational principle?

The amazing thing is that the four Maxwell equations can be obtained from a single variational principle, exactly like $$F = ma$$.

But there is one big conceptual jump:

* Instead of finding the “best trajectory” $$x(t)$$ of a particle,
* We now look for the “best configuration” of fields in space and time.

So we are no longer minimizing a path... We are minimizing how fields behave everywhere.


<!-- <figure style="max-width: 600px; margin: auto; text-align: center;">
<img
    src="./assets/img18.webp"
    alt="A field observatory in space showing intertwined red and blue E and B waves, with panels contrasting a chaotic field configuration and a stable one."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>From paths to fields: the same variational principle gives Maxwell's equations</figcaption>
</figure> -->




<!-- ########################################### -->


<!-- ###################################################################### -->
### 1. From particles to fields
{: .no_toc }

In mechanics, everything depended on a single function:

* Variable: $$x(t)$$
* Action:
  $$
  S = \int L(x,\dot x,t) \, dt
  $$

We varied this function and obtained an equation of motion. In electromagnetism, things are richer. Instead of one function, we now have fields defined at every point in space and time:

* Electric field $$ \mathbf{E}(x,t) $$
* Magnetic field $$ \mathbf{B}(x,t) $$

So instead of a curve, we are dealing with objects that fill space.


<!-- ---------------------------------------------------------------------- -->
#### **Why not vary $$\mathbf{E}$$ and $$\mathbf{B}$$ directly?**
{: .no_toc }

At first glance, it would seem natural to vary $$\mathbf{E}$$ and $$\mathbf{B}$$ but there is a problem:

* They are not independent.
    * Faraday’s law: $$ \nabla \times \mathbf{E} = - \frac{\partial \mathbf{B}}{\partial t}$$
    * Ampère-Maxwell law: $$ \nabla \times \mathbf{B} = \mu_0 \mathbf{J} + \mu_0 \varepsilon_0 \frac{\partial \mathbf{E}}{\partial t} $$
* They must satisfy certain constraints (again, a consequence of Faraday’s law).

This makes the variational calculation messy in practice.


<!-- ---------------------------------------------------------------------- -->
#### **A smarter choice: Add a level of indirection in the form of potentials**
{: .no_toc }

Instead, we introduce more fundamental quantities:

* Scalar potential $$\phi$$
* Vector potential $$\mathbf{A}$$

From these, the fields are defined as:

$$
\mathbf{E} = -\nabla \phi - \frac{\partial \mathbf{A}}{\partial t}
$$

$$
\mathbf{B} = \nabla \times \mathbf{A}
$$


<!-- ---------------------------------------------------------------------- -->
#### **Side Note**
{: .no_toc }

The introduction of $$\mathbf{A}$$ and $$\phi$$ is not magic, this is a lot of work, trial and error. Let's take some time to understand what happened (my shortened version)

<!-- Historically, $$\mathbf{A}$$ and $$\phi$$ were defined from $$ \mathbf{E} $$ and $$ \mathbf{B} $$. Indeed, in classical electromagnetism, the potentials are introduced because of structural properties of the fields, as encoded in Maxwell's equations. -->

Let's start with $$ \mathbf{B} $$. One Maxwell equation says:

$$
\nabla \cdot \mathbf{B} = 0
$$

A vector field with zero divergence can always be written as a curl of "something". Let's call this "something" $$\mathbf{A}$$. So we can write:

$$
\mathbf{B} = \nabla \times \mathbf{A}
$$

At this stage we can say:

* $$\mathbf{A} $$ is introduced to *satisfy this identity*
* $$\mathbf{A}$$ is a mathematical construction


Now let's focus on Faraday’s law which says:

$$
\nabla \times \mathbf{E} = -\frac{\partial \mathbf{B}}{\partial t}
$$

If we substitute $$ \mathbf{B} = \nabla \times \mathbf{A} $$ and use the linearity of the curl it comes:

$$
\nabla \times \mathbf{E} = - \frac{\partial}{\partial t} (\nabla \times \mathbf{A})
$$

$$
\nabla \times \left( \mathbf{E} + \frac{\partial \mathbf{A}}{\partial t} \right) = 0
$$

A vector field with zero curl is a gradient. So $$\mathbf{E} + \frac{\partial \mathbf{A}}{\partial t}$$ is the gradient of "something". Let's call this "something" $$\phi$$. We can write:

$$
\mathbf{E} + \frac{\partial \mathbf{A}}{\partial t} = -\nabla \phi
$$

The minus sign in $$-\nabla \phi$$ is chosen to match how electric potential is defined in electrostatics. We could have:

$$
\mathbf{E} + \frac{\partial \mathbf{A}}{\partial t} = \nabla f
$$

But then we would meet some contradiction in electrostatic formulas. So, since it does not really matter, here, it is better to write $$-\nabla \phi$$.

At the end of the day we have:

$$
\mathbf{E} = -\nabla \phi - \frac{\partial \mathbf{A}}{\partial t}
$$

Here, $$\phi $$ is introduced as another mathematical consequence.


Summary of the classical view:

* $$ \mathbf{A} $$ and $$ \phi $$ are designed from $$ \mathbf{E}, \mathbf{B} $$
* They exist because of:
  * Gauss's law for magnetism: $$ \nabla \cdot \mathbf{B} = 0 $$
  * Faraday's law: $$ \nabla \times \mathbf{E} = -\frac{\partial \mathbf{B}}{\partial t} $$

So initially we can say that fields are "real", potentials are "derived tools".


<!-- ---------------------------------------------------------------------- -->
#### **Why is this useful?**
{: .no_toc }

Because now:

* $$\phi$$ and $$\mathbf{A}$$ are two independent variables
* $$\mathbf{E}$$ and $$\mathbf{B}$$ are automatically constructed

And something remarkable happens. Indeed, two of Maxwell’s equations are already built into these definitions. We will come back to that later.










<!-- ########################################### -->


<!-- ###################################################################### -->
### 2. The electromagnetic action
{: .no_toc }

For fields, the action is no longer just over time. We must integrate over all space and time:

$$
S = \int L \, d^3x \, dt
$$

Here, $$L$$ is no longer just a Lagrangian. It is a Lagrangian density (energy per unit volume). Watch out. We have $$L \, d^3x$$, this is a Lagrangian density multiplied by a volume $$\rightarrow$$ Lagrangian.


The electromagnetic Lagrangian density is:

$$
L = \frac{\epsilon_0}{2}(E^2 - c^2 B^2) - \rho \phi + \mathbf{J}\cdot \mathbf{A}
$$

where:

* $$\rho$$ = charge density
* $$\mathbf{J}$$ = current density


<!-- ---------------------------------------------------------------------- -->
#### **Let’s slow down and interpret each term**
{: .no_toc }

This is crucial.

| Term                             | Meaning                                               |
| -------------------------------- | ----------------------------------------------------- |
| $$\frac{\epsilon_0}{2}E^2$$      | Energy stored in the electric field                   |
| $$-\frac{\epsilon_0}{2}c^2 B^2$$ | Energy stored in the magnetic field                   |
| $$-\rho \phi$$                   | Interaction between charges and the scalar potential  |
| $$+\mathbf{J}\cdot \mathbf{A}$$  | Interaction between currents and the vector potential |


So the action contains:

* Energy of the fields themselves
* Plus how they interact with matter

This plays the same role as $$L = T - V$$ in mechanics, but for fields. The terms in $$E^2$$ and $$B^2$$ correspond to energy stored in the field, while the terms involving $$\rho$$ and $$\mathbf{J}$$ describe how the field interacts with matter.




<!-- ########################################### -->


<!-- ###################################################################### -->
### 3. Apply the variational principle
{: .no_toc }

The rule is unchanged, we want:

$$
\delta S = 0
$$

But what do we vary? Not a trajectory anymore, but the fields themselves

$$
\phi \rightarrow \phi + \delta \phi
$$

$$
\mathbf{A} \rightarrow \mathbf{A} + \delta \mathbf{A}
$$


<!-- ---------------------------------------------------------------------- -->
#### **What does “varying a field” mean?**
{: .no_toc }

It means:

* slightly changing its value
* at every point in space and time

and asking:

> *Does the action increase or decrease?*

And once we answer the question, the physical fields (the reality) are the ones that make the action stationary $$ \delta S = 0 $$.


<!-- ---------------------------------------------------------------------- -->
#### **The field Euler–Lagrange equation**
{: .no_toc }

For any field $$q$$, the equation becomes:

$$
\partial_\mu
\left(
\frac{\partial L}{\partial (\partial_\mu q)}
\right)
-
\frac{\partial L}{\partial q}
= 0
$$

This looks intimidating, but it is just the continuous version of:

$$
\frac{d}{dt}\left(\frac{\partial L}{\partial \dot q}\right) - \frac{\partial L}{\partial q} = 0
$$

This is the field version of the Euler–Lagrange equation.





















<!-- ########################################### -->


<!-- ###################################################################### -->
### 4. Vary the scalar potential
{: .no_toc }

Now we apply the rule to $$\phi$$.

Important idea:

* $$\phi$$ only appears in $$\mathbf{E}$$ and in the term $$-\rho \phi$$

So when we vary $$\phi$$, we are really changing:

* The electric field
* The interaction with charge

After working through the derivatives (this is the technical part), everything simplifies to:

$$
\nabla \cdot \mathbf{E} = \frac{\rho}{\epsilon_0}
$$


This is Gauss’s law. So one Maxwell equation comes directly from the requirement $$\delta S = 0$$.



<!-- ########################################### -->


<!-- ###################################################################### -->
### 5. Vary the vector potential
{: .no_toc }

Now we vary $$\mathbf{A}$$. This affects:

* $$\mathbf{E}$$ (through the time derivative)
* $$\mathbf{B}$$ (through the curl, remember $$\mathbf{B} = \nabla \times \mathbf{A}$$)
* The interaction term $$\mathbf{J} \cdot \mathbf{A}$$

Again, after a (long but systematic) calculation, we obtain:

$$
\nabla \times \mathbf{B} -
\frac{1}{c^2} \frac{\partial \mathbf{E}}{\partial t}
=
\mu_0 \mathbf{J}
$$


This is the Ampère–Maxwell law. Now we have two equations out of four.



<!-- ########################################### -->


<!-- ###################################################################### -->
### 6. The other two equations appear automatically
{: .no_toc }

This is one of the most beautiful parts. Remember how we defined:

$$
\mathbf{B} = \nabla \times \mathbf{A}
$$

Take the divergence:

$$
\nabla \cdot \mathbf{B} = \nabla \cdot (\nabla \times \mathbf{A})
$$

But a fundamental identity in vector calculus says:

$$
\nabla \cdot (\nabla \times \text{anything}) = 0
$$

So:

$$
\nabla \cdot \mathbf{B} = 0
$$


* This is Gauss’s law for magnetism.
* It is not derived, it is automatically true (because of how $$\mathbf{A}$$ was designed)



Now for the electric field:

$$
\mathbf{E} = -\nabla \phi - \frac{\partial \mathbf{A}}{\partial t}
$$

Take the curl:

$$
\nabla \times \mathbf{E}=
-\nabla \times (\nabla \phi)
-
\frac{\partial}{\partial t}(\nabla \times \mathbf{A})
$$

Again, an identity says:

$$
\nabla \times (\nabla \phi) = 0
$$

So we get:

$$
\nabla \times \mathbf{E}
=
-\frac{\partial \mathbf{B}}{\partial t}
$$

This is Faraday’s law.






<!-- ########################################### -->


<!-- ###################################################################### -->
### 7. The four Maxwell equations. Tadaa!
{: .no_toc }

<!-- We now have the full set: -->

**Gauss law**

$$
\nabla \cdot \mathbf{E} = \frac{\rho}{\epsilon_0}
$$

**Gauss law for magnetism**

$$
\nabla \cdot \mathbf{B} = 0
$$

**Faraday law**

$$
\nabla \times \mathbf{E} =
-\frac{\partial \mathbf{B}}{\partial t}
$$

**Ampère–Maxwell law**

$$
\nabla \times \mathbf{B} =
\mu_0 \mathbf{J} +
\frac{1}{c^2}\frac{\partial \mathbf{E}}{\partial t}
$$

All four equations come from:

* One choice of variables ($$\phi, \mathbf{A}$$)
* One Lagrangian
* One principle: $$ \delta S = 0 $$

Smoking!



<!-- ########################################### -->


<!-- ###################################################################### -->
### 8. Why this is conceptually powerful?
{: .no_toc }


The variational approach reveals deep structure.


<!-- ---------------------------------------------------------------------- -->
#### **1. Symmetry**
{: .no_toc }

The action is invariant under gauge transformations:

$$
A \rightarrow A + \nabla \chi
$$

$$
\phi \rightarrow \phi - \partial_t \chi
$$

This symmetry explains charge conservation.


<!-- ---------------------------------------------------------------------- -->
#### **2. Relativity**
{: .no_toc }

The electromagnetic action is naturally written in relativistic form.

That is why electromagnetism fits perfectly with special relativity.


<!-- ---------------------------------------------------------------------- -->
#### **3. Field theory structure**
{: .no_toc }

The same framework works for:

* Electromagnetism
* Quantum fields
* The Standard Model
* Gravity

So Maxwell theory is actually the first modern field theory.





<!-- ########################################### -->


<!-- ###################################################################### -->
### 9. A beautiful consequence: light
{: .no_toc }

If we remove charges ($$\rho=0$$, $$J=0$$) and combine Maxwell equations, we obtain

$$
\nabla^2 \mathbf{E} =
\frac{1}{c^2}
\frac{\partial^2 \mathbf{E}}{\partial t^2}
$$

This is the wave equation.

Meaning:

> *Electromagnetic fields propagate as waves.*

The wave speed is

$$
c = \frac{1}{\sqrt{\mu_0\epsilon_0}}
$$

Which turned out to be exactly the speed of light. This is how Maxwell predicted that light is an electromagnetic wave.






<!-- ########################################### -->


<!-- ###################################################################### -->
### 10. Summary
{: .no_toc }

Just like $$F=ma$$ comes from extremizing

$$
S=\int (T-V) \, dt
$$

Maxwell’s equations come from extremizing the electromagnetic field action

$$
S=\int L(E,B,\rho,J) \, d^3x \, dt
$$

Nature seems to follow a universal rule:

> *The laws of physics come from making an action stationary.*

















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
## All of this is quite reminiscent of Feynman integrals. No?

What we see with the principle of action is indeed very similar to the idea behind Feynman integrals in quantum mechanics. Let's try to establish the connection:


<!-- ###################################################################### -->
### 1. Classical vs quantum
{: .no_toc }

* Classical: the object follows a single path that makes the action $$S$$ stationary.
* Quantum: a particle explores all possible paths between two points, not just the one that minimizes the action. Each path contributes with a complex weight:

$$
\text{Amplitude} \sim e^{i S/\hbar}
$$

* $$S$$ = action for that path
* $$\hbar$$ = reduced Planck constant

The classical path emerges as the one for which contributions from neighboring paths add constructively, while "odd" paths cancel out by interference.


<!-- ###################################################################### -->
### 2. Intuition
{: .no_toc }

* Classically, $$\delta S = 0$$ selects the real/physical path.
* Quantum mechanically, all paths exist, but the classical path corresponds to the maximum of constructive interference, which explains why classical laws emerge at large scales.


<!-- ###################################################################### -->
### 3. So yes
{: .no_toc }

The action principle can be seen as the "classical limit" of the Feynman path integral.

* Both start from the same idea: an action associated with each path.
* The difference: classically one path is chosen; quantum mechanically all paths are summed over.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

Remember that highway, past midnight, everyone asleep? That stubborn question that wouldn't leave:

> *Why does physics use so many first- and second-order derivatives?*

We now have an answer. Several, actually.

Derivatives appear because nature evolves continuously, and the most natural way to describe continuous change is to ask: *what is happening right now, compared to an instant ago?* That question, asked at every point in space and time, is precisely what a derivative is. And because most physical systems have inertia (they remember their velocity) the laws governing them are naturally second-order.

But we went further than that. We discovered that the three great equations of classical physics (heat, waves, quantum mechanics) all share the same skeleton: a time derivative on the left, a Laplacian on the right. Not a coincidence. Locality, symmetry, and conservation laws are so constraining that they leave very little room for the mathematics to differ.

Then came the deeper shift. Differential equations describe physics locally, step by step, from one instant to the next. But there is another language entirely: instead of asking "what force acts here?" we ask "which path, among all possible paths, does nature actually take?" And the answer is: the one that makes the action stationary.

$$
S = \int_{t_1}^{t_2} L(x, \dot{x}, t)\, dt
$$

This is not just a computational trick. It is a different way of thinking about physical law. Nature does not push particles forward with forces. It selects trajectories globally, as if evaluating all possibilities at once and choosing the one that balances kinetic and potential energy in the most efficient way.

From that single principle, Newton's laws, Maxwell's equations, and the Schrödinger equation all fall out. Emmy Noether (watch the video below) then showed that the symmetries of the action are the deepest reason conservation laws exist: time invariance gives energy conservation, spatial invariance gives momentum conservation. The structure runs very deep.

And here is what I find genuinely striking: this same logic shows up far outside physics.

When a neural network learns, it minimizes a loss function over billions of possible parameter configurations. It searches for the path through parameter space that makes something stationary. When a reinforcement learning agent plans ahead, it does not just react locally to the next state; it evaluates entire sequences of decisions and selects the trajectory that maximizes a cumulative reward. The agent, in a very real sense, extremizes its own action.

Nature and intelligence turn out to share the same underlying move: among all possible paths, find the one that matters.

That is not a metaphor. It is the same mathematics.

The highway is still out there, mostly empty, the night still quiet. But the question has an answer now. And the answer, as it usually is in physics, turns out to be more beautiful than the question deserved.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliography


<!-- ###################################################################### -->
### US
{: .no_toc }

* ...

<figure style="max-width: 225px; margin: auto; text-align: center;">
<img
    src="./assets/img15.webp"
    alt="Cover of the book A Student's Guide to Maxwell's Equations by Daniel Fleisch, Cambridge, with a radio dish and two Maxwell equations."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>A Student's Guide to Maxwell's Equations, Daniel Fleisch</figcaption>
</figure>


<!-- ###################################################################### -->
### FR
{: .no_toc }

Your favorite browser should be able to translate if needed.

* [Forme intégrale et différentielle de la loi de Gauss]({%link docs/03_maths/013_gauss_forme_integrale_differentielle/gauss_forme_integrale_et_differentielle.md%}){:target="_blank"}
* [Chaînette]({%link docs/03_maths/000_chainette/000_chainette.md%}){:target="_blank"}
* [Équation Différentielle du 1er Ordre]({%link docs/03_maths/003_equations_differentielles_premier_ordre/003_equations_differentielles_premier_ordre.md%}){:target="_blank"}
* [Équation de Bernoulli]({%link docs/03_maths/004_equation_de_bernoulli/004_equation_de_bernoulli.md%}){:target="_blank"}
* [Dérivées et Différentielles]({%link docs/03_maths/005_derivee_differentielle/005_derivee_differentielle.md%}){:target="_blank"}
* [Équation d'onde]({%link docs/03_maths/006_equation_onde_1d/equation_onde_1d.md%}){:target="_blank"}
* [Distance la plus courte entre 2 points]({%link docs/03_maths/014_distance_entre_2_points/distance_la_plus_courte_entre_2_points.md%}){:target="_blank"}
* [Gradient Descent in 1, 2 or N dimensions]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent.md%}){:target="_blank"}
* [The Energy-Position equation](https://cleonis.nl/physics/phys256/energy_position_equation.php){:target="_blank"}. It is part of a set of 3 articles.


<figure style="max-width: 560px; margin: auto;">
  <div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
      src="https://www.youtube.com/embed/MIeYz6aMBbk"
      title="Le principe de Moindre Action - Passe-science #6"
      style="position: absolute; inset: 0; width: 100%; height: 100%;"
      allowfullscreen>
    </iframe>
  </div>
  <figcaption style="text-align: center;">
    A French video on the principle of least action, a good companion to this article.
  </figcaption>
</figure>

<figure style="max-width: 225px; margin: auto; text-align: center;">
<img
    src="./assets/img14.webp"
    alt="Cover of the French book Les principes variationnels en physique by Jean-Louis Basdevant, Vuibert, with a particle detector photo."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les principes variationnels en physique, Jean-Louis Basdevant (in French)</figcaption>
</figure>


<figure style="max-width: 225px; margin: auto; text-align: center;">
<img
    src="./assets/img11.webp"
    alt="Cover of the French edition of Richard Feynman's QED, Lumière et matière, une étrange histoire, showing a soap bubble reflecting trees."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Lumière et matière, Richard Feynman (French edition of QED)</figcaption>
</figure>



----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 03: Newton from the action]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_03.md%}) | [Back to episode 00: Why derivatives ↺]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics.md%}) |
