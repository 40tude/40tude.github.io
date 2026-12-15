---
published: true
author: 40tude
# lang: en-US
lang: fr
layout: default
title: "Réglage des suspensions moto sur circuit : guide pas à pas pour mesurer et ajuster les réglages essentiels."
description: "Une méthode structurée pour mesurer et régler ses suspensions avant un track day, avec identification du paramètre clé à surveiller en roulage."
image: docs/07_moto/007_suspensions/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Motos"
# nav_order: 36
math: mathjax
date:               2026-04-10 15:00:00
# last_modified_date is updated by .git/hooks/pre-commit
last_modified_date: 2026-12-15 09:09:22
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }





<h2 align="center"><span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span></h2>






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* `FRONT_STATIC_SAG` = 25 mm
* `REAR_STATIC_SAG` = 10 mm
* `FRONT_DRIVER_SAG` = 35 mm
* `REAR_DRIVER_SAG` = 30 mm



<figure style="max-width: 325px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="Fourche RS660 Factory 2025"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Fourche RS660 Factory 2025</figcaption>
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
## Introduction

* On suppose que la fourche et l'amortisseur sont en bon état. Pas de fuite au joint spi, huile pas trop ancienne etc.
* Le but du jeu ici c'est de tenir compte de l'état de la moto et du pilote (poids équipé par exemple) et de régler, si possible, les suspensions pour un usage piste




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 0. Préliminaires

1- Mettre à portée de main la combinaisons, la dorsale, les bottes, le casque, les gants...

2- Vérifier que le réservoir est rempli entre 50% et 100%

3- Vérifier que la chaîne n'est pas trop tendue
* Si c'est le cas, le bras oscillant ne peut pas osciller librement, la chaîne tire sur le PSB... Bref, c'est vraiment pas une bonne chose.
* On peut en profiter pour vérifier que la chaîne est bien alignée

4- Mesurer la hauteur du joint spi de fourche. **Exemple:** $$\text{SPI} = 7 \text{ mm}$$ pour un RS 660 Factory

<figure style="max-width: 325px; margin: auto; text-align: center;">
<img
    src="./assets/img02.webp"
    alt="Mesure de la hauteur du joint spi de fourche"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Mesure de la hauteur du joint spi de fourche</figcaption>
</figure>



5- Mesurer la largeur du zip. **Exemple:** $$\text{ZIP} = 2.5 \text{ mm}$$

<figure style="max-width: 325px; margin: auto; text-align: center;">
<img
    src="./assets/img03.webp"
    alt="Mesure de la largeur du zip. On va dire 2.5 mm"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Mesure de la largeur du zip. On va dire 2.5 mm</figcaption>
</figure>


6- Poser le zip sur un des tubes de fourche

Pas la peine de serrer comme un sourd. Faut juste qu'il puisse coulisser sur le tube lorsque le joint spi va le pousser.

<figure style="max-width: 325px; margin: auto; text-align: center;">
<img
    src="./assets/img01.webp"
    alt="Poser un zip sur un des tubes de fourche"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Poser le zip sur un des tubes de fourche</figcaption>
</figure>





7- Retrouver dans le manuel utilisateur les valeurs des débattements AV er AR.

**Exemple:**

$$
\begin{align*}
\text{FRONT-STROKE} &= 120 \text{ mm} \\
\text{REAR-STROKE} &= 51.5 \text{ mm} \\
\end{align*}
$$




<figure style="max-width: 325px; margin: auto; text-align: center;">
<img
    src="./assets/img05.webp"
    alt=""
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Débattements de la fourche et de l'amortisseur dans la documentation  constructeur.</figcaption>
</figure>








8- Pour l'AV et l'AR retrouver dans la documentation les moyens de régler et les valeurs par défaut de :

- Précharge
- Rebond
- Compression
- Rebond rapide
- Compression rapide

<figure style="max-width: 325px; margin: auto; text-align: center;">
<img
    src="./assets/img04.webp"
    alt="Doc Aprilia. 1=précharge 2=compression (tube de droite) 3=détente (tube de droite)"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Doc Aprilia. 1=précharge 2=compression (tube de droite) 3=détente (tube de droite)</figcaption>
</figure>

En fonction des motos rebond, compression, rebond rapide et compression rapide peuvent ne PAS être disponibles. Certains réglages peuvent se trouver sur le pied de fourche (en bas). Dans certains cas on peut aussi retrouver les réglages de rebond et de compression sur chacun des tubes

**Exemple de valeurs par défaut**: La doc Aprilia du RS660 Factory indique qu'il n'y a qu'une configuration piste et n'indique donc aucune valeur pour un usage route. Ensuite il est précisé :
- Précharge (1) = -5 tours depuis la position complètement serrée
- Compression (2) = -16 clicks depuis la position fermée
- Détente (3) = -12 clicks depuis la position fermée



<figure style="max-width: 325px; margin: auto; text-align: center;">
<img
    src="./assets/img09.webp"
    alt="Doc Aprilia. 2&3=précharge 4=compression 1=détente"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Doc Aprilia. 2&3=précharge 4=compression 1=détente</figcaption>
</figure>

**Exemple de valeurs par défaut**: Là aussi la doc Aprilia du RS660 Factory indique qu'il n'y a qu'une configuration piste et n'indique donc aucune valeur pour un usage route. Ensuite il est précisé :
- Précharge (A) = 143 mm
- Compression (4) = -10 clicks depuis la position fermée
- Détente (1) = -20 clicks depuis la position fermée



7. Préparer les outils en conséquence
- Clé à pipe hexa de 17
- Clé Allen de 3
- ...


<figure style="max-width: 325px; margin: auto; text-align: center;">
<img
    src="./assets/img10.webp"
    alt="Clé pour régler la précontraint de l’amortisseur"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Clé pour régler la précontraint de l’amortisseur</figcaption>
</figure>



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ## 1. Fourche: Vérifier les réglages par défauts

### Pourquoi?:
{: .no_toc }

Pour vérifier car on sait jamais. Pour pouvoir y revenir le cas échéant.

### Comment?:
{: .no_toc }

#### **Précharge**
{: .no_toc }

1. Ouvrir (dévisser) et noter le nombre de tours de précharge sur les tubes gauche et droit
1. Fermer (visser) complètement et noter le nombre de tours disponibles
1. Ouvrir complètement la précharge sur les 2 tubes

### **Rebond (si disponible)**
{: .no_toc }

1. Ouvrir et noter le nombre de clics de rebond sur les tubes gauche et/ou droit
1. Fermer complètement et noter le nombre de clics disponible
1. Ouvrir complètement

#### **Compression (si disponible)**
{: .no_toc }

1. Ouvrir et noter le nombre de clics de compression sur les tubes gauche et/ou droit
1. Fermer complètement et noter le nombre de clics disponible
1. Ouvrir complètement
 -->


<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ## 1. Déterminer la buttée de fourche (bottom out) -->
## 1. Mesure des extensions maximum à l'avant et à l'arrière


### Pourquoi?:
{: .no_toc }

### Comment?:
{: .no_toc }

#### **AVANT:**
{: .no_toc }

1- Dévisser complètement la précharge, le rebond et la compression de la fourche

2- Étendre la fourche à son maximum.
* Il vaut mieux être 2.
* Faire basculer la moto sur sa béquille latérale jusqu'à ce que le pneu AV ne touche plus terre. Ou alors... Utiliser une béquille de stand qui soulève la moto par le té inférieur de la colonne de direction.

<figure style="max-width: 325px; margin: auto; text-align: center;">
<img
    src="./assets/img12.webp"
    alt="Béquille de stand AV"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Béquille de stand AV</figcaption>
</figure>

3- Mesurer alors la longueur entre le fourreau et le pied de fourche (ne pas mesurer sous le joint spi).

**Exemple:**

$$\text{F1} = 143 \text{ mm}$$





#### **ARRIÈRE:**
{: .no_toc }

1- Poser un morceau de scotch bleu à peinture sur le dosseret de selle, à la verticale de l'axe de la roue arrière. Faire une croix au feutre.

2- Dévisser complètement la précharge, le rebond et la compression de l'amortisseur

3- Étendre l'amortisseur à son maximum.
* Il vaut mieux être 2
* Faire basculer la moto sur sa béquille latérale jusqu'à ce que le pneu AR ne touche plus terre.

4- Mesurer alors la longueur entre l'axe de la roue AR et la croix.

**Exemple:**

$$\text{R1} = ??? \text{ mm}$$

















<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 2. Mesure de la course morte (static sag, moto SANS pilote)

### Pourquoi?:
{: .no_toc }

### Comment?:
{: .no_toc }

#### **AVANT:**
{: .no_toc }


1- Manipuler doucement la moto et la mettre verticale sur ses deux roues

2- Mesurer la longueur entre le fourreau et le pied de fourche (ne pas mesurer sous le joint spi).

**Exemple:**

$$\text{F2} = 115 \text{ mm}$$

3- Application numérique:

$$
\begin{align*}
\text{FRONT-STATIC-SAG} & = \text{F1} - \text{F2} \\
\text{FRONT-STATIC-SAG} & = 143 - 115 \\
\text{FRONT-STATIC-SAG} & = 28 \text{ mm}
\end{align*}
$$


* Sur piste on veut un `STATIC_SAG` proche de 25 mm
* Ici, avec 28 mm, la moto s'enfonce un peu trop. Faut ajouter/fermer la précharge
* On ferme de 4 tours par exemple
* On mesure à nouveau et on lit $$\text{F2} = 118 \text{ mm}$$.
* Du coup on a:

$$
\begin{align*}
\text{FRONT-STATIC-SAG} & = \text{F1} - \text{F2} \\
\text{FRONT-STATIC-SAG} & = 143 - 118 \\
\text{FRONT-STATIC-SAG} & = 25 \text{ mm}
\end{align*}
$$

4- On touche plus à rien


#### **ARRIÈRE:**
{: .no_toc }

1- Manipuler doucement la moto et la mettre verticale sur ses deux roues

2- Mesurer la longueur entre l'axe de la roue AR et la croix.

**Exemple:**

$$\text{R2} = ??? \text{ mm}$$

$$
\begin{align*}
\text{REAR-STATIC-SAG} & = \text{R1} - \text{R2} \\
\text{REAR-STATIC-SAG} & = ??? - ??? \\
\text{REAR-STATIC-SAG} & = 10 \text{ mm}
\end{align*}
$$



3- Sur piste on veut un `STATIC_SAG` proche de 10 mm

4- On touche plus à rien





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 4. Mesure de la précharge statique (driver sag, moto AVEC pilote)

### Pourquoi?:
{: .no_toc }

### Comment?:
{: .no_toc }

#### **AVANT:**
{: .no_toc }

1- S'équiper: bottes, gants, casque, combine ou blouson

2- Monter DOUCEMENT sur la moto
* Faire mesurer par "l'esclave" de service

**Exemple:**

$$\text{F3} = 108 \text{ mm}$$



3- Application numérique:

$$
\begin{align*}
\text{FRONT-DRIVER-SAG} & = \text{F1} - \text{F3} \\
\text{FRONT-DRIVER-SAG} & = 143 - 108 \\
\text{FRONT-DRIVER-SAG} & = 35 \text{ mm}
\end{align*}
$$


4- Sur piste on veut un `FRONT_DRIVER_SAG` proche de 35 mm


<!-- 1. Freiner de l'avant et pomper plusieurs fois la fourche
1. Faire une autre mesure.
**Exemple:**
$$\text{F3} = 109 \text{ mm}$$
    1. C'est OK si la difference est de l'ordre du mm
    1. Si y a une grande difference, faire la révision de la fourche (huile, joints...)
1. Prendre la valeur moyenne des 2 valeurs précédentes
1. Objectifs `DRIVER_SAG` = 35 mm -->

Ajustements:
* Si on lit 30 mm il faut ouvrir la précharge. Si on est tout ouvert et si on atteint toujours pas la valeur souhaitée, le pilote est trop léger. Faut changer les ressorts
* Si on lit 40 mm il faut fermer la précharge. Si on est tout fermé et si on atteint toujours pas la valeur souhaitée, le pilote est trop lourd. Faut changer les ressorts







#### **ARRIÈRE:**
{: .no_toc }

**Exemple:**

$$\text{F3} = 108 \text{ mm}$$

1- Application numérique:

$$
\begin{align*}
\text{REAR-DRIVER-SAG} & = \text{F1} - \text{F3} \\
\text{REAR-DRIVER-SAG} & = 143 - 108 \\
\text{REAR-DRIVER-SAG} & = 35 \text{ mm}
\end{align*}
$$


2- Sur piste on veut un `REAR_DRIVER_SAG` proche de 30 mm



Ajustements:
* Si on lit 25 mm il faut ouvrir la précharge. Si on est tout ouvert et si on atteint toujours pas la valeur souhaitée, le pilote est trop léger. Faut changer le ressort
* Si on lit 40 mm il faut fermer la précharge. Si on est tout fermé et si on atteint toujours pas la valeur souhaitée, le pilote est trop lourd. Faut changer le ressort














<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 5. Mesurer la buttée de fourche en fonction du réglage de précharge

### Pourquoi?:
{: .no_toc }

### Comment?:
{: .no_toc }



#### **AVANT:**
{: .no_toc }


1- Étendre la fourche à son maximum

2- Mesurer du fourreau au pied (ne pas mesurer sous le joint spi).
**Exemple:** $$\text{F1} = 146 \text{ mm}$$


3- Application numérique:

$$
\begin{align*}
\text{BOTTOM-OUT} & = \text{FULL-EXT} - \text{FRONT-STROKE} \\
\text{BOTTOM-OUT} & = 146 - 120 \\
\text{BOTTOM-OUT} & = 26 \text{ mm}
\end{align*}
$$









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 6. Calculer la limite à surveiller pendant le track day

### Pourquoi?:
{: .no_toc }

* Il faut faire travailler la suspension sur la plus grande plage possible
* Mais il ne faut pas que la fourche par exemple, arrive en butée car alors il ne reste plus que le pneu AV pour amortir et généralement cela se termine mal

### Comment?:
{: .no_toc }

1- Par exemple, pour l'AV on veut $$\text{MARGIN} = 10 \text{ mm}$$ avant que la fourche n'arrive en butée

2- La distance minimale entre le pied de fourche et le bas du zip doit donc être égale à:

$$
\begin{align*}
\text{LIMIT} & = \text{F1} - \text{FRONT-STROKE} - \text{SPI} - \text{ZIP} + \text{MARGIN} \\
\text{LIMIT} & = 146 - 120 - 7 - 2.5 + 10 \\
\text{LIMIT} & = 26.5 \text{ mm}
\end{align*}
$$

3- Il ne faut pas que le bas du zip descende sous les 27 mm

4- Sur le tube, poser un sticker à 27 mm du pied de fourche ou noter la valeur sur [la feuille de session]({%link docs/07_moto/002_feuille_sessions/assets/sessions.pdf%})

Ajustements:

* Si le bas du zip dépasse la limite (mesure inf à 27 mm) il faut fermer la précharge et/ou vérifier les mesures
* Si le bas du zip reste loin de la limite on peut freiner plus fort et/ou vérifier les mesures





<!-- Link to a video -->
<!-- <figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/MIeYz6aMBbk"
    title="Add a title"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">TODO: Add a legend</figcaption>
</figure> -->





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 7. Mettre les valeurs par défaut des hydrauliques (compression, détente)


### Pourquoi?:
{: .no_toc }

### Comment?:
{: .no_toc }


#### **AVANT:**
{: .no_toc }

1- Retrouver les valeurs qu'on a noté au tout début

2- Pomper à l'AV et vérifier que ce dernier remonte à sa position initiale SANS la dépasser.

3- Ne pas hésiter à faire des tests en ouvrant tout (la moto doit faire le yoyo) et en fermant tout (impossible d'enfoncer la fourche ou bien cette dernière remonte tout doucement).

**Objectif:** Il faut que l'AV remonte vite mais SANS dépasser la position d'équilibre.




#### **ARRIÈRE:**
{: .no_toc }

1- Retrouver les valeurs qu'on a noté au tout début

2- Pomper à l'AR et vérifier que ce dernier remonte à sa position initiale sans la dépasser.

3- Faire des tests en ouvrant tout et en fermant tout.

**Objectif:** Il faut que l'AR remonte vite mais SANS dépasser la position d'équilibre.




#### **AVANT** et **ARRIÈRE:**
{: .no_toc }

1- Pomper AV et AR et vérifier que l'avant et l'arrière se comportent de manière similaire.

2- L'AV ne doit pas plonger ou remonter plus vite que l'AR par exemple.


**kObjectif:** La moto doit rester horizontale si on appui bien sur l'avant et l'arrière.












<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

On va commencer par enlever le scotch du dosseret.

Avant de partir au track day faudra noter sur la feuille de session les réglages usine. En effet si lors de la première session ça va pas du tout faudra les réutiliser.

Ensuite avant de partir en session faudra, de temps en temps, penser à remonter le joint spi si on veut connaître le niveau d'enfoncement de la fourche (faut pas faire une fixette non plus)

Lors du track day on pourra utiliser [la lecture des pneus]({%link docs/07_moto/006_lecture_des_pneus/lecture_des_pneus.md%}) pour affiner les réglages.

Faudra refaire les réglages si le centre de gravité moto+pilote varie. Par exemple le pilote perd 5 kg et devient beau comme un Dieu, on change l'assiette de la moto, on monte des commande reculées, on change les bracelets pour les faire passer sous le té de fourche.

<figure style="max-width: 325px; margin: auto; text-align: center;">
<img src="./assets/img11.webp"
    alt="RS 660 avec des bracelets montés bas"
    style="width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>RS 660 avec des bracelets montés bas</figcaption>
</figure>


<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliography


<!--
https://acidmoto.ch/site/comment-bien-regler-ses-suspensions-guide-pour-comprendre-avant-de-toucher/


 -->