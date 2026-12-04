---
published: true
author: 40tude
lang: fr
#lang: en-US
layout: default
title: "Erreurs de calcul autour de la barre de fraction"
description: "Pour simplifier une fraction, il n'y a qu'une seule règle. Une analogie pour s'en souvenir, et les erreurs classiques autour de la barre de fraction."
image: docs/03_maths/999_erreurs/005_autour_de_la_barre_de_fraction/assets/Division0.webp
twitter:
  card: summary_large_image
parent: "Erreurs de calcul"
nav_order: 6
math: mathjax
date: 2017-10-05 23:12:29
# last_modified_date is updated by tools/hooks/pre-commit
# last_modified_at (Google "dateModified") is copied from it at build time by _plugins/last_modified_at.rb: do not add it here
last_modified_date: 2026-12-05 00:36:51
---


# Erreurs de calcul autour de la barre de fraction

Les articles de la série [Erreurs de calcul]({%link docs/03_maths/999_erreurs/index.md%}) :

1. [La table de multiplication]({%link docs/03_maths/999_erreurs/001_table_multiplication/table_multiplication.md%})
2. [Priorité des opérateurs]({%link docs/03_maths/999_erreurs/002_priorite_des_operateurs/priorite_des_operateurs.md%})
3. [Factorisations et développements]({%link docs/03_maths/999_erreurs/003_factorisations_et_developpements/factorisations_developpements.md%})
4. [Manipulation des puissances]({%link docs/03_maths/999_erreurs/004_manipulation_des_puissances/les_puissances.md%})
5. **Autour de la barre de fraction** (vous êtes ici)
6. [Autour de l'égalité]({%link docs/03_maths/999_erreurs/006_autour_de_legalite/egalite.md%})

Là, on aborde un sujet intéressant. En fait, pour simplifier une fraction, il n'y a qu'**une seule règle**.

1. On ne change pas la valeur d'une fraction si on **divise** ou si on **multiplie** le numérateur (en haut) et le dénominateur (en bas) par un même nombre non nul

Prenons une analogie "débile" afin de bien marquer les esprits.

1. Un père de $$30$$ ans porte sa fille de $$10$$ ans sur ses épaules. Les ages respectifs sont donc dans un rapport $$\frac{10}{30} = \frac{1}{3}$$. Si on attend 5 ans le rapport des ages est devenu $$\frac{10+5}{30+5} = \frac{15}{35}$$. On est plus dans un rapport $$\frac{1}{3}$$. Bref, on comprend bien qu'on n'a pas le droit d'ajouter (soustraire) une même quantité en haut et en bas.
2. Ceci dit, si on imagine une autre famille où le père porte sa fille sur ses épaules mais où les ages sont multipliés par 2... Alors un père de $$60$$ ans porte sa fille de $$20$$ ans sur ses épaules. Les ages ont été multipliés par 2 et le ratio de $$\frac{1}{3}$$ est respecté car $$\frac{20}{60} = \frac{2}{6} = \frac{1}{3}$$. On a donc le droit de multiplier (diviser) par une même quantité **non nulle** en haut et en bas.

Dans un cas très simple (oui, oui, je connais mes tables de multiplication et je sais que $$18$$ divisé par $$9$$ ça fait $$2$$) voilà, en toute rigueur, ce que nous devrions écrire :

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/Division0.webp"
    alt="18/9 écrit en toute rigueur comme 9x2/9 en divisant haut et bas par 9, puis la version rapide où l'on raye les 9 en rouge, résultat 2"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>



## Ligne 1
1. Y a un $$9$$ au dénominateur.
1. Comme je connais ma table de $$2$$, je remarque que $$18$$ est un multiple de $$9$$.
1. Je fais apparaître le $$9$$ en haut.
1. Ensuite, comme $$9$$ n'est pas nul, j'ai le droit de diviser par $$9$$ en haut et en bas.
1. Il reste $$2$$ sur $$1$$. Donc le résultat c'est $$2$$.

## Ligne 2
1. C'est la version "TGV" de la version précédente.
1. Je fais apparaître le $$9$$ en haut.
1. Je simplifie (en rayant les $$9$$) directement en haut et en bas.
1. Il reste le $$2$$.

Voici un autre exemple où on utilise la méthode TGV. Ceci dit, il ne faut jamais oublier que lorsqu'on raye, en fait, on divise par un même nombre (non nul) le dénominateur et le numérateur.


<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/puissance1.webp"
    alt="Simplification manuscrite d'un produit de fractions en x en rayant en rouge les termes communs, résultat x⁵/(x-3)"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>



Dans l'exemple ci-dessus, pas la peine d'additionner les puissances au dénominateur ou au numérateur. Rappelons-nous le fameux mantra Indien.

{: .important }
Avant de me lancer dans le calcul, je prends un peu de recul.

On réalise alors que l'on n'a que des fractions qui se multiplient entre elles et qu'on retrouve au numérateur et au dénominateur des termes communs.

Cela entraîne les simplifications suivantes :
1. Le 1 rouge. Je raye le x carré en haut et en bas
2. Le 2 rouge. Je raye le x cube en haut et en bas

Au pire, on pouvait faire la somme des exposants en haut et en bas. Allez-y faites-le. Vous devez trouver le même résultat. Je rappelle que $$5-5 = 0$$ et que $$x^0=1$$.

## Un exemple plus vraisemblable



<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/fraction.webp"
    alt="Simplification manuscrite de (3x²-18x+27)/(6x-18) : on factorise en 3(x-3)²/6(x-3), on raye, résultat (x-3)/2"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Lire la colonne de gauche puis terminer dans la colonne de droite.</figcaption>
</figure>



* Ligne 1. Je remarque que je peux factoriser le numérateur par $$3$$
* De même, je peux factoriser le dénominateur par $$6$$
* Ligne 2. Je commence par "sécuriser la scène du crime" en entourant le numérateur et le dénominateur avec des parenthèses
* Ligne 3. Ensuite, et seulement ensuite, au dénominateur, je fais sortir le $$3$$.
* Ligne 3. Au dénominateur je fais sortir le $$6$$.
* Ligne 3. Tiens, tiens... Dans la parenthèse du numérateur, je reconnais une identité remarquable.
* Ligne 4. Je vois que je vais pouvoir faire des simplifications entre le $$3$$ et le $$6$$ d'une part et les $$(x-3)$$ d'autre part.
* Ligne 5. Je raye le $$3$$ et le $$6$$ et il reste $$2$$ au dénominateur (au pire je remplace $$6$$ par $$2 \cdot 3$$ et je simplifie les $$3$$ en haut et en bas)
* Ligne 5. Je divise le numérateur et le dénominateur par $$(x - 3)$$. Je raye le $$(x - 3)$$ du dénominateur. En haut, je diminue de $$1$$ la puissance du $$(x-3)$$. Elle passe de $$2$$ à $$1$$. Il reste $$(x-3)^1$$ c'est-à-dire $$(x-3)$$ dont on aurait pu faire sauter les parenthèses.
* Pour finir, j'entoure le résultat parce que c'est trop la classe.



## Next ?
* À toi de jouer.
* Personne ne peut le faire à ta place.
* Prends ton bouquin de maths et fais des exercices, reprends les exercices que vous avez faits en cours
* Au pire si tu butes sur un truc, ramène tes calculs sur une copie propre puis demande à ton prof demain


----

[Précédent : Manipulation des puissances]({%link docs/03_maths/999_erreurs/004_manipulation_des_puissances/les_puissances.md%}) | [Suivant : Autour de l'égalité]({%link docs/03_maths/999_erreurs/006_autour_de_legalite/egalite.md%})
