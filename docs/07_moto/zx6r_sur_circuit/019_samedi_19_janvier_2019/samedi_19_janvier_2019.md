---
published: true
author: 40tude
lang: fr
layout: default
title: "Installation d'une nouvelle batterie"
image: docs/07_moto/zx6r_sur_circuit/019_samedi_19_janvier_2019/assets/img00.webp
twitter:
  card: summary_large_image
parent: "ZX6R sur circuit"
nav_order: 19
date:               2019-01-19 23:31:25
last_modified_date: 2026-12-12 09:00:25
---

# {{ page.title }}
{: .no_toc }


J'ai reçu les pièces de chez [PAM Racing](https://www.pam-racing.com/){:target="_blank"}. Manque de pot, sur le lot, la durite de frein AR "avia" est trop courte. Il en manque même un sacré bout.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt=""
    style="max-width: 100%; height: auto;"
/>
<figcaption></figcaption>
</figure>

Suite appel téléphonique, il s'agit d'une erreur de saisie sur le site web. Je renvoie la durite avec la facture de Colissimo et ils vont me re-expédier la bonne référence et déduire le coût du retour. Bon, c'est pas Amazon mais ça va le faire quand même.

J'en ai profité pour tester l'option d'enlèvement de colis dans la boite aux lettres. Ça a été presque parfait.

En tout cas l'équipe de PAM Racing est sympa et réactive.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Installation d'une nouvelle batterie

Le concessionnaire a finalement reçu et fait tailler la clé de contact qui avait été perdue dans leurs locaux. J'y suis retourné pour faire faire l’appairage entre l'ECU et la nouvelle clé. J'en ai profité pour leur demander qu'ils me mettent un coup de pétard sur le PSB et qu'ils vérifient que la moto démarre bien.

Cela n'a pas pris beaucoup de temps mais au final le verdict est tombé : la batterie est morte. Je m'en doutais quand j'ai acheté la moto car cette dernière n'était pas sous monitoring de type OptiMATE et n'avait pas été utilisée régulièrement.

Une fois la batterie démontée voilà ce que je peux lire. 10.6 V... La cause est entendue.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img01.webp"
    alt=""
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>

Je suis donc allé cherché une batterie de [Sasie Center](https://www.sasiecenter.com/){:target="_blank"}. La batterie arrive vide. C'est à nous de remplir l’électrolyte et de faire la première charge. Les instructions sont en Anglais.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img02.webp"
    alt=""
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>

Faut ôter les "bouchons" noirs du réservoir d'électrolyte mais laisser les capsules en alu.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img03.webp"
    alt=""
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img04.webp"
    alt=""
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>

La batterie (qui est sèche) possède de quoi percer les capsules en alu.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img05.webp"
    alt=""
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>

On place le réservoir et on appuie gentiment dessus. Bien s'assurer que tous les réservoirs se vident. Si besoin tapoter gentiment pour aider un peu (surtout au démarrage).

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img06.webp"
    alt=""
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>

Quand les réservoirs sont vides et que l'électrolyte est dans la batterie y a de la tension mais on va quand même charger la batterie.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img07.webp"
    alt=""
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>

Là, j'ai branché un OptiMATE1. En fait j'ai un chargeur de batteire basique et je ne savais pas comment il allait se comporter. Comme l'OptiMATE charge avec un courant de 500 mA je l'ai laissé en place. J'oublie l'ensemble jusqu'au lendemain matin.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img08.webp"
    alt=""
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>

La tension est alors de 13.4V. Tout va bien, on peut reboucher la batterie avec les bouchons noirs. On peu utiliser une cale en bois et un marteau pour finir d'enfoncer les bouchons. Pas la peine de taper comme un sourd.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img09.webp"
    alt=""
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption></figcaption>
</figure>

La réinstallation dans la moto se fait sans problème. J'en profite pour bien passer les câbles et faire le ménage dans le compartiment.

À propos du compartiment batterie, c'est sûr, je vais retirer la commande de valve d'échappement. Voir [le bas cette page]({%link docs/07_moto/zx6r_sur_circuit/017_lundi_31_decembre_2018/lundi_31_decembre_2018.md%}){:target="_blank"} si besoin. J'ai été chercher les 3 composants électronique dont j'avais besoin ainsi qu'une plaque à bande. Faut juste que je trouve de la résine. Dans tous les cas je ferais ça après que la moto aura été remonté et que je serais sûr que tout est OK par ailleurs. En effet, c'est pas essentiel. Je peux faire les premiers roulages avec la commande de valve à bord.

La vidéo qui va bien en Anglais

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    src="https://www.youtube.com/embed/Xpg10yp4duo?start=0"
    loading="lazy"
    title="Vidéo YouTube"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
</figcaption>
</figure>
