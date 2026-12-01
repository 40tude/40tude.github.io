---
layout: default
title: "Sauvegarde sur disque externe & OneDrive"
description: "Sauvegarder Windows 11 sur un disque USB branché à la box, avec l'historique des fichiers : SMB 1.0, planification, versions, et la cohabitation avec OneDrive."
image: docs/04_windows/015_windows_11_22h2_sauvegarde_sur_disque_externe/assets/image-38.webp
parent: "Windows"
#math: mathjax
date: 2023-01-06 14:33:23
last_modified_date: 2023-01-12 00:20:27
---

# Sauvegarde sur disque externe & OneDrive

# Introduction
Je suis sous Windows 11 22H2. Cette fonction de sauvegarde sur disque externe existe depuis longtemps mais n'est pas/plus mise en avant car Microsoft fait dorénavant la promotion de la sauvegarde sur OneDrive (ce que je peux comprendre dans une certaine mesure). Dans ce qui suit je vais connecter un disque USB sur la LiveBox5 de la maison car cette dernière est toujours allumée. Ensuite on programmera une sauvegarde régulière. Enfin on verra comment ça se passe quand on active OneDrive et ce qu'il peut être judicieux de faire dans son répertoire "users" (création de liens symboliques etc.). Allez, c'est parti...

C'est parti oui mais bon, pour l'instant, alors qu'un disque USB SSD est pourtant branché sur la LiveBox, côté le PC, je ne vois cette dernière que dans l'infrastructure réseau et impossible d'atteindre le disque.

<div align="center">
<img src="./assets/image-1.webp" alt="Section Infrastructure réseau de l'explorateur où l'Orange Livebox apparaît seule, sans accès au disque" loading="lazy"/>
</div>


Quand je clique sur l'icône je n'ai accès qu'à une page web de gestion qui me demande un Id et un mot de passe.

## Installation de SMB 1.0

Pas la peine de râler... À ce jour il n'y a pas le choix... Oui, oui je sais, c'est un peu la honte pour Orange et ses ingénieurs de ne rien supporter de mieux que ça en 2023.

* **WIN + I**

* Applications

* Fonctionnalités facultatives

<div align="center">
<img src="./assets/image-38.webp" alt="Paramètres Windows 11, page Applications avec l'entrée Fonctionnalités facultatives" width="900" loading="lazy"/>
</div>


* Tout en bas, choisir "Plus de fonctionnalités Windows"

<div align="center">
<img src="./assets/image-39.webp" alt="Page Fonctionnalités facultatives avec le lien Plus de fonctionnalités Windows en bas" width="900" loading="lazy"/>
</div>


* Dans "Support de partage de fichiers SMB 1.0/CIFS", choisir
  + Client

  + Serveur

<div align="center">
<img src="./assets/image-3.webp" alt="Fonctionnalités de Windows : Support de partage de fichiers SMB 1.0/CIFS avec Client et Serveur cochés" loading="lazy"/>
</div>


* Redémarrer

<div align="center">
<img src="./assets/image-4.webp" alt="Fonctionnalités de Windows : modifications effectuées, bouton Redémarrer maintenant" loading="lazy"/>
</div>


Dans le File Explorer je vois alors la LiveBox comme un ordinateur

<div align="center">
<img src="./assets/image-5.webp" alt="La LIVEBOX affichée comme un ordinateur dans la section Réseau de l'explorateur" loading="lazy"/>
</div>


Si je clique dessus j'accède dans la joie et la bonne humeur au disque dur SSD qui s'appelle Backup

<div align="center">
<img src="./assets/image-6.webp" alt="Explorateur dans Réseau, LIVEBOX : le disque partagé Backup" loading="lazy"/>
</div>

## Configuration de la sauvegarde

L'option est dorénavant encore plus cachée qu'avant. Un peu comme le cousin machin qu'on n'a pas trop envie de voir sur la photo de mariage....

* **WIN + R**

* "control"

<div align="center">
<img src="./assets/image-7.webp" alt="Boîte Exécuter avec la commande control" loading="lazy"/>
</div>


* Dans le groupe Système et sécurité

* "Enregistrer des copies de sauvegarde..."

<div align="center">
<img src="./assets/image-8.webp" alt="Panneau de configuration, groupe Système et sécurité avec le lien Enregistrer des copies de sauvegarde de vos fichiers" width="900" loading="lazy"/>
</div>


* À gauche

* "Sélectionner un lecteur"

<div align="center">
<img src="./assets/image-9.webp" alt="Historique des fichiers désactivé, aucun lecteur utilisable trouvé, lien Sélectionner un lecteur à gauche" width="900" loading="lazy"/>
</div>


* Sous la liste qui est vide
  + Bien sûr, sur une tour sur laquelle il y a un disque externe ssd connecté ce n'est pas la peine d'aller rechercher un disque sur le réseau... Bon, bref...

* Ajouter un emplacement réseau

<div align="center">
<img src="./assets/image-10.webp" alt="Fenêtre Sélectionner un lecteur d'historique des fichiers vide, avec le lien Ajouter un emplacement réseau" width="900" loading="lazy"/>
</div>


* Retrouver et choisir le disque Backup qui est connecté à la LiveBox 5 (où qui est ailleurs sur le réseau)

<div align="center">
<img src="./assets/image-11.webp" alt="Sélection du dossier Backup dans Réseau, LIVEBOX" width="900" loading="lazy"/>
</div>


Retour à la liste des disques

* OK

<div align="center">
<img src="./assets/image-12.webp" alt="Liste des lecteurs disponibles avec \LIVEBOX\Backup, 931 Go libres" width="900" loading="lazy"/>
</div>


* Bouton Activer (en bas à droite)

<div align="center">
<img src="./assets/image-13.webp" alt="Historique des fichiers prêt à copier vers LIVEBOX Backup, bouton Activer en bas à droite" width="900" loading="lazy"/>
</div>

<div align="center">
<img src="./assets/image-14.webp" alt="Historique des fichiers activé, première copie en cours vers LIVEBOX Backup" width="900" loading="lazy"/>
</div>


* La sauvegarde initiale se met alors en route et ça peut être long... Très long (sur la LiveBox 5 il n'y qu'un pauvre USB 2.0)

Bon après c'est du paramétrage... Le plus dur c'était de retrouver l'option 😊

* On peut aller dans les paramètres avancés
  + Par exemple, je choisis de ne conserver les versions veilles d'un an

<div align="center">
<img src="./assets/image-16.webp" alt="Paramètres avancés : copie toutes les heures et conservation des versions pendant 1 an" width="900" loading="lazy"/>
</div>


Faut lui laisser un peu de temps au début. Dans mon cas j'ai 2 ou 3 VM Windows 11 dans mon espace user... Ensuite, sauf erreur de ma part il ne sauvegarde que les différences (les nouveaux fichiers). Ce sera plus rapide. Si, alors que la première sauvegarde est toujours en cours, on clique sur "Restaurer des fichiers personnels" voilà ce que l'on peut lire.

<div align="center">
<img src="./assets/image-17.webp" alt="Page d'accueil de l'historique des fichiers : première copie en cours, les copies seront accessibles à la fin" width="900" loading="lazy"/>
</div>

## Versioning des fichiers

Une fois que les fichiers sont copiés sur le disque en réseau et que la synchronisation est effective, il est facile de revenir en arrière si on s'est planté. Typiquement dans File Explorer, ALT +ENTER sur un fichier. Je peux alors retrouver les versions précédentes (ci-dessous il n'y a qu'une version qui date de 14:15).

<div align="center">
<img src="./assets/image-19.webp" alt="Propriétés de Test.txt, onglet Versions précédentes, une version du jour listée avec les boutons Ouvrir et Restaurer" width="900" loading="lazy"/>
</div>


Il faut utiliser les options des boutons Ouvrir et Restaurer. Entre-autres faut pas hésiter à tester Ouvrir/Ouvrir dans l'historique des fichiers. Assez sympa je trouve.

<div align="center">
<img src="./assets/image-20.webp" alt="Test.txt ouvert dans l'historique des fichiers à la version du 6 janvier 2023 14:54, bouton vert de restauration" width="900" loading="lazy"/>
</div>


Quand on va directement sur le disque de backup pour regarder ce qui se passe on voit la chose suivante :

<div align="center">
<img src="./assets/image-24.webp" alt="Dossier de sauvegarde avec deux copies de Test.txt suffixées par leur date et heure UTC" width="900" loading="lazy"/>
</div>


Je ne suis pas un expert mais j'ai l'impression qu'ils ont décidé de faire simple et de copier en les taguant avec une date et une heure les différentes versions d'un même fichier. Il n'y a donc pas de sauvegarde différentielle. En revanche, et c'est heureux, Windows ne sauvegarde que les fichiers qui ont été modifiés. Par exemple dans le dossier des VM, on voit que la machine virtuelle de 16 GB qui n'a pas été modifiée, n'a pas été versionnée.

<div align="center">
<img src="./assets/image-25.webp" alt="Sauvegarde d'une VM Win11Pro1 sur LIVEBOX Backup : fichier .vdi de 16 Go suffixé par la date" width="900" loading="lazy"/>
</div>


Vu la taille des VM, il faudra sans doute que j'enlève leur dossier du Backup... On en reparlera sans doute par la suite quand on va activer OneDrive. En effet, il faudra alors absolument exclure de la sauvegarde le répertoire OneDrive car sinon on va copier le contenu du répertoire user et donc aussi tout ce qui se trouve dans OneDrive. Ça va être redondant et pas du tout efficace.

<div align="center">
<img src="./assets/image-26.webp" alt="Fenêtre Exclure des dossiers de l'historique des fichiers, aucun élément exclu, bouton Ajouter" width="900" loading="lazy"/>
</div>

## Forcer une synchro à la main

* **WIN + R**
* "control"
* Seconde option du groupe Système et sécurité
* Dans la boite de dialogue qui apparait on peut cliquer sur le lien "Exécuter maintenant"

<div align="center">
<img src="./assets/image-22.webp" alt="Historique des fichiers activé, dernière copie le 06/01/2023 à 14:54 et lien Exécuter maintenant" width="900" loading="lazy"/>
</div>


On voit alors dans le Gestionnaire de tâches que le Service d'historique des fichiers utilise une petite partie de la bande passante du réseau.

<div align="center">
<img src="./assets/image-23.webp" alt="Gestionnaire des tâches : le Service d'historique des fichiers utilise 37,1 Mbit/s de réseau" width="900" loading="lazy"/>
</div>


Question ouverte : bizarre j'ai l'impression que la synchronisation prend du temps alors que je n'ai modifié qu'un malheureux fichier texte. Faut que je regarde...

## Je n'ai pas réussi

À monitorer la synchronisation

* J'ai pu arrêter/redémarrer une sauvegarde qui était en cours mais bon...

* Via le Gestionnaire de tâches, je peux suivre l'activité réseau du Service d'historique des fichiers mais bon ce n'est pas top non plus.

## Test à faire avec OneDrive

Activer aussi la sauvegarde OneDrive et voir ce que cela donne. En effet si on sauvegarde sur disque SSD et dans OneDrive, d'où vont provenir les différentes versions d'un fichier ?

Pour activer OneDrive

* **CTRL + I**

* OneDrive (tout en haut à la hauteur du compte Microsoft)

<div align="center">
<img src="./assets/image-18.webp" alt="Paramètres Système de Windows 11 avec OneDrive Sauvegarder les fichiers en haut, à côté de Microsoft 365" width="900" loading="lazy"/>
</div>


Ensuite c'est un peu la misère... En effet, si on joue le jeu et si on laisse à OneDrive le droit de synchroniser ce qu'il appelle les fichiers importants... Au pire, pour vérifier :

* Clic sur l'icône OneDrive de la barre de tâche

* Roue crantée

<div align="center">
<img src="./assets/image-28.webp" alt="Roue crantée du menu OneDrive Personnel ouverte sur Paramètres" loading="lazy"/>
</div>


* Gérer la sauvegarde

<div align="center">
<img src="./assets/image-29.webp" alt="Paramètres de OneDrive, Synchronisation et sauvegarde, avec le bouton Gérer la sauvegarde" width="900" loading="lazy"/>
</div>


* Tout choisir et cliquer sur OK

<div align="center">
<img src="./assets/image-30.webp" alt="Gérer la sauvegarde des dossiers : Bureau, Documents et Images sauvegardés dans OneDrive" loading="lazy"/>
</div>


Les documents importants c'est donc Bureau, Documents et Images.

Bon bref, dans ce cas-là alors, le répertoire

* C:/Users/**NOM-UTILISATEUR**/Documents

N'existe plus. Il est transformé en un lien symbolique qui pointe sur le dossier

* C:\Users**NOM-UTILISATEUR**\OneDrive\Documents.

Il en va de même pour les dossiers Images et Bureau. Il est important de comprendre ce qui se passe et il faut prendre le temps de le vérifier dans le gestionnaire de fichiers. Dorénavant, quand dans le répertoire "Phili" je clique sur Documents je suis dirigé automatiquement vers le répertoire Philippe : personnel > Documents qui n'est autre que le répertoire C:\Users\Phili\OneDrive\Documents

<div align="center">
<img src="./assets/image-31.webp" alt="Dossier Documents désormais situé dans OneDrive, avec les icônes d'état de synchronisation" width="900" loading="lazy"/>
</div>


Ensuite pour la gestion de versions... ALT + ENTER sur le nom d'un fichier qui est synchronisé avec OneDrive ne donne plus rien (au moins dans mon cas. Attention j'ai peut-être fait des trucs qui ont mis à mal cette gestion de version... Je me rappelle plus trop).

<div align="center">
<img src="./assets/image-32.webp" alt="Propriétés de Test.txt synchronisé par OneDrive : aucune version précédente n'est disponible" width="900" loading="lazy"/>
</div>


Cela dit, on accède aux différentes versions avec

* Clic droit

* OneDrive

* Historique des versions

<div align="center">
<img src="./assets/image-27.webp" alt="Clic droit sur Test.txt, menu OneDrive ouvert sur Historique des versions" width="900" loading="lazy"/>
</div>


Exemple

<div align="center">
<img src="./assets/image-33.webp" alt="Historique des versions OneDrive de Test.txt : deux versions, il y a 27 minutes et il y a 6 heures" loading="lazy"/>
</div>

## Je ne comprends pas

Je ne comprends pas pourquoi OneDrive se limite à la trilogie Bureau, Documents, Images.

Pourquoi

1. Ne pas faire la même chose pour les répertoires Contacts, Favoris, Liens, Musique, Parties Enregistrées, Recherches, Téléchargements, Vidéos...

1. Proposer une option de synchronisation avec OneDrive quand un répertoire est créé dans mon User. Exemple typique : les machines virtuelles de VirtualBox qui sont stockées dans le répertoire C:\Users**NOM-UTILISATEUR**\VirtualBox VMs

## Conclusions

* Je vais laisser tourner le backup sur le disque SSD quelques jours afin de voir ce que cela donne
  + Le pour : les répertoires qui ne sont pas dans Bureau, Images et Documents seront sauvegardés
  + Le warning : si le backup continue à tourner alors que OneDrive est activé il faut sans doute exclure de la sauvegarde le répertoire C:/user/.../OneDrive
* À mon avis la messe est dite. OneDrive is the way to go.
* J'ai aussi un abonnement DropBox mais je trouve qu'il prend beaucoup trop de ressources au démarrage de Windows et qu'il ne permet pas, à un coup raisonnable, de partager simplement les photos entre les membres de la famille. Je ne vais pas le renouveler.
* Je vais chercher et voir comment ajouter des répertoires à OneDrive. Par exemple comment ajouter le répertoire Musique ou Téléchargement ? À mon avis c'est une question de création de lien symbolique. Je reviendrai sur cette page quand j'aurai une solution.

## Compléments

### Pour les répertoires Vidéos et Musique
* Clic droit sur le nom du répertoire
* Onglet emplacement
* Je mets à jour avec un chemin vers OneDrive
  + Exemple : C:\Users**NOM-UTILISATEUR**\OneDrive\Videos
* Si le répertoire n'existe pas il sera créé
* Windows demandera s'il faut transferer les fichiers etc. Dire oui à tout.

<div align="center">
<img src="./assets/image-34.webp" alt="Propriétés de Vidéos, onglet Emplacement, dossier redirigé vers le OneDrive de l'utilisateur" width="900" loading="lazy"/>
</div>

### Pour le répertoire des machines virtuelles de Virtual Box

C'est un exemple. Ce que l'on va faire ici est applicable à tout type de répertoire. Par exemple le répertoire Téléchargement pourrait être un bon candidat. Bref, ici c'est un répertoire qui se nomme "VirtualBox VMs", qui est sous le répertoire C:/Users/**NOM-UTILISATEUR** et qu'on souhaite rapatrier dans OneDrive (il n'est donc pas dans Bureau, Documents ou Images).

* Déplacement du répertoire C:/Users/**NOM-UTILISATEUR**/VirtualBox VMs vers C:\Users**NOM-UTILISATEUR**\OneDrive\VirtualBox VMs
  + C'est facile c'est du glissé-déposé
* Optionnel mais utile ici compte tenu de la taille des VM.
  + Clic droit sur le nom du répertoire
  + Choisir l'option" Toujours conserver sur cet appareil"

<div align="center">
<img src="./assets/image-35.webp" alt="Clic droit sur le dossier VirtualBox VMs de OneDrive, option Toujours conserver sur cet appareil" width="900" loading="lazy"/>
</div>


* Ouverture d'un terminal en mode **Administrateur** dans le répertoire C:/Users/**NOM-UTILISATEUR**/
* Saisir la commande suivante qui va créer, dans le répertoire courant, un répertoire nommé 'VirtualBox VMs' et qui sera un lien symbolique vers le répertoire qu'on vient de déplacer dans OneDrive.
* new-item -itemtype symboliclink -path . -name 'VirtualBox VMs' -value 'C:\Users**NOM-UTILISATEUR**\OneDrive\VirtualBox VMs\

Voilà ce que je vois dorénavant dans File Explorer dans le répertoire C:/Users/**NOM-UTILISATEUR**/

<div align="center">
<img src="./assets/image-36.webp" alt="Dossier utilisateur où VirtualBox VMs apparaît avec une icône de lien symbolique" loading="lazy"/>
</div>


Sinon dans un terminal voilà ce que je vois quand je liste C:/Users/**NOM-UTILISATEUR**/

<div align="center">
<img src="./assets/image-37.webp" alt="ls dans le dossier utilisateur : OneDrive et VirtualBox VMs portent l'attribut l de lien" width="900" loading="lazy"/>
</div>
