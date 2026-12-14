---
published: true
author: 40tude
lang: en-US
layout: default
title: "From Derivatives to Action: How Physics Describes Change - 03"
description: "Recovering F = ma from the principle of stationary action, then applying it to a mass-spring system and to a ball in free fall."
image: docs/03_maths/020_equa_diff_in_physics/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Maths"
# nav_order: 36
math: mathjax
date:               2026-03-20 08:03:00
last_modified_date: 2026-12-14 10:28:02
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Episode 03
{: .no_toc .fs-5 }


{: .note }
> This post is a series of **5 episodes**. A late-night question on a highway, why does physics speak in derivatives, leads all the way to the principle of stationary action, from Newton to Maxwell and Feynman.
>
> * [Episode 00]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics.md%}): why derivatives appear in physics, first and second order, local laws and the heat equation.
> * [Episode 01]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_01.md%}): why heat, waves and quantum mechanics share the Laplacian, then variational principles and the principle of stationary action.
> * [Episode 02]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_02.md%}): two high school examples of stationary action, where the word action comes from, and why $$L = T - V$$.
> * [Episode 03]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_03.md%}) **(you are here)**: Newton's second law recovered from the action, then the harmonic oscillator and a ball in free fall.
> * [Episode 04]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_04.md%}): Maxwell's equations from a variational principle, Feynman path integrals, conclusion and webliography.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* $$\delta S = 0$$ plus an integration by parts gives the Euler-Lagrange equation
* With $$L = \frac12 m\dot x^2 - V(x)$$, it gives $$m\ddot x = -\frac{dV}{dx}$$, that is $$F = m\ddot x$$
* Same recipe on a spring: $$m \ddot{x} + k x = 0$$, the harmonic oscillator
* Same recipe on a falling ball: $$\ddot{h} = -g$$ and $$h(t) = h_0 - \frac{1}{2} g t^2$$



<figure style="max-width: 450px; margin: auto; text-align: center;">
<img
    src="./assets/img01.webp"
    alt="An astronaut on a rocky alien ridge looks at many glowing paths winding through a canyon toward a lit doorway, one of them brighter than the others."
    style="max-width: 100%; height: auto;"
/>
<figcaption>Different paths to get back to base, but only one is the most efficient.</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}

- TOC
{:toc}




In the [previous episode]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_02.md%}), we computed the action of a free particle and of a particle in gravity, and saw why the Lagrangian is $$L = T - V$$. In this episode, we go one step further and recover $$F = ma$$ in general, then apply the same procedure to a mass-spring system and to a falling ball.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Show me how, using the principle of stationary action (least action), we can recover $$F=ma$$?

I'm always amazed to see that Newton’s law can be derived from a variational principle. I really like this example. Again, I'll go carefully and start from the basics so every step makes sense.

As we said, the key idea comes from the Pierre-Louis Maupertuis principle, later generalized by William Rowan Hamilton and Joseph-Louis Lagrange. The principle says:

> *The trajectory of a physical system is the one that makes the action stationary.*



<!-- ########################################### -->


<!-- ###################################################################### -->
### 1. Define the action
{: .no_toc }

We introduce a quantity called the action:

$$
S = \int_{t_1}^{t_2} L(x,\dot x,t) \, dt
$$

where:

* $$x(t)$$ = position
* $$\dot x = dx/dt$$ = velocity
* $$L$$ = Lagrangian

For a particle in a potential $$V(x)$$:

$$
L = T - V
$$

where:

* $$T = \frac{1}{2} m \dot{x}^2$$ (kinetic energy)
* $$V(x)$$ (potential energy)

So:

$$
L(x,\dot x) = \frac12 m\dot x^2 - V(x)
$$



<!-- ########################################### -->


<!-- ###################################################################### -->
### 2. The principle of stationary action
{: .no_toc }

Nature selects the path $$x(t)$$ such that the action is stationary. So we want:

$$
\delta S = 0
$$

Which means that small variations of the trajectory do not change the action at first order.

We therefore consider a slightly modified path:

$$
x(t) + \epsilon \eta(t)
$$

where:

* $$\epsilon$$ is a small number
* $$\eta(t)$$ is an arbitrary function
* $$\eta(t_1)=\eta(t_2)=0$$. The endpoints are fixed.





<!-- ########################################### -->


<!-- ###################################################################### -->
### 3. Compute how the action changes
{: .no_toc }

The action becomes

$$
S(\epsilon) = \int_{t_1}^{t_2}L(x+\epsilon\eta,\dot x+\epsilon\dot\eta,t) \, dt$$

Now differentiate with respect to $$\epsilon$$:

$$
\frac{dS}{d\epsilon} = \int\left(\frac{\partial L}{\partial x}\eta+\frac{\partial L}{\partial \dot x}\dot\eta\right) \, dt$$

Then we impose:

$$
\frac{dS}{d\epsilon}=0
$$



<!-- ########################################### -->


<!-- ###################################################################### -->
### 4. Remove the derivative on $$\dot{\eta}$$
{: .no_toc }

We integrate by parts:

$$
\int \frac{\partial L}{\partial \dot x}\dot\eta \, dt = \left[\frac{\partial L}{\partial \dot x}\eta \right]_{t_1}^{t_2} - \int\frac{d}{dt}\left(\frac{\partial L}{\partial \dot x} \right)\eta \, dt
$$

The boundary term vanishes because:

$$
\eta(t_1)=\eta(t_2)=0
$$

So the variation becomes

$$
\delta S = \int \left(\frac{\partial L}{\partial x} - \frac{d}{dt} \frac{\partial L} {\partial \dot x} \right) \eta(t) \, dt
$$




<!-- ########################################### -->


<!-- ###################################################################### -->
### 5. Euler–Lagrange equation
{: .no_toc }

Because $$\eta(t)$$ is arbitrary, the only way the integral can always vanish is if:

$$
\frac{d}{dt} \frac{\partial L}{\partial \dot x} - \frac{\partial L}{\partial x} = 0
$$

This is the Euler–Lagrange equation.

<!-- This equation is the core of Lagrangian mechanics. -->



<!-- ########################################### -->


<!-- ###################################################################### -->
### 6. Insert the Lagrangian
{: .no_toc }

Recall:

$$
L = \frac12 m\dot x^2 - V(x)
$$


<!-- ---------------------------------------------------------------------- -->
#### **First term**
{: .no_toc }

$$
\frac{\partial L}{\partial \dot x} = m\dot x
$$

So

$$
\frac{d}{dt}(m\dot x) = m\ddot x
$$


<!-- ---------------------------------------------------------------------- -->
#### **Second term**
{: .no_toc }

$$
\frac{\partial L}{\partial x} = -\frac{dV}{dx}
$$





<!-- ########################################### -->


<!-- ###################################################################### -->
### 7. The resulting equation
{: .no_toc }

Insert into Euler–Lagrange:

$$
m\ddot x - (-\frac{dV}{dx}) = 0
$$

which gives

$$
m\ddot x = -\frac{dV}{dx}
$$

But the force in a potential is

$$
F = -\frac{dV}{dx}
$$

Final result. Tadaa!:

$$
F = m\ddot x
$$

Which is exactly Newton’s second law.



<!-- ########################################### -->


<!-- ###################################################################### -->
### 8. Why this is profound
{: .no_toc }

This derivation shows that Newton’s laws are not fundamental, they are consequences of a deeper principle which is that physical systems extremize the action.

This framework generalizes to almost all physics:
* Classical mechanics
* Optics
* Quantum mechanics
* Quantum field theory
* General relativity





<!-- ########################################### -->


<!-- ###################################################################### -->
### 9. Intuition for why the action works
{: .no_toc }

The action accumulates the difference $$ T - V $$ over time and space.

The system "chooses" the trajectory that balances:

* Kinetic energy
* Potential energy

So that small deviations do not reduce the action.

In some sense, the system "finds" the most economical path in spacetime.



<!-- ########################################### -->


<!-- ###################################################################### -->
### 10. Summary
{: .no_toc }

1. Define the action

$$
S=\int L\,dt
$$

2. Use the Lagrangian

$$
L = T - V
$$

3. Require stationary action

$$
\delta S =0
$$

4. Obtain Euler–Lagrange equation

$$
\frac{d}{dt}\frac{\partial L}{\partial \dot x} - \frac{\partial L}{\partial x} = 0
$$

5. Substitute $$L$$

This gives

$$
F = m\ddot x
$$

























<!-- <figure style="max-width: 450px; margin: auto; text-align: center;">
<img
    src="./assets/img01.webp"
    alt="An astronaut on a rocky alien ridge looks at many glowing paths winding through a canyon toward a lit doorway, one of them brighter than the others."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Different paths to get back to base, but only one is the most efficient.</figcaption>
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
## Application to a mass-spring system (harmonic oscillator)

This time, no gravity. Instead, a mass attached to a spring. The result will be very different from the previous examples: rather than a constant acceleration, we will find oscillatory motion.


<!-- ###################################################################### -->
### 1. Define the energies
{: .no_toc }

Consider a mass $$m$$ on a frictionless surface, attached to a spring of stiffness $$k$$. Let $$x(t)$$ be the displacement from the rest position.

* Kinetic energy: $$T = \frac{1}{2} m \dot{x}^2$$
* Potential energy stored in the spring (Hooke's law): $$V = \frac{1}{2} k x^2$$

The Lagrangian is:

$$
L = T - V = \frac{1}{2} m \dot{x}^2 - \frac{1}{2} k x^2
$$


<!-- ###################################################################### -->
### 2. Write the action
{: .no_toc }

$$
S = \int_{t_1}^{t_2} \left( \frac{1}{2} m \dot{x}^2 - \frac{1}{2} k x^2 \right) dt
$$


<!-- ###################################################################### -->
### 3. Vary the path
{: .no_toc }

Same procedure as before. We replace:

$$
x(t) \rightarrow x(t) + \varepsilon \eta(t), \quad \eta(t_1) = \eta(t_2) = 0
$$

Then:

$$
\dot{x} \rightarrow \dot{x} + \varepsilon \dot{\eta}
$$


<!-- ###################################################################### -->
### 4. Expand and keep first-order terms
{: .no_toc }

$$
S(\varepsilon) = \int \left[ \frac{1}{2} m (\dot{x} + \varepsilon\dot{\eta})^2 - \frac{1}{2} k (x + \varepsilon\eta)^2 \right] dt
$$

Expanding and dropping the $$\varepsilon^2$$ terms:

$$
S(\varepsilon) \approx S(0) + \varepsilon \int \left( m \dot{x}\dot{\eta} - k x \eta \right) dt
$$

So:

$$
\delta S = \varepsilon \int \left( m \dot{x}\dot{\eta} - k x \eta \right) dt
$$


<!-- ###################################################################### -->
### 5. Integration by parts
{: .no_toc }

We transform the first term using integration by parts (boundary terms vanish since $$\eta(t_1) = \eta(t_2) = 0$$):

$$
\int m \dot{x}\dot{\eta} \, dt = - \int m \ddot{x} \eta \, dt
$$

So:

$$
\delta S = \varepsilon \int \left( -m \ddot{x} - k x \right) \eta \, dt
$$


<!-- ###################################################################### -->
### 6. Equation of motion: Tadaa!
{: .no_toc }

For $$\delta S = 0$$ for any $$\eta$$, we need:

$$
m \ddot{x} + k x = 0
$$

or equivalently:

$$
\ddot{x} = -\frac{k}{m} x
$$

This is the equation of the harmonic oscillator. The solution is:

$$
x(t) = A \cos(\omega t + \varphi), \quad \omega = \sqrt{\frac{k}{m}}
$$

The mass oscillates back and forth with angular frequency $$\omega$$. No constant acceleration here -- a completely different physical behavior from free fall, yet obtained with exactly the same variational procedure.


<!-- ---------------------------------------------------------------------- -->
#### **Side Note with Python**
{: .no_toc }

The following script plots the position, kinetic energy, and potential energy of the harmonic oscillator over time. Notice how $$T$$ and $$V$$ constantly exchange energy while the total $$E = T + V$$ remains perfectly constant.

Copy the code below into a [Jupyter Notebook](https://jupyter.org/try-jupyter/lab/){:target="_blank"}.

```python
import numpy as np
import matplotlib.pyplot as plt

# Harmonic oscillator: x(t) = A cos(omega t)
m = 1.0
k = 4.0
A = 1.0

omega = np.sqrt(k / m)
t = np.linspace(0, 3 * np.pi / omega, 500)

x = A * np.cos(omega * t)
v = -A * omega * np.sin(omega * t)
T = 0.5 * m * v**2
V = 0.5 * k * x**2
E = T + V

plt.figure(figsize=(9, 5))
plt.plot(t, x, label="x(t)  position")
plt.plot(t, T, label="T(t)  kinetic energy", linestyle="--")
plt.plot(t, V, label="V(t)  potential energy", linestyle="--")
plt.plot(t, E, label="E = T + V  total energy", linewidth=2, color="black")

plt.axhline(0, color="k", linewidth=0.5)
plt.title("Harmonic oscillator: energy exchange")
plt.xlabel("time t")
plt.ylabel("value")
plt.legend()
plt.tight_layout()
plt.show()
```

You should see

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img
    src="./assets/img19.webp"
    alt="Plot of a harmonic oscillator: position x(t) as a cosine, kinetic and potential energies trading places as dashed curves, total energy as a flat black line."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Harmonic oscillator: kinetic and potential energy exchange while total energy stays constant</figcaption>
</figure>

* When the mass passes through the equilibrium position ($$x = 0$$), speed is maximum: all energy is kinetic
* At the turning points ($$x = \pm A$$), speed is zero: all energy is potential
* The black line $$E = T + V$$ is perfectly flat, total energy is conserved


<figure style="max-width: 600px; margin: auto; text-align: center;">
<img
    src="./assets/img17.webp"
    alt="The space observatory now holds a coiled spring apparatus, with panels showing kinetic and potential energy, a sine wave, L = T - V and m x'' + k x = 0."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Studying a mass-spring system with the principle of least action</figcaption>
</figure>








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
## Can we explain why a ball falls vertically while accelerating?


<!-- Ok... So using the action principle let's work through the reasoning step by step for a ball falling vertically under gravity. We will keep things simple and clear. -->


<!-- ###################################################################### -->
### 1. Define the variables
{: .no_toc }

Let:

* $$h(t)$$ = height of the ball at time $$t$$
* $$v(t) = \dot{h}(t) = \frac{dh}{dt}$$ = velocity
* $$m$$ = mass of the ball (it cancels out in the end)
* $$g$$ = gravitational acceleration

Kinetic energy:

$$
T = \frac{1}{2} m \dot{h}^2
$$

Potential energy:
$$
V = m g h
$$

The Lagrangian:
$$
L = T - V = \frac{1}{2} m \dot{h}^2 - m g h
$$


<!-- ###################################################################### -->
### 2. Derive the Euler-Lagrange equation
{: .no_toc }

Let us take the time to explain where the Euler-Lagrange equation comes from.


<!-- ---------------------------------------------------------------------- -->
#### **1. Starting idea**
{: .no_toc }

We have the action principle:

$$
S[h(t)] = \int_{t_1}^{t_2} L(h, \dot{h}) \, dt
$$

The ball "chooses" the path $$h(t)$$ that makes $$S$$ stationary with respect to small variations of the path.

We therefore consider a slightly modified path:

$$
h(t) \to h(t) + \epsilon \eta(t)
$$

* $$\eta(t)$$ is a small arbitrary function that vanishes at the endpoints $$t_1$$ and $$t_2$$ (we do not change the start and end points).
* $$\epsilon$$ is a small number measuring the size of the variation.

The action principle requires:

$$
\frac{d}{d\epsilon} S[h(t) + \epsilon \eta(t)] \Big|_{\epsilon=0} = 0
$$

That is, the derivative of the action with respect to this small variation is zero.


<!-- ---------------------------------------------------------------------- -->
#### **2. Expand**
{: .no_toc }

Substitute $$L$$:

$$
S[h+\epsilon \eta] = \int_{t_1}^{t_2} L(h + \epsilon \eta, \dot{h} + \epsilon \dot{\eta}) \, dt
$$

Differentiate with respect to $$\epsilon$$ and evaluate at $$\epsilon = 0$$:

$$
\delta S = \int_{t_1}^{t_2} \left( \frac{\partial L}{\partial h} \eta + \frac{\partial L}{\partial \dot{h}} \dot{\eta} \right) dt = 0
$$


<!-- ---------------------------------------------------------------------- -->
#### **3. Integration by parts**
{: .no_toc }

We want to eliminate $$\dot{\eta}$$ and keep only $$\eta$$. We integrate the second term by parts:

$$
\int_{t_1}^{t_2} \frac{\partial L}{\partial \dot{h}} \dot{\eta} \, dt = \left[ \frac{\partial L}{\partial \dot{h}} \eta \right]_{t_1}^{t_2} - \int_{t_1}^{t_2} \frac{d}{dt} \left( \frac{\partial L}{\partial \dot{h}} \right) \eta \, dt
$$

Since $$\eta(t_1) = \eta(t_2) = 0$$, the boundary term vanishes. What remains is:

$$
\delta S = \int_{t_1}^{t_2} \left( \frac{\partial L}{\partial h} - \frac{d}{dt} \frac{\partial L}{\partial \dot{h}} \right) \eta \, dt = 0
$$


<!-- ---------------------------------------------------------------------- -->
#### **4. Arbitrariness of $$\eta$$**
{: .no_toc }

This integral must vanish for every arbitrary function $$\eta(t)$$. The only way this is always true is if the coefficient of $$\eta$$ is zero:

$$
\frac{d}{dt} \frac{\partial L}{\partial \dot{h}} - \frac{\partial L}{\partial h} = 0
$$

This is the Euler-Lagrange equation.



In summary:

1. Perturb the path with a small variation.
2. Require the variation of the action to be zero.
3. Integration by parts yields a condition on $$h(t)$$: the Euler-Lagrange equation.


<!-- ###################################################################### -->
### 3. Write the Euler-Lagrange equation
{: .no_toc }


The action principle says:
$$
\delta S = \delta \int_{t_1}^{t_2} L(h, \dot{h}) \, dt = 0
$$

The Euler-Lagrange equation we just derived says:
$$
\frac{d}{dt} \frac{\partial L}{\partial \dot{h}} - \frac{\partial L}{\partial h} = 0
$$

Let us compute the partial derivatives:

1. $$\frac{\partial L}{\partial \dot{h}} = m \dot{h}$$
2. $$\frac{d}{dt} \frac{\partial L}{\partial \dot{h}} = m \ddot{h}$$
3. $$\frac{\partial L}{\partial h} = - m g$$

The equation therefore becomes:
$$
m \ddot{h} - (- m g) = 0 \quad \Rightarrow \quad m \ddot{h} + m g = 0 \quad \Rightarrow \quad \ddot{h} = - g
$$

Exactly the vertical acceleration under gravity.


<!-- ###################################################################### -->
### 4. Integrate to find the trajectory
{: .no_toc }

Integrating twice gives the height:

$$
\dot{h}(t) = \dot{h}_0 - g t
$$

$$
h(t) = h_0 + \dot{h}_0 t - \frac{1}{2} g t^2
$$

* $$h_0$$ = initial height
* $$\dot{h}_0$$ = initial velocity (often 0 if the ball is dropped)

For a ball released from rest:
$$
\dot{h}_0 = 0 \quad \Rightarrow \quad h(t) = h_0 - \frac{1}{2} g t^2
$$

This is exactly the uniformly accelerated free fall we already know.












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

In [Episode 04]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_04.md%}), we leave particles for fields: Maxwell's four equations from a single variational principle, a detour through Feynman's path integrals, and the conclusion of the series.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 02: First stationary action examples]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_02.md%}) | [Episode 04: Maxwell, Feynman, conclusion →]({%link docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics_04.md%}) |
