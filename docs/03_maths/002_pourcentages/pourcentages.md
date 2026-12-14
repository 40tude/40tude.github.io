---
published: true
author: 40tude
lang: fr
layout: default
title: "Pourcentages, croissance, gestion des ressources - 00"
description: "Mamie, Marty et 1 000 € placés à 5% pendant 35 ans : ce que veut vraiment dire un pourcentage, les intérêts composés et la règle du 70."
image: docs/03_maths/002_pourcentages/assets/image-50.webp
twitter:
  card: summary_large_image
parent: "Maths"
nav_order: 2
math: mathjax
date: 2023-03-21 23:27:31
last_modified_date: 2026-12-12 21:38:33
---






# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }






## Épisode 00
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **3 épisodes**. Le jour de ses 16 ans, Marty passe l'après-midi chez Mamie, qui lui lance défi sur défi avec un papier, un stylo et quelques formules simples.
>
> * [Épisode 00]({%link docs/03_maths/002_pourcentages/pourcentages.md%}) **(vous êtes ici)** : ce que veut dire un pourcentage, les intérêts composés, le temps de doublement et la règle du 70.
> * [Épisode 01]({%link docs/03_maths/002_pourcentages/pourcentages_01.md%}) : des bactéries dans un bocal, l'échiquier de Sissa et ce que l'on produit pendant une période de doublement.
> * [Épisode 02]({%link docs/03_maths/002_pourcentages/pourcentages_02.md%}) : les ressources non renouvelables, du pétrole au cuivre, puis le récapitulatif et la conclusion de la série.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Quand on lit 5%, il faut lire $$\frac{5}{100}$$ et toujours se demander "**de quoi ?**".
* Avec une croissance de $$x\%$$ par an, au bout de $$n$$ années on a $$V_n = V_0 \cdot (1 + x\%)^n$$. Placés à 5% pendant 35 ans, les 1 000 € de Mamie deviennent 5 516 €.
* Quand l'inconnue est en exposant, on sort les logs : à 5% par an, la mise double en 14.2 ans.
* **Règle du 70** : avec un rendement de $$r\%$$, le temps de doublement vaut environ $$\frac{70}{r}$$ années. Sur 70 ans, la valeur initiale est multipliée par $$2^r$$.



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-45.webp"
    alt="Cubes en bois marqués du symbole pourcent empilés en escalier, avec une flèche blanche qui monte en courbe exponentielle"
    style="max-width: 100%; height: auto;"
/>
<figcaption>5% par an, ça n'a l'air de rien... jusqu'au jour où la courbe s'envole</figcaption>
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
## Introduction

Je ne suis pas sûr de vraiment bien comprendre ce qu'est un pourcentage. Dans ce billet, je vais donc repartir de zéro avec des exemples très simples. Ensuite je vais voir s'il y a quelques enseignements à tirer de tout cela. Enfin, je regarderai comment cela peut s'appliquer à la gestion des ressources finies (pensez au pétrole par exemple) dans un monde en croissance etc. Mais bon, trêve de bavardages, on file chez Mamie...




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Le premier challenge de Mamie - Utilisation classique

C'est vrai, elle est sympa Mamie. Elle est très vieille, mais elle est sympa. C'est mon anniversaire, je viens d'avoir 16 ans et elle me demande de venir la voir.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-62.webp"
    alt="Marty McFly et Doc Brown dans Retour vers le futur 2, l'air inquiet, Doc avec ses lunettes relevées sur le front"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Un défi de Mamie, ça inquiète toujours un peu</figcaption>
</figure>


Alors, mon petit Marty (mes parents étaient des fans de Retour vers le futur) je te propose la chose suivante : je peux, au choix, te donner 1 000 € ou alors, sous réserve que tu sois capable de le calculer, te donner le montant correspondant aux 1 000 € que j'ai placés il y a de ça 35 ans et qui depuis, ont été rémunérés à 5% par an. Tiens, voilà un papier et un stylo, tu as 5 min pour trouver la valeur.

Bon, je n'ai pas trop le choix. Je sens que c'est plus avantageux de récupérer les sous qui ont été placés mais bon, elle est gentille Mamie, j'ai un peu la pression là...

Sur le papier je commence par faire un schéma qui ressemble à ça :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-42.webp"
    alt="Schéma des intérêts composés : une case de départ à 1000, puis une suite de cases reliées par des flèches +5% jusqu'au montant final"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>35 sauts à +5% entre les 1 000 € de départ et le montant final</figcaption>
</figure>


À gauche on a les 1 000 € de départ. Ensuite, chaque année, on rajoute 5% et au bout, à droite (après 35 sauts à +5%) on aura le montant final.


<!-- ###################################################################### -->
### Au fait quand on dit 5%, ça veut dire quoi ?
{: .no_toc }

Il y a deux choses importantes : la syntaxe (notation) et la sémantique (signification)

**Notation :** C'est un truc tout bête mais quand on voit écrit 5% il faut lire $$\frac {5}{100} $$. Le signe "%" veut dire "prends la valeur qui est à gauche et divise-la par 100". Ce n'est pas plus compliqué que ça. Autrement dit, on ne peut pas avoir un signe "%" tout seul. Si besoin, dans une phrase, on écrit en toutes lettres le mot "pourcentage". De plus, c'est l'ensemble des deux signes "5" et "%" qu'il faut considérer. Par exemple, en typographie il y a normalement un espace entre les 2 signes mais ce dernier est insécable (on ne peut donc pas séparer le "5" de son "%" favori). Perso, je ne mets pas d'espace entre le "5" et le signe "%". Tiens, vas-y, fais-moi un procès si t'es pas content... 😊

**Signification :** Je vous propose le truc suivant. À partir d'aujourd'hui et jusqu'à votre arrivée au cimetière, à chaque fois que vous lisez ou que vous entendez un truc du style "5%", dans votre tête, vous rajoutez "**de quoi ?**".

Si c'est dans une conversation, et si ce n'est pas clair pour vous, n'hésitez surtout pas à interrompre votre interlocuteur. Peut-être qu'il essaie de vous embrouiller la tête (vendeur de voitures, banquier, assureur...), peut-être que c'est très clair pour lui, peut-être qu'il n'a rien compris lui non plus...

Il ne faut pas oublier que si "5%" représente la valeur $$\frac {5}{100}$$, il ne peut pas exister tout seul. C'est toujours une proportion (un ratio, un rapport de 2 nombres l'un sur l'autre) d'une autre chose : 5% de votre salaire annuel, 5% de la population est rousse (c'est vrai), 5% des extra-terrestres sont verts (c'est vrai aussi). Un pourcentage, c'est toujours le pourcentage de quelque chose d'autre. C'est aussi pour cela que du point de vue pratique, si je veux signifier la valeur 0.05 il est préférable d'utiliser 0.05 plutôt que d'écrire (ou de dire) 5%. En effet si j'utilise 5%, on va se demander "5% **de quoi ?**" alors que le 0.05 dont je voulais parler n'était que le résultat d'un calcul.


<!-- ###################################################################### -->
### Retour au challenge de Mamie
{: .no_toc }

Bon OK, on ajoute 5%, "**de quoi ?**", de la somme précédente. Autrement dit, au bout de la première année, dans la première case vide du dessin précédent il y aura :

$$V_1 = V_0 + 5\% \textrm{ de } V_0$$

De mon point de vue et en français, cela veut dire qu'au bout d'un an, le montant de la première année $$V_1$$ vaut le montant initial $$V_0$$ augmenté de 5% du montant initial $$V_0$$.

Oui, je sais, je suis lourd, tout ça c'est évident et il n'y a pas besoin de faire 10 phrases pour l'expliquer. C'est peut-être vrai pour certains, mais je préfère ne faire aucune supposition, partir sur de bonnes bases et m'assurer qu'on comprend tous la même chose. Bon, Ok, maintenant on peut écrire :

$$V_1 = V_0 + 5\% \cdot V_0$$


<!-- ###################################################################### -->
### Stop ! In the name of love, 🎶
{: .no_toc }

Bon, là, je m'arrête car je dois faire une remarque qui n'est pas liée spécifiquement aux pourcentages mais qui est une règle générique.

La règle dit que (à lire avec une grosse voix qui fout un peu la trouille) :

**Si dans une expression mathématique, un truc apparaît plusieurs fois, tu ne cherches pas, tu le mets en facteur.**

Oui, certains ronchons diront qu'il y a des cas où, justement, il ne faut pas mettre en facteur. Cela dit, dans le doute commençons toujours par mettre en facteur ce qui peut l'être. Dans la grande majorité des cas on sera gagnant.


<!-- ###################################################################### -->
### Retour au challenge de Mamie
{: .no_toc }

Dans l'égalité précédente, à droite, on voit que $$V_0$$ apparaît deux fois. Donc, je ne réfléchis pas, je mets le terme $$V_0$$ en facteur et je me retrouve avec l'égalité suivante :

$$V_1 = V_0 \cdot (1 + 5\%)$$

En cas de doute, prends deux secondes pour distribuer $$V_0$$ sur le contenu entre parenthèses et confirmer que l'on retrouve bien l'égalité précédente.

D'autre part, je décide de laisser "1 + 5%" écrit de cette façon car cela fait bien ressortir le pourcentage et si demain ce dernier change (il passe à 2% ou à 8% par exemple) j'aurai juste à le mettre à jour.

À ce niveau, cela vaut peut-être le coup de réfléchir deux minutes. En effet, ce que l'on vient d'écrire c'est simplement quelque chose qui dit : le montant au bout d'un an, c'est le montant précédent multiplié par "1 plus 5%". En fait on a commencé avec le montant initial et la première année mais finalement ce que l'on a écrit est aussi valable pour n'importe quelles années n et n+1. Par exemple, sans trop réfléchir, je peux écrire :

$$V_2 = V_1 \cdot (1 + 5\%)$$

Bon, ben, c'est gagné on peut facilement calculer le montant au bout des 35 ans. On n'a qu'à écrire :

$$V_{35} = V_{34} \cdot (1 + 5\%)$$

Oui, mais non. Ça ne marche pas mon histoire. En effet, je ne connais pas la valeur de $$V_{34}$$. Mamie... Tu vas mal finir la journée... Bon, Marty, pas de panique, reviens au calcul de $$V_2$$. On a dit :

$$V_2 = V_1 \cdot (1 + 5\%)$$

Mais dans ce cas, $$V_1$$ je le connais. On avait dit :

$$V_1 = V_0 \cdot (1 + 5\%)$$

Donc je peux écrire :

$$V_2 = V_1 \cdot (1 + 5\%)$$

$$V_2 = V_0 \cdot (1 + 5\%) \cdot (1 + 5\%)$$

$$V_2 = V_0 \cdot (1 + 5\%)^2$$

Et ça c'est cool car, comme je connais le montant de $$V_0$$, je peux calculer $$V_2$$ directement sans avoir besoin de calculer $$V_1$$.

Si maintenant je fais la même chose pour le calcul de $$V_3$$ j'écris :

$$V_3 = V_2 \cdot (1 + 5\%)$$

Or

$$V_2 = V_0 \cdot (1 + 5\%)^2$$

Donc

$$V_3 = V_0 \cdot (1 + 5\%)^2 \cdot (1 + 5\%)$$

Finalement on obtient :

$$V_3 = V_0 \cdot (1 + 5\%)^3$$


<!-- ###################################################################### -->
### Stop ! In the name of love, 🎶
{: .no_toc }

Tu le vois venir le motif, le pattern... ? On a :

$$V_3 = V_0 \cdot (1 + 5\%)^3$$

$$V_2 = V_0 \cdot (1 + 5\%)^2$$

$$V_1 = V_0 \cdot (1 + 5\%) = V_0 \cdot (1 + 5\%)^1$$

Et comme $$x^0 = 1$$, on peut même dire que :

$$V_0 = V_0 \cdot (1 + 5\%)^0$$

Alors, le pattern, ça vient ? Oui, en fait, vu comme ça, "on voit bien" qu'on a un motif qui ressemble à :

$$V_n = V_0 \cdot (1 + 5\%)^n$$


<!-- ###################################################################### -->
### Retour au challenge de Mamie
{: .no_toc }

Haha ! Mamie je pense que tu vas devoir passer à la caisse... Pour moi on a :

$$V_{35} = V_0 \cdot (1 + 5\%)^{35}$$

$$V_{35} = 1000 \cdot 1.05^{35}$$

Heu... Mamie, tu peux utiliser ton téléphone et calculer cette valeur pour moi ?

$$V_{35} = 1000 \cdot 1.05^{35} = 5\,516$$

Ah oui quand même... Ça me parait énorme et je n'ai pas envie de vider tes comptes.

T'inquiète Marty ma paupiette. Ce n'est pas tous les jours qu'on a 16 ans. J'avais donc décidé de marquer le coup. Considère ça comme ma contribution à tes [roulages moto sur circuit]({% link docs/07_moto/index.md %}){:target="_blank"}. Tu as trouvé la solution. Bravo. Je suis très fière de toi.

Pour le reste, cet argent je ne l'ai pas mis à la banque il y a 35 ans. Nan, en fait, à l'occasion d'un petit héritage en 2004, j'ai acheté de l'or avec cette somme sur laquelle je ne comptais pas. Crois-le si tu veux, depuis les cours de l'or ont été multipliés par 6 (voir ci-dessous). Ensuite, je me suis arrangée pour te raconter une histoire d'intérêts composés afin de te motiver un peu... 💰

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-43.webp"
    alt="Graphique BullionVault du cours de l'or de 2004 à 2023 : environ 400 USD l'once au départ, 1968,70 USD à la fin, soit près de 6 fois plus"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le cours de l'or entre 2004 et 2023</figcaption>
</figure>


Je ferai le transfert électronique ce soir. Ma banque va encore prendre un temps infini pour exécuter mon ordre sur mon argent (on est très loin des films où on voit les millions de dollars circuler d'un continent à un autre en quelques secondes). Attends-toi à avoir les sous sur ton compte d'ici la fin de la semaine prochaine, pas avant.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Le second challenge de Mamie - Période de doublement de la mise

Marty, tu as l'air d'avoir compris comment ça marche. J'ai maintenant une question pour toi mais cette dernière ne te rapportera rien. Imagine la même valeur initiale (1 000 €), le même pourcentage (5%). Peux-tu calculer au bout de combien d'années le montant initial aura été multiplié par 2 ?

On va essayer... Je sais qu'au bout de $$n$$ années, le montant vaut :

$$V_n = V_0 \cdot (1 + 5\%)^n$$

Tu veux donc que je trouve $$n$$ tel que :

$$V_n = 2 \cdot V_0$$

Autrement dit, il faut trouver $$n$$ tel que :

$$2 \cdot V_0 = V_0 \cdot (1 + 5\%)^n$$

J'ai $$V_0$$ à gauche et à droite de l'égalité. Comme je suppose que $$V_0$$ n'est pas nul, je peux donc diviser par $$V_0$$ à gauche et à droite. Il vient :

$$2 = (1 + 5\%)^n$$

Là, avant d'aller plus loin, je remarque que l'égalité ci-dessus signifie que la période de doublement de la mise ne dépend QUE du pourcentage (et pas de la somme de départ). On pouvait s'en douter mais c'est bien de le dire.

Bref, je cherche $$n$$ mais là, je suis un peu coincé. On pourrait prendre la calculatrice et essayer différentes valeurs de $$n$$. Non ?


<!-- ###################################################################### -->
### Stop ! In the name of love, 🎶
{: .no_toc }

*Si besoin, pour comprendre le titre de cette section, effectuez une recherche sur YouTube sur les [Supremes](https://youtu.be/UGJQPkfwlAc){:target="_blank"} en 1965, mais bon, cela n'a vraiment, vraiment rien à voir avec le second challenge* 😊.

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/UGJQPkfwlAc?start=0"
    title="Diana Ross &amp; The Supremes - Stop! In The Name Of Love"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Diana Ross &amp; The Supremes - Stop! In The Name Of Love
</figcaption>
</figure>


Marty, en maths, il y a une recommandation qui dit à peu près ceci (ne pas oublier la grosse voix) :

**Si dans une égalité une inconnue apparaît comme un exposant, essaie d'utiliser les logs**

Allez, c'est parti. On avait :

$$2 = (1 + 5\%)^n$$

J'applique le log à gauche et à droite. L'égalité devient :

$$\ln(2) = \ln((1 + 5\%)^n)$$

Du coup, je peux faire descendre l'exposant de son perchoir car $$\ln(x^n) = n \cdot \ln(x)$$. On a donc :

$$\ln(2) = n \cdot \ln(1 + 5\%)$$

$$\frac{\ln(2)}{\ln(1 + 5\%)} = n$$

Si on fait le calcul numérique il vient :

$$n = \frac{\ln(2)}{\ln(1 + 5\%)} = \frac{\ln(2)}{\ln(1.05)} = 14.2 \textrm{ années }$$

Avec un taux à 5% par an, si on veut recevoir deux fois ce que l'on a déposé, il faut donc attendre au minimum 14.2 années. Comme les intérêts sont payés en fin d'année, il faudra attendre 15 ans.


<!-- ###################################################################### -->
### Question subsidiaire toute théorique pour se faire les dents
{: .no_toc }

Marty, ça vaut ce que cela vaut mais sur cette [page](https://www.toupie.org/Textes/Empreinte_ecologique_par_habitant.htm){:target="_blank"} je lis que la planète dispose de 1 500 millions d'hectares habitables. Si on considère qu'on est [8 Mds](https://fr.wikipedia.org/wiki/Population_mondiale){:target="_blank"} d'humains et que la croissance démographique mondiale qui est aux alentours de [1%](https://fr.wikipedia.org/wiki/Population_mondiale){:target="_blank"} va le rester, peux-tu me dire dans combien de temps il y aura un humain par mètre carré habitable ?

Un hectare c'est 10 000 m² donc la planète dispose de $$1500 \cdot 10^6 \cdot 10^4 $$ m² soit $$15 \cdot 10^{12}$$ m². Si on suppose que la croissance restera à 1% dans les années à venir, il faut trouver $$n$$ tel que :

$$15 \cdot 10^{12} = 8 \cdot 10^9 \cdot (1 + 1\%)^n$$

$$\frac{15 \cdot 10^{12}}{8 \cdot 10^9} = (1 + 1\%)^n $$

$$1875 = (1 + 1\%)^n $$

Mon inconnue $$n$$ est en exposant, j'utilise donc les logarithmes (voir pourquoi un peu plus haut si besoin).

$$\ln(1875) = n \cdot \ln(1 + 1\%) $$

Du coup

$$n = \frac{\ln(1875)}{\ln(1 + 1\%)} = 757 $$

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-62_1.webp"
    alt="Une foule très dense de personnes dans la rue, épaule contre épaule, pour imaginer un humain par mètre carré"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Un humain par mètre carré habitable, dans 757 ans à 1% de croissance</figcaption>
</figure>


Donc, si on continue comme ça, dans moins de mille ans, on est 1 par mètre carré. Ça va être sympa.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Le troisième challenge de Mamie - Découverte de la règle du 70

Pas mal, pas mal mon p'tit Marty mais bon, je repense à ces histoires de doublement de la valeur initiale. C'est un peu compliqué à calculer. Pourrais-tu me trouver une approximation qui me permette de faire le calcul de tête ?

Tes désirs sont des ordres... Je repars de cette égalité :

$$n = \frac{\ln(2)}{\ln(1 + 5\%)}$$

Cela dit, je ne vois pas trop ce que je peux simplifier...

Marty, as-tu déjà entendu parler des développements limités ? Non ? Ce n'est pas grave, tu verras ça un peu plus tard. Quoi qu'il en soit, je te donne un indice. Pour $$x$$ faible on peut écrire :

$$\ln(1 + x) = x - \frac{x^2}{2} + ...$$

Ce qui pour les valeurs très faibles de $$x$$ peut encore s'arrondir à $$x$$. Vas-y, fais le test avec ma calculatrice.

$$\ln(1 + 5\%) = \ln(1.05) = 0.04879 $$

$$\ln(1 + 5\%) = 5\% - \frac{5\%^2}{2} = 0.05 - \frac{0.05^2}{2} = 0.04875 $$

Il faut comparer ces 2 valeurs à celle de $$x$$ (0.05). L'approximation n'est vraiment pas mal.

Du coup je peux écrire

$$n = \frac{\ln(2)}{\ln(1 + 5\%)}$$

$$n = \frac{\ln(2)}{5\% - \frac{5\%^2}{2}}$$

Je vire le $$5\%^2$$ car c'est vraiment très faible (0.0025). Il vient :

$$n = \frac{\ln(2)}{5\%}$$

$$n = \frac{\ln(2)}{\frac{5}{100}}$$

$$n = \frac{100 \cdot \ln(2)}{5}$$

Comme $$\ln(2) = 0.69 $$ on a :

$$n = \frac{100 \cdot \ln(2)}{5}$$

$$n = \frac{100 \cdot 0.69}{5}$$

$$n = \frac{69}{5}$$

Histoire que ce soit encore plus simple pour les calculs de tête j'écris :

$$n \approx \frac{70}{5}$$

Comme $$7 \cdot 5 = 35$$ et que $$2 \cdot 35 = 70$$ j'en déduis de tête qu'il faudra un peu plus de 14 ans et donc attendre 15 ans pour recevoir au moins le double de ce que l'on a déposé à la banque.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## La règle du 70

Pour approximer le nombre $$n$$ d'années nécessaires pour doubler la valeur initiale quand le rendement est de $$r\%$$ on peut utiliser la formule :

$$n \approx \frac{70}{r}$$

Attention : si le rendement est de 7%, dans la formule, on divise par 7 (pas par 7%).

Avec l'exemple précédent, on voit tout de suite que si la population d'une ville nouvelle croît de 7% par an, le nombre d'habitants aura doublé en 10 ans. Au niveau d'une ville cela veut dire qu'en 10 ans, il faudra doubler le nombre d'écoles, de HLM, prévoir les routes, les parkings, les centres commerciaux, l'aménagement des rues... Il ne va pas falloir trainer.

Bien, bien, bien... Me dit Mamie. Passons à autre chose maintenant. Si on estime que la [population](https://datacommons.org/ranking/Count_Person/Country/europe?h=country%2FFRA&hl=fr){:target="_blank"} française est passée de 56M en 1990 à 67M en 2019 peux-tu me calculer la croissance annuelle que cela représente ?

En fait on cherche $$x$$ tel que :

$$67 = 56 (1 + x\%)^{29}$$

$$\frac{67}{56} = (1 + x\%)^{29}$$

$$\sqrt [29]{\frac{67}{56}} = 1 + x\%$$

$$\sqrt [29]{\frac{67}{56}} -1 = x\%$$

Si on prend une calculatrice on trouve

$$x\% = \sqrt [29]{\frac{67}{56}} -1 = 0.00620 = 0.62\% \approx 0.70\%$$

Et donc, toutes choses égales par ailleurs, tu en déduis quoi mon petit Marty ?

Ben... J'en déduis que si on continue à ce rythme la population française aura doublé dans 100 ans ($$\frac{70}{0.70}$$). Bien sûr, il ne faut pas qu'entre temps des évènements extraordinaires viennent semer la pagaille dans le pays : afflux de réfugiés climatiques, épidémies ou autres guerres en Europe par exemple.

Sur cette page [Wikipédia](https://fr.wikipedia.org/wiki/Population_mondiale){:target="_blank"}, je peux lire que la croissance démographique mondiale est tombée de 2.1% en 1960 à environ 1% en 2020. Vite fait, comme ça, à la louche ça t'inspire quoi mon petit lapin ?

Toujours pareil Mamie. Si la croissance démographique se stabilise à 1% je peux t'assurer que dans 70 ans (3 générations environ) la population mondiale aura doublé ainsi que ses besoins en eau potable, protéines etc. En plus, 70 ans au niveau d'une planète ce n'est rien. Il y a 10 000 ans (400 générations), c'était le Néolithique, les Sapiens étaient entre 3 et 4 millions (on est 8 Mds) et ils se mettaient tout juste à l'agriculture et à l'élevage. 10 000 ans vs 70 ans... On rêve. Je ne vois pas comment on va gérer cette croissance en si peu de temps.

Cela dit elle est vraiment top la règle du 70. Merci de me l'avoir fait découvrir.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Le quatrième challenge de Mamie - Croissance au bout de 70 ans

OK, je vois que tu connais dorénavant la règle du 70 qui permet, connaissant le taux de croissance, d'estimer facilement le temps qu'il faudra pour doubler la quantité initiale.

Cela dit, maintenant je voudrais que tu cherches et que tu trouves une règle simple qui permette de déterminer de combien la quantité initiale va croître, sur une période de 70 ans (la vie d'un homme en gros, un peu moins de 3 générations de 25 ans chacune) si on connait le pourcentage de croissance.

Mouais... Si je prends le cas avec 1% de croissance sur 70 ans. La mise initiale va doubler au bout de :

$$n = \frac{70}{1}= 70$$

Et donc

$$V_f = V_i \cdot 2$$

Prenons le cas 2%. La quantité initiale va être doublée au bout de $$\frac{70}{2}= 35$$ années. Et donc, comme en 70 ans on peut faire 2 sauts de 35 ans, ici on aura :

$$V_f = V_i \cdot 2 \cdot 2 = V_i \cdot 2^2$$

Ensuite, c'est toujours pareil et je peux donc dresser le tableau suivant :

| Si sur 70 ans, la croissance est de | Alors la valeur finale est multipliée par |
| --- | --- |
| 1% | 2^1 = 2 |
| 2% | 2^2 = 4 |
| 3% | 2^3 = 8 |
| 4% | 2^4 = 16 |
| 5% | 2^5 = 32 |






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

Mamie n'en a pas fini avec les doublements. Dans l'[Épisode 01]({%link docs/03_maths/002_pourcentages/pourcentages_01.md%}), Marty se transforme en bactérie, remplit un échiquier de grains de blé et démontre un résultat qui fait réfléchir : pendant une période de doublement, on produit plus que tout ce qui a été produit avant.
