---
published: true
author: 40tude
lang: fr
layout: default
title: "Forme intégrale et différentielle de la loi de Gauss - 01"
description: "Loi de Gauss : passer de la forme intégrale à la forme différentielle en faisant tendre un volume élémentaire vers zéro, étape par étape."
image: docs/03_maths/013_gauss_forme_integrale_differentielle/assets/courbeniveau.webp
twitter:
  card: summary_large_image
parent: "Maths"
#nav_order: 2
math: mathjax
date: 2017-05-05 01:25:37
last_modified_date: 2026-12-15 00:10:21
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Épisode 01
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **2 épisodes**. On y décortique la loi de Gauss sous ses deux formes, puis on passe de l'une à l'autre.
>
> * [Épisode 00]({%link docs/03_maths/013_gauss_forme_integrale_differentielle/gauss_forme_integrale_et_differentielle.md%}) : la forme intégrale et la forme différentielle, terme à terme (flux, produit scalaire, nabla, divergence).
> * [Épisode 01]({%link docs/03_maths/013_gauss_forme_integrale_differentielle/gauss_forme_integrale_et_differentielle_01.md%}) **(vous êtes ici)** : le passage de la forme intégrale à la forme différentielle, avec un volume élémentaire qui tend vers zéro.




Dans l'[épisode précédent]({%link docs/03_maths/013_gauss_forme_integrale_differentielle/gauss_forme_integrale_et_differentielle.md%}), on a décortiqué terme à terme la forme intégrale (flux de $$\vec{E}$$ à travers une surface fermée) et la forme différentielle (divergence de $$\vec{E}$$ en un point) de la loi de Gauss. On a vu que la première regarde la situation globalement et la seconde en un point. Il est temps de montrer comment on passe de l'une à l'autre.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Passage d'une équation à l'autre


<!-- ###################################################################### -->
### Motivation
{: .no_toc }

En fait, on cherche à savoir ce qui se passe en chaque point. On a une première équation qui donne le flux à travers une surface... Très bien... Mais qu'est-ce qui se passe en chaque point ? Du point de vue de la méthode, on va partir de ce que l'on connait (la première équation) et on va faire tendre la surface fermée vers 0 afin qu'elle n'entoure plus qu'un seul point infinitésimal.


<!-- ###################################################################### -->
### C'est parti
{: .no_toc }

On commence par se donner un champ électrique $$ E$$ dont les 3 composantes sont $$ (E_x, E_y, E_z)$$. Je choisis arbitrairement de dire que les composantes $$ E_x$$, $$ E_y$$ et $$ E_z$$ vont toutes dans le sens des $$ x$$, $$ y$$ et $$ z$$ positifs. S'il en était autrement cela ne changerait strictement rien à la démarche. Ce serait juste un peu moins pratique.

Ensuite, on choisit un point $$ (x_0, y_0, z_0)$$ à partir duquel on va construire un volume infinitésimal dont les dimensions sont respectivement $$ dx$$, $$ dy$$ et $$ dz$$.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/setup.webp"
    alt="Volume élémentaire en forme de pavé bleu de côtés dx, dy, dz construit à partir du point (x0, y0, z0) dans un repère 3D"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Le volume élémentaire dx dy dz construit à partir du point (x0, y0, z0).</figcaption>
</figure>


Enfin, on se propose d'évaluer le flux total sortant de ce volume élémentaire puis de faire tendre ce volume vers 0 afin de pouvoir évaluer ce qui se passe au point $$ (x_0, y_0, z_0)$$. Je suis lourd mais c'est pas grave : il est important de garder en tête qu'on va faire tendre le volume vers 0.

On part donc de ce que l'on connait

$$\oint\limits_S \vec{E} \cdot \hat{n} \ \text{d}s=\frac{q_{enc}}{\varepsilon_o}$$

Voilà ce que l'on cherche à évaluer

$$\lim_{S \to 0 } \oint\limits_S \vec{E} \cdot \hat{n} \ \text{d}s=???$$

On oublie la limite pour l'instant et on décompose l'intégration sur toute la surface en une somme d'intégrations par face. En effet, c'est plus simple car sur chaque face la normale est constante (toujours vers le haut, toujours vers la gauche etc.). Il vient :

$$\oint\limits_S \vec{E} \cdot \hat{n} \ \text{d}s = 
\begin{aligned}
&+ \int E_x(x_0 + \text{d}x, y, z) \ \text{d}y \text{d}z - \int E_x(x_0, y, z) \ \text{d}y \text{d}z \\
&+ \int E_y(x, y_0+ \text{d}y, z) \ \text{d}x \text{d}z - \int E_y(x, y_0, z) \ \text{d}x \text{d}z \\
&+ \int E_z(x, y, z_0+ \text{d}z) \ \text{d}x \text{d}y - \int E_z(x, y, z_0) \ \text{d}x \text{d}y
\end{aligned}
$$

Pour expliquer la première ligne à droite de l'égalité il faut remarquer les choses suivantes

* À l'abscisse $$ x_0 + \text{d}x$$ la surface de la face vaut $$ \text{d}y \text{d}z $$.
* À cet endroit, la normale à la surface qui sort du volume est colinéaire avec la composante $$ E_x$$ du champ électrique (ne pas oublier qu'on a choisi $$ E$$ tel que ses composantes soient toutes dans le sens des axes positifs). Le cosinus de l'angle entre la normale et $$ E_x$$ vaut donc +1. Le produit scalaire est donc positif.
* En ce qui concerne la valeur du champ électrique, elle vaut $$ E_x(x_0 + \text{d}x, y, z)$$
* Le cosinus de l'angle entre la normale à la surface élémentaire et $$ E_y$$ (ou $$ E_z$$) vaut 0. Le produit scalaire est donc nul et n'apparaît pas dans la ligne.

On raisonne de la même façon pour le second membre de la première ligne. On est à l'abscisse $$ x_0$$ et la surface élémentaire est identique. Ceci dit, dorénavant, la normale à la surface (qui sort toujours du volume) est de sens opposé à la composante $$ E_x$$ du champ électrique qui est toujours dirigé dans le sens des $$ x$$ positifs. Le produit scalaire est donc négatif. Pour finir, la valeur du champ électrique vaut $$ E_x(x_0, y, z)$$. On ne tient pas compte des composantes $$ E_y$$ et $$ E_z$$ car elles sont orthogonales à la normale et donc leur produit scalaire avec la normale est nul.

On applique le même raisonnement pour écrire les lignes 2 et 3.

Pour passer à l'étape suivante on remarque que chaque intégration élémentaire va se simplifier lors du passage à la limite. En effet, la composante $$ E_x$$ est orthogonale à la surface $$ \text{d}y \text{d}z $$. La somme intégrale élémentaire se réduit donc au produit de la surface par le vecteur. Il en va de même pour les deux autres lignes.

$$
\lim_{S \to 0 } \oint\limits_S \vec{E} \cdot \hat{n} \ \text{d}s =
\begin{aligned}
&+ E_x(x_0 + \text{d}x, y, z) \cdot \text{d}y \text{d}z - E_x(x_0, y, z) \cdot \text{d}y \text{d}z \\
&+ E_y(x, y_0 + \text{d}y, z) \cdot \text{d}x \text{d}z - E_y(x, y_0, z) \cdot \text{d}x \text{d}z \\
&+ E_z(x, y, z_0 + \text{d}z) \cdot \text{d}x \text{d}y - E_z(x, y, z_0) \cdot \text{d}x \text{d}y
\end{aligned}
$$

Là c'est simple on factorise.

$$\lim_{S \to 0 } \oint\limits_S \vec{E} \cdot \hat{n} \ \text{d}s = 
\begin{aligned}
&+ \left( E_x(x_0 + \text{d}x, y, z) - E_x(x_0, y, z) \right) \cdot \text{d}y \text{d}z \\
&+ \left( E_y(x, y_0+ \text{d}y, z) - E_y(x, y_0, z) \right) \cdot \text{d}x \text{d}z \\ 
&+ \left( E_z(x, y, z_0+ \text{d}z) - E_z(x, y, z_0) \right) \cdot \text{d}x \text{d}y
\end{aligned}
$$

Afin de pouvoir progresser, je propose de retourner en classe de Terminale et de revenir à la définition de la dérivée :

$$\lim_{h \to 0 } \frac{f(x+h)-f(x)}{h}=f^{\prime}$$

Pour retomber sur nos pattes et retrouver les notations de la première ligne on peut encore écrire

$$\lim_{dx \to 0 } \frac{f(x+\text{d}x)-f(x)}{\text{d}x}=f^{\prime}$$

À ce point, il faut juste se rappeler qu'en terminale, la dérivée $$ f^{\prime}$$ était une dérivée par rapport à $$ x$$. Ici dans un contexte où l'on a plusieurs variables, on parlera plutôt de dérivée partielle par rapport à $$ x$$ par exemple. On utilise la notation "d-rond" et on écrit :

$$\frac{f(x+\text{d}x)-f(x)}{\text{d}x} = \frac{\partial }{\partial x} f$$

Ensuite, on fait passer le $$ \text{d}x $$ de l'autre côté.

$$f(x+\text{d}x)-f(x) = \frac{\partial }{\partial x} f \ {\text{d}x}$$

Sans trop d'effort on voit dorénavant comment réécrire la première ligne car en effet on a :

$$E_x(x_0 + \text{d}x, y, z) - E_x(x_0, y, z) = \frac{\partial }{\partial x} E_x(x_0, y, z) \ {\text{d}x}$$

La première ligne devient donc :

$$(E_x(x_0 + \text{d}x, y, z) - E_x(x_0, y, z)) \cdot \text{d}y \text{d}z = \frac{\partial }{\partial x} E_x(x_0, y, z) \ {\text{d}x}\text{d}y \text{d}z $$

L'ensemble des trois lignes devient :

$$\lim_{S \to 0 } \oint\limits_S \vec{E} \cdot \hat{n} \ \text{d}s= \frac{\partial }{\partial x} E_x(x_0, y, z) \ {\text{d}x}\text{d}y \text{d}z + \frac{\partial }{\partial y} E_y(x, y_0, z) \ {\text{d}x}\text{d}y \text{d}z + \frac{\partial }{\partial z} E_z(x, y, z_0) \ {\text{d}x}\text{d}y \text{d}z$$

On met en facteur le volume élémentaire $$ \text{d}x \text{d}y \text{d}z$$ et l'ensemble devient :

$$\lim_{S \to 0 } \oint\limits_S \vec{E} \cdot \hat{n} \ \text{d}s = (\frac{\partial }{\partial x} E_x(x_0, y, z) + \frac{\partial }{\partial y} E_y(x, y_0, z) + \frac{\partial }{\partial z} E_z(x, y, z_0)) \ {\text{d}x}\text{d}y \text{d}z $$

Là on peut reconnaître l'expression de la divergence et on écrit :

$$\lim_{S \to 0 } \oint\limits_S \vec{E} \cdot \hat{n} \ \text{d}s = \vec{\nabla} \cdot \vec{E} \ {\text{d}x}\text{d}y \text{d}z$$

Maintenant que l'on a bien simplifié l'intégrale, il est temps de retrouver le second membre de l'égalité de départ. On peut écrire :

$$\vec{\nabla} \cdot \vec{E} \ {\text{d}x}\text{d}y \text{d}z = \lim_{S \to 0 } \frac{q_{enc}}{\varepsilon_o}$$

On peut commencer par appeler $$ \text{d}v$$ le volume $$ \text{d}x\text{d}y\text{d}z$$

$$\vec{\nabla} \cdot \vec{E} \ \text{d}v =\lim_{S \to 0 } \frac{q_{enc}}{\varepsilon_o}$$

Puis le faire passer de l'autre côté de l'égalité.

$$\vec{\nabla} \cdot \vec{E} =\lim_{S \to 0 } \frac{1}{\text{d}v} \ \frac{q_{enc}}{\varepsilon_o}$$

On a presque terminé mais je vais pinailler... Un peu plus haut, au début, quand on simplifiait l'expression de l'intégrale, à un moment j'ai utilisé le passage à la limite. Ceci dit, on a toujours pas fait de passage à la limite pour le membre de droite. C'est ce que l'on va faire maintenant.

Lors du passage à la limite, la surface diminue. Il en va de même pour le volume $$ \text{d}v $$. On se sort d'affaire en remarquant qu'un nombre de charges divisé par un volume c'est une densité de charge $$ \rho$$. On peut donc écrire :

$$\vec{\nabla} \cdot \vec{E} = \frac{\rho}{\varepsilon_o}$$

Et c'est terminé. La suite au prochain épisode...




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À retenir à propos de la forme intégrale et différentielle de la loi de Gauss

1. Les lignes de champ électrostatiques vont des charges positives vers les charges négatives. C'est leur grande différence avec les lignes de champ électriques induites (par un champ magnétique variable par exemple) qui, elles, bouclent sur elles-mêmes.
2. Forme intégrale et différentielle de la loi de Gauss
   1. $$\oint\limits_S \vec{E} \cdot \hat{n} \ \text{d}s=\frac{q_{enc}}{\varepsilon_o}$$
   2. $$\vec{\nabla} \cdot \vec{E} = \frac{\rho }{\varepsilon_o}$$
3. La seconde équation permet de savoir ce qui se passe en chaque point (c'est un cas limite de la première)
4. Bien voir que l'équivalent en un point d'un flux sortant c'est une divergence positive (fontaine)
5. La méthode
   1. On part de la première équation
   2. On construit un volume élémentaire autour d'un point (et on choisit un E facile à manipuler)
   3. On simplifie l'intégrale puis on retombe sur une divergence
   4. $$\vec{\nabla} \cdot \vec{E} = \lim_{\Delta V \to 0 } \frac{1}{\Delta V} \oint\limits_S \vec{E} \cdot \hat{n} \ \text{d}s $$
   La divergence c'est la limite du flux.
   5. Attention avec les passages aux limites




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Pour aller plus loin

* **LE** cours du professeur [R. SHANKAR](https://www.youtube.com/playlist?list=PLD07B2225BB40E582){:target="_blank"}

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/videoseries?list=PLD07B2225BB40E582"
    title="Fundamentals of Physics II with Ramamurti Shankar"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Fundamentals of Physics II with Ramamurti Shankar
</figcaption>
</figure>



----

| Épisode précédent | Épisode suivant |
|:---|---:|
| [← Épisode 00 : Les deux formes décortiquées]({%link docs/03_maths/013_gauss_forme_integrale_differentielle/gauss_forme_integrale_et_differentielle.md%}) | [Retour à l'épisode 00 : Les deux formes décortiquées ↺]({%link docs/03_maths/013_gauss_forme_integrale_differentielle/gauss_forme_integrale_et_differentielle.md%}) |
