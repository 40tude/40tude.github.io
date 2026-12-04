---
published: true
author: 40tude
lang: fr
#lang: en-US
layout: default
title: "Priorité des opérateurs"
description: "Les 4 règles de priorité des opérateurs, parenthèses, multiplications puis additions, et des exercices pour ne plus se tromper. Personne ne regarde."
image: docs/03_maths/999_erreurs/002_priorite_des_operateurs/assets/priorité1.webp
twitter:
  card: summary_large_image
parent: "Erreurs de calcul"
nav_order: 3
math: mathjax
date: 2017-10-05 23:07:28
# last_modified_date is updated by tools/hooks/pre-commit
# last_modified_at (Google "dateModified") is copied from it at build time by _plugins/last_modified_at.rb: do not add it here
last_modified_date: 2026-12-05 00:36:51
---


# Priorité des opérateurs

Les articles de la série [Erreurs de calcul]({%link docs/03_maths/999_erreurs/index.md%}) :

1. [La table de multiplication]({%link docs/03_maths/999_erreurs/001_table_multiplication/table_multiplication.md%})
2. **Priorité des opérateurs** (vous êtes ici)
3. [Factorisations et développements]({%link docs/03_maths/999_erreurs/003_factorisations_et_developpements/factorisations_developpements.md%})
4. [Manipulation des puissances]({%link docs/03_maths/999_erreurs/004_manipulation_des_puissances/les_puissances.md%})
5. [Autour de la barre de fraction]({%link docs/03_maths/999_erreurs/005_autour_de_la_barre_de_fraction/barre_de_fraction.md%})
6. [Autour de l'égalité]({%link docs/03_maths/999_erreurs/006_autour_de_legalite/egalite.md%})

## Rappels
Se sont des choses que l'on commence à voir en cinquième je crois. De toute façon, aucune honte à avoir. Personne ne sait que vous lisez ce billet. Voici les 4 règles à appliquer.

1. J'effectue les calculs de gauche à droite.
2. J'effectue en priorité les opérations situées entre parenthèses.
3. À l’intérieur des parenthèses, j’effectue les multiplications et les divisions **puis** les additions et les soustractions.
4. Quand les calculs entre parenthèses sont terminés je fais sauter les parenthèses.
5. Quand il n'y a plus de parenthèses, j’effectue les multiplications et les divisions **puis** les additions et les soustractions.

Commencez pas à râler, on va simplifier. En effet, à la limite, on pourrait se passer des règles une et cinq. La une car c'est notre façon de lire. La cinq car c'est la même que la trois sauf qu'il n'y a plus de parenthèses. Je propose donc de suivre l'algorithme, la recette de cuisine, suivant :

1. J'effectue en priorité les opérations situées entre **parenthèses**.
2. J’effectue les multiplications et les divisions **puis** les additions et les soustractions.
3. Quand les calculs entre parenthèses sont terminés **je fais sauter les parenthèses**.

## Mise en application

Voici un exemple typique


<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/priorité1.webp"
    alt="Calcul manuscrit pas à pas de (((6+7)·3+4)-9)/2 en partant de la parenthèse la plus interne : 13, 39, 43, 34/2, puis 17"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>


1. Ligne 1. Je repère les parenthèses enfouies le plus profondément. Règle 1
2. J'additionne le $$6$$ et le $$7$$ et je pose $$13$$. Règle 2
3. Comme c'était la dernière opération entre les parenthèses en question, je les fais sauter (Règle 3). Bien sûr, j'écris le reste de l'expression.
4. Ligne 2. Je repère les parenthèses enfouies le plus profondément. Règle 1
5. Elles contiennent $$13 \cdot 3 + 4$$. J'effectue la multiplication et je pose $$39$$ devant le $$+\, 4$$. Règle 2
6. Ligne 3. Je repère les parenthèses enfouies le plus profondément. Règle 1
7. Elles contiennent $$39 + 4$$. J'additionne $$39$$ et $$4$$ et je pose $$43$$. Règle 2
8. Comme c'était la dernière opération entre les parenthèses, je fais sauter ces dernières. Règle 3
9. Ligne 4. Je repère les parenthèses enfouies le plus profondément. Règle 1
10. Elles contiennent $$43-9$$. J'effectue la soustraction et je pose $$34$$. Règle 2
11. Comme c'était la dernière opération entre parenthèses, je fais sauter ces dernières.
12. Ligne 5. Il n'y a plus de parenthèses. Il ne reste plus qu'une division que j'effectue. Règle 2
13. Ligne 6. J'obtiens le résultat, $$17$$

Prenez le temps de lire. Oui je sais c'est débile, infantilisant mais ce que je veux c'est que vous entendiez cette petite musique. C'est toujours la même rangaine en fait.

Un autre exemple pour souligner le fait que l'on peut traiter en parallèle le contenu de plusieurs parenthèses indépendantes. On dit que 2 parenthèses sont indépendantes quand le contenu de l'une ne modifie pas le contenu de l'autre. Penses aux parenthèses et à leur contenu comme à des conteneurs. Ce qu'il y a dans un conteneur (des voitures) est indépendant de ce qu'il y a dans un autre (des vélos).

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/priorité2.webp"
    alt="Calcul manuscrit de 3-(6x5-2)+(12+3x4) en traitant les deux parenthèses en parallèle : 3-28+24, résultat -1"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>


1. Ligne 1. Je repère les parenthèses enfouies le plus profondément. Règle 1.
2. Il y en a 2 qui sont indépendantes car le contenu de l'une ne modifie pas le contenu de l'autre. Je peux donc traiter l'une et l'autre en même temps. J'effectue $$6 \cdot 5$$ dans l'une et $$3 \cdot 4$$ dans l'autre. Je pose $$30$$ et $$12$$ dans les parenthèses respectives. Règle 2.
3. Ligne 2. Je repère les parenthèses enfouies le plus profondément. Règle 1.
4. Il y en a 2 qui sont indépendantes. J'additionne $$30$$ et $$-2$$ d'un côté et $$12$$ et $$12$$ de l'autre. Règle 2.
5. Dans les 2 cas, comme c'était la dernière opération entre parenthèses, je fais sauter ces dernières. Règle 3
6. Ligne 3. Il n'y a plus de parenthèses. Il ne reste plus qu'à additionner $$3$$, $$-28$$ et $$24$$
7. Ligne 4. Je fais ça de tête ($$-28 + 24 = -4$$ puis $$3 -4 = -1$$) et j'obtiens le résultat, $$-1$$


## Next ?

* À toi de jouer.
* **Personne ne peut le faire à ta place.**
* Prends ton bouquin de maths et fais des exercices, reprends les exercices que vous avez faits en cours.
* Au pire si tu butes sur un truc, ramène tes calculs sur une copie propre puis demande à ton prof demain.


----

[Précédent : La table de multiplication]({%link docs/03_maths/999_erreurs/001_table_multiplication/table_multiplication.md%}) | [Suivant : Factorisations et développements]({%link docs/03_maths/999_erreurs/003_factorisations_et_developpements/factorisations_developpements.md%})
