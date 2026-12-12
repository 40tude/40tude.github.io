---
published: true
author: 40tude
lang: fr
layout: default
title: "Équations de Bernoulli"
description: "Équations de Bernoulli : le changement de variable qui les ramène à une équation linéaire du 1er ordre, un exemple, puis le modèle de Verhulst."
image: docs/03_maths/004_equation_de_bernoulli/assets/reseaux.webp
twitter:
  card: summary_large_image
parent: "Maths"
#nav_order: 2
math: mathjax
date: 2012-06-17 17:37:16
last_modified_date: 2026-12-12 19:12:36
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Une équation de Bernoulli s'écrit $$y^{\prime} + p(x)y = q(x)y^{n}$$ : une équation du premier ordre "classique" avec un $$y^n$$ en trop à droite.
* On divise tout par $$y^n$$.
* On pose $$u = y^{1-n}$$ et l'équation devient linéaire en $$u$$ : $$u^{\prime} + (1-n) p(x) u = (1-n) q(x)$$.
* On la résout avec la méthode en 4 points (facteur d'intégration), puis on revient à $$y$$.
* Application : le modèle de Verhulst, qui décrit une population qui croît puis plafonne, est une équation de Bernoulli avec $$n = 2$$.
* Bonus : un script Python trace le réseau de courbes et vérifie la solution exacte avec la méthode d'Euler.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Introduction

Les équations de Bernoulli sont des équations différentielles du premier ordre un peu particulières. Dans un [précédent article]({% link docs/03_maths/003_equations_differentielles_premier_ordre/003_equations_differentielles_premier_ordre.md %}){:target="_blank"} on a vu que les équations différentielles du premier ordre pouvaient s'écrire sous la forme :

$$y ^{\prime} + p(x)y = q(x)$$

Avec les mêmes notations, les équations de Bernoulli vont s'écrire :

$$y ^{\prime} + p(x)y = q(x)y^{n}$$

Pour $$n = 0$$ ou $$n = 1$$, c'est déjà une équation linéaire et il n'y a rien de nouveau. Les choses deviennent intéressantes pour les autres valeurs de $$n$$. Et ce n'est pas qu'un cas d'école : le modèle de Verhulst, qui décrit la croissance d'une population quand les ressources sont limitées, en est une. On le résoudra à la fin de l'article.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Principe de résolution

Le décor étant planté, on va tout faire pour se ramener à une équation différentielle du premier ordre "classique". On le voit bien, on n'a pas 36 solutions, faut au moins qu'on commence par diviser à droite et à gauche par $$y^n$$. Ensuite arrivera ce qui arrivera et on verra bien... Allez on y va :

$$y^{\prime} + p(x)y = q(x)y^{n}$$

$$\frac {y ^{\prime}}{y^{n}} + \frac {p(x)y}{y^{n}} = q(x)$$

$$\frac {y ^{\prime}}{y^{n}} + \frac {p(x)}{y^{n-1}} = q(x)$$

Halte au feu ! On lève la tête et on réfléchit. Ayé, vous avez vu ? On y est presque... Oui, bravo ! En effet, l'équation ci-dessus ressemble presque à ce que l'on veut. On a juste un petit problème de notation. Allez, on va faire un essai et on pose :

$$u = \frac {1}{y^{n-1}}$$

Vu que dans la suite on va avoir besoin de remplacer y', différencions l'expression ci-dessus

$$u = \frac {1}{y^{n-1}}$$

$$u = y^{1-n}$$

$$\mathrm{d}u = (1-n)y^{-n}\mathrm{d}y$$

$$\mathrm{d}y = \frac {y^n}{(1-n)} \mathrm{d}u$$

En utilisant : $$u^{\prime} = \frac {\mathrm{d}u}{\mathrm{d}x}$$

On réécrit notre équation

$$\frac {y ^{\prime}} {y^{n}} + \frac {p(x)} {y^{n-1}} = q(x)$$

$$\frac {\mathrm{d}y} {\mathrm{d}x} \frac {1}{y^n} + \frac {p(x)} {y^{n-1}} = q(x)$$

$$\frac {y^n}{(1-n)} \mathrm{d}u \frac {1} {\mathrm{d}x} \frac {1}{y^n} + \frac {p(x)} {y^{n-1}} = q(x)$$

$$\frac {\mathrm{d}u} {\mathrm{d}x} \frac {1}{(1-n)} + u \cdot p(x) = q(x)$$

$$\frac {u ^{\prime}} {(1-n)} + u \cdot p(x) = q(x)$$

$${u ^{\prime}} + (1-n) \cdot u \cdot p(x) = (1-n) \cdot q(x)$$

Bon, ben voilà, on s'est ramené à une équation du premier ordre sous sa forme linéaire standard. On est maintenant en terre connue. On peut appliquer la [méthode en 4 points]({% link docs/03_maths/003_equations_differentielles_premier_ordre/003_equations_differentielles_premier_ordre.md %}#la-méthode-en-4-points){:target="_blank"} dont on a déjà discuté. Faudra juste penser à ne pas oublier le changement de variable qu'on a fait en cours de route.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Exemple

On souhaite résoudre l'équation suivante : $$y ^{\prime} + \frac{y}{x} = y^{3}$$

On divise à gauche et à droite par $$y^3$$

$$\frac {y ^{\prime}} {y^{3}} + \frac {1}{y^2} \frac{1}{x}  = 1$$

On pose

$$u = \frac {1}{y^2}$$

$$u = y^{-2}$$

On différencie et on détermine $$\mathrm{d}y$$

$$\mathrm{d}u = -2y^{-3}\mathrm{d}y$$

$$\mathrm{d}y = \frac {y^3 \mathrm{d}u} {-2}$$

On réécrit l'équation

$$\frac {y^{\prime}} {y^{3}} + \frac {1}{y^2} \frac{1}{x}  = 1$$

$$\frac {\mathrm{d}y}{\mathrm{d}x y^3} + \frac {1}{y^2} \frac {1}{x}  = 1$$

$$\frac {\mathrm{d}u y^3}{-2 \mathrm{d}x y^3} + u \frac{1}{x}  = 1$$

$$\frac {\mathrm{d}u}{-2\mathrm{d}x} + u \frac{1}{x}  = 1$$

Au final on se retrouve avec une équation sous la forme standard linéaire qui est l'étape 1 de la méthode en 4 points

$$\frac {\mathrm{d}u}{\mathrm{d}x} - \frac {2}{x} u  = -2$$

Calcul du facteur d'intégration en intégrant le coefficient de u

Le coefficient de u c'est $$ - \frac {2}{x} $$

On cherche donc à intégrer $$ \int{}{}{- \frac {2}{x} \mathrm{d}x}$$

$${-2} \int{}{} \frac {1}{x} \mathrm{d}x$$

$$-2 \ln(x)$$

Le facteur d'intégration est donc $$e^{-2 \ln(x)}=(e^{\ln(x)})^{-2}=x^{-2}$$

On multiplie par le facteur d'intégration l'équation initiale

$$\frac {\mathrm{d}u}{\mathrm{d}x} - \frac {2}{x} u  = -2$$

$$\frac {\mathrm{d}u}{\mathrm{d}x} x^{-2} - \frac {2}{x} u x^{-2} = -2 x^{-2}$$

$$\frac {\mathrm{d}u}{\mathrm{d}x} \frac{1}{x^2} - \frac {2}{x^{3}} u = \frac {-2}{ x^2}$$

On vérifie bien que

$$(u \frac{1}{x^2})^{\prime} = \frac {\mathrm{d}u}{\mathrm{d}x} \frac{1}{x^{2}} - \frac {2}{x^3}u$$

On a donc

$$(u \frac{1}{x^2})^{\prime} = \frac {-2}{ x^2}$$

On intègre l'équation précédente

$$u \frac {1}{x^2}= \int{}{} \frac {-2}{ x^2}\mathrm{d}x + K$$

$$u \frac {1}{x^2} = 2 \int{}{} \frac{-1}{x^2}\mathrm{d}x + K$$

$$u \frac {1}{x^2} = {2} \frac{1}{ x} + K$$

$$ u= 2x + Kx^2$$

N'oublions pas le changement de variable que nous avions effectué un peu plus haut

$$u = \frac {1}{y^2}$$

$$y^2 = \frac {1}{u}$$

$$y^2 = \frac {1}{2x + Kx^2}$$

$$y = \frac {1}{\sqrt{2x + Kx^2}}$$




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Exemple d'application pratique

Pour être clair, j'ai pas mal cherché sur le web et dans divers bouquins mais je n'ai pas réussi à trouver un truc bien cool où par exemple une des forces appliquées à un mobile en mouvement à la vitesse v serait du style :

$$F = \lambda_1v + \lambda_2v^{2}$$

Quoi qu'il en soit, lorsqu'on étudie les modèles d'évolution de populations, le [modèle de Verhulst](https://fr.wikipedia.org/wiki/Mod%C3%A8le_de_Verhulst){:target="_blank"} va nous permettre de mettre en application ce que l'on vient d'apprendre. Dans ce modèle, une variable suit le modèle suivant :

$$\frac {\mathrm{d}P}{\mathrm{d}t}  = rP(1 - \frac{P}{K})$$

Dans l'équation ci-dessus r est le taux de croissance maximum et K est la capacité limite. Oublions le "P" et utilisons le "y" de manière "classique". Il vient :

$$\frac {\mathrm{d}y}{\mathrm{d}t}= r y (1- \frac{y}{K})$$

$$\frac {\mathrm{d}y}{\mathrm{d}t}= ry - \frac{r}{K} y^{2}$$

$$\frac {\mathrm{d}y}{\mathrm{d}t} - ry = - \frac{r}{K} y^{2} $$

Maintenant on divise par $$y^2$$

$$\frac {\mathrm{d}y}{\mathrm{d}t} \frac{1}{y^2} - \frac {r}{y} = -\frac {r}{K}$$

On pose $$u = \frac {1}{y}$$

On a donc $$\mathrm{d}u = \frac {-1}{y^2} \mathrm{d}y$$

Soit $$\mathrm{d}y = -\mathrm{d}u \cdot y^{2}$$

Avec le changement de variable, l'équation devient

$$-y^2 \frac {\mathrm{d}u}{\mathrm{d}t} \frac{1}{y^2} - ru = - \frac {r}{K}$$

$$-\frac{\mathrm{d}u}{\mathrm{d}t} - ru = -\frac {r}{K}$$

$$\frac{\mathrm{d}u}{\mathrm{d}t} + ru = \frac {r}{K}$$

On résout cette équation avec la méthode en quatre points (facteur d'intégration)

L'équation est déjà écrite sous sa forme standard linéaire. On intègre le facteur de u pour trouver le facteur d'intégration. On doit donc calculer

$$\int{}{}{r \mathrm{d}t} = rt$$

Le facteur d'intégration est donc $$e^{rt}$$

On multiplie l'équation par le facteur d'intégration

$$\frac{\mathrm{d}u}{\mathrm{d}t} + ru = \frac {r}{K}$$

$$\frac{\mathrm{d}u}{\mathrm{d}t} e^{rt} + rue^{rt} = \frac {r}{K}e^{rt}$$

On reconnait $$(ue^{rt})^{\prime} = \frac {r}{K}e^{rt}$$

On intègre

$$\int{}{}{(ue^{rt})^{\prime} \mathrm{d}t} = \int{}{}{\frac {r}{K}e^{rt} \mathrm{d}t} + C$$

$$ue^{rt} = \frac {r}{K} \frac {1}{r} e^{rt} + C$$

$$ue^{rt} = \frac {1}{K} e^{rt} + C$$

$$u = \frac {1}{K} + Ce^{-rt}$$

On a presque terminé. Faut juste qu'on n'oublie pas le changement de variable qu'on a effectué : $$u = \frac {1}{y}$$

L'équation devient donc

$$\frac {1}{y} = \frac {1}{K} + Ce^{-rt}$$

$$y = \frac {1}{( \frac{1}{K} + Ce^{-rt})}$$

$$y = \frac {K}{(1 + C_1e^{-rt})}$$

À t=0 on a $$y=y_0$$. On peut donc déterminer $$C_1$$

$$y_0 = \frac {K}{(1 + C_1)}$$

$$(1 + C_1) = \frac {K}{y_0}$$

$$C_1 = \frac {K}{y_0} -1$$

Au final y(t) vaut :

$$y = \frac {K}{(1 + (\frac{K}{y_0} -1)e^{-rt})}$$

<!-- ###################################################################### -->
### Application numérique
{: .no_toc }

Si on s'amuse à poser K=4, r=1.5 et à faire varier $$y_0$$ de 0.5 à 5.5 voilà le réseau de courbes obtenu sous Excel

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/reseaux.webp"
    alt="Réseau de courbes Excel pour K = 4 et r = 1,5 : partant de y0 entre 0,5 et 5,5, toutes convergent vers 4 avant t = 6"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Quel que soit le point de départ, la population converge vers la capacité limite K = 4</figcaption>
</figure>

Excel fait le job, mais on peut sans doute faire un truc plus sympa en Python. Tant qu'à faire, profitons-en pour :
* tracer le même réseau de courbes, avec une couleur qui dépend de $$y_0$$,
* marquer le point d'inflexion de la courbe la plus basse,
* vérifier notre solution exacte avec la méthode d'Euler, celle qu'on voit en terminale.

<!-- ###################################################################### -->
### Le code
{: .no_toc }

```python
"""Verhulst (logistic) model: exact solution vs Euler method.

Run with: uv run --with numpy --with matplotlib verhulst.py
"""

import matplotlib.pyplot as plt
import numpy as np

# Model parameters (same values as the Excel chart)
K = 4.0  # carrying capacity
r = 1.5  # maximum growth rate


def y_exact(t, y0):
    """Exact solution found in the article with the Bernoulli substitution."""
    return K / (1 + (K / y0 - 1) * np.exp(-r * t))


def y_euler(y0, t_max, dt):
    """Euler method: step by step, y(t + dt) ~ y(t) + dt * y'(t)."""
    n_steps = int(t_max / dt)
    t = np.linspace(0, n_steps * dt, n_steps + 1)
    y = np.empty_like(t)
    y[0] = y0
    for i in range(n_steps):
        slope = r * y[i] * (1 - y[i] / K)  # y' given by the differential equation
        y[i + 1] = y[i] + dt * slope
    return t, y


# 200 time values between 0 and 6: smooth curves
t = np.linspace(0, 6, 200)

# One curve per initial value y0, from 0.5 to 5.5 (step 0.5)
initial_values = np.arange(0.5, 6.0, 0.5)

# A colormap turns each y0 into a color: low y0 -> blue, high y0 -> yellow
colors = plt.cm.viridis(np.linspace(0, 1, len(initial_values)))

fig, ax = plt.subplots(figsize=(9, 5.5))

for y0, color in zip(initial_values, colors):
    ax.plot(t, y_exact(t, y0), color=color, linewidth=2, label=f"$y_0 = {y0:g}$")

# Horizontal asymptote y = K, where every curve ends
ax.axhline(K, color="gray", linestyle="--", linewidth=1)
ax.text(6.05, K, "K", va="center", color="gray")

# Inflection point for y0 = 0.5: y = K/2, reached at t = ln(K/y0 - 1) / r
t_inflection = np.log(K / 0.5 - 1) / r
ax.plot(t_inflection, K / 2, "o", color="crimson", zorder=3)
ax.annotate(
    "inflection point (y = K/2)",
    xy=(t_inflection, K / 2),
    xytext=(t_inflection + 0.4, K / 2 - 1.0),
    arrowprops={"arrowstyle": "->", "color": "crimson"},
    color="crimson",
)

# Check: Euler method with a coarse step, on top of the exact curve for y0 = 0.5
t_e, y_e = y_euler(0.5, t_max=6, dt=0.25)
ax.plot(t_e, y_e, "x", color="black", markersize=6, label="Euler, dt = 0.25")

ax.set_xlabel("t")
ax.set_ylabel("y(t)")
ax.set_title(f"Verhulst model, K = {K:g}, r = {r:g}")
ax.set_xlim(0, 6)
ax.set_ylim(0, 6)
ax.grid(alpha=0.3)
ax.legend(loc="center left", bbox_to_anchor=(1.04, 0.5), fontsize=9)

fig.tight_layout()
fig.savefig("verhulst.png", dpi=150)
```

Pour le lancer, si [uv](https://docs.astral.sh/uv/){:target="_blank"} est installé, il suffit de taper dans un terminal :

```powershell
uv run --with numpy --with matplotlib verhulst.py
```

uv télécharge `numpy` et `matplotlib` dans un environnement temporaire, exécute le script, et l'image `verhulst.png` apparaît dans le répertoire courant. Pas besoin d'installer quoi que ce soit "en dur" sur la machine.

<!-- ###################################################################### -->
### Quelques explications
{: .no_toc }

**Des calculs sur des tableaux entiers.** `np.linspace(0, 6, 200)` fabrique un tableau de 200 valeurs de $$t$$ régulièrement espacées entre 0 et 6. Ensuite, dans `y_exact(t, y0)`, on écrit la formule une seule fois, exactement comme sur le papier, et `numpy` l'applique aux 200 valeurs d'un coup. Pas de boucle `for` à écrire : c'est plus court, plus lisible et beaucoup plus rapide. C'est la raison pour laquelle on utilise `np.exp` et pas `math.exp`, qui ne sait traiter qu'un nombre à la fois.

**Une couleur par courbe.** Une *colormap* (ici `viridis`) est une palette continue qui va du violet au jaune. `np.linspace(0, 1, len(initial_values))` donne autant de positions dans cette palette qu'on a de courbes. Ensuite, `zip` parcourt en même temps les valeurs de $$y_0$$ et leurs couleurs : au premier tour on a le premier $$y_0$$ et la première couleur, au second tour le second $$y_0$$ et la seconde couleur, etc. Résultat : on lit d'un coup d'œil quelle courbe part d'où.

**Le point d'inflexion.** L'équation nous donne directement la pente : $$y^{\prime} = r y (1 - \frac{y}{K})$$. Vue comme une fonction de $$y$$, c'est une parabole tournée vers le bas qui s'annule en $$0$$ et en $$K$$. Elle est donc maximale au milieu, en $$y = \frac{K}{2}$$. Autrement dit, c'est quand la population atteint la moitié de la capacité limite qu'elle croît le plus vite. Avant, la courbe accélère (elle est convexe), après elle freine (elle est concave) : c'est la définition d'un point d'inflexion. Pour trouver à quel instant on y passe, on résout $$y(t) = \frac{K}{2}$$ avec la solution exacte :

$$\frac{K}{1 + (\frac{K}{y_0} - 1)e^{-rt}} = \frac{K}{2} \iff (\frac{K}{y_0} - 1)e^{-rt} = 1 \iff t = \frac{1}{r} \ln(\frac{K}{y_0} - 1)$$

C'est exactement la ligne `t_inflection = np.log(K / 0.5 - 1) / r` du code. Au passage, ça montre que seules les courbes qui partent sous $$\frac{K}{2}$$ ont un point d'inflexion : pour $$\frac{K}{2} \leq y_0 < K$$ le logarithme est négatif ou nul, donc l'instant correspondant est dans le passé, et pour $$y_0 > K$$ le logarithme n'est même pas défini.

**La méthode d'Euler.** C'est l'idée la plus simple pour résoudre une équation différentielle *sans* la résoudre. On connaît le point de départ $$y_0$$, et l'équation nous donne la pente $$y^{\prime}$$ en chaque point. On fait donc un petit pas $$\mathrm{d}t$$ en suivant la tangente :

$$y(t + \mathrm{d}t) \approx y(t) + \mathrm{d}t \cdot y^{\prime}(t)$$

puis on recommence à partir du nouveau point, encore et encore. C'est ce que fait la boucle `for` de la fonction `y_euler`. Ici on ne peut pas éviter la boucle : chaque valeur dépend de la précédente.

L'intérêt ? Les croix noires (Euler) tombent quasiment sur la courbe violette (solution exacte). Deux méthodes complètement différentes, l'une purement numérique, l'autre issue de tous nos calculs avec le changement de variable, donnent le même résultat. C'est une excellente façon de vérifier qu'on ne s'est pas trompé dans les calculs. On remarque aussi que les croix décrochent un peu autour du point d'inflexion. C'est normal : avec un pas $$\mathrm{d}t = 0.25$$ assez grossier, suivre la tangente fait prendre du retard là où la courbe change le plus. Si vous divisez le pas par 10 dans le code (`dt=0.025`), l'écart maximal est lui aussi divisé par 10 (de 0,16 à 0,016 environ) et devient quasi invisible.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img01.webp"
    alt="Réseau de courbes Python pour K = 4 et r = 1,5 : y0 de 0,5 à 5,5 en couleurs du violet au jaune, toutes convergent vers K = 4 ; point d'inflexion en y = 2 sur la courbe y0 = 0,5 et croix de la méthode d'Euler quasiment sur la courbe exacte"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le même réseau en Python, avec le point d'inflexion et la vérification par la méthode d'Euler</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

Au final, une équation de Bernoulli n'est qu'une équation du premier ordre déguisée. Le $$y^n$$ à droite a l'air de tout casser, mais une division par $$y^n$$ et le changement de variable $$u = y^{1-n}$$ suffisent pour revenir en terre connue. Ensuite, c'est la méthode en 4 points, sans surprise.

Le seul vrai piège, c'est d'oublier de revenir à $$y$$ à la fin. Dans les deux exemples, c'est cette dernière étape qui donne la solution qu'on cherchait vraiment.

Enfin, le modèle de Verhulst montre que ce n'est pas qu'un exercice de style. Avec $$n = 2$$, on obtient la courbe logistique : une population qui croît, puis plafonne à la capacité limite $$K$$, quel que soit son point de départ.
