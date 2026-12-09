---
published: true
author: 40tude
lang: fr
layout: default
title: "Pourcentages, croissance, gestion des ressources..."
description: "Un voyage depuis les intérêts composés jusqu'aux ressources finies de la planète, avec un papier, un stylo et quelques formules simples."
image: docs/03_maths/002_pourcentages/assets/image-50.webp
twitter:
  card: summary_large_image
parent: "Maths"
nav_order: 2
math: mathjax
date: 2023-03-21 23:27:31
last_modified_date: 2026-12-09 17:38:36
---






# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }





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
## Le cinquième challenge de Mamie - Des bactéries dans un bocal

<figure style="max-width: 225px; margin: auto; text-align: center;">
<img src="./assets/image-63_1.webp"
    alt="Un bocal en verre vide avec couvercle à fermeture mécanique, celui dans lequel les bactéries vont se multiplier"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le bocal où les bactéries doublent toutes les minutes</figcaption>
</figure>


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
## Le huitième challenge de Mamie - À propos des ressources non renouvelables

*Bon, là, pour certains va peut-être falloir s'accrocher un peu. Si vous ne pigez pas tout, ce n'est pas grave. Continuez à lire, vous en retiendrez toujours quelque chose et, en tout cas, je vais faire tout mon possible pour expliquer ce qui se passe.*

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-66.webp"
    alt="Trois barils noirs marqués du symbole radioactif jaune, entourés de flaques de liquide noir"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Une ressource non renouvelable, c'est une quantité finie</figcaption>
</figure>


Je sens bien que Mamie est chaude comme la braise sur ces sujets de pourcentage et de croissance. Aussi, quand elle se lève pour aller regarder par la fenêtre, je sais que je n'en ai pas encore tout à fait terminé.

Marty, il est temps qu'on parle des ressources de notre planète me dit-elle.

Ok... C'est quoi le problème ?

Prenons le cas emblématique du pétrole. On l'extrait de la terre, on le transforme un peu. On remplit nos réservoirs, on le crame dans nos moteurs et finalement il disparait (je passe les détails sur le CO2, le réchauffement climatique, les ours polaires etc.). C'est une ressource non renouvelable dont la quantité enfouie dans le sol est limitée, finie, bornée. OK ?

Admettons maintenant que je t'annonce qu'avec le niveau de consommation actuel $$c$$ on a des réserves pour $$T$$ années.

Pour commencer, peux-tu me faire un schéma qui résume tout ça ?

Après quelques essais j'arrive finalement à ce graphique :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-47.webp"
    alt="Graphique de la consommation en barils par an en fonction du temps : niveau constant c jusqu'à T, surface verte du rectangle"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Consommation constante : la surface du rectangle vert, c'est tout le stock</figcaption>
</figure>


L'axe des abscisses, l'axe horizontal, c'est le temps en années. Avec d'autres ressources cela pourrait être des millénaires, des secondes. En fait, on s'en fout.

L'axe des ordonnées (l'axe vertical) c'est la consommation annuelle. Là, par contre, il faut faire attention. Il faut que ce soit une consommation par la même unité de temps que celle utilisée sur l'axe des abscisses. La consommation est donc ici exprimée en nombre de barils par an.


Comme le niveau de consommation mondiale est stable (c'est toi qui l'as dit), je tire un trait horizontal à partir d'une ordonnée quelconque et je le prolonge jusqu'à $$T$$. Ensuite, il n'y a plus de consommation (elle retombe à zéro) car, comme tu l'as dit aussi, à cette date, il n'y a plus de pétrole, tout a été consommé et c'est Mad Max sur la planète.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-67.webp"
    alt="Mad Max en cuir noir sur une route du désert, une arme à la main et son chien à ses pieds"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Plus de pétrole : bienvenue chez Mad Max</figcaption>
</figure>

Ok Marty. C'est d'ailleurs bien que tu aies rempli la zone sous le niveau de consommation. Peux-tu me dire ce que représente vraiment la surface de ce rectangle ?

En fait, la surface du rectangle vert c'est longueur fois largeur. C'est donc un temps en années (l'axe des x) multiplié par une consommation en barils par an (l'axe des y). Si je ne regarde que les unités, on a donc quelque chose du style :

$$\text{Surface} = \text{Ans} \cdot \frac{\text{Barils}}{\text{Ans}} = \text{Barils}$$

La surface verte représente donc le nombre total de barils disponibles. C'est ça ?

Oui, oui, c'est bien ça. Maintenant, la population mondiale ne fait qu'augmenter et même si elle n'augmentait pas, il y a de plus en plus de classe moyenne en Chine et il en sera de même un jour en Inde. Penses-tu vraiment que le niveau de consommation va rester constant ? Si une population croît de $$x\%$$ par an, la croissance est, on l'a vu, exponentielle et donc la consommation va croître de la même façon. Peux-tu compléter ton schéma et faire apparaître le nouveau temps $$T_2$$ auquel il n'y aura plus de pétrole ?

C'est simple, je modifie le niveau de consommation qui dorénavant croît, comme la population, de manière exponentielle. Bien sûr, la courbe rouge est supérieure à la courbe verte mais idéalement (ce n'est sans doute pas le cas sur mon dessin) la surface rouge doit être égale à la surface verte. En effet, le nombre de barils (les surfaces sous les courbes) reste le même. En revanche, comme on consomme de plus en plus au fil du temps, on va consommer moins longtemps et donc $$T_2$$ se trouve quelque part avant $$T$$

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-48.webp"
    alt="Le rectangle vert de consommation constante jusqu'à T et, en rouge, une consommation exponentielle qui épuise la même surface dès T2"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Même stock, mais une consommation qui croît l'épuise bien avant T</figcaption>
</figure>


Tu t'en sors rudement bien Marty. Tu es mon digne petit-fils ! Bon, allez, maintenant calcule-moi $$T_2$$ si tu es un homme 😊

Heu... Qu'est-ce que je sais ? Je sais que les surfaces sous les courbes doivent être égales. J'aurais tendance à partir de là et à écrire quelque chose comme ça :

$$\textrm{ Surface Rouge } = \textrm{ Surface Verte }$$

Pour le membre de droite ça va, on vient d'en parler et je peux donc écrire :

$$\textrm{ Surface Verte } = T \cdot c$$

Pour la surface rouge le seul truc que je peux écrire c'est ça pour l'instant :

$$ \int_{0}^{T_2} f_{Rouge}(t) \, \mathrm{d}t = T \cdot c$$

Là, je suis coincé car je ne connais pas l'expression de la fonction que j'ai appelée $$f_{Rouge}$$. Tu peux m'aider ? Tu as une idée ?

Oui, bien sûr que j'ai une idée, sinon je ne serais pas une super Mamie. On l'a dit, c'est une croissance exponentielle. Son niveau de départ c'est $$c$$ et elle varie avec le temps. Je te propose d'utiliser une fonction du style :

$$f(t) = c \cdot e^{kt} $$

Dans l'expression précédente $$c$$ c'est la consommation que tu as déjà utilisée, $$t$$ c'est le temps qui passe et $$k$$ c'est une constante avec laquelle on va pouvoir jouer. Tiens prends mon PC, ouvre l'excellent Excel et trace-moi cette fonction histoire de te convaincre que c'est bien ce que l'on veut.

Après quelques essais j'arrive à ça. J'ai tracé 2 courbes une bleue avec $$k=0.1$$ et une autre, orange, où $$k=0.15$$. On voit que les deux courbes démarrent bien de $$c=5$$ et pas de zéro. Ensuite ça grimpe d'autant plus fort que $$k$$ est élevé.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-50.webp"
    alt="Courbes Excel de consommation pour c = 5 : avec k = 0,1 en bleu elle atteint 37 en 20 ans, avec k = 0,15 en orange elle dépasse 100"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Plus k est grand, plus la consommation s'emballe</figcaption>
</figure>


Dis-moi, je ne savais pas que tu te débrouillais si bien avec Excel. Tu es vraiment un garçon plein de ressources.

Bon, ce n'est pas tout ça mais en fait j'ai triché. En toute logique, le terme $$k$$ représente un pourcentage (oui, encore un pourcentage). C'est le taux d'augmentation de la consommation. Finalement, et tu vas voir que cela ne change pas grand-chose, pour la fonction rouge, je te propose d'utiliser cette expression :

$$f(t) = c \cdot e^{k\% \cdot t}$$

À toi de jouer maintenant petit padawan !

Je repars de ce que j'avais écrit précédemment :

$$ \int_{0}^{T_2} f_{Rouge}(t) \, \mathrm{d}t = T \cdot c$$

J'introduis la fonction que tu viens de me donner :

$$ \int_{0}^{T_2} c \cdot e^{k\% \cdot t} \, \mathrm{d}t = T \cdot c$$

Je sors la constante $$c$$ de l'intégrale :

$$ c \cdot \int_{0}^{T_2} e^{k\% \cdot t} \, \mathrm{d}t = T \cdot c$$

Comme $$c$$ n'est pas nul, je peux simplifier à droite et à gauche :

$$ \int_{0}^{T_2} e^{k\% \cdot t} \, \mathrm{d}t = T $$

Là, c'est plutôt cool car la primitive d'une exponentielle c'est une exponentielle. Il faut juste faire attention au coefficient de la variable $$t$$ :

$$ \frac{1}{k\%}[e^{k\% \cdot t}]_0^{T_2} = T $$

$$ \frac{1}{k\%} \cdot (e^{k\% \cdot T_2} - 1) = T $$

Je fais passer un max de choses à droite pour garder $$T_2$$ à gauche :

$$ e^{k\% \cdot T_2} = k\% \cdot T + 1$$

On cherche $$T_2$$ qui est en exposant, donc on prend le log de l'égalité (voir plus haut) :

$$ k\% \cdot T_2 = \ln(k\% \cdot T + 1)$$

Finalement je trouve :

$$ T_2 = \frac{\ln(k\% \cdot T + 1)}{k\%}$$

Ok, c'est juste mais ce n'est pas très parlant. Vu que tu maitrises Excel, peux-tu me sortir un graphe ou un tableau qui nous permette d'apprécier la situation ?

Après quelques réflexions, j'arrive à ça :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-51.webp"
    alt="Tableau pour T = 100 ans : T2 vaut 69,31 ans avec 1% de croissance, 35,84 ans avec 5% et 29,71 ans avec 7%"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Pour T = 100 ans, 1% de croissance ramène T2 à 69 ans</figcaption>
</figure>


Le tableau s'explique de la façon suivante :

* En haut on a la période T pendant laquelle on va pouvoir encore extraire telle ou telle ressource non renouvelable au rythme actuel.

* Ensuite, dans la première colonne on a la croissance de la consommation. En gros, au lieu d'être stable, on dit qu'elle va augmenter de 1%...7% par an.

* Ensuite dans la seconde colonne je calcule $$T_2$$ mais, suite à des tests, je me suis rendu compte que ce n'était pas très significatif.

* Du coup dans la troisième colonne je fais apparaître le rapport $$\frac{T_2}{T}$$.

À l'aide de ce petit tableau on peut dire que :

* Si la consommation reste stable (aucune croissance), on va pouvoir utiliser telle ou telle ressource non renouvelable pendant 100 ans. Typiquement c'est ce que l'on nous dit, c'est ce que nous promettent les experts.

* En revanche, si la consommation de la ressource augmente ne serait-ce que de 1% par an dans les prochaines années alors on ne pourra la consommer que pendant 69 ans (-30% par rapport aux 100 ans qu'on nous avait promis).
  Pour bien te rendre compte de quoi on parle, va voir ton banquier et explique-lui qu'au lieu des 10 000 € que tu as empruntés, tu ne vas lui rembourser que 7 000 €. Tu vas voir la tronche qu'il va faire (note qu'en plus, dans mon exemple le prêt était sans intérêt).

* Enfin, si la consommation de la ressource augmente de 7% par an, là, pour le coup on ne pourra plus la consommer que pendant 30% du temps initial.

Attention, dans la dernière équation on avait :

$$ T_2 = \frac{\ln(k\% \cdot T + 1)}{k\%}$$

Autrement dit, la situation dépend aussi de $$T$$ (la période de temps à consommation stable). À titre indicatif, voilà ce que cela donne avec 1 000 ans et 250 ans. Il faut vraiment prendre le temps de comparer les 3 tableaux :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-52.webp"
    alt="Tableau pour T = 1000 ans : T2 vaut 239,79 ans avec 1% de croissance, soit 24% de T, et 60,90 ans avec 7%"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Pour T = 1 000 ans, 1% de croissance divise la durée par 4</figcaption>
</figure>

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-53.webp"
    alt="Tableau pour T = 250 ans : T2 vaut 125,28 ans avec 1% de croissance, soit 50% de T, et 41,68 ans avec 7%"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Pour T = 250 ans, 1% de croissance divise la durée par 2</figcaption>
</figure>


Si jamais on nous dit que telle ressource non renouvelable est, au taux de consommation actuel, disponible pour les 250 ans à venir. Il faut tout de suite se rappeler que si la consommation n'augmente que de 1% alors le temps de disponibilité de la ressource est divisé par 2. Ce n'est pas neutre, loin de là. Est-ce que votre interlocuteur le sait ?

Dans le cas T=1 000 ans, toujours avec 1% de croissance, c'est pire car la ressource ne sera disponible que le quart du temps initialement prévu. Et il dit quoi ton interlocuteur ? Quelles mesures on prend ? En tout cas, on ne pourra pas dire qu'on ne savait pas.

Une dernière remarque. Parfois, on n'a pas accès à T, la durée pendant laquelle on va pouvoir, au rythme actuel, consommer telle ou telle ressource non renouvelable. Dans ce cas-là, pour s'en sortir, il faut trouver 2 autres valeurs :

1. Le montant des réserves estimées.

2. Le taux d'extraction (ou de consommation) actuel.

Ensuite, il ne faut pas sortir du [MIT](https://www.mit.edu/){:target="_blank"} pour faire la division du premier par le second et retrouver T.

Allez, Marty, mettons ça en pratique.

1. Sur ce [site](https://fr.statista.com/statistiques/571213/reserves-de-cuivre-dans-le-monde-par-pays/){:target="_blank"} tu trouves que les réserves de cuivre sont de 815 millions de tonnes

2. Sur ce [site](https://www.strategie.gouv.fr/sites/strategie.gouv.fr/files/atoms/files/fs-2020-dt-consommation-metaux-du-numerique-juin.pdf){:target="_blank"} tu trouves que la consommation de cuivre est de 24 millions de tonnes par an

3. Sur le même site on t'indique que depuis 1900 la consommation progresse de 3.4% par an

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-54.webp"
    alt="Résultat Google : en 2017, la consommation mondiale de cuivre était de 24 millions de tonnes, en hausse de 3,4% par an depuis 1900"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Consommation mondiale de cuivre : 24 millions de tonnes par an, +3,4% par an depuis 1900</figcaption>
</figure>


Ensuite, vite fait, rentre tout dans Excel. On va prendre l'hypothèse basse qu'on va garder les 3.4% de croissance par an. Cela dit, je suis dubitative quand je vois que dans une voiture thermique il y a 20 kg de cuivre et 80 kg dans une voiture électrique. En plus il faut 100 kg de cuivre par prise dans une borne de recharge... Et je ne compte pas tout le cuivre des câbles pour alimenter ces dernières. Enfin bref, rentre tout ça et donne-moi ton commentaire :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-55.webp"
    alt="Tableau Excel du cuivre : réserves 815 millions de tonnes, consommation 24 par an, T = 34 ans, croissance 3,40%, T2 = 22,6 ans"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Cuivre : 34 ans de réserves à consommation constante, 22,6 ans avec 3,4% de croissance</figcaption>
</figure>


En divisant 815 par 24 je trouve 34. Je suis effaré. Cela veut dire que si on ne découvre pas de nouvelles mines de cuivre, selon les chiffres ci-dessus, il ne nous reste que pour une génération et demie de cuivre sur la planète (une génération c'est 25 ans).

Je n'y crois pas. Du coup je vais sur le web et je cherche un peu. Sur ce [site](https://www.planetoscope.com/matieres-premieres/172-production-mondiale-de-cuivre.html){:target="_blank"}, au bas de la page, lui parle de 31 ans. Franchement je ne sais pas quoi dire mais le pire est encore à venir...

En effet, maintenant j'ai $$T$$, je peux donc utiliser notre dernière formule pour calculer $$T_2$$

$$ T_2 = \frac{\ln(k\% \cdot T + 1)}{k\%}$$

Là, je trouve 22.6 années. Moins d'une génération...

Quand, pour me rassurer, je vérifie la quantité de cuivre recyclé annuellement au niveau mondial, je trouve 4M de tonnes. C'est-à-dire le 6e de la production annuelle. Cela me parait très loin d'être suffisant pour compenser quoi que ce soit.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-56.webp"
    alt="Résultat Google : la production mondiale de cuivre recyclé serait de l'ordre de 4 millions de tonnes par an"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Cuivre recyclé : environ 4 millions de tonnes par an</figcaption>
</figure>


Dans cette [vidéo](https://youtu.be/UmbFaPrXFcE?t=1144){:target="_blank"} on retrouve les chiffres du cuivre précédent **MAIS**, il explique pourquoi il en est ainsi. Toute la vidéo est vraiment superbe mais je pointe sur la section qui m’intéresse. Prenez le temps de tout regarder, ça vaut vraiment le coup.

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/UmbFaPrXFcE?start=1144"
    title="Peut-on modéliser la transition ? [Baptiste Andrieu]"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Peut-on modéliser la transition ? [Baptiste Andrieu]
</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Récapitulatif

* Quand on lit 5% il faut lire $$\frac {5}{100} $$

* Quand on lit 5%, il faut toujours rajouter "**de quoi ?**"

* $$V_n = V_0 \cdot (1 + x\%)^n$$

* Quand le rendement est de $$r\%$$, le temps pour doubler la valeur initiale peut être approximé avec $$t \approx \frac{70}{r}$$

* Avec un rendement de $$r\%$$, au bout de 70 ans, la valeur initiale sera approximativement multipliée par $$2^r$$

* Si on a une augmentation de $$x \cdot 100\%$$ (100%, 200%, 500%...) cela revient à multiplier la quantité initiale par $$(x + 1)$$ (2, 3, 6...)

* Durant une période de doublement, on produit/consomme plus que tout ce qui a été produit/consommé avant la période en question.

* $$ T_2 = \frac{\ln(k\% \cdot T + 1)}{k\%}$$




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion


Bon, Marty, on a fait un sacré voyage depuis le premier challenge. On est partis d'une question toute bête sur les pourcentages et on s'est retrouvés à parler de ressources non renouvelables et de cuivre. Pas mal pour un anniversaire.

Ce qu'il faut retenir de tout ça, c'est qu'une croissance exponentielle, c'est quelque chose que notre cerveau gère très mal. On a tendance à penser de manière linéaire, à imaginer des droites alors que la réalité nous colle des courbes qui s'emballent. Et c'est là que ça devient dangereux.

La règle du 70, les périodes de doublement, la formule de $$T_2$$... tout ça ne sont que des outils. Des outils simples, accessibles à n'importe qui muni d'un papier, d'un stylo et d'un peu de curiosité. Le vrai message, c'est qu'une croissance même modeste (1%, 2%, 3%...) sur une ressource finie finit toujours par poser un problème. Toujours. Sans exception.

Alors la prochaine fois qu'un expert ou un politicien te parle de réserves de pétrole, de cuivre ou de quoi que ce soit d'autre en te donnant un nombre d'années au taux de consommation actuel, tu sais ce que tu as à faire. Tu sors ta calculette, tu appliques notre petite formule, et tu te demandes si ton interlocuteur, lui, l'a fait avant de te parler.

Et si ce n'est pas le cas... tu peux toujours partager l'URL de ce billet.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliographie

* Cet [article]({%link docs/03_maths/022_interets_composes/interets_composes.md%}){:target="_blank"} est la suite naturelle de celui-ci. On rentre un peu plus dans les détails de la formule des intérêts composés afin de bien comprendre quels sont les leviers les plus importants. On y parle de placement, de retraite et surtout il y a un notebook Python pour tout vérifier.