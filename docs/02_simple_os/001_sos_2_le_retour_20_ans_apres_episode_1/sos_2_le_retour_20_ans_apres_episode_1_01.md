---
published: true
author: 40tude
lang: fr
layout: default
title: "SOS2 Episode 1 - 01"
description: "SOS2, épisode 1, partie 01 : inodes à 128 octets, Grub 1 recompilé, et le SOS de 2004 redémarre enfin sous QEMU dans la VM Lenny."
image: docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/assets/image-1.webp
twitter:
  card: summary_large_image
parent: "Simple OS"
nav_order: 3.1
#math: mathjax
date:               2023-11-30 16:20:19
last_modified_date: 2026-12-14 11:34:36
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


## Épisode 1, partie 01
{: .no_toc .fs-5 }


{: .note }
> Cet épisode 1 de la série SOS2 est découpé en **2 parties**. On y remonte une machine de 2004, une Debian Lenny dans une VM, pour compiler et faire tourner le code historique de SOS sans y toucher.
>
> * [Partie 00]({%link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1.md%}) : le choix de la méthode, l'installation de Lenny sous VMware, la compilation de SOS et l'échec au lancement (Error 13 de Grub).
> * [Partie 01]({%link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1_01.md%}) **(tu es ici)** : la piste des inodes à 128 octets, la réinstallation de Lenny, Grub 1 recompilé, et SOS qui redémarre enfin.
>
> La série commence avec l'[Episode 0]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0.md%}) et continue ensuite avec l'[Episode 2]({%link docs/02_simple_os/002_sos_2_le_retour_20_ans_apres_episode_2/sos_2_le_retour_20_ans_apres_episode_2.md%}).


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/article2_fonctionne.webp"
    alt="Fenêtre QEMU sous KDE dans la VM lenny128X : SOS de l'article 2 avec les marques rouges à gauche et vertes à droite, RAM is 127MB"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Sous X, QEMU affiche enfin les exceptions et les IRQ du timer</figcaption>
</figure>


Dans la [partie précédente]({%link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1.md%}), on a installé une Debian Lenny dans une VM VMware, récupéré et compilé le code de l'article 1 de SOS... pour finir sur un "Error 13 : Invalid or unsupported executable format" au lancement sous QEMU. Il est temps de suivre le lapin blanc.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Follow the white rabbit...

Heu... Je vais te calmer tout de suite. On ne va pas aller au pays des merveilles mais plutôt à la cave... Et encore, je vais te donner une version édulcorée, un truc bien propre, à la chronologie bien linéaire, genre tuto de YouTube où tout se passe toujours bien.

En réalité ça ne s'est pas du tout passé comme ça. C'est parti dans tous les sens, j'ai pas mal cherché, j'ai fait les trucs dans le mauvais ordre, j'ai perdu pas mal de VM... Une vraie boucherie, y avait du sang partout. Le genre d'expérience qui te donne envie de tout jeter. Un peu comme ces [p💀t@ins de randos qui n'en finissent pas de monter...](https://www.youtube.com/shorts/d92jbkVY8wY){:target="_blank"}

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/d92jbkVY8wY?start=0"
    title="T’avais dit que c’était une balade 😱"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    L'état d'esprit de cette partie de l'aventure : une montée qui n'en finit pas
</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Ce que je crois avoir compris

* SOS fonctionne avec Grub 1
* Dans la configuration actuelle, avec le Grub 1 installé sur la VM lenny, le Makefile retrouve bien ses petits mais ça part en vrille à l'exécution. Message du style "Invalid or unsupported executable format".
* En cherchant sur le web, je finis par fouiller, à la main, message par message, dans les [archives de la mailing list de SOS](http://the-doors.enix.org/pipermail/sos/){:target="_blank"} (merci les gars, franchement merci de tout laisser en ligne après autant d'années)
* Plus précisément, je tombe sur ce message : [http://the-doors.enix.org/pipermail/sos/2011-January/001076.html](http://the-doors.enix.org/pipermail/sos/2011-January/001076.html){:target="_blank"}. Là, tu te dis qu'il y a des mecs qui ont plus d'idées que toi et qu'il y a peut-être un truc à tenter.
* Du coup je recompile un Grub 1 et je l'installe sur la VM lenny
* Ensuite je recompile SOS. Ça génère un nouveau fichier fd.img en utilisant, entre autres, le fichier Stage 2 du "nouveau" Grub 1
* Et là... Ça ne marche toujours pas... P💀t@in fait suer !!!
* Grand moment de solitude... Pas le moral... Je tombe dans l'alcool, la drogue et la prostitution...
* Mais bon, en continuant à chercher je trouve ce billet : [https://wiki.archlinux.org/title/Talk:GRUB_Legacy](https://wiki.archlinux.org/title/Talk%3AGRUB_Legacy){:target="_blank"}

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image.webp"
    alt="Le mot inode en lettres blanches sur un bouton bleu brillant en forme de gélule"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La piste qui débloque tout : la taille des inodes</figcaption>
</figure>


* Là, tu comprends que pour Grub 1, il faut que les [inodes du système de fichiers](https://fr.wikipedia.org/wiki/N%C5%93ud_d%27index){:target="_blank"} aient une taille de 128 octets.
* Bien sûr, quand je vérifie la taille des inodes de la VM lenny je découvre qu'ils ont une taille de 256 octets. C'est bizarre et contradictoire avec ce qui est dit dans le billet mais bon... On va quand même essayer de mettre les inodes à 128 octets.
* Le problème c'est que je ne peux pas changer la taille des inodes sur un disque qui est monté
* Je récupère une distribution qui possède un mode "live".
* Je boote la VM lenny sur le CD de la distribution live en question
* Je vérifie la taille des inodes. Ils sont à 256 bytes.
* Je demande à les faire passer à 128...
* Et là on me dit que ce n'est pas possible de réduire la taille des inodes, qu'on ne peut que les faire grandir
* P💀t@in, je suis maudit ou quoi ?

Re alcool, re drogue et re prostitution...

* J'essaie de jouer avec l'installeur de la Debian Lenny. J'essaie le mode expert mais là il y a trop de questions auxquelles je n'ai pas les réponses. Je pense cependant qu'un "bon" aurait choisi cette voie.
* Finalement je fais un entre-deux un peu "cracra". Accroche ta ceinture et reste avec moi deux minutes. Imagine... :
    * Je boote le live CD sur la VM lenny
    * Cette dernière a toutes ses partitions, tout va bien. Y a juste la première dont il faut faire passer la taille des inodes de 256 à 128 octets
    * On sacrifie la première partition en claquant dessus un nouveau système de fichiers dont les inodes ont une taille de 128. Ça ne va sans doute pas matcher au niveau de la taille de la partition mais on s'en fout on est plus à ça près.
    * Par contre, c'est sûr, on aura perdu tous les fichiers.
    * Faut donc refaire une installation de la Debian Lenny
    * Je reboote donc la VM lenny avec le CD d'installation de la Debian Lenny
    * Lors du paramétrage de l'installation on demande à garder les partitions ainsi que les systèmes de fichiers en place et à simplement copier les fichiers de Lenny dessus
    * Enfin je reboote la VM lenny.
    * Tout devrait être pareil sauf que dorénavant, les inodes de sda1 devraient être à 128 octets.

* Pour faire bonne mesure, je recompile un Grub 1 et je le réinstalle
* Je reboote de la VM lenny
* Je compile et je teste SOS
* Et si ça ne marche pas... Ben je ne sais pas... J'élève des brebis sur les hauteurs de [Solenzara](https://www.sarisolenzara.fr/){:target="_blank"} ?

Mouai... Ça a l'air compliqué ton affaire. Tu peux résumer ?




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## La checklist qu'on va suivre

1. Récupérer une distribution "live" et booter dessus
1. Créer un système de fichiers avec des inodes à 128 octets sur le sda1 de la VM
1. Rebooter la VM sur le CD d'installation Debian Lenny
1. Refaire une installation en conservant les systèmes de fichiers en place
1. Rebooter la VM, compiler et installer Grub 1
1. Rebooter la VM, compiler et tester SOS

Ça a l'air tellement facile, tellement naturel quand c'est résumé de cette façon...




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 1 - Récupérer une distribution live et booter dessus

Après coup je pense que j'aurais pu prendre une BusyBox, une ToyBox ou un truc de ce genre. Sur le moment je n'ai pas réfléchi, j'ai fait simple et j'ai récupéré une [Mint XFCE](https://www.linuxmint.com/edition.php?id=307){:target="_blank"} parce que c'est pas trop lourd, que je sais qu'il y a `gparted` etc.

Je la dépose dans le répertoire `/home/philippe/Téléchargements` du host Mint

Je fais une copie du répertoire `/home/philippe/vmware/lenny` que je renomme `/home/philippe/vmware/lenny128` (128 comme les 128 octets des inodes. Malin le mec 🦊)

Je fais apparaître cette VM dans VMware Player (un clic sur home puis "Open a Virtual Machine" à droite).

Dans les settings je fais passer la mémoire à 4GB et je fais pointer le CD sur l'ISO de Mint XFCE.

J'en profite pour créer un répertoire partagé que je nomme `shared-lenny128`. Sur le host Mint il pointe sur `/home/philippe/Documents/tmp/shared_lenny128`

Au démarrage de la VM je confirme que j'ai copié la VM (c'est pour des histoires de duplication d'adresse MAC, je sais plus trop).

Concernant le démarrage sur le CD live il faut, quand la VM boote, appuyer sur la touche `F2` pour accéder à son BIOS. Là, dans l'onglet boot du BIOS, il faut mettre le CD en haut de la liste, quitter le BIOS et reprendre le démarrage de la VM.

On se retrouve sur une Mint XFCE live




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 2 - Créer un système de fichiers avec des inodes à 128 octets sur le sda1 de la VM

J'utilise l'excellent `gparted` de la Mint live et je vérifie les différentes partitions du disque ainsi que le nom de ce dernier. Ici c'est sda, la partition swap est sur sda5 et le système de fichiers sur sda1

Dans un terminal, pour vérifier la taille des inodes je tape : `sudo tune2fs -l /dev/sda1`

Dans tout ce qui est affiché je vois un truc du style : `Inode size 256`

Pour vérifier la taille des inodes on peut aussi faire un `cat /etc/mke2fs.conf | more`

Ça va pas marcher mais on peut tenter : `sudo tune2fs -I 128 /dev/sda1`

C'est là qu'il répond : `tune2fs 1.46.5 (30 Dec 2020) Shrinking inode size not supported`

Pas de remords, on n'a pas trop d'autre solution. On crée un nouveau système de fichiers sur la partition sda1 avec : `sudo mke2fs -t ext3 -I 128 /dev/sda1`

On éteint gentiment la VM (`sudo shutdown -h now`) et on revient sur le VMware Player




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 3 - Rebooter la VM sur le CD d'installation Debian Lenny

Dans le VMware Player je m'assure que le CD de la VM lenny128 pointe bien sur l'ISO `debian-5010-i386-netinst.iso`

On redémarre la VM




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 4 - Refaire une installation en conservant les systèmes de fichiers en place

On commence à avoir l'habitude

Je laisse tout par défaut sauf que je nomme la machine lenny128

Le truc le plus important c'est l'étape partition/système de fichiers. Faut lui faire comprendre qu'on garde le partitionnement et le système de fichiers qui est en place

On passe à la suite et il copie les fichiers

L'installation se termine normalement




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 5 - Rebooter la VM, compiler et installer Grub 1

Une fois que la VM lenny128 a démarré, je tape `sudo tune2fs -l /dev/sda1` dans un terminal

Je dois voir un truc du style `Inode size : 128`. Si je n'ai pas cette valeur, c'est pas la peine d'aller plus loin. Il faut revenir en arrière.


<!-- ###################################################################### -->
### 5.1 - Compiler Grub 1
{: .no_toc }

```bash
sudo nano /etc/apt/sources.list
```

Ajouter la ligne

```bash
deb-src http://archive.debian.org/debian-archive/debian/ lenny main
```

Sauver, quitter. Normalement il y a un répertoire `tmp` dans `$HOME`

```bash
sudo apt-get update
cd ~/tmp
mkdir grub_build
cd grub_build
apt-get source grub
cd grub-0.97
```

Allez, on compile et on installe. Pas de panique ça va bien se passer. En fait on a déjà téléchargé tout ce dont on a besoin (rappelle-toi le `sudo apt-get install build-essential` par exemple).

Ensuite le make install ne va rien installer sur l'installation déjà en place. En fait tous les fichiers générés vont se retrouver dans `/usr/local`. Donc, encore une fois, pas de panique.

```bash
./configure
make                    # jette ton œil
make -n install         # jette ton œil, vérifie que tout semble OK
sudo make install

```

Quand c'est terminé et que tout semble s'être bien passé

```bash
ls -al /usr/local/sbin
ls -al /usr/local/lib/grub/i386-pc
```

À titre d'exercice je te propose de comparer les tailles, les dates et les heures des fichiers `stage2` des répertoires `/boot/grub` et `/usr/local/lib/grub/i386-pc`.

Moi j'ai respectivement 128 552 octets d'un côté et 101 978 de l'autre.

Ce qu'il faut qu'on fasse maintenant c'est qu'on installe notre Grub 1 nouvellement compilé en lieu et place de celui qui est venu avec la Debian Lenny.

On vérifie le petit nom de notre disque avec cette commande par exemple

```bash
sudo fdisk -l
```

Moi je vois `sda1`… `sda5`. Mon disque s'appelle `sda`.

Ensuite j'installe le nouveau Grub 1.

```bash
cd /usr/local/sbin
sudo ./grub-install /dev/sda
```

Aucune erreur à l'écran normalement.

Si c'est pas le cas on est mal...

Dans `/boot/grub` je vois que la taille de stage2 est dorénavant 101 978.

On reboote

```bash
sudo reboot -h now
```


<!-- ###################################################################### -->
### 5.2 À lire si besoin
{: .no_toc }

* [https://www.gnu.org/software/grub/manual/grub/html_node/Installing-GRUB-using-grub_002dinstall.html](https://www.gnu.org/software/grub/manual/grub/html_node/Installing-GRUB-using-grub_002dinstall.html){:target="_blank"}
* [https://www.cyberciti.biz/faq/how-to-get-source-code-of-package-using-the-apt-command-on-debian-or-ubuntu/](https://www.cyberciti.biz/faq/how-to-get-source-code-of-package-using-the-apt-command-on-debian-or-ubuntu/){:target="_blank"}
* [https://www.malekal.com/comment-compiler-un-logiciel-depuis-des-sources-sur-linux/](https://www.malekal.com/comment-compiler-un-logiciel-depuis-des-sources-sur-linux/){:target="_blank"}




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 6 - Rebooter la VM, compiler et tester SOS


<!-- ###################################################################### -->
### 6.1 Article 1 de SOS
{: .no_toc }

* Oups... On a déjà rebooté. Tiens, vas-y, fais-moi un procès si t'es pas content.
* On récupère ensuite le code de l'article 1 de SOS.

```bash
cd /mnt/hgfs/shared_lenny128
wget -P ./ http://sos.enix.org/wiki-fr/upload/SOSDownload/sos-code-art1.tgz
tar -xvf sos-code-art1.tgz
cd sos-code-article1

```

* Comme on a recompilé Grub 1 je te propose de mettre à jour les variables `grub_dirs_common` et `sbin_grub_path` du fichier `../sos-code-article1/support/build-image.sh` comme suit :

```bash
# grub_dirs_common= .................
# sbin_grub_path= .................

grub_dirs_common="/usr/local/lib/grub/i386-pc"
sbin_grub_path="/usr/local/sbin"

```

* Quand c'est fait on build.
* Il ne doit pas y avoir d'erreur. Il y a juste un warning à propos d'une variable `i` qui n'est pas utilisée dans `main.c`.

```bash
make
```

* On boote SOS dans QEMU
* Note que je demande à l'émulateur QEMU de simuler une machine avec 256 MB de RAM mais bon on s'en fout...
* Oh, p💀t@in ça démarre enfin !

```bash
qemu -m 256M --curses -fda fd.img
```
<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/article1.webp"
    alt="VM lenny128 dans VMware : menu GRUB avec l'entrée Simple OS et le message Welcome From GRUB to SOS, RAM is 255MB"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le code de l'article 1 démarre enfin, avec un affichage un peu mélangé</figcaption>
</figure>


Je pense que les problèmes d'affichage sont liés au fait que QEMU est en mode "curses" (ça ressemble à Rhide et à l'interface graphique qu'avait [Turbo C 2.0](https://winworldpc.com/product/borland-turbo-c/2x){:target="_blank"}) et que cela ne correspond pas exactement à la représentation que SOS se fait de la mémoire vidéo.

Faut regarder dans le détail. Je ne suis pas sûr de tout comprendre.

Mais... Nom de Zeus, Marty, il a démarré !

Pour sortir proprement, il faut :

* Ouvrir un second terminal (ALT+F2)
* Se loguer
* Saisir la commande `top`
* Appuyer sur '`k`'
* Donner le N° du PID de qemu puis saisir '9' pour le type de signal à envoyer


<!-- ---------------------------------------------------------------------- -->
#### 6.1.1 À lire si besoin
{: .no_toc }

* [https://fr.wikipedia.org/wiki/Ncurses](https://fr.wikipedia.org/wiki/Ncurses){:target="_blank"}
* [https://arnaud-feltz.developpez.com/tutoriels/ncurses/?page=premier_pas](https://arnaud-feltz.developpez.com/tutoriels/ncurses/?page=premier_pas){:target="_blank"}


<!-- ###################################################################### -->
### 6.2 Article 2 de SOS
{: .no_toc }

Je te la fais courte

```bash
cd /mnt/hgfs/shared_lenny128
wget -P ./ http://sos.enix.org/wiki-fr/upload/SOSDownload/sos-code-art2.tgz
tar -xvf sos-code-art2.tgz
cd sos-code-article2
```

Mise à jour des variables `grub_dirs_common` et `sbin_grub_path` du fichier `../sos-code-article2/support/build-image.sh`.

```bash
# grub_dirs_common= .................
# sbin_grub_path= .................

grub_dirs_common="/usr/local/lib/grub/i386-pc"
sbin_grub_path="/usr/local/sbin"

```

Build et run

```bash
make
qemu -m 256M --curses -fda fd.img
```

Voilà ce que je vois.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/article2.webp"
    alt="SOS de l'article 2 dans qemu en mode curses : marques rouges en haut à gauche et message 40tude : Welcome From GRUB to SOS, RAM is 255MB"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Article 2 en mode curses : les exceptions s'affichent, pas les IRQ du timer</figcaption>
</figure>


Comme dans l'article 2 on retrouve des marques rouges à gauche pour les exceptions liées aux divisions par 0.

Cependant, je ne retrouve pas à droite les marques vertes qui comptent les IRQ matérielles du timer qui tourne à 100 Hz.

M'en fout. Je suis trop content, je regarderai ça plus tard. Je suis presque sûr que c'est un problème d'affichage, de mapping mémoire...


<!-- ###################################################################### -->
### 6.3 Article 2 de SOS, bis
{: .no_toc }

Je m'en doutais... Lorsque la VM lenny ne comporte qu'une console... Alors, quand on demande à QEMU d'exécuter SOS ça ratatouille un peu côté affichage. En effet, dans ce cas, QEMU met à la disposition de l'OS un affichage ncurses. De son côté SOS manque encore un peu de subtilité et attaque directement l'affichage vidéo via son mapping mémoire. Voir la dernière capture d'écran par exemple.

Afin de lever le doute, voilà ce que j'ai fait.


<!-- ---------------------------------------------------------------------- -->
#### Duplication de la VM lenny128
{: .no_toc }

* Copie du répertoire `lenny128`
* Je renomme la copie `lenny128X`
* Le nom c'est juste pour dire qu'on va passer sous système de fenêtrage
* Dans VMware Player, faire apparaître la VM `lenny128X`
* Dans ses settings
    * Lui donner 8 ou 4 GB de mémoire
    * Lui donner le nom `lenny128X`
    * Mettre en place un répertoire partagé avec le host Mint. J'ai appelé ce répertoire `shared_lenny128X`
* Je lance la VM `lenny128X`
* Je confirme que c'est une VM que j'ai copiée
* Quand je suis sur le terminal je tape les commandes suivantes

```bash
sudo apt-get install xorg kde-core --no-install-recommends
startx
```

* Du coup on a un KDE minimal
* Sous KDE, j'ouvre un terminal où je tape

```bash
cd /mnt/hgfs/shared_lenny128X
wget -P ./ http://sos.enix.org/wiki-fr/upload/SOSDownload/sos-code-art2.tgz
tar -xvf sos-code-art2.tgz
cd sos-code-article2
```

Mise à jour des variables `grub_dirs_common` et `sbin_grub_path` du fichier `../sos-code-article2/support/build-image.sh`.

```bash
# grub_dirs_common= .................
# sbin_grub_path= .................

grub_dirs_common="/usr/local/lib/grub/i386-pc"
sbin_grub_path="/usr/local/sbin"

```

Build et run

```bash
make
qemu -fda fd.img
```

Tadaaa !

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/article2_fonctionne.webp"
    alt="Fenêtre QEMU sous KDE dans la VM lenny128X : SOS de l'article 2 avec les marques rouges à gauche et vertes à droite, RAM is 127MB"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Sous X, QEMU affiche enfin les exceptions et les IRQ du timer</figcaption>
</figure>


On retrouve bien tous nos petits. Les exceptions à gauche en rouge et les IRQ du compteur en vert à droite. Ça clignote, c'est beau... En ces temps de préparation de Noyel me voilà tout "émouvé".

Sérieux, je suis super content. Je vais pouvoir comparer des pommes avec des pommes (SOS2 vs SOS) et ne pas perdre de temps avec QEMU en mode console dans une VM.

Ah oui, sinon, pour arrêter SOS... Comme d'habitude maintenant, j'ouvre une nouvelle console, j'invoque la commande `top`. Ensuite je tape "`k`" puis le N° du PID de qemu. Enfin je reviens sur la console où j'avais appelé QEMU.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

1. ~~Il faut que je relise et que je rajoute des captures d'écran. Ça manque.~~

1. ~~Il faut que je comprenne mieux ces histoires de mémoire vidéo sur QEMU qui tourne lui même dans une VM...~~

1. Tout ceci me confirme qu'en 2023 c'est de la perte de temps que de s'entêter à faire ce genre de truc. Grub 1 (aka Grub Legacy) n'existe plus, tout le monde est en Grub 2, ma Mint "normale" a des inodes de 256 octets... Bref, il n'y a plus grand chose qui matche.

1. Par contre dans mon cas c'est nécessaire car j'ai besoin de pouvoir comparer SOS à SOS2 (la version qui tourne sur Docker, via Grub 2 et dont l'assembleur est en NASM)

*Allez, à plus et la suite au prochain épisode... Ce sera quand le code de l'épisode 2 tournera dans SOS2 aussi bien que celui-là. J'y suis presque, il manque juste (yaka, faukon) les exceptions que je loupe complètement.*




----

| Partie précédente | Partie suivante |
|:---|---:|
| [← Partie 00 : VM Lenny et Error 13]({%link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1.md%}) | [Retour à la partie 00 : VM Lenny et Error 13 ↺]({%link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1.md%}) |
