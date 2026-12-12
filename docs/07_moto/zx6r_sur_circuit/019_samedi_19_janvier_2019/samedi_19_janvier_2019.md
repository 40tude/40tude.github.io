---
published: true
author: 40tude
lang: fr
layout: default
title: "Installation d'une nouvelle batterie"
description: "Durite PAM Racing trop courte, puis batterie morte à 10,6 V : remplissage d'électrolyte et première charge d'une Yuasa neuve pour la ZX6R."
image: docs/07_moto/zx6r_sur_circuit/019_samedi_19_janvier_2019/assets/img00.webp
twitter:
  card: summary_large_image
parent: "ZX6R sur circuit"
nav_order: 19
date:               2019-01-19 23:31:25
last_modified_date: 2026-12-12 10:32:22
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


J'ai reçu les pièces de chez [PAM Racing](https://www.pam-racing.com/){:target="_blank"}. Manque de pot, sur le lot, la durite de frein AR "avia" est trop courte. Il en manque même un sacré bout.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="Main tenant la durite de frein arrière aviation neuve, trop courte pour rejoindre le maître-cylindre"
    style="max-width: 100%; height: auto;"
/>
<figcaption>La durite reçue est bien trop courte.</figcaption>
</figure>

Suite appel téléphonique, il s'agit d'une erreur de saisie sur le site web. Je renvoie la durite avec la facture de Colissimo et ils vont me réexpédier la bonne référence et déduire le coût du retour. Bon, c'est pas Amazon mais ça va le faire quand même.

J'en ai profité pour tester l'option d'enlèvement de colis dans la boite aux lettres. Ça a été presque parfait.

En tout cas l'équipe de PAM Racing est sympa et réactive.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Installation d'une nouvelle batterie

Le concessionnaire a finalement reçu et fait tailler la clé de contact qui avait été perdue dans leurs locaux. J'y suis retourné pour faire faire l’appairage entre l'ECU et la nouvelle clé. J'en ai profité pour leur demander qu'ils me mettent un coup de pétard sur le PSB et qu'ils vérifient que la moto démarre bien.

Cela n'a pas pris beaucoup de temps mais au final le verdict est tombé : la batterie est morte. Je m'en doutais quand j'ai acheté la moto car cette dernière n'était pas sous monitoring de type OptiMATE et n'avait pas été utilisée régulièrement.

Une fois la batterie démontée voilà ce que je peux lire. 10,6 V... La cause est entendue.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img01.webp"
    alt="Multimètre affichant 10,66 V branché sur l'ancienne batterie GS GTX9-BS posée sur l'établi"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>10,6 V : l'ancienne batterie est morte.</figcaption>
</figure>

Je suis donc allé chercher une batterie de [Sasie Center](https://www.sasiecenter.com/){:target="_blank"}. La batterie arrive vide. C'est à nous de remplir l’électrolyte et de faire la première charge. Les instructions sont en anglais.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img02.webp"
    alt="Batterie Yuasa YTX9-BS neuve et sèche à côté de son pack d'électrolyte encore emballé"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La batterie neuve arrive vide, avec son électrolyte.</figcaption>
</figure>

Faut ôter les "bouchons" noirs du réservoir d'électrolyte mais laisser les capsules en alu.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img03.webp"
    alt="Pack d'électrolyte avec sa barrette de bouchons noirs marquée Do not open posée au-dessus"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les bouchons noirs à retirer, les capsules alu à laisser.</figcaption>
</figure>

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img04.webp"
    alt="Pack d'électrolyte retourné, les six capsules en aluminium encore scellées"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les six capsules en alu, encore intactes.</figcaption>
</figure>

La batterie (qui est sèche) possède de quoi percer les capsules en alu.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img05.webp"
    alt="Dessus de la batterie Yuasa ouverte, six orifices de remplissage avec leurs pointes de perçage"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les pointes qui percent les capsules.</figcaption>
</figure>

On place le réservoir et on appuie gentiment dessus. Bien s'assurer que tous les réservoirs se vident. Si besoin tapoter gentiment pour aider un peu (surtout au démarrage).

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img06.webp"
    alt="Pack d'électrolyte retourné et enfoncé sur la batterie Yuasa, en train de se vider"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le pack se vide dans la batterie.</figcaption>
</figure>

Quand les réservoirs sont vides et que l'électrolyte est dans la batterie y a de la tension mais on va quand même charger la batterie.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img07.webp"
    alt="Multimètre affichant 12,81 V sur la batterie Yuasa juste après le remplissage"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Déjà 12,8 V, mais on charge quand même.</figcaption>
</figure>

Là, j'ai branché un OptiMATE1. En fait j'ai un chargeur de batterie basique et je ne savais pas comment il allait se comporter. Comme l'OptiMATE charge avec un courant de 500 mA je l'ai laissé en place. J'oublie l'ensemble jusqu'au lendemain matin.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img08.webp"
    alt="Multimètre Tora en mode ampèremètre affichant 508, le courant de charge de l'OptiMATE en mA"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'OptiMATE charge à environ 500 mA.</figcaption>
</figure>

La tension est alors de 13,4 V. Tout va bien, on peut reboucher la batterie avec les bouchons noirs. On peut utiliser une cale en bois et un marteau pour finir d'enfoncer les bouchons. Pas la peine de taper comme un sourd.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img09.webp"
    alt="Multimètre affichant 13,42 V sur la batterie Yuasa chargée, câble du chargeur encore branché"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>13,4 V le lendemain matin : on peut reboucher.</figcaption>
</figure>

La réinstallation dans la moto se fait sans problème. J'en profite pour bien passer les câbles et faire le ménage dans le compartiment.

À propos du compartiment batterie, c'est sûr, je vais retirer la commande de valve d'échappement. Voir [le bas de cette page]({%link docs/07_moto/zx6r_sur_circuit/017_lundi_31_decembre_2018/lundi_31_decembre_2018.md%}){:target="_blank"} si besoin. J'ai été chercher les 3 composants électroniques dont j'avais besoin ainsi qu'une plaque à bande. Faut juste que je trouve de la résine. Dans tous les cas je ferai ça après que la moto aura été remontée et que je serai sûr que tout est OK par ailleurs. En effet, c'est pas essentiel. Je peux faire les premiers roulages avec la commande de valve à bord.

La vidéo qui va bien, en anglais :

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    src="https://www.youtube.com/embed/Xpg10yp4duo?start=0"
    loading="lazy"
    title="How to Fill and Charge Yuasa YTX14-BS Motorcycle Battery"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">Remplir et charger une batterie Yuasa neuve.</figcaption>
</figure>
