---
published: true
author: 40tude
lang: fr
layout: default
title: "Intérêts composés : montant, taux ou durée, quel levier ? - 00"
description: "Marty, 18 ans, reçoit un PEA Jeune. Avec sa Mamie, il retrouve la formule du gain des intérêts composés et la teste en Python."
image: docs/03_maths/022_interets_composes/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Maths"
# nav_order: 36
math: mathjax
date:               2026-11-10 11:00:00
# last_modified_date is updated by .git/hooks/pre-commit
last_modified_date: 2026-12-13 18:16:29
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Épisode 00
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **5 épisodes**. Le lendemain de ses 18 ans, Marty passe la matinée chez Mamie avec son PC : intérêts composés, dérivées partielles, élasticités, frais, PEA Jeune et retraite, tout est vérifié en Python.
>
> * [Épisode 00]({%link docs/03_maths/022_interets_composes/interets_composes.md%}) **(vous êtes ici)** : la formule du gain $$G = M [(1+r)^n - 1]$$, le PEA Jeune et les premiers tests en Python en doublant chaque paramètre.
> * [Épisode 01]({%link docs/03_maths/022_interets_composes/interets_composes_01.md%}) : les dérivées partielles du gain par rapport au montant, au rendement et à la durée, et ce que dit chaque tangente.
> * [Épisode 02]({%link docs/03_maths/022_interets_composes/interets_composes_02.md%}) : les élasticités, pour comparer les trois leviers en relatif : rendement et durée font presque jeu égal.
> * [Épisode 03]({%link docs/03_maths/022_interets_composes/interets_composes_03.md%}) : les frais composés, le contrat de la mère de Jennifer, puis le PEA Jeune de Marty, les ETF et le CAGR.
> * [Épisode 04]({%link docs/03_maths/022_interets_composes/interets_composes_04.md%}) : l'inflation, les euros constants, un DCA de 1 % du salaire, les retraits à la retraite, puis la conclusion de la série.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Marty a 18 ans et un PEA Jeune : une enveloppe fiscale qui permet, entre autres, d'acheter des actions.
* Le gain d'un placement s'écrit $$G = M [(1+r)^n - 1]$$. Le montant $$M$$ agit de façon linéaire, le rendement $$r$$ et la durée $$n$$ de façon explosive.
* Avec Python on vérifie que doubler la mise double le gain (9 000 €). Doubler le rendement ou la durée le multiplie par six (27 000 € et 29 000 €).
* Pour quantifier l'influence de chaque paramètre, il faudra des dérivées partielles.



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="Une surface de gain en 3D projetée en hologramme, avec ses dérivées partielles"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Le gain, une surface à plusieurs paramètres</figcaption>
</figure>








<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Prérequis

* Normalement un niveau de maths de terminale scientifique devrait suffire
* Si par moment, vous pensez que vous êtes dépassé, sautez la série d'égalités, rejoignez le prochain paragraphe. J'essaie à chaque fois d'expliquer en français ce que nous racontent les équations. Vous en retiendrez toujours quelque chose.
* Je vous conseille très sérieusement d'avoir lu cette [page]({%link docs/03_maths/002_pourcentages/pourcentages.md%}){:target="_blank"} **AVANT** de commencer à lire celle-ci.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À propos du notebook Python

Sur les liens suivants, faites un clic droit et choisissez l'option "Enregistrez le lien sous".

* Le notebook qui accompagne ce billet c'est [interets_composes.ipynb](assets/interets_composes.ipynb){:target="_blank"}
* Prenez le temps de lire le fichier [README.md](assets/README.md){:target="_blank"} qui contient les instructions pour installer tout ce dont vous avez besoin pour pouvoir exécuter le notebook Python dans la joie et la bonne humeur. Je ne peux pas le faire à votre place. Je ne fais aucune supposition sur les outils dont vous disposez déjà. Du coup, j'explique comment installer `VSCode`, `uv`, etc.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Introduction

Y a deux ans, j'étais allé chez Mamie et à l'occasion de mon 16e anniversaire on avait fêté ce dernier à sa manière. Je vais pas me plaindre, j'étais sorti de là avec 5 500 € de plus sur mon compte. Si tu ne me crois pas, ou si tu te poses des questions à propos des pourcentages, va lire cet [excellent article]({%link docs/03_maths/002_pourcentages/pourcentages.md%}){:target="_blank"}.

Cette année c'est bizarre. Comme mon école est loin et que je ne rentre plus à la maison qu'un week-end sur deux, on a fêté mes 18 ans en petit comité avec un peu de retard. Ensuite, assez tard dans la soirée Mamie m'a envoyé un message WhatsApp un peu énigmatique me demandant de venir la voir ce matin à 10:00 avec mon PC portable…

Je suis très proche de ma grand-mère alors ni une ni deux, à 10:00 pétante, je sonne à sa porte.

Salut Marty chéri. Je sais que tu as un truc de prévu ce midi avec tes potes alors, on va faire court et efficace. Tiens, prends un café et assieds-toi là. Alléluia, il va pleuvoir des grenouilles demain mais pour une fois ton père m'a écouté… La semaine dernière il t'a ouvert un [PEA Jeune](https://www.yomoni.fr/apprendre/pea-jeune){:target="_blank"}. En deux mots c'est une enveloppe fiscale. Arrête de me regarder avec ces yeux-là, tu vas voir c'est simple. En gros, tu vas pouvoir l'utiliser pour acheter, entre autres, des actions. Tu ne pourras pas y déposer plus de 20 k€ mais même si un jour tes intérêts font que la somme montant+dividende va au-delà de ce montant, ce ne sera pas un problème. En effet, seuls les versements sont limités à 20 k€, pas la somme totale. Mais bon, à ce stade on s'en fout car à mon avis tu ne seras pas concerné. Quand tu quitteras fiscalement le foyer fiscal de tes parents (t'es pas un Tanguy, rassure-moi, tu vas partir avant tes 25 ans) il sera automatiquement transformé en PEA. Là ce sera cool car il ne perdra pas son antériorité, tu pourras le garder toute ta vie, y déposer jusqu'à 150 k€ et comme il aura plus de 5 ans, les taxes à payer quand tu sortiras de l'argent seront, un peu, allégées.

Ok Mamie, super, mais j'ai rien compris…

T'es bien le fils de ton père ! Gentil mais il percute pas vite. Bon, alors là tout de suite ce qu'il faut que tu retiennes c'est que tu as un compte, que tu peux acheter des actions, laisser l'argent travailler pour toi, etc.

Moi, ce que je veux voir avec toi ce matin, c'est comprendre comment ça marche afin que tu puisses en tirer le meilleur. Et tu vas voir que c'est encore une question d'intérêts composés.

Alors mon p'tit gars… Est-ce que tu te rappelles le marché que je t'avais proposé y a 2 ans et le raisonnement que tu avais dû poser afin de me répondre ? Tu avais le choix entre 1 000 € tout de suite ou la somme correspondant à 1 000 € placés à 5 % pendant 35 ans.

Tu m'étonnes. Bien sûr que je m'en rappelle. Je crois que c'est LA formule que je n'oublierai jamais…




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## La formule

C'était un truc du style :

$$V_n = V_0 \cdot (1 + 5\%)^n$$

Dans lequel $$V_n$$ c'était la valeur au bout de $$n$$ années, $$V_0$$ le montant initial et $$n$$ le nombre d'années. Tu vois, je m'en rappelle comme si c'était hier. Mais bon pourquoi tu me poses la question ?

Patience petit Padawan… Bon, est-ce que tu peux m'écrire la formule qui donne le gain au bout de $$n$$ années ?

Ben oui… Je vais partir de l'égalité précédente. Ensuite, j'ai envie d'écrire un truc du style :

$$
\begin{align*}
\textrm{Montant final} &= \textrm{Montant initial} \cdot (1 + 5\%)^n \\
\textrm{Gain} &= \textrm{Montant final} - \textrm{Montant initial} \\
\textrm{Gain} &= \textrm{Montant initial} \cdot (1 + 5\%)^n - \textrm{Montant initial} \\
G &= M \cdot (1 + 5\%)^n - M \\
G &= M [(1 + 5\%)^n - 1] \\
G &= M [(1 + r\%)^n - 1] \\
G &= M [(1 + r)^n - 1]
\end{align*}
$$

Où $$M$$ est le montant initial, $$r$$ le rendement annuel et $$n$$ le nombre d'années.

OK Marty. Imagine que pour tes 18 ans je te donne 1000 € à placer sur ton PEA Jeune. Non, non ne me remercie pas car tu ne les as pas encore gagnés. J'imagine que dans ton école vous apprenez à écrire des scripts en Python. Si c'est pas le cas, sors de cette maison, je te déshérite, ha ! ha ! ha ! Plus sérieusement, ouvre ton PC et écris-moi un script de 3 lignes qui calcule le gain au bout de 35 ans de tes 1 000 € placés à 5 %.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img01.webp"
    alt="Un jeune homme en doudoune rouge tape sur un ordinateur portable, sa grand-mère le regarde en souriant"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Marty, son PC et sa Mamie : les travaux pratiques commencent</figcaption>
</figure>


OK… Du coup, j'ouvre mon PC puis VSCode et dans un notebook que je nomme `interets_composes.ipynb` j'écris :

```python
M = 1_000  # mise initiale (EUR)
r = 0.05   # rendement annuel
n = 35     # nombre d'années

G = M * ((1 + r) ** n - 1)

print(f"Montant final : {M + G:,.2f} €".replace(",", " "))
print(f"Gain          : {G:,.2f} €".replace(",", " "))
```

À l'exécution, je vois :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img02.webp"
    alt="Calcul du gain de 1 000 € placés à 5% sur 35 ans"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le cas de référence : environ 4 516 € de gain en 35 ans</figcaption>
</figure>

Mamie, c'est pas pour me vanter mais l'honneur est sauf. On retrouve bien les 5 500 € de mes 16 ans mais ici comme on imagine que la mise de fond est de 1 000 €, à la fin le gain est de 4 500 € environ.

Bien, bien, bien… Je vois que tu as au moins appris 1 ou 2 trucs dans ton école. Est-ce que tu peux afficher tout ça dans un graphe s'il te plaît ?

Tes désirs sont des ordres…

```python
import matplotlib.pyplot as plt

M = 1_000  # mise initiale (€)
r = 0.05   # rendement annuel
N = 35     # duree max (annees)

annees = list(range(N + 1))
gains = [M * ((1 + r) ** n - 1) for n in annees]

fig, ax = plt.subplots(figsize=(9, 5))
ax.plot(annees, gains, marker='o', markersize=3)
ax.set_xlabel("Années")
ax.set_ylabel("Gain (€)")
ax.set_title(f"Évolution du gain de {M:,.2f} € placés à {r:.0%} sur {N} ans".replace(",", " "))
ax.grid(True, alpha=0.3)
fig.tight_layout()
plt.show()

```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img03.webp"
    alt="Évolution du gain de 1 000 € placés à 5% sur 35 ans"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le gain grossit lentement au début, puis de plus en plus vite</figcaption>
</figure>



Super. Maintenant, on peut commencer à discuter. Tiens, affiche-moi les 3 graphes quand on double
1. le montant initial (2 000 € au lieu de 1 000 €)
1. le rendement (10 % au lieu de 5)
1. la durée (70 ans au lieu de 35)

Voilà ce que je vois. Respectivement 9 000 €, 27 000 € et 29 000 €.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img04.webp"
    alt="Évolution du gain de 2 000 € placés à 5% sur 35 ans"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Doubler la mise double le gain : environ 9 000 €</figcaption>
</figure>

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img06.webp"
    alt="Évolution du gain de 1 000 € placés à 10% sur 35 ans"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Doubler le rendement multiplie le gain par six : environ 27 000 €</figcaption>
</figure>

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img05.webp"
    alt="Évolution du gain de 1 000 € placés à 5% sur 70 ans"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Doubler la durée multiplie le gain par six et demi : environ 29 000 €</figcaption>
</figure>


Et du coup Marty, qu'est-ce qui te vient en tête ?

J'ai pas l'impression que doubler la mise au départ soit si intéressant. En fait si, c'est rentable, car on gagne 2 fois plus (9 k au lieu de 4.5 k) mais bon c'est linéaire.

Dans les autres cas, c'est une tout autre histoire. Au bout de 70 ans, troisième cas, j'aurai une hanche en titane, plus de dents mais je pourrai m'acheter une Rolex avec les 29 k€ de gains mais…

Le mieux, c'est peut-être le compromis du second cas et trouver un placement qui double les intérêts. Dans ce cas à 53 ans ($$18+35=53$$) je pourrai m'acheter et profiter pendant quelques années encore d'une très belle moto à 27 000 balles.

Tu es mon digne petit-fils. Oui, il y a 3 paramètres indépendants dans ton équation et en jouant sur les valeurs, on voit que certains ont plus d'influence que d'autres. Alors… Commence pas à faire ta mijaurée ou ton wokiste de base. Imagine… Imagine que tu te balades sur une plage et qu'en marchant, tu rattrapes une fille que tu vois de dos. Qu'est-ce qui va faire que tu vas vouloir engager la conversation avec elle ? La longueur des cheveux, ses fesses, son bronzage… Bon ben voilà, t'as tout compris. Là aussi y a plusieurs paramètres indépendants mais certains sont plus importants que d'autres.

Du coup, la question à 1 M$ c'est : est-ce que tu es capable d'aller plus loin que les tests de doublement de valeur qu'on vient de faire et de retrouver, par calcul, l'influence de chacun des 3 paramètres ?

Mouai… Normalement c'est possible. On a vu ça en physique et mon prof qui lui n'est pas un obsédé avait un exemple tout aussi pertinent. Il disait : imaginez que vous êtes au sommet d'une petite colline avec votre snowboard. Le terrain c'est une surface dont l'altitude est une fonction de $$x$$ et de $$y$$, un truc du style $$z = f(x, y)$$. Du coup si tu pars vers le nord, $$x$$ ne change pas, seul $$y$$ varie et la pente est peut-être douce. Si tu pars vers l'ouest, $$y$$ ne change pas, seul $$x$$ varie et la pente est peut-être plus prononcée, et c'est donc plus de fun assuré (In tartiflette we trust !). Du coup les gars, pas de panique, calculer une dérivée partielle ça revient à étudier la formule initiale en bloquant tous les paramètres sauf un et à regarder alors ce qui se passe.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img07.webp"
    alt="Un snowboardeur au sommet d'une colline enneigée, une flèche jaune vers le nord (+y) et une flèche rouge vers l'ouest (+x)"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Dérivées partielles en snowboard : on ne fait bouger qu'une coordonnée à la fois</figcaption>
</figure>

Allez, c'est parti.


<!-- ###################################################################### -->
### Ce qu'il faut retenir
{: .no_toc }

1. Le gain d'un placement à intérêts composés s'écrit $$G = M \left[ (1+r)^n - 1 \right]$$ avec $$M$$ le montant initial, $$r$$ le rendement annuel (0.05 pour 5 %) et $$n$$ le nombre d'années.

1. Les 3 paramètres n'ont pas la même influence sur le gain. Le montant a une influence linéaire. Le rendement et la durée semblent avoir un effet beaucoup plus important mais similaire entre eux.

1. Pour quantifier l'influence de chaque paramètre on va devoir calculer les dérivées partielles.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

Mamie veut des chiffres, pas des impressions. Dans l'[épisode 01]({%link docs/03_maths/022_interets_composes/interets_composes_01.md%}), Marty sort l'artillerie : une colline, un snowboard et trois dérivées partielles aux comportements très différents pour le montant, le rendement et la durée.




----

| Épisode précédent | Épisode suivant |
|:---|---:|
|  | [Épisode 01 : Les dérivées partielles →]({%link docs/03_maths/022_interets_composes/interets_composes_01.md%}) |
