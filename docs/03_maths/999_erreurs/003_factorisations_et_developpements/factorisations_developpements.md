---
published: true
author: 40tude
lang: fr
#lang: en-US
layout: default
title: "Factorisations et développements"
description: "Développer et factoriser sans erreur : 7 outils, des parenthèses à faire sauter jusqu'aux 3 identités remarquables à connaître par cœur."
image: docs/03_maths/999_erreurs/003_factorisations_et_developpements/assets/simplifier.webp
twitter:
  card: summary_large_image
parent: "Erreurs de calcul"
nav_order: 4
math: mathjax
date: 2017-10-05 23:09:38
# last_modified_date is updated by tools/hooks/pre-commit
# last_modified_at (Google "dateModified") is copied from it at build time by _plugins/last_modified_at.rb: do not add it here
last_modified_date: 2026-12-05 00:36:51
---


# Factorisations et développements

Les articles de la série [Erreurs de calcul]({%link docs/03_maths/999_erreurs/index.md%}) :

1. [La table de multiplication]({%link docs/03_maths/999_erreurs/001_table_multiplication/table_multiplication.md%})
2. [Priorité des opérateurs]({%link docs/03_maths/999_erreurs/002_priorite_des_operateurs/priorite_des_operateurs.md%})
3. **Factorisations et développements** (vous êtes ici)
4. [Manipulation des puissances]({%link docs/03_maths/999_erreurs/004_manipulation_des_puissances/les_puissances.md%})
5. [Autour de la barre de fraction]({%link docs/03_maths/999_erreurs/005_autour_de_la_barre_de_fraction/barre_de_fraction.md%})
6. [Autour de l'égalité]({%link docs/03_maths/999_erreurs/006_autour_de_legalite/egalite.md%})

On s'intéresse ici aux différents outils qui permettent de simplifier les écritures algébriques. Pour cela on va être amené à développer, déplier ces dernières. Ensuite on va sans doute factoriser, les condenser.

Quelques rappels sur les règles et les outils qui sont à notre disposition.



## Outil N°1

Pour alléger les écritures algébriques, je peux supprimer le signe multiplier devant une lettre ou une parenthèse. En règle générale, on met d'abord le scalaire puis les variables. On écrit donc $$5t$$ plutôt que $$t5$$ car on dit "j'ai 2 portables" plutôt que "j'ai portables 2". De manière pratique ça donne :


* Exemple 1 : $$6 \cdot t = 6t$$
* Exemple 2 : $$3 \cdot (2 \cdot t - 3) = 3 \cdot (2t -3) = 3(2t - 3)$$
* Exemple 3 : $$1 \cdot t = t$$



Il faut remarquer que sur la dernière ligne, au lieu d'écrire $$1t$$, on écrit encore plus simplement $$t$$.



## Outil N°2

Pour alléger les écritures algébriques je peux changer l'ordre des facteurs et les regrouper différemment.

**Attention** : on parle bien des facteurs. On parle donc des opérandes (les machins) qui apparaissent autour du signe multiplier. On peut le faire car $$3 \cdot 4 = 4 \cdot 3$$. Ceci n'est pas possible avec une soustraction car par exemple $$4 - 3 \neq 3 - 4$$.

Dans la pratique cela donne :

* Exemple 1: $$2 \cdot t \cdot 4 = 4 \cdot 2 \cdot t = 8 \cdot t = 8t$$
* Exemple 2: $$2t \cdot 4t = 2 \cdot 4 \cdot t \cdot t = 8t^2$$




## Outil N°3 - Faire sauter les parenthèses 1/2

Pour alléger les écritures algébriques, quand il y a un signe $$+$$ devant une parenthèse que je veux supprimer

1. Je supprime le signe $$+$$ en question
2. J'écris chaque terme de la parenthèse **en faisant apparaître son signe**

Deux exemples vite fait :

* Exemple 1: $$3t + (3 - 4t) = 3t + 3 - 4t = 3 + 3t - 4t = 3 - t$$
* Exemple 2: $$5 + (-6 +3t) = 5 - 6 + 3t = -1 + 3t$$

Dans le premier exemple, il faut noter que le $$3$$ qui est le premier terme de la parenthèse est positif. Quand la parenthèse saute, on écrit donc $$+3$$.



## Outil N°4 - Faire sauter les parenthèses 2/2

{: .warning }
Généralement, c'est cette règle qui pose problème.

Pour alléger les écritures algébriques, quand il y a un signe $$-$$ devant une parenthèse que je veux supprimer

1. Je supprime le signe $$-$$ en question
2. J'écris chaque terme de la parenthèse **en faisant apparaître son signe opposé**

Deux exemples :

* Exemple 1: $$t - ( u + 5 ) = t - u - 5$$
* Exemple 2: $$x - ( y - 42 ) = x - y + 42$$

Il faut *vraiment* bien voir ce qui se passe :
1. Dans le second exemple j'écris $$x$$.
1. Comme je veux faire sauter les parenthèses je n'écris pas le signe moins et je n'écris pas la parenthèse ouvrante.
1. Ensuite pour chaque terme de la parenthèse je fais apparaître le signe opposé.
1. Je vois $$y$$.
1. Je lis "plus $$y$$" dans ma tête.
1. J'inverse son signe dans ma tête et j'écris $$-y$$.
1. De même, je vois $$-42$$, j'inverse son signe dans ma tête et j'écris $$+42$$.




## Outil N°5 - Développer un produit

Généralement ça ne pose pas trop de problèmes.

Il faut multiplier chaque élément du premier terme par chaque élément du second.

Lors des multiplications les opérandes gardent leur signe.

De plus, on peut faire la remarque suivante : s'il y a 3 éléments dans le premier terme et 4 dans le second alors, je dois me retrouver avec $$4 \cdot 3 = 12$$ éléments. Un moyen comme un autre de vérifier qu'on n'a pas fait l'erreur d'oublier une multiplication entre termes.

Deux exemples typiques :

* Exemple 1: $$a (5 + 4b) = a5 + a4b = 5a + 4ab$$
* Exemple 2: $$(5a - 2b) (a - b) = 5a^2 - 5ab - 2ba + 2b^2 = 5a^2 - 5ab - 2ab + 2b^2 = 5a^2 - 7ab + 2b^2$$

Dans le second exemple on a un terme avec 2 éléments et un autre terme avec encore 2 éléments. On retrouve bien 4 éléments après le premier signe d'égalité. De manière pratique, on a fait :

1. $$(+5a) \cdot (+a) = 5a^2$$ (les deux opérandes sont positifs)
2. $$(+5a) \cdot (-b) = - 5ab$$ (le premier opérande est positif et le second est négatif)
3. $$(-2b) \cdot (+a) = - 2ba$$ (ça va, c'est bon, tu suis toujours ?)
4. $$(-2b) \cdot (-b) = 2b²$$ (c'est le fameux [moins par moins égale plus]({%link docs/03_maths/015_moins_par_moins_egale_plus/moins_par_moins_egale_plus.md %}))





## Outil N°6 - Factoriser une somme de termes algébriques

* C'est identifier leur facteur commun et le mettre devant.
* Je sais, je suis lourd mais le **facteur commun** c'est le terme qui est **répété**.

Quelques exemples pour se faire les dents :

1. Exemple 1: $$6t + 2t = (6 + 2) \cdot t = 8t$$
2. Exemple 2: $$-6t + 2t = t (-6 + 2) = t(-4) = (-4)t = -4t$$
3. Exemple 3: $$6t - 2t = t (6 - 2) = t4 = 4t$$
4. Exemple 4: $$-4t - 2t = -t (4 + 2) = -t6 = -6t$$
5. Exemple 5: $$-25x² + 15x = x(-25x + 15) = x 5 (-5x + 3) = 5x (3 - 5x)$$


Prenons la ligne 3 par exemple

1. Qu'est-ce qui est en commun ? Le $$t$$. Je pose $$t$$ et j'ouvre une parenthèse.
2. Pour remplir la parenthèse je me demande "$$6t$$ divisé par $$t$$, il reste quoi?". Il reste $$6$$.
3. Je pose $$6$$ dans la parenthèse.
4. Ensuite entre $$6t$$ et $$2t$$ je repère un signe négatif ($$-$$). Je reporte le signe négatif ($$-$$) dans la parenthèse.
5. Pour continuer à remplir la parenthèse, je me demande "$$2t$$ divisé par $$t$$, il reste quoi ?". Il reste $$2$$.
6. Je pose le $$2$$ dans la parenthèse.
7. Il n'y a plus de facteurs qui contiennent de $$t$$, je referme la parenthèse. Je me retrouve avec $$t \cdot (6-2)$$
8. Les règles de priorité des opérateurs (voir paragraphe précédent) m'incitent à calculer $$6-2$$. Je me retrouve avec $$t4$$
9. Comme on ne dit pas "passe-moi bananes 4" mais plutôt "passe-moi 4 bananes" j'écris $$4t$$.

On est d'accord ? Les 4 premiers exemples sont débiles. En effet, si 't' est une orange, la première ligne revient à dire "6 oranges plus 2 oranges". Et tout le monde voit (... ben si, quand même...) que cela fait 8 oranges ($$8t$$ dans le cas qui nous occupe).



## Outil N°7 - Apprendre par cœur les 3 identités remarquables

1. Identité N°1: $$(a+b)^2 = a^2 + 2ab + b^2$$
2. Identité N°2: $$(a-b)^2 = a^2 - 2ab + b^2$$
3. Identité N°3: $$(a-b)(a+b) = a^2 - b^2$$

* Et il faut les apprendre dans les **2 sens**
* C'est tout simplement **pas négociable**. Point. Le reste c'est de la poésie et des discussions de comptoir.
* Apprendre dans les 2 sens ça veut dire que si j'entends $$a^2 - b^2$$, de suite, je balance "$$(a-b)$$ facteur de $$(a+b)$$". Ça doit devenir [Pavlovien](https://fr.wikipedia.org/wiki/Conditionnement_classique){:target="_blank"}.
* Il faut aussi pratiquer, pratiquer encore, pratiquer toujours.

Voici un exemple de simplification d'expression


<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/simplifier.webp"
    alt="Simplification manuscrite de 6(x²-9)+(2x-1)(x+3) : on factorise x²-9, on met (x+3) en facteur et on obtient (x+3)(8x-19)"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>



{: .important }
Avant de me lancer dans le calcul, je prends un peu de recul

C'est beau, ça rime. C'est normal, c'est un mantra bien connu des mathématiciens Indiens.

Quoi qu'il en soit, on me demande de simplifier. Ceci dit, je remarque à gauche, une identité remarquable du type $$a^2 - b^2$$.

- De plus cette dernière s'articule autour de $$x^2$$ et de $$9$$ qui vont permettre de faire apparaître des $$x$$ et des $$3$$.
- Tiens, tiens, on a un (x + 3) à la fin de l'expression à simplifier.
- Je pourrais donc le mettre en facteur par la suite.
- Allez, je me lance...



## Next ?

* A toi de jouer.
* Je suis pas ta mère et personne ne peut le faire à ta place.
* Prends ton bouquin de math et fais des exercices, reprends les exercices que vous avez faits en cours
* Au pire si tu buttes sur un truc, ramène tes calculs sur une copie propre puis demande à ton prof demain


----

[Précédent : Priorité des opérateurs]({%link docs/03_maths/999_erreurs/002_priorite_des_operateurs/priorite_des_operateurs.md%}) | [Suivant : Manipulation des puissances]({%link docs/03_maths/999_erreurs/004_manipulation_des_puissances/les_puissances.md%})
