---
published: true
author: 40tude
lang: fr
layout: default
title: "Nettoyage de Windows 10 - 00"
description: "Nettoyer Windows 10, épisode 00 : conventions, point de restauration, état des lieux, programmes au démarrage, registre, fichiers temporaires."
image: docs/04_windows/013_windows_10_debloat/assets/image-75_1.webp
twitter:
  card: summary_large_image
parent: "Windows"
#math: mathjax
date: 2022-11-28 19:16:38
last_modified_date: 2026-12-13 22:38:58
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }



## Épisode 00
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **3 épisodes**. Des notes de 2023 pour nettoyer Windows 10 pas à pas, outil par outil (prudence sous Windows 11).
>
> * [Épisode 00]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat.md%}) **(vous êtes ici)** : conventions, point de restauration, état des lieux, programmes au démarrage, registre et fichiers temporaires.
> * [Épisode 01]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_01.md%}) : nettoyage du disque, Windows10Debloater, confidentialité, indexation, outils de Chris Titus et de Pegasun.
> * [Épisode 02]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_02.md%}) : Windows Search, Autoruns, Planificateur de tâches, O&O AppBuster et ShutUp10++, conclusion et post-scriptum.

{: .warning }
Janvier 2025. Je viens de transférer ce billet. Pas d'embrouille, le billet parle de **Windows 10**. Si certains points sont sans doute applicables à Windows 11, la dernière mise à jour du billet date de janvier 2023. Beaucoup de choses ont évolué depuis. Bonne lecture mais prudence quand même...



<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-75_1.webp"
    alt="Boîte de dialogue Exécuter ouverte avec WIN + R, champ Ouvrir vide, au-dessus de la barre des tâches"
    style="max-width: 100%; height: auto;"
/>
<figcaption>WIN + R ouvre la boîte Exécuter</figcaption>
</figure>



1. TOC
{:toc}



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Introduction

Il y a très longtemps que je souhaitais faire un billet de ce type mais je ne trouvais jamais le temps de mettre mes notes au clair. Je ne promets rien, pas de multiplication de la vitesse par 10, pas de division par 4 du nombre de process en mémoire ou quoi que ce soit. Non, au mieux on aura un système Windows qui démarrera un peu plus vite, qui aura plus de RAM libre... Enfin bref, pas de miracles mais on aura appris des choses et le système sera dans un état plus sain.

Idéalement, je pense qu'il faudrait faire ce type de nettoyage 2 fois par an (en mai et en novembre par exemple car il y a des ponts et qu'on doit être capable de se programmer un slot). Désolé mais je n'ai pas une idée très claire du temps que cela prend.

Afin de faire de cette page un outil, une fois n'est pas coutume, il y a une table des matières. Comme on ne va pas tout faire ou tout relire à chaque fois, cela permet de retrouver rapidement tel ou tel paragraphe qui nous intéresse plus que les autres.

En plus, je pense que j'aurai l'occasion de revenir sur la page (c'est une "never ending story" cette affaire). De nouvelles sections vont apparaître, d'autres seront là mais "*à finir*", finalement certaines seront estampillées "obsolètes"... Bref, cette page est vivante et je vous propose :


<!-- ###################################################################### -->
### Méthode
{: .no_toc }

* De la parcourir une fois sans **rien faire** à part noter les sections intéressantes
* De refaire une passe en mettant en oeuvre telle ou telle section

<!-- Enfin, il pourra être utile d'aller faire un tour sur cette page qui recense quelques [trucs et astuces](https://www.40tude.fr/windows-10-notes-diverses/) supplémentaires et/ou sur celle-ci où je conserve les [raccourcis claviers](https://www.40tude.fr/win10-raccourcis-clavier/) que j'utilise au quotidien. -->




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conventions d'écriture utilisées dans ce billet


<!-- ###################################################################### -->
### 1er cas
{: .no_toc }

Dans le billet, si on voit :

* **WIN + R**
* "winver" + ENTER

Cela veut dire :

* Appuyer sur les touches Windows et "r"
* Taper le mot "winver" dans la boîte de dialogue puis taper sur ENTER

Si on revoit l'action au ralenti, voilà ce que cela donne à l'écran. Appui sur les touches Windows et "r". Pas besoin de saisir un "R" majuscule, il faut juste appuyer sur la touche "r". La boîte de dialogue pour la saisie de la commande apparaît.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-75_1.webp"
    alt="Boîte de dialogue Exécuter ouverte avec WIN + R, champ Ouvrir vide, au-dessus de la barre des tâches"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>WIN + R ouvre la boîte Exécuter</figcaption>
</figure>

Saisie de la commande "winver" puis appui sur ENTER

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-76.webp"
    alt="Boîte Exécuter avec la commande winver saisie avant d'appuyer sur ENTER"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On saisit la commande puis ENTER</figcaption>
</figure>


<!-- ###################################################################### -->
### 2e cas
{: .no_toc }

Maintenant, si dans le billet, j'écris

* WIN
* "info" + ENTER

Cela veut dire :

* Appuyer sur la touche Windows
* Commencer à taper le mot "info"
* Quand l'application recherchée apparaît, appuyer sur ENTER

À l'écran, voilà ce que cela donne. Appui sur la touche Win. Le menu Windows apparaît.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-75.webp"
    alt="Menu Démarrer de Windows 10 ouvert après un appui sur la touche WIN, liste des applications"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La touche WIN seule ouvre le menu Démarrer</figcaption>
</figure>


Il ne faut pas se poser de question et commencer à taper le mot "info" au clavier. Quand je tape les lettres, les différentes applications susceptibles d'être lancées apparaissent. Quand je vois celle que je veux en haut de la liste j'appuie sur ENTER.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-75-1.webp"
    alt="Recherche du menu Démarrer : en tapant info, Informations système apparaît en meilleur résultat"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Quelques lettres suffisent pour faire remonter l'application</figcaption>
</figure>


Dans le cas où il faudrait lancer l'application en question en mode **Administrateur**, pas besoin d'utiliser la souris. Il suffit d'utiliser les flèches du clavier pour se déplacer une fois à droite puis une fois vers le bas pour mettre le focus sur l'option "Exécuter en tant que...". Quand c'est fait, on appuie sur ENTER.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-77.webp"
    alt="Volet de droite de la recherche avec l'option Exécuter en tant qu'administrateur sélectionnée au clavier"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les flèches du clavier suffisent pour lancer en Administrateur</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Version de Windows

C'est pour fixer les idées et éviter d'appliquer à la version de Windows de l'année 2058 des options qui étaient valables sur la version 10 que j'utilise ici. Il peut y avoir des différences dans certaines boîtes de dialogue d'une révision de Win 10 à l'autre mais bon, je pense que les procédures seront très similaires. Fin 2022, je suppose aussi qu'une bonne partie de ce qui est dit ici est aussi applicable à la version courante de Windows 11.

Allez, c'est parti je vérifie la version de Windows que j'utilise :

* **WIN + R**
* "winver" + ENTER

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-21.webp"
    alt="Fenêtre À propos de Windows : Windows 10 version 22H2, build 19045.2311"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>winver donne la version exacte de Windows</figcaption>
</figure>


On va aller jeter un oeil dans les informations système

* WIN
* "info" + ENTER

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-61.webp"
    alt="Informations système : Windows 10 Professionnel, version 10.0.19045, ordinateur SURF-PHILIPPE, modèle Surface Book"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les informations système confirment l'édition et le modèle</figcaption>
</figure>


<!-- ###################################################################### -->
### Ligne de commande (PowerShell ou WT)
{: .no_toc }

* **WIN + X**
* "i" + ENTER

* Saisissez les commandes ci-dessous
```powershell
(Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" -Name DisplayVersion).DisplayVersion
[System.Environment]::OSVersion.Version
Get-ComputerInfo -Property WindowsUBR
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-124.webp"
    alt="PowerShell 7.3.0 affiche la version 22H2, l'OSVersion 10.0.19045 et WindowsUBR 2311"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les mêmes informations depuis PowerShell</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Point de restauration

Là, on ne rigole pas.

**Avant** de se lancer dans ce genre de nettoyage de printemps il faut obligatoirement faire un point de restauration. C'est **non négociable**. En effet, on n'est pas à l'abri d'une grosse bêtise. En plus, cela ne prend pas beaucoup de temps. Ce serait vraiment dommage de ne pas le faire puis, de n'avoir plus que ses yeux pour pleurer une fois le désastre arrivé.

Je vais prendre un peu de temps pour expliquer, promouvoir et illustrer. L'idée est que ceux qui ne l'ont jamais fait puissent s'y mettre en toute confiance. Au pire, même si vous n'avez pas l'intention de faire un nettoyage de printemps, faites un point de restauration maintenant, c'est toujours utile de savoir le faire.

* WIN
* "rest" + ENTER
* Si besoin je sélectionne le disque C (celui où Windows est installé) et j'appuie sur Configurer...

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-23.webp"
    alt="Propriétés système, onglet Protection du système, protection activée sur Windows (C:) avec les boutons Configurer et Créer"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Point de départ : l'onglet Protection du système</figcaption>
</figure>


Là, j'active la protection et je réserve un certain pourcentage du disque pour y stocker le ou les points de restauration. Typiquement 5% du disque dur suffisent. Voilà ce que l'on voit quand on clique sur le bouton Configurer...

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-77_1.webp"
    alt="La protection système pour Windows montre que 25% du disque pourra y être consacrée."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On réserve une partie du disque aux points de restauration</figcaption>
</figure>


À titre informatif, en ce qui me concerne, j'ai 2 points de restauration qui prennent 15.5 GB

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-78.webp"
    alt="Restauration du système listant deux points : Before using W10DebloaterGUI.ps1 et RestorePoint1"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Mes deux points de restauration existants</figcaption>
</figure>


Bon bref, quand la première boîte de dialogue est à l'écran, j'appuie sur Créer, je donne un nom au point de restauration et c'est terminé.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-79.webp"
    alt="Fenêtre Créer un point de restauration avec la description 20221127 - Redaction billet blog"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Un nom explicite pour retrouver le point plus tard</figcaption>
</figure>


En cas de problème il faudra revenir sur la boîte de dialogue initiale et appuyer sur le bouton "Restauration de système...". Il suffira alors de choisir le nom du bon point de restauration.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-23_2022_11.webp"
    alt="Propriétés système, onglet Protection du système, avec le bouton Restauration du système en haut"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>En cas de pépin, on repart de ce bouton</figcaption>
</figure>

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-81.webp"
    alt="Assistant Restauration du système : restauration recommandée ou choix d'un autre point de restauration"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'assistant propose de choisir le point de restauration</figcaption>
</figure>

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-82.webp"
    alt="Liste des points de restauration avec le nouveau point manuel 20221127 - Redaction billet blog en tête"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le point créé plus tôt apparaît en tête de liste</figcaption>
</figure>


<!-- ###################################################################### -->
### Note
{: .no_toc }

Si un jour il faut trouver de la place on peut supprimer les points de restauration (à l'exception du dernier)

* WIN
* "nett" + lancer en tant qu'Administrateur
* Onglet "Autres options"
* Bouton "Nettoyer..." de la section "Restauration du système..." en bas
* Bouton "Supprimer" sur la boîte de dialogue

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-140.webp"
    alt="Nettoyage de disque, onglet Autres options : confirmation pour supprimer tous les points de restauration sauf le plus récent"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Libérer de la place en supprimant les anciens points</figcaption>
</figure>


<!-- ###################################################################### -->
### Version résumée
{: .no_toc }

* WIN
* "rest" + ENTER
* Cliquer sur "Créer..."
* Donner un nom au Point de restauration
* Attendre 2 min.


<!-- ###################################################################### -->
### Ligne de commande (PowerShell en mode Administrateur)
{: .no_toc }

* **WIN + X**
* "a" + ENTER
* Coller la ligne ci-dessous
  + `Get-ComputerRestorePoint`
  + `Checkpoint-Computer -Description "20221129 - Billet Blog"`

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-125.webp"
    alt="Get-ComputerRestorePoint liste quatre points de restauration, de RestorePoint1 à O&O ShutUp10++"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Get-ComputerRestorePoint liste les points existants</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## État des lieux : avant le nettoyage

L'idée c'est d'avoir une photographie du système avant de faire quoi que ce soit. Cela nous permettra de mesurer nos progrès (s'il y en a...) J'estime avoir un usage "normal" du PC. Par exemple, je n'installe pas 30 softs par semaine et je ne me suis pas occupé du PC depuis un bon moment (quelques mois).

* **CTRL + SHIFT + ESC**
* **CTRL + TAB** pour aller sur l'onglet performance

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-22.webp"
    alt="Onglet Performance du Gestionnaire des tâches au démarrage : 192 processus, 2821 threads, processeur à 30 pour cent"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La photo de départ : 192 processus</figcaption>
</figure>


Au bas de la page, je vois qu'il y a 192 processus qui tournent. Idéalement je recommande de faire une copie de toute la fenêtre (**WIN + SHIFT + S** puis sélection du mode capture de fenêtre) et de coller cette capture dans OneNote. Là, j'ai fait la bêtise de ne copier que le bas de la fenêtre et finalement je le regrette.

* **CTRL + SHIFT + TAB** pour aller sur l'onglet processus
* Je clique sur l'en-tête de la colonne Processeur pour mettre les process les plus gourmands en puissance CPU en haut de la liste
* Faire une capture et la mettre dans OneNote


<!-- ###################################################################### -->
### Les process les plus gourmands en processeur
{: .no_toc }

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-26.webp"
    alt="Gestionnaire des tâches trié par Processeur : l'indexeur Microsoft Windows Search en tête à 10 pour cent"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Qui consomme le plus de processeur avant le nettoyage</figcaption>
</figure>


* Je clique sur l'en-tête de la colonne Mémoire pour mettre les process les plus gourmands en haut de la liste


<!-- ###################################################################### -->
### Les process les plus gourmands en mémoire
{: .no_toc }

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-62.webp"
    alt="Gestionnaire des tâches trié par Mémoire : Dropbox en tête avec 293 Mo, suivi de Google Chrome"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Qui consomme le plus de mémoire avant le nettoyage</figcaption>
</figure>


<!-- ###################################################################### -->
### Ligne de commande (PowerShell ou WT)
{: .no_toc }

* **WIN + X**
* "i" + ENTER
* Coller les lignes ci-dessous
  + *À faire*




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Faire le tri des process lancés au démarrage

Cela se fait via le gestionnaire de tâches

* **CTRL + SHIFT + ESC**
* Faire un clic droit dans l'en-tête et cliquer sur toutes les cases à cocher

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-63.webp"
    alt="Clic droit sur l'en-tête des colonnes de l'onglet Détails, toutes les colonnes cochées sauf Ligne de commande"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Afficher toutes les colonnes du Gestionnaire des tâches</figcaption>
</figure>


* Faire ensuite le tri dans les informations que vous souhaitez garder. Par exemple, j'aime bien voir la ligne de commande utilisée

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-83.webp"
    alt="Gestionnaire des tâches avec la colonne Ligne de commande affichée pour chaque processus"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La ligne de commande aide à identifier chaque processus</figcaption>
</figure>


* Cliquer sur l'onglet "Démarrage"
* Les classer par "Statut"
* Revoir les tâches qui sont "Activé" au démarrage
* Si besoin double clic sur une ligne et la mettre en "Désactivé"

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-64.webp"
    alt="Onglet Démarrage : Dropbox, OneDrive et Windows Security activés, les autres applications désactivées"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les applications lancées au démarrage, classées par statut</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Visite de la base de registre

Il y a encore 2 endroits où on peut trouver des lancements de programmes au démarrage. Pour cela il va falloir aller dans la base de registre. /!\ On a vite fait de mettre le bronx sur le PC si on n'est pas très prudent. Allez, on y va :

* **WIN + R**
* "regedit" + ENTER

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-114.webp"
    alt="Éditeur du Registre ouvert sur Ordinateur avec les cinq ruches HKEY à gauche"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'Éditeur du Registre, à manier avec prudence</figcaption>
</figure>


* Copier et coller le chemin ci-dessous dans la barre d'adresse (là où il y a écrit "Ordinateur" dans l'image ci-dessus)

* HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Run
* Voilà alors ce que je vois

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-115.webp"
    alt="Clé Run de HKEY_CURRENT_USER contenant les lancements de Microsoft Edge et de OneDrive"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Ce que l'utilisateur courant lance à l'ouverture de session</figcaption>
</figure>


* Cela concerne les applications qui sont démarrées au lancement de la session de l'utilisateur actuel (``HKEY_CURRENT_USER``).
* Inspecter les entrées. En cas de doute ne rien faire. Attention, avec un clic droit on peut juste supprimer l'entrée. On ne peut pas la désactiver.
* Ici, il y aurait peut-être quelque chose à faire avec la clé "MicrosoftEdgeAutoLaunch" mais bon je ne suis pas sûr de mon coup donc, dans le doute, je ne fais rien. Un jour j'irai effectuer une recherche sur le web ...
* Copier et coller le chemin ci-dessous dans la barre d'adresse
    * ``HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Run``

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-116.webp"
    alt="Clé Run de HKEY_LOCAL_MACHINE ne contenant que SecurityHealth"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Ce que la machine lance pour tous les utilisateurs</figcaption>
</figure>


* A priori je suis clean. Ce qui a été dit précédemment pour le ``HKEY_CURRENT_USER`` reste valable mais s'appliquera à l'ensemble des utilisateurs.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Faire le tri dans les process de la barre des tâches

* Appuyer sur la flèche de la barre des tâches

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-30.webp"
    alt="Zone de notification ouverte par la flèche de la barre des tâches, info-bulle Dropbox 161.4.4923 à jour"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les applications qui tournent dans la zone de notification</figcaption>
</figure>


* Désactiver/arrêter ce qui peut l'être
* Il faut comprendre que les process arrêtés ici reviendront au prochain démarrage si rien n'a été fait à l'étape "Faire le tri des process lancés au démarrage"




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Empêcher le redémarrage des applications

* WIN
* "options de conn" + ENTER
* Vérifier que le switch est off dans "Redémarrer des applications"

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-106.webp"
    alt="Options de connexion, section Redémarrer des applications avec le switch sur Désactivé"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On empêche Windows de relancer les applications à la connexion</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Nettoyage du répertoire temporaire

Ça ne va pas nous faire gagner de la puissance CPU ni de la mémoire mais bon c'est un nettoyage de printemps donc on sort les tapis et on fait le ménage.

* WIN
* "%temp%" + ENTER

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-34.webp"
    alt="Recherche %temp% saisie dans la zone de recherche de la barre des tâches"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>%temp% mène directement au répertoire temporaire</figcaption>
</figure>


* **CTRL + A** pour sélectionner tous les fichiers
* **SHIFT + SUPPR** pour supprimer les fichiers sans les mettre dans la corbeille

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-65.webp"
    alt="Dossier Temp de l'utilisateur dans AppData Local, rempli de dossiers aux noms de GUID"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le répertoire temporaire avant le ménage</figcaption>
</figure>


* Si besoin cocher la case "Faire ceci..." et appuyer sur le bouton "Ignorer".

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-66.webp"
    alt="Message Dossier en cours d'utilisation avec la case Faire ceci pour tous les éléments actuels cochée et le bouton Ignorer"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On ignore les fichiers encore utilisés</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Vider le cache Dropbox

Pas la peine de vider le cache si Dropbox fonctionne bien. Cela dit, si en inspectant l'utilisation de l'espace sur le disque dur (voir la section "[Nettoyage du disque bis]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_01.md%}#nettoyage-du-disque-bis)"), vous estimez que Dropbox prend trop de place, il y a peut-être 2 choses à faire :

* Mettre un max de fichiers en ligne
* Purger le cache

Allez, on y va

* **WIN + E**
* Cliquer sur Affichage
* S'assurer que les cases "Extensions de noms de fichiers" et "Éléments masqués" sont bien cochées

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-109.webp"
    alt="Ruban Affichage de l'explorateur avec Extensions de noms de fichiers et Éléments masqués cochés"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Afficher les extensions et les éléments masqués</figcaption>
</figure>


* Retrouver le répertoire Dropbox
* Le répertoire .dropbox.cache doit être visible
* Clic droit sur le nom du répertoire puis "Propriétés" afin d'évaluer sa taille
* Assurez-vous que Dropbox est à jour et qu'il n'y a pas de transferts en cours

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-112.webp"
    alt="Icône Dropbox de la zone de notification avec l'info-bulle Dropbox 161.4.4923 à jour"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Vérifier que Dropbox est à jour avant de toucher au cache</figcaption>
</figure>

* Double cliquer sur .dropbox.cache

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-110.webp"
    alt="Dossier Dropbox dans l'explorateur, le dossier caché .dropbox.cache en tête de liste"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le cache de Dropbox est un dossier caché</figcaption>
</figure>


* **CTRL + A** pour sélectionner tous les répertoires et fichiers
* **SHIFT + SUPPR** pour les supprimer sans les stocker dans la corbeille

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-111.webp"
    alt="Contenu du dossier .dropbox.cache : app_fs_ephemeral_files, new_files, old_files, tmp_dirs et autres"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le contenu du cache, à supprimer</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Inspecter les répertoires de "Démarrage"

* **WIN + R**
* "shell:startup"

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-96.webp"
    alt="Boîte Exécuter avec la commande shell:startup"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Ouvrir le répertoire de démarrage de l'utilisateur</figcaption>
</figure>


On arrive sur le répertoire de démarrage qui est propre à l'utilisateur courant. Y a-t-il des choses à supprimer ?

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-97.webp"
    alt="Dossier Démarrage de l'utilisateur dans AppData Roaming, qui ne contient que le raccourci Envoyer à OneNote"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le répertoire de démarrage de l'utilisateur courant</figcaption>
</figure>


* **WIN + R**
* "shell:common startup"

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-98.webp"
    alt="Boîte Exécuter avec la commande shell:common startup"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Ouvrir le répertoire de démarrage commun</figcaption>
</figure>


On arrive sur le répertoire de démarrage qui est commun à tous les utilisateurs. Apparemment je n'ai rien à supprimer.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-99.webp"
    alt="Dossier Démarrage commun dans ProgramData : le dossier est vide"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le répertoire de démarrage commun est vide</figcaption>
</figure>





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

Le système est déjà un peu plus propre, mais on n'a encore lancé aucun outil. Dans l'[épisode 01]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_01.md%}), on termine le ménage du disque puis on sort l'artillerie : Windows10Debloater, l'outil de Chris Titus et celui de Pegasun. Objectif : passer sous la barre des 100 processus.




----

| Épisode précédent | Épisode suivant |
|:---|---:|
|  | [Épisode 01 : Disque et outils de debloat →]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_01.md%}) |
