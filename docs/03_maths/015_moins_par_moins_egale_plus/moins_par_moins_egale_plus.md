---
published: true
author: 40tude
lang: fr
layout: default
title: "Pourquoi moins par moins égale plus ?"

description: "Pourquoi moins par moins égale plus, et pourquoi ce n'est pas vrai pour moins plus moins ? Une explication en 2 minutes à ressortir devant un enfant."

image: "docs/03_maths/003_equations_differentielles_premier_ordre/assets/img00.webp"
twitter:
  card: summary_large_image
parent: "Maths"
#nav_order: 2
math: mathjax
date: 2017-09-24 14:56:28
# last_modified_date is updated by tools/hooks/pre-commit
# last_modified_at (Google "dateModified") is copied from it at build time by _plugins/last_modified_at.rb: do not add it here
last_modified_date: 2026-12-03 12:08:47

---

# Moins par moins égale plus

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="Professeur de mathématiques exubérant des années 1970 expliquant au tableau que moins un multiplié par moins un égale plus un."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Moin par moins égale plus. Vraiment?</figcaption>
</figure>


Il n'est généralement pas très difficile d'expliquer pourquoi, lorsqu'on multiplie deux nombres positifs le résultat est positif. En revanche, se rappeler comment expliquer "moins par moins égale plus" est généralement plus "touchy". Je vais donc prendre 2 minutes pour faire le point.

## Prérequis

### Premier prérequis : $$-1 \cdot 0 = 0$$

Vérifions tout d'abord que nous sommes d'accord sur le fait que $$3 \cdot 2 = 6$$

Cela n'a l'air de rien mais quand je dis cela, je veux juste être sûr qu'on comprend tous que :

$$3 \times \heartsuit = \heartsuit + \heartsuit + \heartsuit$$

Ce que je veux dire c'est que le 3 dans le membre de gauche précédent est un facteur de mise à l'échelle (un scalaire, il faut penser à "scale", mise à l'échelle en Anglais) et que le $$\heartsuit$$ hé bien, c'est un... Un cœur. Il en serait de même si on avait compté des bananes, des vaches ou tout autre objet. Autrement dit quand on annonce $$3 \cdot \heartsuit$$, c'est en fait une façon condensée de dire $$\heartsuit + \heartsuit + \heartsuit$$.

Là où ça demande un tout petit peu d'attention c'est quand on dit un truc du style $$3 \cdot 2$$. En fait, ce que l'on veut dire c'est qu'on a sous la main des trucs (ils se trouve que se sont des deux) et qu'on en a 3. Afin d'être concis, on ne dit pas $$2 + 2 + 2$$ mais plutôt $$3 \cdot 2$$. Un peu comme dans un jeu de cartes quand on annonce "tiens, j'ai deux dames".

Avançons d'un cran et vérifions que:

$$3 \cdot 0 = 0$$

En effet, en appliquant le même principe que précédemment, $$3 \cdot 0$$ c'est $$0 + 0 + 0$$ ce qui vaut encore $$0$$

Pour ce qui nous intéresse, on retiendra que ce qui est vrai pour 3 l'est aussi pour tout autre scalaire et entre autres pour $$-1$$

On a donc $$-1 \cdot 0 = 0$$

Si jamais le $$-1$$ pose problème, il n'y a qu'à inverser les rôles dans l'égalité précédente et dire que l'on a zéro objet de type $$-1$$. Autrement dit, on n'a rien, zéro, nada.



### Second prérequis : $$-1 \cdot 1 = -1$$

Maintenant vérifions que nous sommes d'accord sur le fait que

$$5 \cdot (-4) = -20$$

En effet, compte tenu de ce que l'on a dit dans le premier prérequis, $$5 \cdot (-4)$$ c'est $$(-4) + (-4) + (-4)  + (-4) + (-4)$$

Ce qui vaut $$-4 - 4 -4 -4 -4$$ soit $$-20$$.

Pour ce qui nous intéresse, on retiendra que ce qui est vrai pour $$5$$ et $$-4$$ l'est aussi pour $$1$$ et $$-1$$

Autrement dit $$-1 \cdot 1 = -1$$

Si tu as toujours un problème, dis-toi que tu as dans la main $$1$$ objet de genre $$-1$$




## Moins par moins égale plus

Ayé, on est équipé, on peut y aller et pour ça on part du premier prérequis : 

$$-1 \cdot 0 = 0$$

Ce qui peut s'écrire de la façon suivante : 

$$-1 \cdot (1 - 1) = 0$$

On distribue le $$-1$$ sur le contenu de la parenthèse et il vient : 

$$(-1) \cdot 1 + (-1) \cdot (-1) = 0$$

On a vu que $$(-1) \cdot 1 = -1$$ et on sait que le résultat de la ligne vaut $$0$$.

Autrement dit, on n'a pas le choix. Il *faut* que $$(-1) \cdot (-1)$$ soit l'opposé de $$(-1) \cdot 1$$. Ben si, quand même... C'est la définition. Deux machins qui quand on les additionne donnent $$0$$ sont des machins opposés entre eux. L'un est l'opposé de l'autre. Allez, on avance...

Il *faut* que $$(-1) \cdot (-1)$$ soit l'opposé de $$-1$$

Il *faut* que $$(-1) \cdot (-1)$$ soit égale à $$1$$

Ce qui est vrai pour $$-1$$ et $$1$$ l'est aussi pour n'importe quel autre couple de nombres de signe opposés.

Au final on a bien, **moins par moins égale plus**.

### Note

Pour prouver que $$(-4) \cdot (-5) = 20$$ on suit le raisonnement suivant:

$$
\begin{align*}
(-4) \cdot (0) & = 0 \\
(-4) \cdot (5 - 5) & = 0 \\
(-4) \cdot 5 + (-4) \cdot (-5) & = 0 \\
-20 + (-4) \cdot (-5) & = 0 \\
(-4) \cdot (-5) & = 20
\end{align*}
$$

## Et moins plus moins ?

*Attention* au piège. La règle "moins par moins égale plus" ne vaut que pour la multiplication (et pour la division, qui n'est qu'une multiplication par l'inverse). Avec l'addition, c'est une autre histoire.

Si je dois $$3$$ euros à un copain et $$2$$ euros à un autre, je ne suis pas riche de $$5$$ euros. Je dois $$5$$ euros en tout. Autrement dit :

$$(-3) + (-2) = -3 - 2 = -5$$

Moins plus moins, ça fait donc toujours moins. On ajoute deux dettes, on obtient donc une dette plus grosse.

Pour ne plus se mélanger les pinceaux :
* $$(-3) \cdot (-2) = 6$$ : on **multiplie**, deux signes moins donnent un plus
* $$(-3) + (-2) = -5$$ : on **additionne**, deux nombres négatifs donnent un nombre négatif

Le cas qui embrouille, c'est "moins moins", comme dans $$5 - (-3)$$. Ici le premier signe moins est une soustraction et le second est le signe du nombre.

Retirer une dette, c'est comme gagner de l'argent :

$$5 - (-3) = 5 + 3 = 8$$.

Et si on préfère le voir comme une multiplication, on peut se dire que $$5 - (-3)$$ c'est $$5 + (-1) \cdot (-3)$$. On retombe alors sur nos pattes car on sait maintenant que moins par moins égale plus. Du coup on écrit $$5 + 3$$ et on trouve $$8$$.

## Démonstrations sur YouTube

Sinon, Ford Coppola a réalisé un excellent film sur le sujet. Vous allez voir, les effets spéciaux et les décors sont à couper le souffle et l'intrigue est insoutenable...

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/AmiVCEzfyTE?start=0"
    title="Moins par moins égale plus, le film"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Moins par moins égale plus, le film
</figcaption>
</figure>

