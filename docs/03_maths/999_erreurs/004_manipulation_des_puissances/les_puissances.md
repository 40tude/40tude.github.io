---
published: true
author: 40tude
lang: fr
#lang: en-US
layout: default
title: "Manipulation des puissances"
description: "Les règles de calcul sur les puissances, à comprendre plutôt qu'à réciter, et quelques exercices pour vérifier qu'on les manipule sans erreur."
image: docs/03_maths/999_erreurs/004_manipulation_des_puissances/assets/q0.webp
twitter:
  card: summary_large_image
parent: "Erreurs de calcul"
nav_order: 5
math: mathjax
date: 2017-10-05 23:11:11
# last_modified_date is updated by tools/hooks/pre-commit
# last_modified_at (Google "dateModified") is copied from it at build time by _plugins/last_modified_at.rb: do not add it here
last_modified_date: 2026-12-04 23:15:13
---


# Manipulation des puissances

Les articles de la série [Erreurs de calcul]({%link docs/03_maths/999_erreurs/index.md%}) :

1. [La table de multiplication]({%link docs/03_maths/999_erreurs/001_table_multiplication/table_multiplication.md%})
2. [Priorité des opérateurs]({%link docs/03_maths/999_erreurs/002_priorite_des_operateurs/priorite_des_operateurs.md%})
3. [Factorisations et développements]({%link docs/03_maths/999_erreurs/003_factorisations_et_developpements/factorisations_developpements.md%})
4. **Manipulation des puissances** (vous êtes ici)
5. [Autour de la barre de fraction]({%link docs/03_maths/999_erreurs/005_autour_de_la_barre_de_fraction/barre_de_fraction.md%})
6. [Autour de l'égalité]({%link docs/03_maths/999_erreurs/006_autour_de_legalite/egalite.md%})

## Les trucs à comprendre

Voilà les principales règles qu'il faut *comprendre*. Je dis comprendre car idéalement faut savoir pourquoi c'est comme ça. Pas de panique, on va voir qu'on peut en virer pas mal et de toute façon, faut pas hésiter à rayer celles que vous connaissez déjà.


$$

\begin{align}
q^0 &= 1 \\
q^1 &= q \\
q^n &= q \cdot q \cdot q \ldots q \textrm{ n fois} \\
q^{-n} &= \frac{1}{q^n} \\
q^n * q^m &= q^{n+m} \\
(q^n)^m &= q^{n*m} \\
q^{\frac{1}{2}} &= \sqrt{q} \\
q^{\frac{1}{n}} &= \sqrt[n]{q} \\
\end{align}
$$


Essayons de faire le tri :
* On remarque que la ligne 2 est une application de la ligne 3.
* De même la ligne 3 c'est la nature même de l'exposant.
* Du coup, on a peut-être pas besoin de garder 2 et 3 dans notre liste.
* La ligne 1, quant à elle, c'est une convention qui se démontre si on accepte la ligne 4.

On peut se convaincre que $$ q^0 = 1 $$ de cette façon :

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/q0.webp"
    alt="Démonstration manuscrite : q puissance n, q puissance -n = 1/qⁿ, donc q⁰ = q¹ x q⁻¹ = q/q = 1"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Démonstration manuscrite de q^0=1</figcaption>
</figure>



À ce stade il semble utile de ne garder **QUE la règle 4** qui peut poser quelques problèmes de mémorisation.

$$ q^{-n} = \frac{1}{q^n}$$

Ceci dit, c'est juste une façon de décrire l'inverse de $$q^n$$.

Il faut faire un travail similaire sur les autres lignes et **ne garder que celles avec lesquelles on n'est pas à l'aise** ou que l'on ne connaît pas encore **par cœur**.





## Mise en applications
C'est bien gentil tout ça mais on peut regarder les rappels précédents autant de temps que l'on veut, si on ne les utilise pas, on n'arrivera jamais à se les approprier et à les manipuler efficacement.

Voici des exemples de mise en œuvre :

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/puissance0-1.webp"
    alt="Trois exemples manuscrits de calcul de puissances : 2⁴/2⁵ = 1/2, 1/2⁻¹ = 2 et x³/(x⁻⁴x²) = x⁵"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Trois exemples manuscrits de calcul de puissances</figcaption>
</figure>



### Ligne 1

* On utilise la règle 4 pour faire "remonter" le $$2^{-5}$$.
* Bien voir le changement de signe.
* On fait ensuite la somme des exposants (règle 5).
* À la fin, au lieu d'avoir un exposant négatif, on remet ça sous forme de fraction (règle 4).
* Comme $$2^{1}$$ c'est 2 (règle 2) on simplifie encore l'expression et il reste 1/2.


### Ligne 2

* Pour le fun j'écris $$2^{-1}$$ sous forme de fraction (règle 4).

{: .note }
Diviser c'est multiplier par son inverse

* Je multiplie 1 par l'inverse de 1/2.
* Je multiplie donc 1 par 2/1.
* Je trouve 2.
* On aurait pu directement "faire monter" le $$2^{-1}$$ et trouver 2 en un coup.


### Ligne 3

* Je fais la somme des puissances au dénominateur (règle 5).
* Ensuite, on applique la règle 4 et on fait la somme des exposants (règle 5).




## Next ?

* À toi de jouer.
* Personne ne peut le faire à ta place.
* Prends ton bouquin de maths et fais des exercices, reprends les exercices que vous avez faits en cours
* Au pire si tu butes sur un truc, ramène tes calculs sur une copie propre puis demande à ton prof demain


----

[Précédent : Factorisations et développements]({%link docs/03_maths/999_erreurs/003_factorisations_et_developpements/factorisations_developpements.md%}) | [Suivant : Autour de la barre de fraction]({%link docs/03_maths/999_erreurs/005_autour_de_la_barre_de_fraction/barre_de_fraction.md%})
