---
published: true
author: 40tude
lang: fr
layout: default
title: "Pourcentages, croissance, gestion des ressources - 01"
description: "Des bactéries dans un bocal, l'échiquier de Sissa et une démonstration : pendant une période de doublement, on produit plus que tout ce qui précède."
image: docs/03_maths/002_pourcentages/assets/image-63_1.webp
twitter:
  card: summary_large_image
parent: "Maths"
nav_order: 2.1
math: mathjax
date: 2023-03-21 23:28:31
last_modified_date: 2026-12-12 21:38:33
---






# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }






## Épisode 01
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **3 épisodes**. Le jour de ses 16 ans, Marty passe l'après-midi chez Mamie, qui lui lance défi sur défi avec un papier, un stylo et quelques formules simples.
>
> * [Épisode 00]({%link docs/03_maths/002_pourcentages/pourcentages.md%}) : ce que veut dire un pourcentage, les intérêts composés, le temps de doublement et la règle du 70.
> * [Épisode 01]({%link docs/03_maths/002_pourcentages/pourcentages_01.md%}) **(vous êtes ici)** : des bactéries dans un bocal, l'échiquier de Sissa et ce que l'on produit pendant une période de doublement.
> * [Épisode 02]({%link docs/03_maths/002_pourcentages/pourcentages_02.md%}) : les ressources non renouvelables, du pétrole au cuivre, puis le récapitulatif et la conclusion de la série.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Une croissance exponentielle trompe notre intuition : le bocal plein à 10H était à moitié plein à 9H59 et encore vide à 96% à 9H55.
* Augmenter de $$x\%$$ revient à multiplier par $$(1 + \frac{x}{100})$$ : +100% double la quantité, +300% la multiplie par 4.
* L'échiquier de Sissa, c'est une croissance à 100% par case : sur la dernière, il faudrait déposer environ 660 ans de production mondiale de blé.
* La somme d'une suite géométrique vaut $$S_n = V_0 \cdot \frac{q^{n+1} - 1}{q - 1}$$.
* **Durant une période de doublement, on produit plus que tout ce qui a été produit avant cette même période.**



<figure style="max-width: 225px; margin: auto; text-align: center;">
<img src="./assets/image-63_1.webp"
    alt="Un bocal en verre vide avec couvercle à fermeture mécanique, celui dans lequel les bactéries vont se multiplier"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Le bocal où les bactéries doublent toutes les minutes</figcaption>
</figure>










<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table des matières
{: .no_toc .text-delta}
- TOC
{:toc}





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Le cinquième challenge de Mamie - Des bactéries dans un bocal



Ma grand-mère me regarde alors droit dans les yeux. On va changer de registre me dit-elle. On va se transformer en bactéries et s'attaquer à une devinette hyper classique qu'on raconte soit avec des nénuphars soit avec des bactéries. Imagine, dans un bocal, une bactérie. Cette dernière se dédouble toutes les minutes. Les laborantins constatent qu'à 9H il y a une bactérie dans le bocal et qu'à 10H le bocal est plein.

Question : à quelle heure le bocal était rempli à moitié ?

J'imagine qu'il y a un piège mais bon, comme je te connais, qu'on a fait pas mal de calculs autour des doublements de populations etc. Je vais réfléchir à voix haute. Voilà ce qui me vient en tête...

Qu'est-ce que je sais ? Je sais que la bouteille est pleine à 10H et que la population de bactéries double toutes les minutes. Si au lieu de partir du début (1 bactérie, puis 2, puis 4...) je pars de la fin alors je peux dire que... À 10H c'est plein donc à 9H59 c'est à moitié plein. Allez, Jean-Pierre, c'est mon dernier choix, le bocal était à moitié rempli à 9H59.

Très bien, bravo ! La plupart des gens disent 9H30 car ils raisonnent de manière linéaire (proportionnelle) alors qu'en fait ici la croissance est exponentielle. Faible au départ la quantité ajoutée est de plus en plus grande.

Sinon, dis-moi Marty, tu te rappelles être déjà allé dans une salle de cinéma pour découvrir que cette dernière est à moitié pleine ? Comment tu te sentais ? Tu étais à l'aise, tu avais de la place, tout allait bien ? Si vous aviez été des bactéries, d'après toi, qui aurait eu le courage de tirer la sonnette d'alarme pour prévenir que dans une minute, la salle serait comble, l'air irrespirable etc.

Bien sûr, le cas est ici extrême mais bon, pense aux histoires de doublement de population en 10 ans dans une ville quand la croissance est de 7%. Qui, 10 ans en avance, va crier au loup pour dire qu'il faut, dès maintenant se mettre à chercher des budgets puis lancer les travaux pour construire de nouvelles stations d'épuration, construire des maternelles, des écoles et des lycées, revoir l'accès à la ville par les autoroutes etc. Tout le monde s'en fout. On est bien, y a de la place, le maire ne pense qu'à sa réélection de l'année prochaine, le reste on verra plus tard.

Un dernier mot... Tu es une bactérie, tu rentres dans la salle de cinéma et la salle est remplie au quart. On est laaaaarge, la salle est vide aux 3/4. Combien de temps il te reste avant que vous soyez les unes sur les autres ? 2 minutes. Oui mon gars, 2 petites minutes. Et tu crois que tu vas te lever pour aller prévenir la direction que dans 2 minutes ça va être l'émeute, que les bactéries vont se battre pour les sièges etc. ?

Imagine maintenant le cas où tu rentres à 9H55. La salle est vide à 96% (voir le tableau ci-dessous). Est-ce qu'à ce moment-là tu peux imaginer que dans 5 minutes ça va être la guerre pour la ressource "fauteuil" dans la salle de cinéma ?

Tiens, regardes attentivement le tableau ci-dessous :

| Heure | % de remplissage de la salle | Espace vide |
| --- | --- | --- |
| 10H00 | 100% plein | 0 |
| 09H59 | 1/2 - 50% plein | 1/2 vide - Vide à 50% |
| 09H58 | 1/4 - 25% plein | 3/4 vide - Vide à 75% |
| 09H57 | 1/8 | 7/8 vide - Vide à 87% |
| 09H56 | 1/16 | 15/16 vide - Vide à 93% |
| 09H55 | 1/32 | 31/32 vide - Vide à 96% |
| 09H54 | 1/64 | 63/64 vide - Vide à 98% |

À quelle heure tu prends conscience qu'il va y avoir un problème de gestion de la ressource "fauteuil" ?

Pour être complet, la fin de l'histoire originale des bactéries se poursuit ainsi. On ne sait pas pourquoi mais une bactérie nommée Colomb sort de la bouteille, explore les alentours et revient ensuite vers ses pairs pour leur annoncer, à 10H00, une excellente nouvelle : Hé les gars, j'ai résolu notre problème de surpopulation, j'ai trouvé 3 nouvelles bouteilles vides. C'est top, non ?

Question : Marty, en tant que bactérie, il nous reste combien de temps ?

Mamie, la situation n'est pas si top que ça. Il ne nous reste que 2 minutes. À 10H00 la bouteille est pleine, à 10H01, 2 bouteilles sont pleines et à 10H02 les 4 bouteilles sont pleines. Mais bon, tes histoires de bouteilles et de bactéries, tout ça, c'est très théorique.

Bien sûr, Marty, c'est une fable mais il ne faut pas se leurrer mon petit gars. Tu peux prendre les pourcentages que tu veux, on parle de croissances exponentielles. Et qu'il s'agisse d'eau potable, de pétrole, de population... Les temps de doublement vont varier (70 ans, 1 siècle, 5 minutes...), les pourcentages paraîtront plus ou moins innocents (1%, 3%, 5%...) mais fondamentalement ce sont tous, toujours, des problèmes de croissance exponentielle.

Ton père (pauvre garçon) est directeur commercial. Tu crois que s'il annonce fièrement que l'année prochaine il va s'attacher à consolider sa position auprès des clients existants et faire 0% de croissance avec son équipe il va rester longtemps en place ? Le conseil d'administration ne veut rien entendre en dessous de 15% de croissance par an et pour les banques auprès desquelles sa boîte a des emprunts c'est encore pire.

On est piqué à la croissance : que ce soit à propos des salaires, du nombre de télés dans la maison... On en veut plus, toujours plus. On veut "progresser" et depuis trop longtemps nos politiques (qui ont, eux aussi, les mains liées par les banques car les mairies, les régions, le pays, l'Europe... contractent des prêts avec des taux d'intérêt) ont fait du mot "croissance" un synonyme du mot "progrès". Du coup, si tu proposes de réfléchir au coup d'après, de lever le pied, tu es "has-been", tu prônes la décroissance, tu veux nous voir revenir à l'âge de pierre et porter des peaux de bêtes etc.

Bref, pas simple de se faire entendre quand les gens n'ont toujours pas compris que ces histoires de pourcentages c'étaient toujours des histoires de croissances exponentielles et que ces dernières ne sont tout simplement pas soutenables dans un monde aux ressources finies (quand il n'y a plus de cuivre, il n'y a plus de cuivre. Point).


<!-- ###################################################################### -->
### Note
{: .no_toc }

À l'occasion lis ou relis [Projet Dernière Chance](https://www.amazon.fr/Projet-Derni%C3%A8re-Chance-Andy-Weir/dp/B0B5KP9NCL){:target="_blank"}. Comme [Seul sur Mars](https://amzn.eu/d/0hY8BV9D){:target="_blank"}, j'avais bien aimé. En tout cas, tu retrouveras ce genre de calculs quand ils discutent de la multiplication des astrophages tous les 8 jours et que sur le porte-avions chinois ils déterminent qu'avec un mois de plus ils devraient produire ce dont ils ont besoin.

<figure style="max-width: 225px; margin: auto; text-align: center;">
<img
    src="./assets/image-68.webp"
    alt="Couverture du roman Projet Dernière Chance d'Andy Weir : un astronaute en combinaison blanche flotte, relié par un câble, sur fond doré et noir"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Projet Dernière Chance - Andy Weir</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Le sixième challenge de Mamie - L'échiquier de Sissa

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-63-1.webp"
    alt="Échiquier en bois avec 1 grain de riz sur la première case puis 2, 4, 8 et 16 sur les cases suivantes"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'échiquier de Sissa : on double à chaque case</figcaption>
</figure>


À ce propos Marty je voudrais être sûr que tu as bien compris ce qu'est une croissance exponentielle. Tu es d'accord avec moi que, quel que soit le pourcentage de croissance annuel, dans plus ou moins longtemps, il y aura un moment où on aura doublé la mise. OK ? Alors, laisse-moi te raconter l'histoire de [l'échiquier de Sissa](https://fr.wikipedia.org/wiki/Probl%C3%A8me_de_l%27%C3%A9chiquier_de_Sissa){:target="_blank"}.

Enjolive ça comme tu veux avec tes potes à l'école mais, en gros, un prince est tellement content du boulot que vient de faire l'un de ses arpettes qu'il lui propose de choisir sa récompense. Le gars regarde autour de lui, repère un échiquier et dit : sur la première case vous allez faire déposer un grain de blé, 2 sur la seconde, 4 sur la troisième... Et ce, jusqu'à ce que toutes les cases aient leur lot de grains de blé. Telle sera ma récompense.

Bien sûr c'est une fable, une parabole, mais est-ce que tu comprends qu'on peut la regarder comme un problème de croissance à 100% ?

Oui, c'est clair pour moi. On double à chaque case, tout se passe donc comme si on avait une croissance de 100%.

Au fait, Marty, tu comprends bien que lorsqu'on dit "augmentation de 300%", cela revient à multiplier par 4 la quantité de départ et donc ici, si on fait 100% de croissance ça double. Tu peux me l'expliquer avec tes mots ?

En fait, si on a +300% d'augmentation on peut écrire :

$$V_f = V_0 + V_0 \cdot 300\% $$

$$V_f = V_0 \cdot (1 + 300\%)$$

$$V_f = V_0 \cdot (1 + 3)$$

$$V_f = V_0 \cdot 4 $$

En conclusion, si on dit augmentation de "$$x\%$$" cela revient à multiplier la quantité initiale par $$(1 + \frac{x}{100})$$.

Ici on a 100% d'augmentation donc on multiplie par 2.

OK, j'ai une autre question pour toi. Combien y a-t-il de grains de blé sur la dernière case ?

Facile. On a 100% de croissance, une valeur initiale de 1 et 63 cases à remplir donc :

$$V_f = V_0 \cdot (1 + 100\%)^{63}$$

$$V_f = 1 \cdot (1 + 1)^{63}$$

$$V_f = 2^{63} = 9223372036854775808 = 9.22 \cdot 10^{18}$$

Ah oui, quand même... Respect.

Marty, on estime qu'un grain de blé pèse [0.05 g](https://seppi.over-blog.com/2017/08/les-mathematiques-du-ble-et-du-pain.html){:target="_blank"}. Donc on a $$9.22 \cdot 10^{18} \cdot 0.05 = 4.61 \cdot 10^ {17}$$ grammes. Une tonne c'est 1 000 kg, c'est donc $$10^6$$ grammes. Pour finir, sur la dernière case il y a $$4.61 \cdot 10^ {11}$$ tonnes de blé ou $$4.61 \cdot 10^ {5}$$ millions de tonnes de blé. Si on considère [qu'on produit](https://www.yara.fr/fertilisation/solutions-pour-cultures/ble/production-mondiale-ble/){:target="_blank"} 700 millions de tonnes de blé par an c'est environ 660 ans de production annuelle qu'il faut déposer sur la dernière case. Du délire... Et je ne te parle même pas du total de tout ce qui a été déposé sur les autres cases...

Le drame des croissances exponentielles c'est qu'on commence avec 1 ou 2 grains de blé et qu'on termine avec 1000 fois la production annuelle... Oui oui, je sais on vient de montrer que c'était 660 mais bon 1000 permet de fixer les idées. Faut vraiment en être conscient si on ne veut pas raconter de bêtises ou demander n'importe quoi à la planète.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Le septième challenge de Mamie - Plus que tout ce qui précède

Marty, on n'en a pas terminé avec l'échiquier mais, comme je n'ai pas envie que tu me dises que "tout ça c'est très théorique" on va parler production. Choisis ce que tu veux : pétrole, cuivre, farine, motos... Peu importe. De plus, je te propose de prendre 5% de croissance annuelle et comme valeur de départ, on va prendre 100 si cela ne te fait rien. Tiens, j'ai préparé ce tableau prévisionnel pour toi.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-57.webp"
    alt="Tableau Excel d'une production qui croît de 5% par an : 100 l'année 0, 105 l'année 1, 162,89 l'année 10 et 411,61 l'année 29"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Une production qui croît de 5% par an double tous les 14 ans environ</figcaption>
</figure>


Tu remarques que je suis allée jusqu'à l'année 29 car elle correspond à la deuxième période de doublement de la valeur initiale. En effet si tu divises 70 par 5 tu trouves 14. Dans le tableau ci-dessus à T=15 on a bien doublé la valeur initiale et en T=29 on l'a quadruplée. C'est bon pour toi ? OK, on continue.

Question : quelle est la somme des valeurs entre l'indice 0 et l'indice n ? Cela n'a rien à voir avec les pourcentages, mais on en a besoin pour la suite. Aie confiance, crois en moi...

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-63.webp"
    alt="Kaa, le serpent du Livre de la jungle de Disney, enroulé autour de Mowgli, pour illustrer Aie confiance"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Aie confiance, crois en moi...</figcaption>
</figure>

Heu là... Ça me rappelle un truc mais je sais plus quoi. On avait vu ça avec les suites, les suites géométriques je crois. Ah oui, ayé, ça me revient.

Je pars de ce que je sais, soit :

$$V_n = V_0 \cdot (1 + 5\%)^n$$

Ce que je peux encore écrire sous la forme :

$$V_n = V_0 \cdot q^n$$

Comme ça, ça ressemble à une suite géométrique comme on a l'habitude de les voir. Il faudra juste ne pas oublier que :

$$q = 1 + 5\%$$

Maintenant, ce que tu me demandes c'est de calculer la somme suivante :

$$S_n = V_0 \cdot q^0 + V_0 \cdot q^1 + \ldots + V_0 \cdot q^n$$

C'est bien ça que tu veux que je calcule ?

Oui, oui, c'est exactement ça.

Du coup, la ruse pour s'en sortir c'est d'écrire et de raisonner sur les deux lignes suivantes.

$$S_n = V_0 \cdot q^0 + V_0 \cdot q^1 + \ldots + V_0 \cdot q^n$$

$$q \cdot S_n = V_0 \cdot q^1 + \ldots + V_0 \cdot q^n + V_0 \cdot q^{n+1}$$

Là, ce n'est pas bien aligné et on ne voit pas vraiment bien mais il faut remarquer que dans les 2 sommes $$S_n$$ et $$q \cdot S_n$$ il y a énormément de termes en commun. Du coup on peut les faire disparaitre si on soustrait une ligne de l'autre. Par exemple, si je soustrais la première de la seconde je peux écrire :

$$q \cdot S_n - S_n = V_0 \cdot q^{n+1} - V_0 \cdot q^0$$

C'est magique ! Tous les termes ont disparu. Allez, je continue et je remplace le $$ \cdot q^0$$ par 1 que je fais disparaître. Il vient :

$$q \cdot S_n - S_n = V_0 \cdot q^{n+1} - V_0$$

Je mets en facteur les termes qui sont répétés :

$$S_n \cdot (q -1) = V_0 \cdot (q^{n+1} - 1)$$

Pour finir je trouve :

$$S_n = V_0 \cdot \frac{(q^{n+1} - 1)}{q -1}$$

Très bien Marty. Peux-tu vérifier ton résultat avec une calculatrice et mon tableau Excel. Ce n'est pas une preuve mais c'est rassurant et satisfaisant. Prends $$n=18$$ par exemple.

Avec la formule j'écris :

$$S_{18} = V_0 \cdot \frac{(q^{19} - 1)}{q -1}$$

Comme on a dit que $$V_0=100$$ et que $$q=1.05$$ j'écris :

$$S_{18} = 100 \cdot \frac{(1.05^{19} - 1)}{1.05 -1}=3053.90$$

Dans Excel ça va beaucoup plus vite, je sélectionne les cellules de $$n=0$$ à $$n=18$$ et je lis directement le résultat en bas dans le bandeau noir :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-58.webp"
    alt="Tableau Excel avec les valeurs des années 0 à 18 sélectionnées : la barre d'état affiche Somme : 3053,90"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Excel confirme : de l'année 0 à l'année 18, la somme vaut 3053,90</figcaption>
</figure>


3053.90. Ouf l'honneur est sauf, on trouve la même valeur.

Bien Marty. J'aurais pu commencer par ça mais bon, maintenant, je te pose la même question mais pour la somme des valeurs comprises entre $$n_1$$ et $$n_2$$.

Je veux bien Mamie, mais bon, je crois qu'on s'éloigne "grave" des histoires de pourcentages. Toutefois, je me dis que ça peut aller vite ton histoire car je pense que, là aussi, il y a un motif, un pattern. Allez, je n'hésite pas et je me lance. On avait écrit :

$$S_n = V_0 \cdot \frac{(q^{n+1} - 1)}{q -1}$$

Quand les indices vont de 0 à $$n$$. Je te propose donc :

$$S_{n1-n2} = V_0 \cdot \frac{(q^{n_2+1} - q^{n_1})}{q -1}$$

Quand les indices vont de $$n_1$$ à $$n_2$$.

En fait je me dis que le $$q^{n+1} - 1$$ de la première somme peut être réécrit sous la forme $$q^{n+1} - q^0$$. Là, je vois que les indices de départ et d'arrivée se retrouvent comme exposants et j'en déduis la formule pour les indices $$n_1$$ et $$n_2$$.

Pas mal raisonné Marty. Afin d'assurer le coup, fais le calcul à la main et avec Excel pour les indices 3 et 10 par exemple.

OK. Je vais vite mais la formule devient :

$$S_{n1-n2} = V_0 \cdot \frac{(q^{n_2+1} - q^{n_1})}{q -1}$$

$$S_{3-10} = 100 \cdot \frac{(1.05^{11} - 1.05^{3})}{1.05 -1} = 1105.43$$

Avec Excel voilà ce que je vois

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-59.webp"
    alt="Tableau Excel avec les valeurs des années 3 à 10 sélectionnées : la barre d'état affiche Somme : 1105,43"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Excel confirme : de l'année 3 à l'année 10, la somme vaut 1105,43</figcaption>
</figure>


On retrouve bien les mêmes valeurs. Ce n'est pas une preuve mais ça sent bon. Heu... Mamie on peut revenir aux croissances exponentielles ?

Oui, oui justement, on y revient. Compte tenu de ce que tu viens de retrouver, peux-tu me démontrer que le total de la production pendant une période de doublement est toujours supérieur à ce qui a été produit depuis la nuit des temps jusqu'au début de la période en question ?

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-64.webp"
    alt="Les Inconnus dans le sketch Télémagouille : l'animateur, fiches en main, face à un candidat en chemise jaune qui demande de répéter la question"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Vous pouvez répéter la question ?</figcaption>
</figure>


Heu... Pouvez répéter la question ?

Tiens Marty, j'ai remanié mon tableau de valeurs :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-60.webp"
    alt="Tableau Excel de production à 5% : années 0 à 14 en jaune, somme 2157,86, puis années 15 à 28 en vert, somme 4074,41, presque le double"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La seconde période de doublement produit presque deux fois plus que tout ce qui précède</figcaption>
</figure>


Par exemple, je te demande de me prouver que la production entre $$n=15$$ et $$n=28$$ (la seconde période de doublement) est supérieure à tout ce qui a été produit entre les indices $$n=0$$ et $$n=14$$. Bien sûr, j'attends une démonstration générale, pas un cas particulier.

OK... Je le redis avec mes mots pour être sûr d'avoir compris. Tu veux que je compare tout ce qui est produit pendant une période de doublement de valeur avec tout ce qui a déjà été produit avant cette même période de doublement.

Exactement !

Hmmm... Qu'est-ce que je sais ? Mais oui, mais c'est bien sûr, je vais utiliser ce que je viens de faire et on va comparer les sommes de $$n=0$$ à $$n_1$$ avec la somme de $$n_1+1$$ à $$n_2$$. Il faudra garder en tête qu'à l'indice $$n_2$$ la valeur produite est le double de la valeur produite à l'indice $$n_1$$. Voilà ce que j'ai en tête :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-61.webp"
    alt="Bande de cases : de 0 à n_1 en jaune, puis de n_1+1 à n_2 en vert, pour comparer les deux sommes"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les deux sommes à comparer : avant et pendant la période de doublement</figcaption>
</figure>


Du coup, ce qui a été produit depuis la nuit des temps c'est la somme de 0 à n1. Elle vaut :

$$S_{n1} = V_0 \cdot \frac{(q^{n_1+1} - 1)}{q -1}$$

Ensuite la somme de n1+1 à n2 vaut :

$$S_{n1+1-n2} = V_0 \cdot \frac{(q^{n_2+1} - q^{n_1+1})}{q -1}$$

Maintenant il faut vérifier que l'on a :

$$V_0 \cdot \frac{(q^{n_1+1} - 1)}{q -1} < V_0 \cdot \frac{(q^{n_2+1} - q^{n_1+1})}{q -1}$$

On peut déjà commencer par faire le ménage et comme $$V_0$$ n'est pas nul, on peut diviser à droite et à gauche par cette valeur. Ensuite on peut virer le $$q-1$$ qu'on retrouve dans les dénominateurs. Il ne reste plus que :

$$q^{n_1+1} - 1 < q^{n_2+1} - q^{n_1+1}$$

Je regroupe les termes de même puissance :

$$2 \cdot q^{n_1+1} - 1 < q^{n_2+1}$$

Et là... Là, je sèche un petit peu. Sauf que... Sauf que je connais une relation entre $$q^{n_1}$$ et $$q^{n_2}$$. En effet on a :

$$V_0 \cdot q^{n_2} = 2 \cdot V_0 \cdot q^{n_1}$$

Cela traduit juste le fait que la valeur en $$n_2$$ vaut deux fois la valeur en $$n_1$$. Je commence par supprimer $$V_0$$ et il vient :

$$q^{n_2} = 2 \cdot q^{n_1}$$

Comme dans l'inégalité précédente je me retrouve avec $$q^{n_1+1}$$ et des $$q^{n_2+1}$$, je vais multiplier à gauche et à droite par $$q$$ et l'égalité devient :

$$q^{n_2+1} = 2 \cdot q^{n_1+1}$$

J'avais cette inégalité :

$$2 \cdot q^{n_1+1} - 1 < q^{n_2+1}$$

Si je remplace $$q^{n_2+1}$$ par sa valeur alors on a :

$$2 \cdot q^{n_1+1} - 1 < 2 \cdot q^{n_1+1}$$

Et ça c'est tout le temps vrai. En langage compliqué par les indices et les exposants ça veut dire que 2 bananes moins 1 c'est inférieur à 2 bananes. Bref, CQFD.


<!-- ###################################################################### -->
### Le truc à retenir
{: .no_toc }

*Ne pas oublier la grosse voix* 😊.

**Durant une période de doublement de production, on produit plus que tout ce qui a été produit avant cette même période.**

Il faut vraiment garder ça en tête, c'est important. Regardez cette [vidéo](https://www.youtube.com/live/FkiMqLD3_YQ?feature=share&t=436){:target="_blank"} par exemple.

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/FkiMqLD3_YQ?start=436"
    title="Effondrement : notre civilisation au bord du gouffre ? Aurore Stéphant [EN DIRECT]"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Effondrement : notre civilisation au bord du gouffre ? Aurore Stéphant [EN DIRECT]
</figcaption>
</figure>


Cela permet aux politiques et aux journalistes de faire des gros titres alarmistes mais en fait ce type d'annonce n'est qu'une conséquence de la nature exponentielle de la croissance commentée. Il y a donc des cas où il faut rester impassible (car on sait d'où ça vient et que cela n'a rien de magique) et d'autres où il faut carrément remettre son interlocuteur en place tout simplement parce qu'il dit des choses qui sont des aberrations.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

Dans l'[Épisode 02]({%link docs/03_maths/002_pourcentages/pourcentages_02.md%}), on applique tout ça aux ressources non renouvelables : le pétrole, le cuivre, et ce que deviennent "100 ans de réserves" quand la consommation augmente de 1% par an.
