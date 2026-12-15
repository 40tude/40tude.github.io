---
published: true
author: 40tude
lang: fr
layout: default
title: "Forme intégrale et différentielle de la loi de Gauss - 00"
description: "Loi de Gauss, première équation de Maxwell : décortiquer terme à terme sa forme intégrale et sa forme différentielle, du flux à la divergence."
image: docs/03_maths/013_gauss_forme_integrale_differentielle/assets/courbeniveau.webp
twitter:
  card: summary_large_image
parent: "Maths"
#nav_order: 2
math: mathjax
date: 2017-05-05 01:24:37
last_modified_date: 2026-12-15 01:18:35
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Épisode 00
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **2 épisodes**. On y décortique la loi de Gauss sous ses deux formes, puis on passe de l'une à l'autre.
>
> * [Épisode 00]({%link docs/03_maths/013_gauss_forme_integrale_differentielle/gauss_forme_integrale_et_differentielle.md%}) **(vous êtes ici)** : la forme intégrale et la forme différentielle, terme à terme (flux, produit scalaire, nabla, divergence).
> * [Épisode 01]({%link docs/03_maths/013_gauss_forme_integrale_differentielle/gauss_forme_integrale_et_differentielle_01.md%}) : le passage de la forme intégrale à la forme différentielle, avec un volume élémentaire qui tend vers zéro.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Introduction

Forme intégrale et différentielle de la loi de Gauss... Pour être honnête à propos des [équations de Maxwell](https://fr.wikipedia.org/wiki/%C3%89quations_de_Maxwell){:target="_blank"}, quand j'étais étudiant, je ne suis pas sûr d'avoir compris de quoi il s'agissait vraiment. Je voyais bien des signes au tableau, dans les livres et sur mes feuilles, j'arrivais à calculer des trucs mais bon, franchement, je ne crois pas que j'avais saisi de quoi on parlait.

Je ne me rappelle plus très bien mais je suis presque certain qu'à l'époque je ne savais pas quand utiliser l'une ou l'autre. Quant à passer d'une forme à l'autre...

Bref, je vais essayer de remédier à cela et expliquer les choses de la façon dont j'aurais voulu qu'on me les explique à l'époque. C'est parti.

La loi de Gauss est la première et la plus simple des quatre équations. Sous sa forme intégrale, elle s'exprime de la façon suivante :

$$\oint\limits_S \vec{E} \cdot \hat{n} \ \text{d}s=\frac{q_{enc}}{\varepsilon_o}$$

Sous forme différentielle, elle s'exprime de la façon suivante :

$$\vec{\nabla} \cdot \vec{E} = \frac{\rho }{\varepsilon_o}$$

Si le but du jeu ici est de comprendre la forme intégrale et différentielle de la loi de Gauss, il est aussi de montrer comment on passe de la première forme à la seconde. On en profitera pour revenir sur les différents éléments qui constituent chacune des formules. Ce sera aussi une bonne occasion pour remettre à plat un certain nombre de choses pas toujours bien comprises (en tout cas cela ne l'était pas pour moi).




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Décortiquons la forme intégrale

$$\oint\limits_S \vec{E} \cdot \hat{n} \ \text{d}s=\frac{q_{enc}}{\varepsilon_o}$$


<!-- ###################################################################### -->
### Le terme de gauche de la forme intégrale
{: .no_toc }

$$\oint\limits_S \vec{E} \cdot \hat{n} \ \text{d}s$$

$$\vec{E}$$ : le champ électrique. Dans la formule, c’est un vecteur. En effet, un champ électrique possède (comme un vecteur…) un sens, une direction et une amplitude.

Pour faire simple, un champ électrique est une région de l'espace où s'exercent des forces électriques sur des particules chargées. Pour faire encore plus simple... Je me promène et j'ai dans la main une charge électrique positive. J'ouvre ma main. La charge ne bouge pas... J'en déduis qu'il n'y a pas de champ électrique dans le coin. Si la charge bouge... J'en déduis qu'il y a un champ électrique qui exerce une force sur la charge ($$ \vec{F} = q \vec{E}$$).

Pour représenter les champs électriques, on utilise généralement des lignes, dites lignes de champ. Plus les lignes sont espacées et plus le champ est faible. Plus elles sont resserrées et plus le champ est fort (la force exercée sur une charge sera importante). On peut penser aux courbes de niveaux des cartes géographiques. Plus les lignes sont espacées et plus le terrain est plat et plus elles sont resserrées et plus l'altitude varie rapidement.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/courbeniveau.webp"
    alt="Carte de course d'orientation avec courbes de niveau marron : là où elles sont serrées la pente est forte, comme un champ intense"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Courbes de niveau : plus elles sont serrées, plus la pente est forte. Les lignes de champ se lisent de la même façon.</figcaption>
</figure>


Dans cette [vidéo](https://www.youtube.com/watch?v=Y6YdC2UoDYY){:target="_blank"}, via diverses expériences, on visualise les lignes de champ électrique :

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/Y6YdC2UoDYY?start=0"
    title="10 Ways to SEE the ELECTRIC FIELD - Part 1"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    10 Ways to SEE the ELECTRIC FIELD - Part 1
</figcaption>
</figure>




$$ \hat{n} $$ : c'est un vecteur unitaire. Sa longueur vaut 1. Comme il est un peu spécial, pour bien le repérer dans la formule, au lieu d'une flèche il est recouvert par un chapeau. Pour construire un tel vecteur, c'est relativement simple :

$$\hat{V} = \frac {\vec{V}} {|\vec{V}|}$$

Dans la formule, au point considéré, $$ \hat{n} $$ est le vecteur normal à la surface $$ \text{d}s $$.

$$ \cdot $$ : Le "point" c'est le produit scalaire entre deux vecteurs. Ce dernier vaut :

$$V_1V_2\cos(V_1,V_2) $$

Le résultat est un scalaire, une valeur. À cause du (ou grâce à) cosinus, le produit scalaire est :

* maximal quand les vecteurs sont colinéaires et dans le même sens (cos vaut alors 1 et il ne peut pas valoir plus).
* nul quand les vecteurs sont à 90° l'un de l'autre.
* minimal quand les vecteurs sont colinéaires mais de sens opposé (le cos vaut -1 et ne peut pas valoir moins).

$$ \text{d}s $$ : c'est une surface infinitésimale, une surface élémentaire. Si on pense à un ballon de rugby, il suffit d'imaginer qu'on dessine dessus des carrés de 1 mm de côté. Vu de loin on recouvre parfaitement le ballon. À y regarder de plus près chaque facette, chaque carré élémentaire, possède une orientation différente de celle de son voisin. Les différences sont faibles entre deux carrés adjacents. Ci-dessous, une illustration de ce que j'ai en tête. Quoi qu'il en soit, on constate que les facettes qui sont au sommet et à la base du ballon sont à 90° des facettes qui se trouvent à l'équateur (aux pôles les facettes sont horizontales alors qu'à l'équateur les facettes sont verticales).

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/gauss-ballon.webp"
    alt="Surface 3D en forme de dôme découpée en petites facettes colorées, chacune avec sa propre orientation, comme les surfaces élémentaires ds"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Une surface découpée en facettes élémentaires ds, chacune avec sa propre orientation.</figcaption>
</figure>


$$ \vec{E} \cdot \hat{n} \ \text{d}s $$ : c'est le flux élémentaire de $$ \vec{E}$$ à travers $$ \text{d}s $$. Quand on pense à un flux, on pense souvent à l'eau qui coule à travers un trou. Ici rien ne coule. En fait ici le flux mesure la quantité de champ électrique qui passe à travers la surface élémentaire. Dans l'illustration ci-dessous, le champ électrique est constant (les lignes sont parallèles sur toute la largeur de la page) mais on fait varier l'angle de la surface élémentaire $$ \text{d}s$$. À gauche il y a 8 lignes qui passent à travers. Forcément plus il y a de l'angle et moins il y a de lignes de champ qui traversent la surface (l'épaisseur est censée être nulle). À la fin, à droite, plus aucune ligne ne passe et le flux est nul.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/flux.webp"
    alt="Lignes de champ E horizontales traversant un élément de surface ds rouge de plus en plus incliné, avec sa normale n, du flux maximal au flux nul"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Champ constant, surface de plus en plus inclinée : le flux passe du maximum à zéro.</figcaption>
</figure>


$$ \oint\limits_S $$ : c'est la somme intégrale sur toute la surface de tous les flux élémentaires. Il faut bien comprendre que c'est une intégrale double sur toute la surface (y a pas le signe de double intégration mais y a un "S". Le cercle indique que la surface est fermée). Si on reprend le ballon de rugby, "l’algorithme" de la somme intégrale pourrait ressembler à ce qui suit.

Pour chaque facette sur la surface du ballon :

* Déterminer la valeur de sa surface $$ \text{d}s $$ (elle peut être constante. 1 mm x 1 mm par exemple).
* Déterminer $$ \hat{n} $$ (on sait que ce vecteur a une longueur de 1 mais quelle est son orientation et son sens ?).
* Ceci fait, au point, déterminer les caractéristiques du champ électrique (intensité, sens, orientation).
* Faire le produit scalaire de $$ \vec{E}$$ par $$ \hat{n} $$.
* Multiplier le nombre obtenu par la valeur de $$ \text{d}s $$ (hé oui, il ne faut pas l'oublier celui-là, chaque facette a une surface...).


<!-- ###################################################################### -->
### Le terme de droite de la forme intégrale
{: .no_toc }

$$\frac{q_{enc}}{\varepsilon_o}$$

$$ q_{enc} $$ : c'est la quantité de charges enfermées par la surface close. C'est une quantité nette exprimée en coulombs. S'il y a autant de charges positives que négatives la somme est nulle.

***Remarque :*** C'est un point de vocabulaire. Les charges électriques dont on parle ici sont des charges "statiques". Ce sont elles qui engendrent un champ électrostatique. Il existe un autre type de champ électrique qui lui est induit par la variation dans le temps d'un champ magnétique (loi de Faraday).

$$ \varepsilon_o $$ : c'est la permittivité du vide. C'est un coefficient qui traduit le fait que le vide est plus ou moins sensible au champ électrique. On le voit, dans la formule $$ \varepsilon_o $$ agit comme un facteur de mise à l'échelle. On pourrait très bien imaginer un système d'unités dans lequel $$ \varepsilon_o $$ n’apparaîtrait pas dans cette formule (mais bon, il apparaîtrait ailleurs c'est sûr).




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À propos de la première équation

En français dans le texte on doit lire : le flux électrique qui passe au travers d'une surface fermée S est proportionnel au nombre de charges électriques contenues dans le volume ainsi délimité.

En ce qui me concerne, je "visualise" la situation de la façon suivante :

1. J'imagine un ballon de baudruche dans lequel je dépose quelques charges positives. Des lignes de champ électrostatiques sortent alors de ce dernier et vont rejoindre des charges négatives quelque part en dehors du ballon. Le flux électrique est positif car les lignes sortent du ballon. C'est ce qui est représenté dans la figure suivante.
2. Si je mets 5 charges positives et 5 charges négatives, aucune ligne de champ ne sort du ballon. Il y a bien des lignes de champ électriques entre les charges positives et négatives mais elles vont directement des unes aux autres. De toute façon, si une ligne de champ issue d'une charge positive sortait du ballon elle serait obligée de revenir dans le ballon pour rejoindre une charge négative. Le flux sortant serait donc compensé par un flux rentrant et le flux résultant serait nul.
3. Si je mets uniquement des charges négatives alors, venues de l'espace, des lignes de champ rentrent dans le ballon et vont terminer leur course sur les charges négatives. Le flux électrique est négatif car les lignes de champ rentrent dans le ballon.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/lignechamp.webp"
    alt="Lignes de champ partant d'une charge + entourée d'une sphère bleue et allant vers une charge -, le flux sort de la sphère"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Charges positives dans le ballon : les lignes de champ sortent, le flux est positif.</figcaption>
</figure>


<!-- ###################################################################### -->
### Remarque
{: .no_toc }

L'univers est en équilibre électrique. Il y a donc autant de charges positives que de charges négatives. En conséquence, dans l'expérience de pensée précédente, si je mets des charges positives dans le ballon, je ne romps pas l'équilibre. Il y a simplement un nombre identique de charges de signe opposé qui sont en dehors du ballon. C'est pour cette raison que je peux dire que dans le cas 1, des lignes sortent du ballon pour rejoindre des charges négatives en dehors de ce dernier. Idem dans le cas 3, si je mets des charges négatives dans le ballon alors je suis sûr que dans l'espace il y a autant de charges positives qui ne "cherchent" plus qu'à tendre une ligne de champ entre elles et les charges qui sont à l'intérieur du ballon.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Décortiquons la forme différentielle

$$\vec{\nabla} \cdot \vec{E} = \frac{\rho }{\varepsilon_o}$$


<!-- ###################################################################### -->
### Le terme de gauche de la forme différentielle
{: .no_toc }

$$\vec{\nabla} \cdot \vec{E}$$

$$ \vec{\nabla}$$ : le triangle inversé se nomme nabla. C'est un opérateur différentiel vectoriel. Pas de panique... Cela veut simplement dire qu'il s'agit d'un vecteur dont les composantes sont des dérivées partielles. Typiquement on a :
$$\vec{\nabla} = \hat{i} \frac{\partial }{\partial x} + \hat{j} \frac{\partial }{\partial y} + \hat{k} \frac{\partial }{\partial z}$$

Histoire de bien garder en tête que $$ \vec{\nabla}$$ est un vecteur et quitte à être un peu lourd, notons qu'on peut l'écrire aussi comme ça :

$$
\vec{\nabla} = \begin{pmatrix}\frac{\partial }{\partial x}
\\ \frac{\partial }{\partial y}
\\ \frac{\partial }{\partial z}
\end{pmatrix}
$$

Ce qui est gênant c'est que pour l'instant on ne voit pas sur quoi l'opérateur s'applique et on ne voit pas non plus comment on va pouvoir manipuler tout ça. En fait tout va dépendre de l'opération (produit scalaire, produit vectoriel...) ainsi que de l'objet auquel on va appliquer l'opérateur $$ \vec{\nabla}$$ (sur un vecteur, sur un champ scalaire).

Dans le cas qui nous intéresse, première ligne de la table ci-dessous, le produit scalaire du vecteur nabla et d'un vecteur, retourne un scalaire (c'est le propre du produit scalaire). Ce dernier est la somme des dérivées partielles de chacune des composantes du vecteur (dérivée de $$E_x$$ par rapport à $$x$$ plus la dérivée de $$E_y$$ par rapport à $$y$$ etc.)

| Opération | Écriture | Nom | Opérandes | Résultat |
|:---       |:---      |:--- |:---       |:---      |
| Produit scalaire | $$ \vec{\nabla} \cdot \vec{E} $$ | Divergence | $$ (\frac{\partial }{\partial x},\frac{\partial }{\partial y},\frac{\partial }{\partial z}) \cdot (E_x,E_y,E_z)$$ | $$ \frac{\partial E_x }{\partial x} + \frac{\partial E_y}{\partial y} + \frac{\partial E_z}{\partial z}$$ |
| Produit vectoriel | $$ \vec{\nabla} \times \vec{E}$$ | Rotationnel (Curl) | $$ (\frac{\partial }{\partial x},\frac{\partial }{\partial y},\frac{\partial }{\partial z}) \times (E_x,E_y,E_z)$$ | $$ \begin{pmatrix}\frac{\partial E_z}{\partial y}-\frac{\partial E_y}{\partial z} \\ \frac{\partial E_x}{\partial z}-\frac{\partial E_z}{\partial x} \\ \frac{\partial E_y}{\partial x}-\frac{\partial E_x}{\partial y}\end{pmatrix}$$|
| Application sur un champ scalaire | $$\vec{\nabla} \phi$$ | Gradient | $$(\frac{\partial }{\partial x},\frac{\partial }{\partial y},\frac{\partial }{\partial z})  \phi$$ | $$ \begin{pmatrix}\frac{\partial \phi}{\partial x} \\ \frac{\partial \phi}{\partial y} \\ \frac{\partial \phi}{\partial z} \end{pmatrix}$$ |


<!-- ###################################################################### -->
### Remarque
{: .no_toc }

Non, non, je n'ai pas l'intention d'expliquer les lignes 2 et 3 du tableau. Elles sont là pour illustrer le fait que l'opérateur nabla s'applique de 3 façons différentes (divergence, rotationnel, gradient).

Pour essayer de saisir à quoi correspond la divergence (1re ligne), raisonnons à une dimension. On considère dans l'exemple qui suit que les composantes $$E_y$$ et $$E_z$$ sont nulles. Je m'impose en plus que $$E_x$$ varie en $$x^2$$. Alors si je calcule la divergence, seule la composante en $$x$$ va rentrer en jeu. Cette dernière vaut $$2x$$.

Ci-dessous, on a tracé le champ électrique aux abscisses 1, 2 et 3, ainsi que la divergence en ces points :

| $$x$$ | $$E_x = x^2$$ (longueur de la flèche) | $$\vec{\nabla} \cdot \vec{E} = 2x$$ |
|:---:|:---:|:---:|
| 1 | 1 | 2 |
| 2 | 4 | 4 |
| 3 | 9 | 6 |

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/Div.webp"
    alt="Axe x avec trois vecteurs E1, E2, E3 de plus en plus longs aux points 1, 2 et 3, et leurs divergences 2, 4 et 6"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Un champ en x² le long de l'axe x et la divergence calculée en trois points.</figcaption>
</figure>


Une autre façon de "voir" les choses est de se placer en 2 et de calculer la divergence qui dans notre cas correspond à la dérivée (dans l'exemple, il n'y a pas de composante en y ni en z).

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/div2.webp"
    alt="Courbe de Ex en x² en bleu et sa tangente en x=2 en pointillés orange, de pente 4, égale à la divergence de E en ce point"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>En une dimension, la divergence en x = 2 est la pente de la tangente.</figcaption>
</figure>


On retiendra qu'une divergence positive indique que les vecteurs s'écartent du point où on fait le calcul. Le point se comporte comme une source, une fontaine qui coule. Réciproquement une divergence négative indique que les vecteurs concourent vers le point où la divergence est évaluée (le point se comporte donc comme la bonde d'un évier). Ci-dessous un champ vectoriel à deux dimensions dont la divergence est négative au point (0,0).

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/div3.webp"
    alt="Champ de vecteurs 2D dont toutes les flèches convergent vers l'origine : divergence négative, le point se comporte comme un puits"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Divergence négative à l'origine : le point se comporte comme la bonde d'un évier.</figcaption>
</figure>


$$ \vec{\nabla} \cdot \vec{E}$$ : c'est la divergence du champ électrique au point considéré. Si elle est positive les vecteurs du champ électrique s'écartent du point d'étude. Dans le cas contraire, quand la divergence est négative, les vecteurs du champ électrique convergent vers le point d'étude.


<!-- ###################################################################### -->
### Le terme de droite de la forme différentielle
{: .no_toc }

$$\frac{\rho }{\varepsilon_o}$$

$$ \rho $$ : c'est la densité de charge électrique au point d'étude. C'est donc le rapport d'une quantité de charge sur un volume.

$$ \varepsilon_o $$ : c'est la même que tout à l'heure.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Ça va mieux en le disant

* La forme intégrale met en relation le flux à travers une surface fermée et la quantité de charges contenue dans la surface en question. On regarde donc la situation "de loin", globalement. On intègre la situation. Typiquement on l'utilisera lorsque, connaissant une distribution de charges, on cherche à déterminer le flux électrique à travers une surface (flux à travers un cylindre qui entoure un fil conducteur contenant n charges par centimètre par exemple). Il faut donc garder en tête qu'on s'intéresse au résultat global et pas à ce qui se passe en chaque point.
* La forme différentielle s’intéresse à ce qui se passe en un point particulier. C'est un cas limite dans lequel on fait tendre la surface fermée précédente vers un tout petit volume autour d'un point particulier. Par exemple, on l'utilisera lorsque, connaissant l'expression du champ électrique en fonction de x, y et z, on souhaite déterminer la densité de charge en un point particulier (x = 2, y = 0 et z = 42 par exemple).



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

On sait maintenant lire chaque terme des deux formes et quand utiliser l'une ou l'autre. Reste la question qui me gênait le plus à l'époque : comment passe-t-on de la première à la seconde ? Dans l'[épisode 01]({%link docs/03_maths/013_gauss_forme_integrale_differentielle/gauss_forme_integrale_et_differentielle_01.md%}), on construit un petit volume autour d'un point, on le fait tendre vers zéro et la divergence apparaît d'elle-même.




----

| Épisode précédent | Épisode suivant |
|:---|---:|
| | [Épisode 01 : De l'intégrale à la différentielle →]({%link docs/03_maths/013_gauss_forme_integrale_differentielle/gauss_forme_integrale_et_differentielle_01.md%}) |
