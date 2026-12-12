---
published: true
author: 40tude
lang: fr
layout: default
title: "Montage récepteur GPS Starlane pour le chronomètre"
description: "Installation d'un récepteur GPS Starlane sur le RSV4 pour déclencher le chrono tout seul : dépose de la selle, levée du réservoir et passage du câble."
image: docs/07_moto/rsv4_sur_circuit/018_montage_recepteur_gps_starlane_pour_le_chronometre/assets/img00.webp
twitter:
  card: summary_large_image
parent: "RSV4 sur circuit"
nav_order: 18
date:               2023-03-28 23:35:00
last_modified_date: 2026-12-12 15:02:54
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


L'idée, c'est qu'à l'instar de ce qui est disponible en standard sur les Ducati (je crois), je puisse utiliser un récepteur GPS pour déclencher automatiquement le chronomètre du RSV4. Il faut dire que l'année dernière je n'ai jamais été capable de déclencher une fois correctement le chrono de manière manuelle. Souvent j'oublie, j'appuie mal, avant, après... Bref, c'est n'importe quoi et de mon point de vue, sur une moto de ce calibre le récepteur devrait être installé en standard.

Le récepteur se branche sur le bus CAN de la moto et normalement quand cette dernière est dans l'un des 3 modes RACE les temps sont enregistrés et consultables au tableau de bord. En fait, je ne sais pas vraiment comment cela se passe car je n'ai pas encore eu l'occasion de faire des tests. Dès que j'aurai pu essayer je viendrai faire une mise à jour de cette page. 😊

Quoi qu'il en soit je vais partager ici ce que j'ai fait lors de l'installation. Le truc important c'est qu'avec le récepteur Starlane il faut s'assurer qu'on va pouvoir appuyer sur le bouton afin de marquer l'endroit où l'on souhaite prendre les chronos. Du point de vue pratique cela veut dire qu'il faut que le chrono soit du côté du tableau de bord. Comme la prise de connexion au bus CAN est à l'arrière de la moto (sous la selle passager), il y a une rallonge qui est fournie. Pour le reste le colis comprend 2 malheureux autocollants/scratchs qui ne collent plus, une documentation et bien sûr le récepteur qu'il faut mettre "au soleil" pour qu'il puisse recevoir les signaux des satellites.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="Le récepteur GPS Starlane dans son sachet avec sa rallonge, posé sur la notice d'installation."
    style="max-width: 100%; height: auto;"
/>
<figcaption>Le contenu du colis.</figcaption>
</figure>


Démontage de la selle. ☣️ATTENTION : il faut vraiment être prudent et ne pas faire tomber les vis en question. Elles ont alors la fâcheuse habitude de glisser du côté de la batterie et c'est une vraie galère pour les récupérer. Ça sent le vécu ? Oui, oui je confirme ça sent le vécu. Ça m'est encore arrivé au remontage. Une buse, je suis une buse...🥴

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img01.webp"
    alt="Clé en T engagée dans l'une des vis de la selle, à côté de la coque arrière grise du RSV4."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Gare aux vis de la selle.</figcaption>
</figure>


Je dévisse ensuite les 2 vis arrière qui tiennent le réservoir. Pas de difficulté. Ça manque de graisse de mon point de vue. Au remontage il ne faudra pas serrer comme un sourd. Il y a un silent-bloc en caoutchouc qui s'écrase (la doc dit 7 Nm).

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img02.webp"
    alt="Clé à cliquet sur l'une des vis arrière du réservoir, sous la selle, près de la batterie."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les 2 vis arrière du réservoir.</figcaption>
</figure>

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img03.webp"
    alt="Vue éclatée du réservoir dans la documentation, avec le tableau des couples dont 7 Nm pour les vis arrière."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La doc dit 7 Nm.</figcaption>
</figure>


On dévisse ensuite l'avant du réservoir.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img04.webp"
    alt="Clé en T dans la vis avant du réservoir, juste devant le té de fourche."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'avant du réservoir.</figcaption>
</figure>


Pour démonter les caches latéraux il y a 3 vis à enlever de chaque côté.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img05.webp"
    alt="Clé en T sur l'une des vis du cache latéral gauche, sous le réservoir, au-dessus du moteur."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les vis des caches latéraux.</figcaption>
</figure>

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img06.webp"
    alt="Main qui dévisse une vis du cache latéral, près de l'amortisseur jaune."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Trois vis de chaque côté.</figcaption>
</figure>


Si on a l'intention d'enlever le réservoir, il ne faut pas oublier de déconnecter les 3 connecteurs qui sont du côté de la selle. Il ne faut pas forcer. Au pire prendre son temps avec la lampe d'un portable ou une baladeuse. Si je me rappelle, sur le blanc faut lever une languette, sur les noirs faut presser un truc.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img07.webp"
    alt="Les connecteurs électriques blanc et noirs à débrancher sous l'arrière du réservoir, tenus à la main."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les 3 connecteurs.</figcaption>
</figure>


Avant de pouvoir soulever l'avant du réservoir, il faut encore débrancher les 2 durites. Attention, l'une des deux (pourquoi une sur 2 et pas les 2 ou aucune... Mystère...) est tenue par un clip. Faut une pince "spéciale" sinon ça va être une orgie.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img08.webp"
    alt="Les deux durites sous l'avant du réservoir, l'une d'elles tenue par un clip métallique."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les 2 durites, dont une avec clip.</figcaption>
</figure>


Sur ce type de [pince](https://www.amazon.fr/KS-TOOLS-115-1045-Pince-forg%C3%A9e/dp/B001NYXZH2){:target="_blank"} il faut faire attention au sens lors de l'utilisation. Pour déclipser, le mors fin de la pince se trouve du côté du clip qui va se "détacher" (voir ci-dessous ainsi que l'autre photo à la fin de ce billet).

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img09.webp"
    alt="Mors de la pince à clips KS Tools engagés sur le clip de la durite pour le déclipser."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le mors fin côté clip.</figcaption>
</figure>


Les 2 durites sont libérées, délivrées 🎶

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img10.webp"
    alt="Les deux durites débranchées tenues entre les doigts, sous l'avant du réservoir."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Libérées, délivrées.</figcaption>
</figure>


On peut dorénavant soulever l'avant du réservoir.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img11.webp"
    alt="Le réservoir soulevé et calé par un manche en bois, laissant voir le boîtier électronique en dessous."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'avant du réservoir soulevé.</figcaption>
</figure>


J'utilise un maillet manche en bois et tête en caoutchouc pour ne rien abîmer mais tenir le réservoir en l'air.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img12.webp"
    alt="Maillet à manche en bois qui maintient le réservoir levé au-dessus de la boîte à air et du boîtier électronique."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le maillet en guise de béquille.</figcaption>
</figure>


Ensuite on arrive au raccord jaune de la durite d'essence. Normalement c'est simple. Il faut lever le raccord jaune, tenir en place la durite de droite qui est "dure" et susceptible de casser, puis tirer sur la durite de gauche qui est plus souple.

Je n'ai pas été fichu de les débrancher. Honte à moi, je suis une bouse... Si vous savez le faire je veux bien que vous laissiez un message dans les [Discussions](https://github.com/40tude/40tude.github.io/discussions){:target="_blank"}. J'y arrivais facilement sur le ZX6R mais là... Je n'arrive à rien et j'ai peur de casser un truc.

Quand c'est fait on peut enlever le réservoir et accéder à la boîte à air etc.

Cela dit pour passer le câble du récepteur GPS de l'arrière à l'avant de la moto, on peut s'en sortir avec le réservoir levé. Allez, on va continuer avec le réservoir en l'air.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img13.webp"
    alt="Raccord rapide jaune de la durite d'essence sous le réservoir, entre les faisceaux et le cadre."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le raccord jaune, invaincu.</figcaption>
</figure>


Il faut ensuite retrouver à l'arrière de la moto le connecteur à trois broches. Dans la photo ci-dessous il se trouve juste au-dessus du ressort de la serrure qui tient la selle du passager.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img14.webp"
    alt="Arrière de la moto sans selle, le connecteur à trois broches au-dessus du ressort de la serrure, la batterie en dessous."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le connecteur à 3 broches.</figcaption>
</figure>


Une pince plate fine permet de le faire sortir.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img15.webp"
    alt="Doigts qui extraient le connecteur blanc à trois broches à côté de la serrure de selle."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Sorti à la pince.</figcaption>
</figure>


Je connecte la rallonge fournie avec le récepteur et je commence à faire circuler le câble vers l'avant de la moto. En ce qui me concerne je suis parti du côté droit de la moto.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img16.webp"
    alt="La rallonge connectée qui part le long du faisceau sur le côté droit, à côté de la boîte à fusibles."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Départ côté droit.</figcaption>
</figure>


Sur le cadre il y a déjà pas mal d'autres câbles qui circulent. On trouve donc de la place facilement.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img17.webp"
    alt="Doigt qui montre le câble de la rallonge glissé le long du cadre, à côté des autres faisceaux."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le long du cadre.</figcaption>
</figure>

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img18.webp"
    alt="Le câble de la rallonge qui suit le cadre gris vers l'avant, au-dessus de l'amortisseur jaune."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Vers l'avant de la moto.</figcaption>
</figure>

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img19.webp"
    alt="Le câble qui passe sous le cadre entre le réservoir et le moteur, presque invisible."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Discret.</figcaption>
</figure>


Si besoin on peut fixer le câble avec un ou deux zips. Il ne faut pas serrer les zips comme une mule. À la fin j'ai aussi ajouté un bout de scotch américain pour coller le câble au cadre et m'assurer qu'il n'aille pas trop vers le moteur. Le scotch est caché par le réservoir quand on le repose à sa place. On ne voit rien. Ça va.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img20.webp"
    alt="Câble scotché au cadre le long de la boîte à air, avec le réservoir encore levé."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Un bout de scotch américain.</figcaption>
</figure>


Finalement l'autre extrémité de la rallonge arrive au tableau de bord.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img21.webp"
    alt="Connecteur blanc de la rallonge tenu à la main, sorti près de la clé de contact et du té de fourche."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'arrivée au tableau de bord.</figcaption>
</figure>


J'ai essayé pas mal d'options mais rien n'allait vraiment. Par exemple scratcher le récepteur sur la casquette de l'écran du tableau de bord. Un : les scotchs fournis ne collent pas. Deux : je vais encore moins voir quand ma tête sera sur le réservoir... Ensuite, pas vraiment de place pour faire une petite patte en alu, pas moyen de faire tenir le récepteur du côté de la serrure, entre les tubes de fourche.

Pour finir, comme il n'y a pas de poids, je décide de zipper le récepteur sur le câble d'embrayage. Sur la photo ci-dessous, à droite de la clé de contact, il faut remarquer le bout de scotch noir qui empêche le câble du récepteur de se balader. Concernant les connecteurs (celui du récepteur et de la rallonge) je les ai enroulés de chatterton puis j'ai "bourré" tout ça dans la tête de fourche.

Enfin, j'ai pris le temps de m'assurer que la rallonge ne gêne pas la rotation du guidon.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img22.webp"
    alt="Récepteur Starlane zippé près de la clé de contact, devant le tableau de bord, avec un bout de scotch noir sur le câble."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le récepteur à côté du contacteur.</figcaption>
</figure>


À ce stade, un tour de clé permet de s'assurer que le récepteur est bien alimenté et clignote.

Le remontage n'appelle pas de remarque particulière si ce n'est l'utilisation de la pince à clips. Ce coup-ci c'est le bord épais qui se trouve du côté du clip qu'on veut accrocher (voir ci-dessous).

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img23.webp"
    alt="Pince à clips engagée par son bord épais sur le clip de la durite, pour le remonter."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le bord épais pour remonter.</figcaption>
</figure>


Finalement ça donne ça. En agrandissant la photo on voit la LED. En dessous il y a le petit interrupteur qu'il faut presser une fois par circuit (lire la doc) mais qu'on ne voit pas ici. Il faudra voir ce que cela donne avec les gants cette histoire.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img24.webp"
    alt="Vue d'ensemble du poste de pilotage avec le récepteur GPS Starlane noir installé à côté de la clé de contact."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le résultat.</figcaption>
</figure>


Ci-dessous une photo de la documentation livrée avec le récepteur.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img25.webp"
    alt="Notice Starlane en anglais : positionnement, branchement, mise en route et signification des clignotements de la LED."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La documentation Starlane.</figcaption>
</figure>
