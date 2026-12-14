---
published: true
author: 40tude
lang: fr
layout: default
title: "SOS2 Episode 1 - 00"
description: "SOS2, épisode 1, partie 00 : une Debian Lenny dans une VM VMware pour compiler le SOS de 2004 tel quel, jusqu'à l'Error 13 de Grub."
image: docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/assets/image-1.webp
twitter:
  card: summary_large_image
parent: "Simple OS"
nav_order: 3
#math: mathjax
date:               2023-11-30 16:19:20
last_modified_date: 2026-12-14 11:34:36
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


## Épisode 1, partie 00
{: .no_toc .fs-5 }


{: .note }
> Cet épisode 1 de la série SOS2 est découpé en **2 parties**. On y remonte une machine de 2004, une Debian Lenny dans une VM, pour compiler et faire tourner le code historique de SOS sans y toucher.
>
> * [Partie 00]({%link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1.md%}) **(tu es ici)** : le choix de la méthode, l'installation de Lenny sous VMware, la compilation de SOS et l'échec au lancement (Error 13 de Grub).
> * [Partie 01]({%link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1_01.md%}) : la piste des inodes à 128 octets, la réinstallation de Lenny, Grub 1 recompilé, et SOS qui redémarre enfin.
>
> La série commence avec l'[Episode 0]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0.md%}) et continue ensuite avec l'[Episode 2]({%link docs/02_simple_os/002_sos_2_le_retour_20_ans_apres_episode_2/sos_2_le_retour_20_ans_apres_episode_2.md%}).





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Les épisodes de la série

* [Episode 0]({% link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0.md %}){:target="_blank"}
* [Episode 1]({% link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1.md %}){:target="_blank"}
* [Episode 2]({% link docs/02_simple_os/002_sos_2_le_retour_20_ans_apres_episode_2/sos_2_le_retour_20_ans_apres_episode_2.md %}){:target="_blank"}
* [Episode 3]({% link docs/02_simple_os/003_sos_2_le_retour_20_ans_apres_episode_3/sos_2_le_retour_20_ans_apres_episode_3.md %}){:target="_blank"}




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Introduction

J'explique ici la galère que c'est, en 2023, de remonter une machine susceptible de faire tourner le code d'un OS écrit en 2004. C'est un excellent exemple de ce qu'il ne faut **PAS** faire.

La lecture de ce billet est facultative pour comprendre comment on passe de SOS à SOS2. Tu peux donc passer au billet suivant si tu ne souhaites pas faire démarrer le SOS "historique" dans une VM.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-1.webp"
    alt="Écran bleu de SOS après le boot avec le texte jaune Welcome From GRUB to SOS, RAM is 32MB (upper mem = 0x7c00 kB)"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Le but : revoir l'écran d'accueil du SOS de 2004, compilé tel quel</figcaption>
</figure>

Commence par lire [cet article]({% link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0.md %}){:target="_blank"} avant de revenir ici.

Ayé, t'as lu ? Donc maintenant tu sais que j'ai décidé de faire du bouche-à-bouche à un code qui a une vingtaine d'années et de le faire tourner dans un setup modernisé à base de Grub2, Docker, NASM etc.

So far so good... À l'issue de mon premier billet, le code de l'épisode 1 historique tourne et c'est le sourire aux lèvres que je m'attaque au code de l'épisode 2 de la [saga SOS](http://sos.enix.org/fr/SOSDownload){:target="_blank"}. Ce dernier concerne les interruptions (exceptions et IRQ). Là aussi, ça se passe plutôt bien et assez rapidement j'ai un code qui "marchotte". Je dis "marchotte" car si les IRQ matérielles du timer sont bien prises en compte, je passe complètement à côté des exceptions (entre autres la division par 0 qui est mise en œuvre dans le code de démonstration de l'article). J'ai beau chercher je ne trouve pas... Je vois bien un ou deux trucs dans mon code mais globalement je suis sec... Finalement j'en arrive à la **très mauvaise idée** qu'il serait judicieux de remonter une machine de l'époque. Le principe serait d'y faire tourner le code "canal historique", sans y toucher du tout et de voir comment ça se passe.

Je confirme. C'était une **très mauvaise idée** et je m'en vais te raconter ici ce qui m'est arrivé. Je vais tout détailler mais franchement je ne te conseille pas de le refaire de ton côté. De mon point de vue, il est très intéressant et instructif de refaire tourner le code de SOS mais il vaut mieux le faire dans un setup "moderne". À toi de voir. Sur ce, allez, c'est parti...




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## La méthode

<figure style="max-width: 225px; margin: auto; text-align: center;">
<img src="./assets/image-38.webp"
    alt="Un Macintosh Classic II beige, le dernier ordinateur de la maison à accepter encore les disquettes"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le seul lecteur de disquettes encore en service à la maison</figcaption>
</figure>


Je ne peux pas porter le code de SOS sur une disquette. Je n'ai plus de PC avec disquette. À la maison, le seul qui accepte encore les floppy c'est un Mac Classic II mais bon, c'est une autre histoire. En plus, dans la série SOS, on ne peut utiliser des disquettes que sur les épisodes 1 et 2. Bref, ça ne vaut pas le coup.

Je ne peux pas porter le code sur une machine sur laquelle tourne une distribution moderne. En effet, cette dernière utilise Grub 2 comme bootloader. Or le code original de SOS n'est compatible qu'avec Grub 1 (aussi connu sous le nom Grub Legacy). En plus on est dans un contexte 64 bit, faudrait un cross-compiler... Ça ne sent pas la sérénité...

J'ai essayé, vraiment essayé d'utiliser une image Docker mais je me suis retrouvé rapidement face à des problèmes de version de Grub 2 vs Grub Legacy, des soucis de compilateur trop récent, des problèmes dans le Makefile qui passait plus... En plus, il y a un mélange entre l'image qui peut être de type 386 et le sous-jacent du container qui est "moderne". Là, je ne suis pas sûr de tout comprendre. Bref, j'ai essayé, j'ai passé/perdu beaucoup de temps et finalement je me dis qu'il vaut mieux émuler une configuration matérielle et logicielle "historique".

<!-- ### Note -->

{: .note }
Compte tenu de ce que j'ai appris avec les tests ci-dessous... Un jour de pluie, je ferai peut-être un nouveau test avec une image Docker. À voir...

Comme je manque de PC, je vais installer une "vieille" distribution dans une machine virtuelle "vieille" qui sera émulée à l'aide de VMware Workstation 17 Player (sérieux, t'as vu la longueur du nom... Ils ont fumé quoi au marketing ?). Je décide de faire tout ça sur un host Linux sur lequel tourne une Mint 21.2 (cela ne change pas grand-chose à mon avis si on met l'émulateur VMware sur un host WIN11).

Pour me mettre dans les conditions de l'article originel, il me faut donc une distribution Linux de l'époque. En 2004 chez Debian on avait Woody. Je suis parti avec une Lenny, qui est sortie en 2009 car, sauf erreur de ma part c'est la [dernière version de Debian qui avait un Grub 1 comme bootloader](https://wiki.debian.org/Grub){:target="_blank"} (ensuite ils sont passés sur Grub 2). Je pense que tout ce qui va être expliqué ci-dessous peut s'appliquer à une version Woody mais bon, franchement, je ne souhaite pas réitérer l'expérience.

Donc jusque-là c'est simple :

* Un portable qui fonctionne sous Mint 21.2
* Installation d'un player VMware
* Installation d'une Debian Lenny en tant que VM dans le player




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Installer VMware sur le host Mint

* C'est récent, hyper facile. No problemo
* Si besoin lire [https://linuxways.net/mint/how-to-install-vmware-workstation-on-linux-mint-20/](https://linuxways.net/mint/how-to-install-vmware-workstation-on-linux-mint-20/){:target="_blank"}




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Récupérer une image ISO de Lenny

* [https://cdimage.debian.org/mirror/cdimage/archive/5.0.10/i386/iso-cd/](https://cdimage.debian.org/mirror/cdimage/archive/5.0.10/i386/iso-cd/){:target="_blank"}
* Choisir `debian-5010-i386-netinst.iso`
* Copie dans `/home/philippe/Téléchargements` du host Mint




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Créer une machine virtuelle lenny

* Sous VMware Player c'est évident.
* Tout laisser par défaut sauf le disque qu'on garde en un seul fichier.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/settings2.webp"
    alt="Assistant de VMware Workstation 17 Player : disque de 20 Go pour Debian 5, option Store virtual disk as a single file cochée"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le disque de la VM est gardé en un seul fichier</figcaption>
</figure>


Oui, bien sûr, avant de lancer la VM, il faut faire pointer le CD de la VM vers le fichier ISO qu'on vient de récupérer.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/settings1.webp"
    alt="Réglages de la VM dans VMware Player : le lecteur CD/DVD pointe vers l'image ISO debian-5010-i386-netinst.iso"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le CD de la VM pointe sur l'ISO de Lenny avant le premier démarrage</figcaption>
</figure>


Lancer la VM




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Installation de Debian Lenny

* Tout laisser par défaut (`lenny` au lieu de `debian` comme nom de machine)
* Installer SANS miroir (plus rien n'est dispo depuis l'installeur). Faut appuyer sur **ESC** pour sauter cette étape et finir l'installation en installant le minimum minimorum.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/mirroir.webp"
    alt="Installeur Debian Lenny dans VMware : message d'erreur Miroir de l'archive Debian corrompu"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Plus aucun miroir Debian ne sert Lenny depuis l'installeur</figcaption>
</figure>

On est gentil, on confirme qu'on sait (plus ou moins) ce que l'on fait

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/miroir2.webp"
    alt="Installeur Debian Lenny : aucun miroir réseau détecté, l'option Oui est cochée pour continuer sans miroir"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On continue sans miroir : l'installation sera minimale</figcaption>
</figure>


Pour finir, on a donc un système minimum dans la VM. Je passe les détails mais à la fin, comme la chenille, c'est la VM qui redémarre 🎵🎶.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Quand on est logué sur la VM lenny

```bash
su                                          # il n'y a pas encore de sudo
nano /etc/apt/sources.list
```

* Lire [https://www.debian.org/distrib/archive](https://www.debian.org/distrib/archive){:target="_blank"}
* Mettre en commentaire ou **supprimer la ligne** `deb cdrom ...`
* Ajouter la ligne ci-dessous :

```bash
deb http://archive.debian.org/debian-archive/debian/ lenny main contrib non-free
```

* **CTRL + O** pour écrire
* **CTRL + X** pour quitter nano

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/nano1.webp"
    alt="Le fichier /etc/apt/sources.list édité dans nano sur Lenny, avec la ligne deb http://archive.debian.org/debian-archive/debian/ lenny main contrib non-free"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le fichier sources.list pointe désormais sur les archives Debian</figcaption>
</figure>


On est toujours super user. Si on fait un :

```bash
apt-get update
```

On a un message qui dit que certaines clés sont expirées

```text
KEYEXPIRED 1520281423
KEYEXPIRED 1337087218
```

Je n'ai pas réussi à mettre à jour les clés. Par exemple, les 2 commandes ci-dessous n'aident pas.

```bash
apt-key list
apt-key adv --recv-keys --keyserver keyserver.ubuntu.com F42584E6
```

* Lire : [https://futurestud.io/tutorials/fix-ubuntu-debian-apt-get-keyexpired-the-following-signatures-were-invalid](https://futurestud.io/tutorials/fix-ubuntu-debian-apt-get-keyexpired-the-following-signatures-were-invalid){:target="_blank"}
* Faire une recherche sur `KEYEXPIRED apt-key`




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Installer les softs sur la VM lenny


<!-- ###################################################################### -->
### Méthode que j'utilise finalement
{: .no_toc }

On peut éviter de changer la date de la VM et laisser `apt-get install` râler et nous demander de confirmer qu'on veut faire l'installation sans vérification (authentification).


<!-- ###################################################################### -->
### Changer la date de la VM
{: .no_toc }

* Lire [https://stackoverflow.com/questions/29070471/gpg-error-http-archive-debian-org-lenny-updates-release-the-following-signat](https://stackoverflow.com/questions/29070471/gpg-error-http-archive-debian-org-lenny-updates-release-the-following-signat){:target="_blank"}
* Outre le fait que c'est un peu "bourrin" comme méthode il faut, en plus, se rappeler à chaque fois qu'on relance la VM de changer la date. Finalement ce n'est pas tenable.
* Enfin bref, j'ai essayé, j'ai eu des problèmes... Je ne recommande pas.

```bash
su
date --set "2009-10-10"
apt-get update
apt-get upgrade
```


<!-- ###################################################################### -->
### Les softs à installer
{: .no_toc }

```bash
apt-get install sudo
visudo
```

* Quand `apt-get` râle parce que le paquet `sudo` n'a pas été authentifié faut appuyer sur `o`
* Dans le fichier qui s'ouvre sous nano, rajouter une ligne du style `nom_user ALL=…` comme pour `root`.
* On sauve **CTRL + O**
* On quitte **CTRL + X**

```bash
exit                                      # pour ne plus être root
sudo apt-get install locate
sudo updatedb
```

* Ce n'est peut-être pas une bonne idée que de vouloir optimiser en mettant tout dans une même commande.
* Je ne mets pas `-y` pour bien tout confirmer moi-même à chaque fois

```bash
sudo apt-get install build-essential
sudo apt-get install linux-headers-$(uname -r)
sudo apt-get install mtools
sudo apt-get install file
sudo apt-get install qemu
```




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Installer les VMTools

* Faut le faire car je veux un répertoire partagé entre le host Mint et la VM lenny
* Menu Virtual Machine (en haut de la fenêtre)
* Cliquer alors sur VMware Tools Installation
* Revenir dans la console de la VM lenny

```bash
sudo mount /dev/cdrom /cdrom
ls /cdrom
```

* On voit `VMwareTools-10.0.12-14792880.tar.gz`
* Normalement on est dans `$HOME`
* Saisir les commandes ci-dessous :

```bash
cd
mkdir tmp
cd tmp
tar -xvf /cdrom/VMwareTools-10.0.12-14792880.tar.gz
cd vmware-tools-distrib
sudo ./vmware-install.pl
```

* Garder tous les choix par défaut (`ENTER`, `ENTER`...)
* Quand c'est terminé

```bash
cd
rm -rf ./tmp/vmware-tools-distrib/
sudo shutdown -h now
```




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Faire une copie de la VM


{: .warning }
Copie de la VM

* C'est très important car en cas de plantage total de la VM on sera bien content de pouvoir repartir d'une copie. Oui, je te confirme, ça sent le vécu...
* Si la VM s'appelle `lenny` et que je m'appelle `philippe` elle est dans : `/home/philippe/vmware/lenny` (`~/vmware/lenny` pour les intimes)
* Suffit de copier le répertoire `lenny` et de le nommer `lenny.bak` par exemple
* Ne pas faire apparaître `lenny.bak` dans le player VMware
* En cas de souci :
  + On supprime la VM lenny de VMware Workstation Player
  + On fait une copie de `lenny.bak` qu'on renomme `lenny`
  + On la fait apparaître dans VMware Workstation Player
  + Le coût par VM n'est pas énorme. 1.3 GB environ.

**Ne pas passer à la suite** sans avoir fait une copie. Aie confiance, crois en moi...🎵🎶

{: .warning }
Copie de la VM. Je peux pas mettre beaucoup plus de warnings. Tu es prévenu.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Installer un répertoire partagé

* Entre le host Mint et la VM lenny
* Dans VMware Workstation Player, clic droit sur la VM, option Virtual Machine Settings puis onglet Options
* Lors de la config je nomme le répertoire `shared_lenny` et il pointe sur le répertoire `/home/philippe/Documents/tmp/shared_lenny` du host Mint.
* C'est un truc tout bête mais ça permet d'éditer du code avec le VSCode du host Mint plutôt qu'avec le nano de la VM lenny etc.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Récupérer le code de l'article 1 historique

* Relancer la VM lenny
* Sur la VM, le répertoire partagé est dans `/mnt/hgfs/shared_lenny` (c'est tellement intuitif... J'adore ce genre de truc...).

```bash
cd /mnt/hgfs/shared_lenny
wget -P ./ http://sos.enix.org/wiki-fr/upload/SOSDownload/sos-code-art1.tgz
tar -xvf sos-code-art1.tgz
cd sos-code-article1
```




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Compiler le code de SOS

```bash
make
```

* Pas d'erreur
* Un warning dans `main.c` ligne 32, variable `i` non utilisée.
* On s'en fout pour l'instant

Sur la VM lenny, si dans la console je tape :

```bash
file fd.img
```

Alors je vois :

```text
fd.img: DOS floppy 1440k, x86 hard disk boot sector
```

Comme la compilation a été faite dans un répertoire partagé entre le host Mint et la VM lenny, on peut relancer la même commande `file fd.img` depuis le host. Voilà ce que l'on voit alors :

```text
fd.img: DOS/MBR boot sector, code offset 0x48+2, OEM-ID "MTOO3911", root entries 224, sectors 2880 (volumes <=32 MB), sectors/FAT 9, sectors/track 18, serial number 0x78a5cd31, unlabeled, FAT (12 bit), followed by FAT
```

Que ce soit sur le host Mint ou la VM lenny, la commande `file sos.elf` retourne la même chose :

```text
sos.elf: ELF 32-bit LSB executable, Intel 80386, version 1 (SYSV), statically linked, not stripped
```

Sur le host Mint, on peut monter l'image `fd.img`. Suffit de cliquer sur le nom du fichier dans "l'explorateur de fichiers" (je sais plus comment il s'appelle. Nemo ? Pas sûr...). On retrouve les sous-répertoires `/boot`, `/modules`, `/system`. Dans `/system` il y a `sos.elf`.

On peut aussi monter `fd.img` depuis la VM lenny

```bash
sudo mkdir /media/tmp_dsk
sudo mount -o loop fd.img /media/tmp_dsk
ls -al /media/tmp_dsk
```

On retrouve bien le contenu du floppy

```bash
sudo umount /media/tmp_dsk
```




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Lancement

* On est toujours dans le répertoire `/mnt/hgfs/shared_lenny/sos-code-article1`

```bash
qemu -fda fd.img
```

* On a une erreur du type :

```text
Use fbdev option or set FRAMEBUFFER environment variable
```

Il faudrait peut-être que je creuse la question après avoir lu ça par exemple : [https://linux.debian.user.narkive.com/HxaW9M7S/fbdev-requirement-of-qemu](https://linux.debian.user.narkive.com/HxaW9M7S/fbdev-requirement-of-qemu){:target="_blank"}

Normalement SOS fonctionne avec la mémoire vidéo qui est mappée en mémoire (0xB8000, 80x25x2).

Bon allez, on relance en évitant le frame buffer

```bash
qemu --curses -fda fd.img
```

On voit Grub Ver 0.97 tout en haut de l'écran et le menu Simple OS (c'est rassurant, c'est la preuve qu'on est en Grub 1).

Après sélection de SOS dans le menu ça part en vrille

```text
Booting 'Simple OS'
root (fd0)
Filesystem type is fat, using whole disk
kernel /system/sos.elf
Error 13 : Invalid or unsupported executable format
Press any key to continue...
```

* Là, c'est mort
* Sur la VM, il faut ouvrir un second terminal (ALT+F2)
* Se loguer
* Saisir

```bash
top
```

* Appuyer sur '`k`'
* Donner le N° du PID de qemu puis saisir '9' pour le type de signal à envoyer
* C'est équivalent à la commande : `kill -9 2684 # où 2684 est le PID de qemu`

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-39.webp"
    alt="Les Inconnus sur scène, perruques et blouse blanche, dans le sketch de la caissière où ça passe pas"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Error 13 : comme à la caisse, ça passe pas</figcaption>
</figure>


Bon, ben, "ça passe pas...". Va falloir trouver autre chose.

Je pensais avoir trouvé un truc grâce à ce lien : [https://stackoverflow.com/questions/27939316/bochs-2-4-6-grub-0-97-error-13-invalid-or-unsupported-executable-format-wh](https://stackoverflow.com/questions/27939316/bochs-2-4-6-grub-0-97-error-13-invalid-or-unsupported-executable-format-wh){:target="_blank"}

Dans `sos.ldS` je déplace `*(.rodata)` dans la section `.text` du code.

```text
/* Beginning of the text section */
    .text ALIGN(4096) :
    {
        /* This section includes the code */
        *(.text*)
        *(.rodata*)
        /* Defines the 'etext' and '_etext' at the end */
        PROVIDE(etext = .);
        PROVIDE(_etext = .);
    }
    /* Beginning of the data section */
    .data . :
    {   *(.data*)
        PROVIDE(edata = .);
        PROVIDE(_edata = .);
    }
    /* Beginning of the read-only data section */
    /*
    .rodata . :
    {   *(.rodata*)
        PROVIDE(erodata = .);
        PROVIDE(_erodata = .);
    }
    */
```

Dans le même fichier je modifie ensuite la ligne :

```text
.bss SIZEOF(.rodata) + ADDR(.rodata) :
```

Qui devient :

```text
.bss SIZEOF(.data) + ADDR(.data) :
```

En effet, il n'y a plus de section `.rodata`. Je relance

```bash
make clean
make
qemu --curses -fda fd.img
```

Mais, bon, "ça passe toujours pas...". De toute façon c'était une bêtise. Le code original tournait. De plus, à mon avis, cette histoire de `.rodata` n'est valable **QUE** si le code assembleur est assemblé par NASM. Je pense même que NASM supporte pleinement `.rodata` (depuis la version 0.98.32, pour le format elf, voir [le pdf de NASM 2.16.01 p175](https://www.nasm.us/docs.php){:target="_blank"}). Bon, on s'en fout, on perd du temps là... En effet, sous SOS, le code assembleur historique est assemblé par GAS qui gère très bien les sections `.rodata`. Et, encore une fois, le code original fonctionnait très bien...

J'enlève les modifications de `sos.ldS` puis je repars carrément de zéro en décompressant l'article 1 à nouveau.

```bash
rm -rf sos-code-article1/
tar -xvf sos-code-art1.tgz
```

Mouai... Et on fait quoi maintenant qu'on est revenu au point de départ ?





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

La VM Lenny tourne, SOS compile... et Grub 1 refuse de le charger. Dans la [partie 01]({%link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1_01.md%}), on descend à la cave : taille des inodes, réinstallation de Lenny, Grub 1 recompilé à la main. Jusqu'à ce que, enfin, SOS redémarre.




----

| Partie précédente | Partie suivante |
|:---|---:|
|  | [Partie 01 : Inodes, Grub 1 et redémarrage →]({%link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1_01.md%}) |
