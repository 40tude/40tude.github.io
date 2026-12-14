---
published: true
author: 40tude
lang: fr
layout: default
title: "Nettoyage de Windows 10 - 02"
description: "Nettoyer Windows 10, épisode 02 : Windows Search, Autoruns, tâches planifiées, O&O AppBuster et ShutUp10++, conclusion et bilan sur deux PC."
image: docs/04_windows/013_windows_10_debloat/assets/image-75_1.webp
twitter:
  card: summary_large_image
parent: "Windows"
#math: mathjax
date: 2022-11-28 19:18:38
last_modified_date: 2026-12-14 10:28:02
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }



## Épisode 02
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **3 épisodes**. Des notes de 2023 pour nettoyer Windows 10 pas à pas, outil par outil (prudence sous Windows 11).
>
> * [Épisode 00]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat.md%}) : conventions, point de restauration, état des lieux, programmes au démarrage, registre et fichiers temporaires.
> * [Épisode 01]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_01.md%}) : nettoyage du disque, Windows10Debloater, confidentialité, indexation, outils de Chris Titus et de Pegasun.
> * [Épisode 02]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_02.md%}) **(vous êtes ici)** : Windows Search, Autoruns, Planificateur de tâches, O&O AppBuster et ShutUp10++, conclusion et post-scriptum.



<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-129.webp"
    alt="Autoruns, onglet Drivers : la ligne dg_ssudbus en jaune, fichier introuvable, au milieu des pilotes"
    style="max-width: 100%; height: auto;"
/>
<figcaption>En jaune, un pilote dont le fichier est introuvable</figcaption>
</figure>



1. TOC
{:toc}



Dans l'[épisode précédent]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_01.md%}), on a nettoyé le disque puis enchaîné Windows10Debloater, les paramètres de confidentialité, l'arrêt de l'indexation et les outils de Chris Titus et de Pegasun. On est passé de 192 à 94 processus. Place maintenant aux réglages plus fins : Windows Search, Autoruns, le Planificateur de tâches et les outils d'O&O.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Arrêter Windows Search

À chaque démarrage, je vois bien que j'ai toujours de la charge processeur liée à Windows Search. Donc en plus d'avoir [supprimé l'indexing]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_01.md%}#disable-indexing-du-disque) sur le disque C:, on va carrément arrêter le service Windows Search. Je vais le supprimer car je fais peu ou pas de recherche de fichiers et je ne cherche jamais tel ou tel texte dans un fichier que j'aurai perdu de vue.

* WIN + "serv" + ENTER

* Retrouver Windows Search dans la liste

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-52.webp"
    alt="Console Services avec la ligne Windows Search sélectionnée, en cours d'exécution"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Windows Search dans la console Services</figcaption>
</figure>


* Double clic sur la ligne
* L'arrêter (bouton Arrêter) et choisir "Désactiver" dans la liste déroulante en face de "Type de démarrage"
* Cliquer sur OK

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-44.webp"
    alt="Propriétés de Windows Search : type de démarrage Désactivé, état du service Arrêté"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Windows Search arrêté et désactivé</figcaption>
</figure>


* Reboot




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## État des lieux

J'ai toujours Dropbox et l'antivirus qui prennent pas mal de ressources. Je me demande s'il n'y a pas un truc à faire pour Dropbox… Voilà ce que je vois au bout de 5 min.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-55.webp"
    alt="Gestionnaire des tâches 4 minutes après le reboot : 94 processus, processeur à 3 pour cent"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Après l'arrêt de Windows Search</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Faisons un break

Sors les Magnums (les [glaces](https://www.magnumicecream.com/fr/produits.html){:target="_blank"} pas les [357](https://www.spotern.com/fr/spot/movie/l-inspecteur-harry/9301/le-magnum-357-de-harry-callahan-clint-eastwood-dans-l-inspecteur-harry){:target="_blank"}) et regardons cette vidéo : [https://youtu.be/sUXcMaP6wRQ](https://youtu.be/sUXcMaP6wRQ){:target="_blank"}

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/sUXcMaP6wRQ?start=0"
    title="Finding Hidden Startup Programs in Windows: Ultimate Guide"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Où se cachent les programmes lancés au démarrage
</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Utilisation de l'outil Autoruns de SysInternals

[SysInternals](https://learn.microsoft.com/en-us/sysinternals/){:target="_blank"} est dorénavant développé et maintenu par Microsoft. Il s'agit d'une collection d'outils (je compte 69 outils en 64 bit) très puissants qui peuvent nous aider à très rapidement mettre le brin sur notre machine.

Remember : "Un grand pouvoir implique de grandes responsabilités" : [https://youtu.be/s0F3Tvc-3eI](https://youtu.be/s0F3Tvc-3eI){:target="_blank"}

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/s0F3Tvc-3eI?start=0"
    title="Un grand pouvoir...  Spiderman 1"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    À garder en tête avant d'ouvrir Autoruns
</figcaption>
</figure>


On va utiliser un de leurs outils : Autoruns. Cela dit comme les outils de la suite évoluent très vite on va se faire un lien sur le repository "live" ce qui nous permettra de toujours utiliser la dernière version à jour.

* **WIN + E**
* Créer un répertoire
* Y créer un raccourci

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-102.webp"
    alt="Clic droit dans un dossier, menu Nouveau ouvert sur Raccourci"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Créer un raccourci</figcaption>
</figure>


* Dans la boîte de dialogue qui s'ouvre, taper

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-103.webp"
    alt="Assistant Créer un raccourci demandant l'emplacement de l'élément"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'assistant demande la cible du raccourci</figcaption>
</figure>


* [https://live.sysinternals.com/](https://live.sysinternals.com/){:target="_blank"}
* Quand on clique ensuite sur le lien qu'on vient de créer on arrive sur cette page qui contiendra toujours la dernière version des différents exécutables de la suite SysInternals.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-104.webp"
    alt="Page live.sysinternals.com listant les exécutables de la suite Sysinternals, dont Autoruns64.exe"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>live.sysinternals.com sert toujours la dernière version</figcaption>
</figure>


* Cliquer sur Autoruns64.exe
* L'application se télécharge et se lance

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-126.webp"
    alt="Autoruns en administrateur, onglet Everything : entrées NVIDIA, Dropbox, Google, Intel et NordVPN"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Autoruns au premier lancement</figcaption>
</figure>


* Il n'y a pas de miracle, l'application a été téléchargée (répertoire Téléchargements) puis lancée. Cela veut dire que si besoin, demain, vous pouvez toujours la lancer depuis ce répertoire au lieu de la télécharger.
* Une fois à l'écran, allez dans le menu File et choisissez "Run As Administrator"

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-137.webp"
    alt="Menu File d'Autoruns ouvert sur Run As Administrator"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Relancer Autoruns en administrateur</figcaption>
</figure>


En haut il y a un onglet par catégorie : Everything, Logon... Pour l'instant on a "Everything" sous les yeux. Autrement dit on voit tout ce qui se lance. Histoire d'alléger l'affichage je vous propose de choisir les options ci-dessous :

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-138.webp"
    alt="Menu Options d'Autoruns avec Hide Empty Locations et Hide Microsoft Entries cochés"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Masquer les entrées Microsoft et les emplacements vides</figcaption>
</figure>


Si je déroule la catégorie "Everything", je retrouve le service d'Acrobat qui est désactivé.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-127.webp"
    alt="Autoruns, onglet Everything : la tâche Adobe Acrobat Update Task apparaît décochée"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On retrouve la tâche Adobe désactivée plus tôt</figcaption>
</figure>


De la même façon on retrouve dans ``HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Run`` les entrées correspondant à OneDrive et Edge. Ensuite, si on déroule encore la liste "Everything", on "découvre" tous les autres process qui sont lancés.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-136.webp"
    alt="Autoruns, onglet Logon : la clé Run de HKCU contient MicrosoftEdgeAutoLaunch et OneDrive"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On retrouve la clé Run vue dans le Registre</figcaption>
</figure>


Si je prends une autre catégorie moins bondée (Drivers par exemple), voilà ce que je vois sur ma machine.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-129.webp"
    alt="Autoruns, onglet Drivers : la ligne dg_ssudbus en jaune, fichier introuvable, au milieu des pilotes"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>En jaune, un pilote dont le fichier est introuvable</figcaption>
</figure>


La ligne en jaune correspond à un fichier qui n'a pas été trouvé par Autoruns. Cela ne veut pas dire qu'il n'est plus sur le disque. Cela veut dire qu'il n'a pas été trouvé. Si après avoir vérifié que le fichier en question n'est pas ailleurs sur le disque, je peux donc supprimer la ligne avec un clic droit (**CTRL + D**). À noter les options "Search Online" et "Properties" (qu'on ne voit pas sur la capture d'écran ci-dessous). Allez, je supprime la ligne.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-130.webp"
    alt="Clic droit sur le pilote dg_ssudbus dans Autoruns, menu ouvert sur Delete"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Supprimer l'entrée orpheline</figcaption>
</figure>


Il y a quand même une boîte de confirmation.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-131.webp"
    alt="Confirmation d'Autoruns avant de supprimer l'entrée dg_ssudbus, action irréversible"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Autoruns demande confirmation</figcaption>
</figure>


Voilà la liste mise à jour.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-132.webp"
    alt="Liste des pilotes d'Autoruns mise à jour, la ligne dg_ssudbus a disparu"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'entrée a disparu</figcaption>
</figure>


Du coup, je peux aller dans la catégorie Everything, vérifier s'il y a d'autres lignes jaunes associées à des fichiers manquants et supprimer les entrées correspondantes. De retour dans la catégorie Drivers j'ai 3 lignes rouges. Elles correspondent à des fichiers non signés. Hein, hein... Il y a peut-être un risque.

* Clic droit sur une des lignes
* Clic sur l'option "Check VirusTotal"

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-133.webp"
    alt="Clic droit sur le pilote BthA2dp dans Autoruns, option Check VirusTotal"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Soumettre un pilote non signé à VirusTotal</figcaption>
</figure>


* Aller voir tout à droite de la fenêtre
* Il y a une note en cours d'élaboration
* Ci-dessous : 0/76

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-134.webp"
    alt="Colonne Virus Total d'Autoruns : le pilote BthA2dp obtient 0/76"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le score VirusTotal s'affiche dans Autoruns</figcaption>
</figure>


* Pour en apprendre plus, clic sur la note (ici 0/76)
* On arrive sur une page qui contient un rapport spécifique. A priori ici tout va bien, aucun des antivirus utilisés n'a trouvé quoi que ce soit. Il ne faut pas hésiter à visiter les autres onglets du rapport web.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-135.webp"
    alt="Rapport VirusTotal du fichier btha2dp.sys : 0 sur 71, aucun antivirus ne le signale comme malveillant"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le rapport détaillé de VirusTotal</figcaption>
</figure>


Il y a vraiment plein de bonnes choses dans Autoruns. Mon conseil ? Vu que la documentation est très "light", le mieux c'est encore de voir et revoir la première des 2 vidéos ci-dessous. Je pense quand même qu'il faut en savoir un minimum sur la base de registre.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Faisons un break

Sors les Knackis et la moutarde et regardons ces vidéos.


<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/L6Zp_fwYJa8?start=0"
    title="Advanced Autoruns Tutorial - How to disable programs that start with Windows"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Un tutoriel Autoruns, à voir et revoir
</figcaption>
</figure>


<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/G_YlltkI2mA?start=0"
    title="Sysinternals: Autoruns deep dive (demo) | Startup, Boot, Login, Apps, Windows | Microsoft"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    La démonstration détaillée d'Autoruns par Microsoft
</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Utiliser le Task Manager

* WIN
* "plan" + ENTER
* **WIN + Flèche HAUT**

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-105.webp"
    alt="Planificateur de tâches, Bibliothèque : liste des tâches Adobe, Dropbox, Google, Edge et NVIDIA"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les tâches planifiées à passer en revue</figcaption>
</figure>


Typiquement, il faut relire la liste et désactiver ce qui peut l'être. Par exemple la mise à jour d'Adobe (encore lui !) et les rapports de crash de Nvidia. Il vaut mieux désactiver les lignes car si besoin, bien sûr, on peut les réactiver (con, mais pas con Jean-Pierre).

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-113.webp"
    alt="Planificateur de tâches : Adobe Acrobat Update Task et les quatre NvTmRep_CrashReport désactivés"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Mises à jour Adobe et rapports NVIDIA désactivés</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Utiliser l'application OOAppBuster

Là c'est facile, c'est de l'utilisation d'application.

* [https://www.oo-software.com/fr/ooappbuster](https://www.oo-software.com/fr/ooappbuster){:target="_blank"}

* Récupérer et lancer l'application

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-117.webp"
    alt="O&O AppBuster en administrateur listant les applications installées, plusieurs cochées pour suppression"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>O&O AppBuster liste les applications installées</figcaption>
</figure>


* Cliquer sur les applications à supprimer
* Appuyer sur Remove
* Confirmer le choix

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-118.webp"
    alt="Confirmation Remove apps d'O&O AppBuster pour 7 applications, dont Drawboard PDF et Flipboard, pour l'utilisateur courant"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Confirmation avant suppression</figcaption>
</figure>


Je crois qu'il faut garder Cortana (même si on ne l'utilise pas) car elle est impliquée dans toutes les recherches que l'on fait. Par exemple rechercher une application avant de la lancer etc.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Utiliser l'application OOShutUp

L'idée est d'utiliser un soft qui va pour nous aller positionner tous les switchs relatifs à la vie privée. On a vu [comment faire à la main]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_01.md%}#param%C3%A8tres-confidentialit%C3%A9) mais bon il est sans doute beaucoup plus exhaustif que nous.

* [https://www.oo-software.com/fr/shutup10](https://www.oo-software.com/fr/shutup10){:target="_blank"}
* Récupérer et lancer l'application

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-121.webp"
    alt="O&O ShutUp10++ en administrateur, liste de paramètres de confidentialité avec leurs interrupteurs et recommandations"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>O&O ShutUp10++ et ses paramètres de confidentialité</figcaption>
</figure>


* Dans Actions cliquer sur "Appliquer tous les paramètres recommandés"

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-122.webp"
    alt="Menu Actions de ShutUp10++ ouvert sur Appliquer tous les paramètres recommandés"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Appliquer d'un coup les paramètres recommandés</figcaption>
</figure>


* Dire oui quand il propose de faire un point de restauration
* Reboot




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

Fin 2022 voilà ce que je pouvais mettre noir sur blanc. Il y a sans doute encore beaucoup de choses qui manquent, des imprécisions, des erreurs. Cela dit j'espère que les différentes sections vont aider certains à désengorger leur OS préféré.

De mon côté, maintenant que la page est en place, je n'hésiterai pas à revenir pour faire des mises à jour, ajouter ou supprimer des sections.

J'espère pouvoir un jour supprimer complètement cette page si à un moment ou un autre un projet "libre" permettra de faire tout ça à partir d'un unique script. Je pensais que c'était la voie qu'allait prendre CTT mais a priori ils ajoutent de plus en plus de choses autour de l'installation des logiciels etc. Ce n'est pas franchement ce que je souhaite. Pour ça il y a [Chocolatey](https://chocolatey.org/){:target="_blank"}, [WinGet](https://learn.microsoft.com/fr-fr/windows/package-manager/winget/){:target="_blank"} et [Ninite](https://ninite.com/){:target="_blank"} par exemple.

Non, moi ce dont j'ai besoin c'est d'un outil qui fasse une seule chose (le nettoyage de Windows) et qui le fasse bien.

Sinon je me demande s'il ne serait pas utile de compléter chacune des sections avec la ou les commandes PowerShell correspondantes. À méditer...




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Post-scriptum


<!-- ###################################################################### -->
### PS N°1
{: .no_toc }

J'ai eu l'occasion de faire les manipulations ci-dessus sur une machine assez ancienne, Intel I7 avec 1 cœur, 16GB de RAM pas à jour depuis longtemps, etc. J'ai fait exprès d'intervertir l'ordre des outils pour voir l'influence des uns et des autres. Voilà en mode télégraphique ce que cela a donné :

* Départ 175 Threads - 3.3 GB
* Point de restauration
* Nettoyage de disque etc.
* Après WinDebloat : 152 threads - 2.5 GB
* Enlever l'indexing a pris un temps infini
* Après System Utilities : 135 threads - 2.2 GB
* Après OOAppBuster & OOShutup (5 min.) : 132 - 2.1 GB
* Après Chris Titus Tech (5 min.) : 86 threads - 2.1 GB

À la fin :

* J'avais vraiment l'impression (pas de mesure) que le PC démarrait plus vite.

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image.webp"
    alt="Gestionnaire des tâches en fin de nettoyage, 5 minutes après le démarrage : 85 processus, 1352 threads, mémoire 2,2 sur 15,9 Go"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Machine ancienne, en fin de nettoyage</figcaption>
</figure>


<!-- ###################################################################### -->
### PS N°2
{: .no_toc }

J'ai dû réinstaller un Windows 10 2022H2 Home (pas pro) sur un Dell XPS 13 9343. Une bonne occasion de voir ce que la "méthode" et les outils ci-dessus pourraient donner. Pour l'installation de Windows je fais simple, je dis oui à tout, je le laisse faire et j'utilise un compte Microsoft (pas un compte local).

Après l'installation je déroule la séquence. J'arrive à ça. Je suis content, le PC démarre rapidement et n'utilise que 55 process et 2 GB de RAM. Cela dit, on ne peut pas faire grand-chose avec car il manque la plupart des softs...

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/Img1.webp"
    alt="Gestionnaire des tâches du Dell XPS 13 réinstallé : 55 processus, mémoire 2,1 sur 7,9 Go"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Dell XPS 13 réinstallé, après la séquence</figcaption>
</figure>


Sauf erreur de ma part j'ai installé

* Windows 365
* XnView
* VLC
* Acrobat reader
* Chrome (uBblock Origin, Rédacteur Microsoft)
* Paint.net
* 7-Zip
* Teams

La plupart ont été installés avec l'excellent Chocolatey, d'autres avec winget et d'autres encore "à la main" (Windows 365 par exemple). J'ai dû réinstaller un driver son qui est venu avec 3 ou 4 softs parasites qu'il a fallu éradiquer. Ensuite, j'ai fait une repasse sur la séquence. J'arrive à ça :

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/Img4.webp"
    alt="Gestionnaire des tâches du Dell XPS 13 après installation des applications : 63 processus, mémoire 1,5 sur 7,9 Go"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Même machine, applications installées</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Optionnel - Arrêter Windows Update ?

Je ne suis franchement pas sûr que ce soit une bonne idée. De toute façon il peut être réactivé dans notre dos. Heu... C'est tout bête mais avant de le faire il faut vérifier que la machine est à jour et s'assurer qu'il n'est PAS en cours d'utilisation et/ou l'arrêter.

* **WIN + R**
* "services.msc"

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-91.webp"
    alt="Propriétés du service Windows Update : type de démarrage Manuel, service arrêté"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le service Windows Update</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Optionnel - Forcer les performances settings ?

Je ne suis pas vraiment chaud non plus pour cet ajustement. Si on en est là, c'est que le PC n'est franchement plus à la hauteur de ce que l'on veut faire. Il est sans doute temps d'en changer.

* WIN
* "adv" + ENTER

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-107.webp"
    alt="Recherche adv dans le menu Démarrer : Afficher les paramètres système avancés"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Ouvrir les paramètres système avancés</figcaption>
</figure>


* Dans la section Performances
* Cliquer sur le bouton Paramètres...

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-107_1.webp"
    alt="Propriétés système, onglet Paramètres système avancés, bouton Paramètres de la section Performances"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le bouton Paramètres de la section Performances</figcaption>
</figure>


* Cliquer sur le 3e bouton radio (meilleures performances)
* OK

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-108.webp"
    alt="Options de performances, onglet Effets visuels, avec l'option Ajuster afin d'obtenir les meilleures performances"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Privilégier les performances aux effets visuels</figcaption>
</figure>




----

| Épisode précédent | Épisode suivant |
|:---|---:|
| [← Épisode 01 : Disque et outils de debloat]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat_01.md%}) | [Retour à l'épisode 00 : Préparer et trier le démarrage ↺]({%link docs/04_windows/013_windows_10_debloat/windows_10_debloat.md%}) |
