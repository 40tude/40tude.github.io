---
published: true
author: 40tude
lang: fr
layout: default
title: "VirtualBox"
description: "Configurer une Debian console dans VirtualBox (2013) : sudo, mc, Additions invité, PuTTY depuis l'hôte, résolution, copier-coller et répertoire partagé."
image: docs/04_windows/023_virtualbox/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Windows"
# It is better to not include mathjax by default
# math: mathjax
date: 2013-05-10 21:34:15
# last_modified_date is updated by tools/hooks/pre-commit
# last_modified_at (Google "dateModified") is copied from it at build time by _plugins/last_modified_at.rb: do not add it here
last_modified_date: 2026-12-08 10:54:45
---

# VirtualBox
{: .no_toc }

{{ page.description }}
{: .lead }

<!-- The first img is NOT lazy -->
<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img00.webp"
    alt="Le logo de VirtualBox : un cube bleu et blanc posé sur un socle, marqué Oracle et VirtualBox"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Une machine dans la machine : une Debian en console, bien à l'abri dans sa boîte.</figcaption>
</figure>

{: .warning }
> Cette page date de 2013 (VirtualBox 4.2, Windows 7). Les grandes étapes restent valables, mais certains détails ont changé : `ifconfig` a cédé la place à `ip a`, et Windows 10/11 intègre désormais un client `ssh` en ligne de commande.

## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}

## Introduction

Je viens d'installer [VirtualBox](https://www.virtualbox.org/) 4.2.12 (mai 2013) afin d'y faire tourner une Debian 64 bits Standard (pas de fenêtres pour l'instant, juste une simple console pour faire des tests de compilation).

Vous trouverez dans cette checklist deux ou trois trucs que j'ai dû faire pour pouvoir configurer l'invité comme je voulais et dont je veux garder trace.


## Installer sudo

```bash
# adduser philippe sudo
```

Allez, une bonne chose de faite. On passe à la suite.

## Installer mc et mcedit

```bash
$ sudo apt-get install mc
```

Maintenant on peut "graphiquement" naviguer dans les répertoires avec `mc`. On peut surtout éditer les fichiers avec `mcedit`. En fait je préfère `mcedit` à `nano` car on n'a pas besoin de faire **CTRL + C** pour savoir sur quelle ligne on est (toutes les informations sont affichées en haut de la "fenêtre"). Enfin bref, c'est du détail. Pour en apprendre plus, on peut aller jeter un œil sur ce [guide de Midnight Commander](https://www.thegeekstuff.com/2008/10/midnight-commander-mc-guide-powerful-text-based-file-manager-for-unix/){:target="_blank"}.

## Pour installer les Additions invité

```bash
$ su
# apt-get update
# apt-get upgrade
# aptitude install dkms                 # installs gcc and the matching headers
# apt-get install build-essential
```

Pas besoin d'installer les headers avec un truc du style `apt-get install linux-headers-$(uname -r)` car les fichiers sont déjà là.

Reboot de la machine pour activer les mises à jour :

```bash
# reboot
```

* Éjecter le CD virtuel s'il y en a un
* Dans le menu de la machine virtuelle, cliquer sur : Périphériques/Installer les Additions invité...

Si jamais vous ne savez pas comment retrouver le nom du périphérique du CD-ROM :

```bash
# sysctl dev.cdrom.info
```

Dans mon cas, je vois que c'est `sr0`.

```bash
# mount /dev/sr0 /media/cdrom
# cd /media/cdrom
# sh ./VBoxLinuxAdditions.run
# reboot
```

Normalement c'est bon. Dans mon cas le script râle un peu car je n'ai pas X Window.

## Pour faire du PuTTY entre l'hôte (Windows 7) et l'invité (Debian console)

* `openssh-server` est déjà installé
* Il faut se mettre en "Accès par pont" dans la configuration réseau de la machine virtuelle
* Lancer l'invité
* Dans l'invité, retrouver son adresse IP :

```bash
$ ifconfig
```

Lancer `putty.exe` (à récupérer sur le [site de PuTTY](https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html){:target="_blank"}) depuis l'hôte Windows.

Utiliser l'adresse IP de l'invité pour se connecter.

Penser à mettre UTF-8 ou ISO-8859-15 dans les paramètres de "Translation".

## Changer la résolution de la console (par défaut 640x480)

```bash
$ su
# nano /etc/default/grub
```

Il faut changer la ligne `GRUB_GFXMODE`. Par exemple, dans mon cas, je mets :

```text
GRUB_GFXMODE=1024x768
```

Ajouter la ligne suivante juste en dessous de la précédente :

```text
GRUB_GFXPAYLOAD_LINUX=keep
```

Sauver, quitter. Ensuite il ne faut pas oublier de mettre à jour GRUB :

```bash
# update-grub2
# reboot
```

## Copier-coller entre l'hôte et la console de l'invité

Settings de la machine virtuelle -> General -> Advanced -> Shared Clipboard (Bidirectional), puis reboot de la machine.

*Je ne suis pas sûr que ça marche encore comme je veux. Il faut que je trouve un test significatif.*

Une solution qui ne marche pas trop mal : utiliser **PuTTY** à partir de l'hôte Windows.

Si à un moment il faut faire un copier-coller, alors dans la console de l'invité, un clic droit insère le texte copié dans l'hôte.

## Monter un répertoire partagé

Dans les Settings de la machine virtuelle, déclarer un dossier partagé nommé `shared` (Shared Folders), puis dans l'invité :

```bash
# mkdir shared
# mount -t vboxsf shared ./shared
```
