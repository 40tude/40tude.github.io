---
published: true
author: 40tude
lang: fr
layout: default
title: "Nettoyage de Windows 10 - 01"
description: "Nettoyer Windows 10, épisode 01 : nettoyage du disque, Windows10Debloater, confidentialité, indexation, outils de Chris Titus et de Pegasun."
image: docs/04_windows/013_windows_10_debloat/assets/image-75_1.webp
twitter:
  card: summary_large_image
parent: "Windows"
#math: mathjax
date: 2022-11-28 19:17:38
last_modified_date: 2026-12-14 10:28:02
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }



## Épisode 01
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **3 épisodes**. Des notes de 2023 pour nettoyer Windows 10 pas à pas, outil par outil (prudence sous Windows 11).
>
> * [Épisode 00]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat.md%}) : conventions, point de restauration, état des lieux, programmes au démarrage, registre et fichiers temporaires.
> * [Épisode 01]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_01.md%}) **(vous êtes ici)** : nettoyage du disque, Windows10Debloater, confidentialité, indexation, outils de Chris Titus et de Pegasun.
> * [Épisode 02]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_02.md%}) : Windows Search, Autoruns, Planificateur de tâches, O&O AppBuster et ShutUp10++, conclusion et post-scriptum.



<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-43.webp"
    alt="Outil de Chris Titus, onglet Tweaks, avec les sélections recommandées Desktop et Laptop"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Les sélections recommandées de l'outil de Chris Titus</figcaption>
</figure>



1. TOC
{:toc}



Dans l'[épisode précédent]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat.md%}), on a posé les conventions, créé un point de restauration et pris une photo du système avant nettoyage (192 processus). On a ensuite fait le tri dans les programmes lancés au démarrage, visité la base de registre et vidé les fichiers temporaires. On continue avec le nettoyage du disque, puis on sort les premiers outils de debloat.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Nettoyage du disque

Pareil. Ça ne va pas nous faire gagner de la puissance CPU ni de la mémoire mais bon ça fait partie du nettoyage de printemps.

* WIN
* "Clean"
* Lancer en tant qu'**Administrateur**

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-67_1.webp"
    alt="Recherche cle dans le menu Démarrer : Nettoyage de disque, avec l'option Exécuter en tant qu'administrateur"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le Nettoyage de disque se lance en Administrateur</figcaption>
</figure>


* Tout cocher
* OK

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-29.webp"
    alt="Nettoyage de disque pour C: avec toutes les catégories cochées, 204 Mo à libérer"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On coche toutes les catégories avant de valider</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Nettoyage du disque bis

C'est sans doute un peu redondant avec ce que l'on vient de faire mais bon...

* WIN
* "temp" + ENTER

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-84-scaled.webp"
    alt="Paramètres Stockage : Assistant de stockage désactivé, Windows (C:) 236 Go dont 138 utilisés, répartition par catégorie"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La page Stockage des paramètres</figcaption>
</figure>


* Cliquer sur le premier lien "Configurer l'Assistant de stockage..."

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-84.webp"
    alt="Page Configurer l'Assistant de stockage : suppression des fichiers temporaires, de la Corbeille après 30 jours"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'Assistant de stockage peut faire une partie du ménage tout seul</figcaption>
</figure>


Il y a là moyen de paramétrer certains nettoyages ou allègements. Par exemple, j'utilise OneDrive et je peux ici programmer le fait qu'un fichier pas ouvert depuis 30 jours passe automatiquement "En ligne".

* Cliquer sur "Nettoyer maintenant"
* Revenir à la première page

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-85.webp"
    alt="Haut de la page Stockage avec la catégorie Applications et fonctionnalités à 45,3 Go"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Retour à la page Stockage, côté applications</figcaption>
</figure>


* Sous Applications, cliquer sur "Désinstaller les applications..." quand cela a du sens.
  Cela dit, avec le temps, je me dis qu'il est sans doute plus efficace de faire le ménage dans les applications installées avec l'outil **OOAppBuster** : voir cette [section]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_02.md%}#utiliser-lapplication-ooappbuster) de l'épisode 02.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-86.webp"
    alt="Liste Applications et fonctionnalités avec Drawboard PDF sélectionné et le bouton Désinstaller"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Désinstaller les applications qui ne servent plus</figcaption>
</figure>


* Là, il faut parcourir la liste et appliquer la règle de ma grand-mère : "*Dans ton armoire, tout ce que tu n'as pas mis pendant un an, tu peux le donner*".
* Là, c'est pareil. Les applications qu'on n'a jamais utilisées ou qu'on n'utilise plus... Pas de quartier, il faut les virer. Au pire, le jour venu on réinstallera la dernière version. Exemple Drawboard PDF qu'on voit ci-dessus. Je ne sais même pas ce que c'est...
* Revenir à la première page
* Je regarde la taille des différentes catégories. Dans mon cas, je vois que le Bureau est à 4 GB et que "Autre" est à 16 GB. Le Bureau, je sais ce qui se passe, c'est une image ISO. Il faut que je la range ailleurs.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-84-scaled_2022_11.webp"
    alt="Paramètres Stockage : Bureau à 4,22 Go et Autre à 15,5 Go dans la répartition de Windows (C:)"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le Bureau et la catégorie Autre prennent de la place</figcaption>
</figure>


* Allez, je clique sur Autre. En fait c'est mon dossier Dropbox qui prend de la place. Il faudra que je pense à mettre ses fichiers en ligne et/ou à le paramétrer de manière plus fine. En revanche, .vscode à 700MB... Aucune idée de ce qui se passe là.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-87.webp"
    alt="Détail de la catégorie Autre de 15,5 Go : le dossier Dropbox occupe 11,7 Go et le dossier .vscode 702 Mo"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Dans Autre, Dropbox et .vscode dominent</figcaption>
</figure>


* Quand je clique sur la ligne, je vérifie rapidement que ce sont les extensions qui prennent de la place. Voir ci-dessous :

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-88.webp"
    alt="Dossier .vscode extensions de l'explorateur listant les extensions VSCode installées"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Ce sont bien les extensions VSCode qui pèsent</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Faisons un break

Sors le popcorn et regardons cette vidéo : [https://youtu.be/9a_BHAMrdsw?t=94](https://youtu.be/9a_BHAMrdsw?t=94){:target="_blank"}

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/9a_BHAMrdsw?start=94"
    title="🔧How To DEBLOAT Windows 10 for Better Performance! *SPEED UP WINDOWS* ✅"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Un tour d'horizon du nettoyage de Windows 10, à partir de 1 min 34
</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Utiliser l'outil Windows10Debloater

{: .warning }
À ne PAS utiliser sous Windows 11


* Le projet semble assez vieux et pas mis à jour depuis quelques temps déjà. Voir ci-dessous les dates de mise à jour : 2 ans, 17 mois...

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-89.webp"
    alt="Dépôt GitHub Sycnex Windows10Debloater : derniers commits vieux de 17 mois à 5 ans"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Un projet qui n'évolue plus beaucoup</figcaption>
</figure>


* Récupérer le zip
  + Faut se rendre sur : [https://github.com/Sycnex/Windows10Debloater](https://github.com/Sycnex/Windows10Debloater){:target="_blank"}

  + Cliquer sur le bouton vert et tout en bas cliquer sur "Download Zip"

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-101.webp"
    alt="Menu du bouton vert Code sur GitHub avec l'option Download ZIP en bas"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Télécharger le dépôt au format zip</figcaption>
</figure>


* Décompresser le fichier

Lancer un terminal en mode **Administrateur**

* **WIN + X**
* "a" + ENTER
* Se déplacer dans le répertoire où on a décompressé Windows10Debloater

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-31.webp"
    alt="PowerShell dans le dossier Windows10Debloater-master : ls liste Windows10Debloater.ps1, la version GUI et SysPrep"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les scripts du projet une fois décompressés</figcaption>
</figure>


* Taper la commande "Set-ExecutionPolicy Unrestricted -Force"
* ENTER
* Lancer Windows10Debloater.ps1

* Ne **PAS** lancer la version GUI (Windows10DebloaterGUI.ps1) car lancer Windows10Debloater.ps1 est le seul moyen que j'ai trouvé pour contrôler ce qu'il fait. En effet avec Windows10Debloater.ps1 des boîtes de dialogue apparaissent et aux étapes importantes on peut répondre "Oui", "Non"... Voir ci-dessous :

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-67.webp"
    alt="Boîte Debloat or Revert du script : Oui pour nettoyer Windows 10, Non pour annuler les changements"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Première question du script : nettoyer ou revenir en arrière</figcaption>
</figure>

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-68.webp"
    alt="Boîte Everything or Specific : Oui pour tout supprimer, Non pour supprimer les applications d'une liste noire"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Tout supprimer ou seulement la liste noire</figcaption>
</figure>

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-25.webp"
    alt="Boîte Edge PDF demandant d'empêcher Edge de devenir la visionneuse PDF par défaut"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Edge comme lecteur PDF par défaut ?</figcaption>
</figure>

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-69.webp"
    alt="Boîte Delete OneDrive demandant s'il faut désinstaller OneDrive, le focus sur Annuler"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Garder ou désinstaller OneDrive</figcaption>
</figure>

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-32.webp"
    alt="Boîte Unpin demandant s'il faut désépingler tous les éléments du menu Démarrer"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Désépingler le menu Démarrer ?</figcaption>
</figure>

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-27.webp"
    alt="Boîte Install .Net demandant s'il faut installer .NET 3.5"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Installer .NET 3.5 ?</figcaption>
</figure>

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-28.webp"
    alt="Boîte Reboot recommandant de redémarrer la machine pour appliquer les changements"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le script recommande un redémarrage</figcaption>
</figure>


<!-- ###################################################################### -->
### Ce que je n'aime pas dans la version GUI
{: .no_toc }

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-90.webp"
    alt="Interface graphique de Windows10Debloater avec les boutons Remove all bloatware, Cortana, Edge PDF, Uninstall OneDrive"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La version GUI, plus tentante mais moins contrôlable</figcaption>
</figure>


* Il fait des trucs que je n'ai pas demandé
* Si je clique sur "Remove all bloatware" (second bouton à partir du haut), clairement, je ne demande pas à virer les tuiles (bouton de droite sur première ligne de la catégorie "Other changes fixes")
* Pourtant à l'exécution de "Remove all bloatware" il vire les tuiles (voir ci-dessous)
* Bon la version GUI c'est une bonne idée mal exécutée. À éviter je pense.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-57.webp"
    alt="Sortie PowerShell de la version GUI, Disabling scheduled tasks et Unpinning tiles from the Start Menu encadrés"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La version GUI désépingle les tuiles sans qu'on le demande</figcaption>
</figure>


<!-- ###################################################################### -->
### Pour revoir les tuiles
{: .no_toc }

* WIN
* Retrouver l'application
* Clic droit sur l'icône
* Choisir "Épingler au menu Démarrer"

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-120_1.webp"
    alt="Clic droit sur Visual Studio Code dans le menu Démarrer, option Épingler au menu Démarrer"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Épingler à nouveau une application, une par une</figcaption>
</figure>


* Faut ensuite aller chercher les autres... Good luck

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-120-1.webp"
    alt="Menu Démarrer avec la tuile Visual Studio Code épinglée à droite de la liste des applications"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Une première tuile est revenue</figcaption>
</figure>


Une fois qu'on a au moins une tuile on peut suivre la méthode suivante

* **WIN + R**
* explorer shell:AppsFolder

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-119.webp"
    alt="Dossier Applications ouvert avec explorer shell:AppsFolder, grille de toutes les applications installées"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>shell:AppsFolder liste toutes les applications installées</figcaption>
</figure>


* Clic droit sur une application
* Choisir l'option "Épingler à l'écran de démarrage" (je pense qu'il y a là un souci de traduction)

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-120.webp"
    alt="Clic droit sur Resolve dans shell:AppsFolder, option Épingler à l'écran de démarrage"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Épingler depuis shell:AppsFolder</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## État des lieux

Après l'utilisation de Windows10Debloater.ps1 le PC passe de 192 à 160 process (-16% quand même). Je pense qu'on peut faire mieux.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-47.webp"
    alt="Onglet Performance après Windows10Debloater : 159 processus, 2287 threads, processeur à 51 pour cent"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Après Windows10Debloater : 159 processus</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Paramètres confidentialité

Un peu comme le ménage sur le disque dur, ça ne va pas nous faire gagner de la puissance CPU ni de la mémoire mais bon ça fait partie du nettoyage de printemps.

* WIN
* "pri" + ENTER
* Parcourir TOUTES les options à gauche

Quelques exemples qui me semblent importants ci-dessous :

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-39.webp"
    alt="Paramètres Confidentialité, Général : options d'identifiant de publicité, de langues et de suivi toutes désactivées"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Confidentialité, onglet Général</figcaption>
</figure>


Localisation

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-61_1.webp"
    alt="Paramètres Localisation : l'accès à l'emplacement exact est désactivé pour Caméra, Cartes, Courrier, Météo et Skype"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Couper la localisation application par application</figcaption>
</figure>


Arrêter les applications en arrière-plan

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-63_1.webp"
    alt="Paramètres Applications en arrière-plan : l'exécution en arrière-plan est désactivée"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Interdire les applications en arrière-plan</figcaption>
</figure>


Diagnostic

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-61-1.webp"
    alt="Paramètres Diagnostics de l'application : accès aux informations de diagnostic désactivé"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Couper l'accès aux diagnostics</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Disable Indexing du disque

À chaque démarrage, je vois bien que la charge processeur est liée en grande partie à l'indexation du disque dur. Je vais donc la supprimer.

* **WIN + E** pour lancer l'explorateur de fichiers
* Retrouver le disque C
* Clic droit
* Propriétés

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-92.webp"
    alt="Clic droit sur le disque Windows (C:) dans Ce PC, menu ouvert sur Propriétés"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les propriétés du disque C</figcaption>
</figure>


* En bas, décocher "Autoriser l'indexation..."
* Cliquer sur OK

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-36.webp"
    alt="Propriétés de Windows (C:) avec la case Autoriser l'indexation du contenu des fichiers en bas"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La case qui désactive l'indexation</figcaption>
</figure>


* Quand c'est parti ça peut prendre un peu de temps (5 min ou plus par exemple)




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Faisons un break

* Sors la bière et regardons cette vidéo : [https://youtu.be/GOz_foQcPcY](https://youtu.be/GOz_foQcPcY){:target="_blank"}
* Si tu sais lire, passe un peu de temps sur cette [page](https://christitus.com/debloat-windows-10-2020/){:target="_blank"}
* Enfin, comme il y a pas mal de mise à jour sur le projet, il peut être utile de regarder cette [vidéo](https://youtu.be/vXyMScSbhk4){:target="_blank"} mais bon ce n'est pas indispensable. Tu peux passer à la suite directement si besoin

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/GOz_foQcPcY?start=0"
    title="Making Windows Faster without Tools"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Les réglages manuels de Chris Titus, avant de passer à son outil
</figcaption>
</figure>

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/vXyMScSbhk4?start=0"
    title="One Tool for Everything"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Les évolutions de l'outil de Chris Titus (facultatif)
</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Utiliser l'outil de Chris Titus Tech

Lancer un terminal en mode **Administrateur**

* **WIN + X**
* "a" + ENTER

Ou alors, si tu as l'excellent [Windows Terminal](https://learn.microsoft.com/fr-fr/windows/terminal/){:target="_blank"} sur ton PC tu peux faire...

* WIN
* Taper "wt"
* GAUCHE + BAS + ENTER
* Dans l'une ou l'autre console, taper la commande suivante
  + ``irm christitus.com/win | iex``

Quand l'interface graphique est à l'écran, cliquer sur Tweaks puis sur Laptop (ou autre selon la situation) dans la section "Recommended Selections".

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-43.webp"
    alt="Outil de Chris Titus, onglet Tweaks, avec les sélections recommandées Desktop et Laptop"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les sélections recommandées de l'outil de Chris Titus</figcaption>
</figure>


* Reboot




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## État des lieux

On passe de 159 à 95 process. Depuis le départ on a diminué le nombre de process de près de 50%. On est sous la barre des 100. Je pense que ce n'est pas trop mal.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-70.webp"
    alt="Onglet Performance après les réglages de Chris Titus : 97 processus, 1963 threads, processeur à 40 pour cent"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Après l'outil de Chris Titus : moins de 100 processus</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Faisons un break

Sors les Curly et regardons cette vidéo : [https://youtu.be/AAC0Jb4YRc0](https://youtu.be/AAC0Jb4YRc0){:target="_blank"}

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/AAC0Jb4YRc0?start=0"
    title="Speed up Windows 10 PC for MAXIMUM performance (Hidden secrets) - 2021"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    D'autres réglages pour gagner en performance
</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Utiliser l'outil System Utilities de Pegasun

* Aller sur cette page : [https://pegasun.com/system-utilities](https://pegasun.com/system-utilities){:target="_blank"}
* Tout en bas de la page, récupérer la version portable (pas d'installeur, rien dans la base de registre etc.)

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-93.webp"
    alt="Page de Pegasun System Utilities 7.7 avec les liens de téléchargement Installer (.exe) et Portable (.zip)"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Télécharger la version portable</figcaption>
</figure>


* Il suffit de décompresser le fichier et de double cliquer sur SystemUtilities.exe

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-94.webp"
    alt="Dossier SystemUtilities décompressé contenant bin, SystemUtilities.exe et son fichier .config"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Pas d'installation, juste un exécutable</figcaption>
</figure>


<!-- ###################################################################### -->
### État des lieux
{: .no_toc }

On commence à aller chercher les derniers %. Je vais donc affiner un peu les choses au niveau de la mesure. Bref, tu n'es pas obligé de faire ce que j'explique ci-dessous. Lis et dans 2 minutes on va lancer l'outil de Pegasun.

* Je fais un reboot
* Je lance le gestionnaire de tâches et je ne touche à rien
* J'attends 5 min.
* Je fais une copie d'écran (**WIN + SHIFT + S**)
* Je lance OneNote et je colle l'image dedans

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-53.webp"
    alt="Gestionnaire des tâches 5 minutes après le reboot : 95 processus, processeur à 2 pour cent, mémoire 3,6 sur 7,9 Go"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Mesure 5 minutes après le reboot</figcaption>
</figure>


* Si je ferme OneNote
* Que j'attends encore 5 min.
* Je fais une copie d'écran
* Je lance OneNote et je colle la copie dedans

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-71.webp"
    alt="Gestionnaire des tâches 10 minutes après le reboot : 98 processus, processeur à 2 pour cent"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Mesure 10 minutes après le reboot</figcaption>
</figure>


* Si je refais la même chose 5 minutes plus tard

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-59.webp"
    alt="Gestionnaire des tâches 15 minutes après le reboot : 97 processus, processeur à 2 pour cent"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Mesure 15 minutes après le reboot</figcaption>
</figure>


* Lancer "SystemUtilities.exe" en double cliquant dessus. Voilà l'IHM :

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-48.webp"
    alt="Interface de Pegasun System Utilities avec ses outils rapides, dont Optimize PC et Boost PC Startup"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'interface principale de System Utilities</figcaption>
</figure>


* Choisir Optimize PC à droite
* Clique sur bouton radio "Maximum" puis sur le bouton vert "Optimize" (en bas)

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-45.webp"
    alt="Pegasun Service Manager en mode Maximum, liste des services avec Adobe Acrobat Update Service sélectionné"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le Service Manager en mode Maximum</figcaption>
</figure>


* Avant de faire quoi que ce soit, il montre ce qu'il va optimiser. Faut lire le contenu des colonnes "Currently" et "New"

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-72.webp"
    alt="Fenêtre Service Optimizer listant les services à passer de Manual à Disabled, 39 services optimisables"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Ce qui va changer, service par service</figcaption>
</figure>


* Faire une repasse rapide de la liste
* Moi, je vais laisser le service "Service de clavier tactile blablabla" en route car sinon il y a des soucis avec WT (Windows Terminal)
  + Voir aussi le bouton Describe qui peut aider quand on passe en revue certaines lignes

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-73.webp"
    alt="Service Optimizer avec le Service du clavier tactile (TabletInputService) sélectionné et sa description"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le service du clavier tactile reste actif pour Windows Terminal</figcaption>
</figure>


* Clic sur Optimize
* De retour dans l'interface du Service Manager de Pegasun on peut encore faire des ajustements manuels

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-45_2022_11.webp"
    alt="Pegasun Service Manager en mode Maximum, Adobe Acrobat Update Service sélectionné"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Retour au Service Manager pour des ajustements manuels</figcaption>
</figure>


* Par exemple, clic droit sur Adobe Update pour le désactiver au démarrage.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-95.webp"
    alt="Clic droit sur Adobe Acrobat Update Service, menu Set Service Startup ouvert sur Set to Disable"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Désactiver la mise à jour d'Adobe au démarrage</figcaption>
</figure>


Voilà ce qui reste quand je cache les services Microsoft et que je liste en premier les services qui sont lancés au démarrage. Il y a peut-être encore des trucs à virer

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-51.webp"
    alt="Pegasun Service Manager avec les services Microsoft masqués : NordSec, NVIDIA, Intel et autres services tiers lancés"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les services tiers qui restent</figcaption>
</figure>


* Fermer la fenêtre
* Revenir dans l'interface principale de Pegasun
* Cliquer sur Boost PC Start Up à droite

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-38.webp"
    alt="Quick Tools de Pegasun System Utilities avec Boost PC Startup sous Clean your PC"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Boost PC Startup dans l'interface principale</figcaption>
</figure>


* Voilà ce que je vois

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-50.webp"
    alt="Pegasun Startup Manager, Boost Startup : Dropbox, OneDrive, Edge et Envoyer à OneNote listés, Teams introuvable en rouge"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les programmes lancés au démarrage selon Pegasun</figcaption>
</figure>


* Je clique sur Scan Items
* Voilà ce que je vois alors

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-54.webp"
    alt="Pegasun Startup Manager après Scan Items : Dropbox et OneDrive marqués To Disable, 1 élément optimisable"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le résultat de Scan Items</figcaption>
</figure>


* Je peux faire du ménage et supprimer carrément la ligne en rouge

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-74.webp"
    alt="Clic droit sur la ligne com.squirrel.Teams en rouge, option Delete Selected Item(s)"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Supprimer l'entrée orpheline de Teams</figcaption>
</figure>


* Je peux aussi décocher "MicrosoftEdge" et "Envoyer à OneNote"
* Clic sur Apply


<!-- ###################################################################### -->
### État des lieux
{: .no_toc }

Après reboot et attente de 10 minutes voilà ce que je vois à l'écran :

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-60.webp"
    alt="Gestionnaire des tâches 10 minutes après le reboot : 94 processus, processeur à 2 pour cent, mémoire 3,6 sur 7,9 Go"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Après Pegasun : 94 processus</figcaption>
</figure>


On fait passer le nombre de processus de 97 à 94 mais on fait baisser le nombre de threads de 95. La mémoire quant à elle passe de 3.7 à 3.6 GB.

À la fin quand on estime qu'on en a terminé avec Pegasun on peut l'enlever de la barre de tâche... Hé oui...

* Clic droit sur l'icône
* Exit

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-100.webp"
    alt="Clic droit sur l'icône Pegasun de la zone de notification, menu avec Exit en bas"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Quitter Pegasun depuis la zone de notification</figcaption>
</figure>





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

Sous la barre des 100 processus, chaque gain se fait plus rare. Dans l'[épisode 02]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_02.md%}), on arrête Windows Search, on plonge dans Autoruns de SysInternals et on finit avec les outils d'O&O, avant un bilan sur deux autres machines.




----

| Épisode précédent | Épisode suivant |
|:---|---:|
| [← Épisode 00 : Préparer et trier le démarrage]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat.md%}) | [Épisode 02 : Autoruns, O&O et bilan →]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_02.md%}) |
