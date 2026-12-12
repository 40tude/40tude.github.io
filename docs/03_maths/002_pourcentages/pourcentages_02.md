---
published: true
author: 40tude
lang: fr
layout: default
title: "Pourcentages, croissance, gestion des ressources - 02"
description: "Pétrole, cuivre et 1% de croissance par an : combien de temps durent vraiment les ressources non renouvelables quand la consommation augmente ?"
image: docs/03_maths/002_pourcentages/assets/image-50.webp
twitter:
  card: summary_large_image
parent: "Maths"
nav_order: 2.2
math: mathjax
date: 2023-03-21 23:29:31
last_modified_date: 2026-12-12 21:38:33
---






# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }






## Épisode 02
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **3 épisodes**. Le jour de ses 16 ans, Marty passe l'après-midi chez Mamie, qui lui lance défi sur défi avec un papier, un stylo et quelques formules simples.
>
> * [Épisode 00]({%link docs/03_maths/002_pourcentages/pourcentages.md%}) : ce que veut dire un pourcentage, les intérêts composés, le temps de doublement et la règle du 70.
> * [Épisode 01]({%link docs/03_maths/002_pourcentages/pourcentages_01.md%}) : des bactéries dans un bocal, l'échiquier de Sissa et ce que l'on produit pendant une période de doublement.
> * [Épisode 02]({%link docs/03_maths/002_pourcentages/pourcentages_02.md%}) **(vous êtes ici)** : les ressources non renouvelables, du pétrole au cuivre, puis le récapitulatif et la conclusion de la série.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Si une ressource dure $$T$$ années à consommation constante, une consommation qui croît de $$k\%$$ par an l'épuise au bout de $$T_2 = \frac{\ln(k\% \cdot T + 1)}{k\%}$$ années.
* Pour $$T = 100$$ ans, 1% de croissance suffit à ramener la durée à 69 ans. Pour $$T = 1\,000$$ ans, elle est divisée par 4.
* Cuivre : environ 34 ans de réserves au rythme actuel, 22.6 ans si la consommation continue de croître de 3.4% par an.
* En fin de billet, le récapitulatif de toute la série.



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-66.webp"
    alt="Trois barils noirs marqués du symbole radioactif jaune, entourés de flaques de liquide noir"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Une ressource non renouvelable, c'est une quantité finie</figcaption>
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
## Le huitième challenge de Mamie - À propos des ressources non renouvelables

*Bon, là, pour certains va peut-être falloir s'accrocher un peu. Si vous ne pigez pas tout, ce n'est pas grave. Continuez à lire, vous en retiendrez toujours quelque chose et, en tout cas, je vais faire tout mon possible pour expliquer ce qui se passe.*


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

On cherche $$T_2$$ qui est en exposant, donc on prend le log de l'égalité (voir le second challenge de Mamie dans l'[Épisode 00]({%link docs/03_maths/002_pourcentages/pourcentages.md%})) :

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