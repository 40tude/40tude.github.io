---
published: true
author: 40tude
lang: fr
layout: default
title: "SOS2 Episode 0 - 00"
description: "SOS2, épisode 0, partie 00 : pourquoi relancer Simple OS (Linux Mag, 2004) 20 ans après, installer Docker, QEMU et VSCode, créer le projet."
image: docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/assets/image-2.webp
twitter:
  card: summary_large_image
parent: "Simple OS"
nav_order: 2
#math: mathjax
date:               2025-02-12 00:22:00
last_modified_date: 2026-12-13 19:17:47
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


## Épisode 0, partie 00
{: .no_toc .fs-5 }


{: .note }
> Cet épisode 0 de la série SOS2 est découpé en **3 parties**. On y fait redémarrer, avec des outils d'aujourd'hui, le code du premier article de la série SOS publiée en 2004 dans GNU Linux Magazine France.
>
> * [Partie 00]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0.md%}) **(tu es ici)** : le contexte, l'objectif, l'installation des outils et la création des répertoires du projet.
> * [Partie 01]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0_01.md%}) : l'environnement de compilation sous Docker, le passage à Grub 2 et multiboot 2, le script du linker et le Makefile.
> * [Partie 02]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0_02.md%}) : la création de l'image ISO, le premier boot sous QEMU, l'affichage des informations mémoire et l'exploration des sections du binaire.
>
> La série continue ensuite avec l'[Episode 1]({%link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1.md%}).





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

<figure style="max-width: 225px; margin: auto; text-align: center;">
<img src="./assets/image-2.webp"
    alt="Logo de SOS Fantômes 2 : le fantôme barré fait un V avec deux doigts, clin d'oeil au 2 de SOS2"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>SOS2, clin d'œil au 2 de SOS Fantômes</figcaption>
</figure>

En 2004, rappelez-vous, c'était l'année des Black Eyed Peas, de la sortie du film le prisonnier d'Azkaban, de l'atterrissage d'Opportunity sur Mars... Le noyau Linux était en 2.6 et Chirac était président... Toute une époque... En plus, en juin de cette année-là, avec le numéro 62 de GNU Linux Magazine France, a débuté une série d'articles dont l'objectif était d'expliquer comment on pouvait écrire son propre système d'exploitation (SOS comme [Simple OS](http://sos.enix.org/fr/SOSDownload){:target="_blank"}). Je ne sais pas pourquoi, mais il y a des articles et des sujets qui vous restent dans la tête...

<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/image-5_1.webp"
    alt="Couverture de GNU Linux Magazine France numéro 62 de juin 2004, avec en titre principal Créez votre OS, principes et implémentation"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le numéro 62 de GNU Linux Magazine France, où tout a commencé en juin 2004</figcaption>
</figure>


Par exemple, à la fin du premier épisode de la série (je pense qu'on peut même parler de saga...) on était capable de faire booter SOS et on avait déjà un affichage à l'écran.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-1.webp"
    alt="Écran bleu de SOS après le boot avec le texte jaune Welcome From GRUB to SOS, RAM is 32MB (upper mem = 0x7c00 kB)"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Fin du premier article de 2004 : SOS boote et affiche déjà un message</figcaption>
</figure>


Sans divulguer la fin de l'histoire (mais oui, oui, ils vont se marier et avoir beaucoup d'enfants), la série s'est déployée sur 13 articles de juin 2004 à octobre 2007. Sauf erreur de ma part, rien n'a été publié par la suite (c'est dommage, j'attendais avec impatience l'implémentation de la stack réseau).

Heu... Non, non je ne suis pas nostalgique. Je n'aime pas particulièrement les voitures anciennes, je préfère bien mieux ma [RSV4](https://www.motoplanete.com/aprilia/8740/RSV4-1100-Factory-2021/contact.html){:target="_blank"} à une vieille [RG 500 Gama](https://www.motoplanete.com/suzuki/3154/RG-500-GAMMA-1985/contact.html){:target="_blank"}. Cela dit, je trouve que pour ceux qui veulent comprendre ce qui se passe au démarrage d'un PC et/ou ce qui se cache dans un operating system, cette série reste d'actualité et peut être une excellente base de départ.


<!-- ###################################################################### -->
### Quelles sont les caractéristiques de SOS ?
{: .no_toc }

* 32 bits, mode protégé
* Pas préemptif, monolithique
* Chargement par Grub 1 et multiboot 1
* Pagination mémoire
* Pas de swap
* Gestion des IT
* Clavier, écran, driver disque dur
* Partitions, Virtual File System
* Pas d'interface réseau
* Processus, threads, pas de DLL
* On part de 0 et tout est fait "maison"

Si à ce stade, il y a des caractéristiques qui te passent au-dessus de la tête, ce n'est pas très grave. Dis-toi que pour un OS "maison" c'est déjà vraiment bien et que cela va te permettre d'aborder beaucoup de sujets qui t'aideront à mieux comprendre les OS d'aujourd'hui.

Sinon... Le site de référence est [sur cette page](http://sos.enix.org/fr/SOSDownload#TOC_0_2_1){:target="_blank"}. On y trouve les PDF et les codes des différents articles. Attention, pour l'épisode 10, le source est bien sur la page précédente mais pas l'article. On peut toutefois retrouver ce dernier sur [cette page](https://www.abandonware-magazines.org/affiche_mag.php?mag=303&page=8){:target="_blank"} (il faut alors prendre le N°98 d'octobre). Ce ne sera pas un beau PDF mais plutôt une suite d'images. J'ai essayé de retrouver les numéros sur le site de [Linux Mag](https://connect.ed-diamond.com/gnu-linux-magazine){:target="_blank"} mais sans succès.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## L'objectif de ce billet

Faire redémarrer SOS en utilisant des moyens contemporains.

* Docker
* Grub 2 et multiboot 2
* Git
* QEMU (dernière version)
* NASM (au lieu de GAS dans les articles de l'époque)
* VSCode
* Éviter de tout casser et de tout réécrire. Rester respectueux et humble devant ce qui a été écrit.
* Être indépendant de l'OS qu'utilise le lecteur

Là aussi, si certains sujets ne sont pas encore très clairs, pas d'angoisse on aura l'occasion de revenir dessus. Oui, bien sûr, beaucoup de choses ont évolué : 64 bits partout, UEFI, NVMe, Git a vu le jour, plus de lecteur de disquette dans les PC, plus de CD dans les magazines etc. N'empêche, tout ce qui est dit dans les articles, tout ce qui y est expliqué reste valable en grande partie encore aujourd'hui. Cerise sur le gâteau pour certains, tout est en français (j'ai pensé écrire ce billet en anglais mais ce n'était pas raccord avec les articles alors, j'ai laissé tomber l'idée).


<!-- ###################################################################### -->
### Note
{: .no_toc }

Si tu veux avoir une idée de ce qu'il faut faire en 2023 pour faire tourner SOS dans une configuration similaire à celle de l'époque, tu peux [lire ce billet]({% link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1.md %}){:target="_blank"}. Good luck, ce sera sans moi. 😊




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Qu'est-ce qui tourne aujourd'hui ?

Cet après-midi (18 nov. 2023) j'ai réussi à mettre en route le code de l'épisode 1. Voilà par exemple ce que j'étais capable d'afficher lors du boot.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-4.webp"
    alt="Fenêtre QEMU où SOS2 affiche les tags multiboot reçus de GRUB 2.06, avec mem_lower 639 KB et mem_upper 523136 KB surlignés"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Novembre 2023 : le code de l'épisode 1 tourne à nouveau sous QEMU</figcaption>
</figure>


Théoriquement et sauf grosse mauvaise surprise le plus gros du travail est fait.

* Les différents outils sont en place (arborescence des fichiers, compilateur, linker, Makefile...)
* Les codes qui devaient être adaptés sont, eux aussi, en place
* À mon avis, on n'est pas trop mal. Je m'attends à ce que dans les autres articles il y ait principalement du code C auquel on n'aura pas besoin de trop toucher. Oui, c'est sûr, il y aura bien une petite louche d'assembleur ici ou là, mais ça devrait bien se passer. J'y crois.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## C'est quoi la suite ?

Déjà, je vais préciser le vocabulaire. À partir de maintenant j'appelle **SOS**, le système d'exploitation "canal historique", le vrai, celui dont il est question dans les articles. Ensuite, j'appelle **SOS2** (sans espace) la version de SOS qu'on va adapter à nos besoins.

Ok mais la suite c'est quoi ? Je vais repartir d'une page blanche, refaire toutes les étapes et tout mettre par écrit au fur et à mesure. Pendant ce temps-là, je te propose de :

* [Récupérer l'article 1](http://sos.enix.org/fr/SOSDownload#TOC_0_2_25){:target="_blank"} et de l'imprimer (pas la peine de râler, 66 % du papier c'est du papier recyclé)
* Le lire de manière "active" en prenant des notes, beaucoup de notes, dans les marges
* De ne pas passer trop de temps sur la section 4.2.3 qui traite du boot avec le secteur de boot d'une diskette. C'est instructif mais nous on ne va pas faire ça. En effet, SOS2 sera chargé en mémoire par Grub 2 (voir la section 4.2.2 de l'article).
* Suite à la lecture de l'article (pas de soucis si tu dois le lire 2 ou 3 fois, c'est dense, très dense), n'hésite pas à aller faire le plein d'informations complémentaires sur le web. En effet, je ne vais ni reprendre ni revenir sur le contenu des articles. Ce n'est pas l'objet de ce billet. Rappelle-toi Barbara, moi ce que je veux, c'est que le code "historique" puisse tourner à nouveau.

Je pense que ce billet va être le plus long de la série car c'est ici qu'on va mettre la "toolchain" en place, faire les adaptations pour le support de Grub 2 et de multiboot 2. On va aussi modifier le makefile, traduire et adapter des fichiers assembleur etc. Quand ce travail préliminaire indispensable sera terminé et que tout sera en place j'espère qu'on pourra facilement transposer les autres épisodes. On verra, on n'y est pas encore.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 1 - Installation des outils

Je suis sous Windows 11 (23H2) mais c'est exactement la même chose si tu es sous Linux (je fais aussi les tests sur un host [Mint 21.2](https://github.com/40tude/mint_config_latitude){:target="_blank"})


<!-- ###################################################################### -->
### WIN11
{: .no_toc }


<!-- ---------------------------------------------------------------------- -->
#### Installer Docker
{: .no_toc }

Soit, tu vas sur [le site de Docker](https://www.docker.com/products/docker-desktop/){:target="_blank"}, soit, si tu as installé l'excellent [choco](https://chocolatey.org/){:target="_blank"}. Dans ce cas tu saisis les 2 lignes ci-dessous dans un terminal PowerShell en **mode Administrateur** (WIN + X puis A). À propos de choco tu peux [aller sur cette page]({%link docs/04_windows/000_install_windows_11_with_a_usb_key/install_windows_11_with_a_usb_key.md%}) et y rechercher le mot "choco". La procédure d'installation y est expliquée. Pour le reste Docker doit demander que l'on s'enregistre à un moment ou à un autre.

```powershell
choco install docker-desktop -y
Update-SessionEnvironment
```

Je crois qu'après l'installation de Docker il faut redémarrer. Je ne suis plus sûr. Si c'est le cas, attends d'avoir installé QEMU et VSCode.


<!-- ---------------------------------------------------------------------- -->
#### Installer QEMU
{: .no_toc }

Tu peux aller [sur cette page](https://www.qemu.org/download/){:target="_blank"} ou taper la ligne ci-dessous dans le terminal Admin déjà ouvert :

```powershell
choco install qemu -y
```


<!-- ---------------------------------------------------------------------- -->
#### Installation de VSCode
{: .no_toc }

Pareil. Pilule bleue ou pilule rouge. Soit, tu vas sur [la page de VSCode](https://code.visualstudio.com/download){:target="_blank"} soit tu tapes cette ligne :

```powershell
choco install vscode -y
```

Ensuite

* Redémarre si besoin
* Quand c'est fait, assure-toi que tu arrives à lancer les 3 outils.
    * Dans une console normale (**WIN + X, I**)
    * Tape : `code .`
    * Ferme ensuite la fenêtre VSCode
    * Tape : `qemu-system-i386`
    * Ferme la fenêtre de l'émulateur qui pleure car il ne trouve pas d'OS à faire démarrer
    * Tape : `docker --help`
    * S'il pleut ou si tu n'as pas d'amis lis ce qui est écrit, sinon passe à la suite...


<!-- ###################################################################### -->
### LINUX
{: .no_toc }


<!-- ---------------------------------------------------------------------- -->
#### Installer Docker
{: .no_toc }

```bash
sudo apt install docker docker-compose docker-doc docker-registry docker.io -y
sudo usermod -aG docker $USER
```


<!-- ---------------------------------------------------------------------- -->
#### Installer QEMU
{: .no_toc }

```bash
 sudo apt install qemu-system -y
```


<!-- ---------------------------------------------------------------------- -->
#### Installation de VSCode
{: .no_toc }

```bash
sudo apt install dirmngr ca-certificates software-properties-common apt-transport-https -y
curl -fSsL https://packages.microsoft.com/keys/microsoft.asc | sudo gpg --dearmor | sudo tee /usr/share/keyrings/vscode.gpg > /dev/null
echo deb [arch=amd64 signed-by=/usr/share/keyrings/vscode.gpg] https://packages.microsoft.com/repos/vscode stable main | sudo tee /etc/apt/sources.list.d/vscode.list
sudo apt update
sudo apt install code -y
```

Ensuite

* Redémarre si besoin
* Quand c'est fait, assure-toi que tu arrives à lancer les 3 outils.
    * Dans une console
    * Tape : `code .`
    * Ferme ensuite la fenêtre VSCode
    * Tape : `qemu-system-i386`
    * Ferme alors la fenêtre de l'émulateur qui pleure car il ne trouve pas d'OS à faire démarrer
    * Tape : `docker --help`
    * S'il pleut ou si tu n'as pas d'amis lis ce qui est écrit, sinon passe à la suite...




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 2 - Création des répertoires du projet


<!-- ###################################################################### -->
### Comment ça va se passer ?
{: .no_toc }

* T'inquiète paupiette, ça va bien se passer...
* Comme il y a peu ou pas d'intérêt à mettre par écrit toutes les instructions à suivre, on va utiliser un script.
* Ce dernier va :
    * Créer un sous-répertoire `sos2`
    * Aller chercher le code de SOS de l'article 1 et le mettre dans un sous-répertoire `download`
    * Créer les différents sous-répertoires dont on aura besoin plus tard
    * Copier, depuis le sous-répertoire `download` les sources qu'on va utiliser pour créer SOS2
    * Créer un fichier `.gitignore` (utile si tu as git sur ta machine)

À l'issue du script on sera placé dans le sous-répertoire `sos2` et on pourra vraiment commencer.


<!-- ###################################################################### -->
### WIN11
{: .no_toc }

Déplace-toi dans le répertoire dans lequel tu veux créer le sous-répertoire `sos2` qui contiendra le projet SOS2

* Exemple : `C:\Users\phili\OneDrive\Documents\Tmp`

Copie colle le code ci-dessous dans un script `sos2.ps1` dans le répertoire en question

* Exemple : `C:\Users\phili\OneDrive\Documents\Tmp\sos2.ps1`

```powershell
New-Item sos2 -ItemType Directory
Set-Location sos2
New-Item download -ItemType Directory
Invoke-WebRequest -URI http://sos.enix.org/wiki-fr/upload/SOSDownload/sos-code-art1.tgz -OutFile ./download/sos-code-art1.tgz

tar -xvzf ./download/sos-code-art1.tgz -C ./download

New-Item build -ItemType Directory
New-Item buildenv -ItemType Directory
New-Item target/iso/boot/grub -ItemType Directory

Copy-Item ./download/sos-code-article1/bootstrap ./bootstrap -Recurse
Copy-Item ./download/sos-code-article1/drivers ./drivers -Recurse
Copy-Item ./download/sos-code-article1/hwcore ./hwcore -Recurse
Copy-Item ./download/sos-code-article1/sos ./sos -Recurse

"dist/
build/" | Out-File -FilePath ./.gitignore.txt -Encoding ascii
```

Note les précautions que prend le script avec le type d'encodage du fichier `.gitignore`. Git semble en effet incapable de gérer correctement un fichier `.gitignore` encodé en UTF. Il faut donc générer ce dernier en ASCII basique. J'en parle car il m'a fallu pas mal de temps avant de réaliser ce qui se passait.

Voilà ce que cela peut donner dans un terminal avant qu'on appelle le script

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-5.webp"
    alt="Terminal PowerShell : ls du répertoire Tmp qui contient le script sos2.ps1 avant son exécution"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Avant le script : le répertoire ne contient que sos2.ps1</figcaption>
</figure>


Lance le script `sos2.ps1`

À la fin, on se retrouve dans le répertoire `sos2` qui est organisé de la façon suivante

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-6.webp"
    alt="Terminal PowerShell : ls du répertoire sos2 créé par le script, avec bootstrap, build, buildenv, download, drivers, hwcore, sos, target et .gitignore"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Après le script : l'arborescence du projet SOS2 est en place</figcaption>
</figure>


Si jamais PowerShell râle pour des raisons de sécurité...

* Ouvrir un terminal en mode **Administrateur** et saisir la commande ci-dessous qui autorise l'exécution des scripts créés localement mais qui demande que les scripts qui viennent de l'extérieur soient signés.

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned
```


<!-- ###################################################################### -->
### LINUX
{: .no_toc }

Déplace-toi dans le répertoire dans lequel tu veux créer le sous-répertoire `sos2` qui contiendra le projet SOS2

* **Exemple** : `/home/philippe/temp`

Copie colle le code ci-dessous dans un script `sos2.sh` dans le répertoire en question

* **Exemple** : `/home/philippe/temp/sos2.sh`

Rends le script exécutable

* `chmod u+x ./sos2.sh`

```bash
#!/usr/bin/env bash

mkdir ./sos2
cd ./sos2

mkdir ./download
wget -P ./download http://sos.enix.org/wiki-fr/upload/SOSDownload/sos-code-art1.tgz
tar -xvzf ./download/sos-code-art1.tgz -C ./download

mkdir ./build
mkdir ./buildenv
mkdir -p ./target/iso/boot/grub

cp -r ./download/sos-code-article1/bootstrap ./bootstrap
cp -r ./download/sos-code-article1/drivers ./drivers
cp -r ./download/sos-code-article1/hwcore ./hwcore
cp -r ./download/sos-code-article1/sos ./sos

echo "dist/
build/" > .gitignore

```

État du répertoire avant d'avoir lancé le script

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-29.webp"
    alt="Terminal Linux : ls du répertoire ~/temp qui ne contient que le script sos2.sh avant son exécution"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Avant le script : le répertoire ne contient que sos2.sh</figcaption>
</figure>


Lance le script `sos2.sh` (n'oublie pas le point devant le nom du script, je l'oublie toujours...)

```bash
. sos2.sh
```

À la fin, on se retrouve dans le répertoire `sos2` qui est organisé de la façon suivante

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-30.webp"
    alt="Terminal Linux : ls -al du répertoire sos2 créé par le script, avec .gitignore et les dossiers bootstrap, build, buildenv, download, drivers, hwcore, sos et target"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Après le script : même arborescence que sous Windows</figcaption>
</figure>


<!-- ###################################################################### -->
### Organisation des répertoires de travail
{: .no_toc }

Je ne reviens pas sur les répertoires de SOS (`./bootstrap`, `./drivers`, `./hwcore` et `./sos`)

* `./build` : va contenir les fichiers compilés (.o). Ça évite d'avoir des fichiers .o qui "trainent" dans les répertoires `./bootstrap`, `./sos` etc. On verra par la suite si au lieu de tout mettre "à plat" dans `./build` on ne crée pas des sous-répertoires du style `./build/sos`, `./build/drivers` etc.
* `./buildenv` : c'est dans ce répertoire qu'on va écrire le fichier en charge de créer l'environnement dans lequel on va compiler, linker puis graver sur CD virtuel SOS2. On en parle dans 2 minutes. C'est par lui qu'on va commencer.
* `./download` : on en a déjà parlé brièvement. C'est là qu'on met une copie des sources de SOS de l'épisode en question. Ici le 1 par exemple.
* `./target` : un répertoire dont va avoir besoin [grub-mkrescue](https://www.gnu.org/software/grub/manual/grub/html_node/Invoking-grub_002dmkrescue.html){:target="_blank"} afin de créer l'image .iso de SOS2. On en reparle au moment de la rédaction du `Makefile`.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

Les outils sont installés et le projet `sos2` est prêt, mais rien ne compile encore. Dans la [partie 01]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0_01.md%}), on monte l'environnement de compilation sous Docker et on réécrit le bootstrap pour qu'il soit chargé par Grub 2. C'est là que se trouve le gros du travail.




----

| Partie précédente | Partie suivante |
|:---|---:|
|  | [Partie 01 : Docker, Grub 2 et Makefile →]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0_01.md%}) |
