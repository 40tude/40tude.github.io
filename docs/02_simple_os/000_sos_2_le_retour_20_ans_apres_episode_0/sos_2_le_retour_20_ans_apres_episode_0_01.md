---
published: true
author: 40tude
lang: fr
layout: default
title: "SOS2 Episode 0 - 01"
description: "SOS2, épisode 0, partie 01 : image Docker de compilation, bootstrap NASM pour Grub 2 et multiboot 2, grub.cfg, script du linker et Makefile."
image: docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/assets/image-13.webp
twitter:
  card: summary_large_image
parent: "Simple OS"
nav_order: 2.1
#math: mathjax
date:               2025-02-12 00:23:00
last_modified_date: 2026-12-13 19:17:47
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


## Épisode 0, partie 01
{: .no_toc .fs-5 }


{: .note }
> Cet épisode 0 de la série SOS2 est découpé en **3 parties**. On y fait redémarrer, avec des outils d'aujourd'hui, le code du premier article de la série SOS publiée en 2004 dans GNU Linux Magazine France.
>
> * [Partie 00]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0.md%}) : le contexte, l'objectif, l'installation des outils et la création des répertoires du projet.
> * [Partie 01]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0_01.md%}) **(tu es ici)** : l'environnement de compilation sous Docker, le passage à Grub 2 et multiboot 2, le script du linker et le Makefile.
> * [Partie 02]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0_02.md%}) : la création de l'image ISO, le premier boot sous QEMU, l'affichage des informations mémoire et l'exploration des sections du binaire.
>
> La série continue ensuite avec l'[Episode 1]({%link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1.md%}).


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-13.webp"
    alt="Explorateur VSCode : le dossier bootstrap contient multiboot_header.asm, multiboot.asm et les anciens fichiers renommés en .bak"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Les anciens fichiers de bootstrap mis de côté, les deux nouveaux fichiers NASM créés</figcaption>
</figure>


Dans la [partie précédente]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0.md%}), on a installé Docker, QEMU et VSCode, puis un script a créé l'arborescence du projet `sos2` avec les sources de l'article 1. Il est temps d'ouvrir VSCode, de mettre en place l'environnement de compilation et d'adapter le bootstrap à Grub 2 et multiboot 2.







<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 3 - Modifications des fichiers du projet

Bon, à partir de là, que tu sois sur un host Windows ou Linux la façon de procéder va être identique. C'est tant mieux car cela va simplifier la rédaction du billet. Allez, on ne perd pas de temps et on lance VSCode depuis un terminal :

```powershell
code .
```
<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-7.webp"
    alt="Explorateur de VSCode ouvert sur le projet SOS2 avec ses dossiers bootstrap, build, buildenv, download, drivers, hwcore, sos, target"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le projet SOS2 ouvert dans VSCode</figcaption>
</figure>


<!-- ###################################################################### -->
### Création du buildenv
{: .no_toc }

Dans le répertoire `buildenv`

On va créer un fichier `Dockerfile` dans lequel on va copier les lignes ci-dessous

```bash
FROM gcc
RUN apt-get update
RUN apt-get upgrade -y

RUN apt-get install -y nasm
RUN apt-get install -y xorriso
RUN apt-get install -y grub-pc-bin
RUN apt-get install -y grub-common

VOLUME /root/env
WORKDIR /root/env
```

On sauve, on ouvre un terminal dans VSCode

Pas d'embrouille... Assure-toi que dans le terminal tu es bien dans le répertoire `sos2`

Saisir alors la commande

```bash
docker build buildenv -t sos2-buildenv
```

Voilà ce que je vois :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-9.webp"
    alt="VSCode avec le Dockerfile basé sur gcc qui installe nasm, xorriso et grub, et dans le terminal la commande docker build buildenv -t sos2-buildenv réussie"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Construction de l'image Docker sos2-buildenv</figcaption>
</figure>

**Séquence explications :**

Docker permet de faire tourner des **images** qui, comme les vraies photos sont des instantanés. Autrement dit, dans le monde Docker, une image c'est un groupe de logiciels qu'on a mis ensemble. Un peu comme les invités sur une photo de mariage. Ceci dit, la configuration est figée. Les invités auront toujours le même âge sur la photo de même que les logiciels auront toujours les mêmes versions dans l'image Docker.

Ce qui est vraiment cool avec Docker et qu'on ne peut pas faire avec une photo, c'est qu'on peut prendre l'image et la faire "tourner", la faire "rouler" au sein d'un OS (Linux bien souvent). Quand on a une image qui tourne, on appelle ça un **container**. On doit sans doute dire conteneur en FR mais je vais continuer à écrire container.

L'exemple classique c'est celui d'un développeur qui utilise 12 000 bibliothèques pour son développement et une configuration bien pourrie que personne n'arrive à reproduire. Si la config n'est disponible que sur le disque dur du développeur c'est mort. Personne ne peut mettre en route l'application car personne ne sait comment installer tout ce qui est nécessaire (dans quel ordre, quelles versions, où...). Cependant si l'application et les bibliothèques sont dans une image Docker, bingo ! Passe-moi l'image, je peux la mettre en route dans un container sur mon PC et zou je peux tester l'application, donner du feedback etc.

Donc, en français dans le texte, dans le projet SOS2, on utilise Docker pour créer une image. Cette image s'appuie elle-même sur une configuration Linux équipée du compilateur gcc (voir la ligne 1 du Dockerfile). Ensuite on rajoute sur cette image préexistante, deux ou trois trucs dont on a besoin (nasm, grub...) et zou on est prêt. Pour les curieux qui se demandent d'où provient l'image gcc sur laquelle on s'appuie je vous propose d'aller faire un tour sur le site [Docker Hub](https://hub.docker.com/_/gcc){:target="_blank"} (je crois que là aussi faut s'enregistrer).

La ligne de commande qu'on saisit ensuite demande à Docker de construire l'image qui s'appellera `sos2-buildenv`.

Sur ton terminal l'affichage sera différent car moi, j'ai déjà construit l'image plusieurs fois déjà et tout est en cache. Pas de panique si rien ne bouge au début. Il faut que Docker aille chercher l'image gcc sur le net, fasse des vérifications etc.

Attention c'est une image (une photo), il n'y a encore rien qui tourne.


<!-- ###################################################################### -->
### Lancement du container
{: .no_toc }

Toujours dans le terminal de VSCode il faut maintenant saisir la commande suivante :


<!-- ---------------------------------------------------------------------- -->
#### Windows
{: .no_toc }

Attention au '/' avant les 2 points

```powershell
docker run --rm -it -v $pwd/:/root/env sos2-buildenv
```


<!-- ---------------------------------------------------------------------- -->
#### Linux
{: .no_toc }

Attention aux '(' et ')' autour de `pwd`

```bash
docker run --rm -it -v $(pwd):/root/env sos2-buildenv
```
**Séquence explications :**

La ligne dit :

* Fais tourner l'image qui s'appelle `sos2-buildenv`
* Fais-la tourner en mode interactif `-it`
* Quand on en aura terminé, pense à supprimer le container `--rm` (l'image, elle, sera conservée)
* Débrouille-toi pour que le contenu du répertoire local (`$pwd`, process working directory) corresponde au répertoire `/root/env` du container. Heu... Il est donc très important d'invoquer cette ligne de commande depuis le répertoire `sos2` de l'hôte.

Voilà ce que je vois quand je lance la commande. Le prompt a changé. Je suis `root` (le maître du monde, vizir à la place du vizir mais bon, un grand pouvoir implique de grandes responsabilités). La machine s'appelle `f284af14db9e` et je suis dans le répertoire `~/env` (voir si besoin les 2 dernières lignes du fichier Dockerfile).

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-10.webp"
    alt="Terminal : docker run de l'image sos2-buildenv, le prompt devient root@f284af14db9e:~/env# dans le container"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Dans le container, le prompt change : on est root sur une autre machine</figcaption>
</figure>


Si je tape `ls` puis `gcc --version` dans ce terminal, voilà ce que je vois

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-11.webp"
    alt="Terminal du container Docker : ls liste les dossiers du projet et gcc --version affiche gcc 13.2.0"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le container voit les fichiers du projet et dispose de gcc</figcaption>
</figure>


Le container est donc une machine Linux équipée d'un compilateur gcc plus deux ou trois bricoles que je peux utiliser pour compiler du code etc.


<!-- ---------------------------------------------------------------------- -->
#### Note importante
{: .no_toc }

Il faut comprendre que tous les fichiers qui seront générés dans le répertoire `~/env` du container se retrouveront dans le répertoire `$pwd` du host Windows ou Linux. Par exemple sous Windows ça peut être un chemin du style : `C:\Users\phili\OneDrive\Documents\Tmp\sos2`

Ça c'est super cool car à chaque lancement du container on aura la même config soft mais on pourra sauver notre travail (persistance) sur le disque dur du host.

Si on veut un autre terminal "local", dans VSCode il suffit d'appuyer sur le "+" au bout à droite. On voit alors qu'il y a déjà un terminal nommé `docker` et un autre qui se nomme `pwsh` (je suis sous Win11). Voilà ce que je vois si je tape la commande `ls` :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-12.webp"
    alt="Terminal VSCode avec deux onglets, docker et pwsh, le second montrant un ls du répertoire sos2 côté Windows"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Un terminal dans le container, un autre sur le host : les mêmes fichiers des deux côtés</figcaption>
</figure>

Pour quitter le container docker, il suffit de l'activer et de saisir la commande `exit`.

Si plus tard on veut relancer le container, il suffit de relancer la commande ci-dessous (pas besoin de refaire une image `sos2-buildenv` car celle-ci existe déjà).

```powershell
docker run --rm -it -v $pwd/:/root/env sos2-buildenv
```

```bash
docker run --rm -it -v $(pwd):/root/env sos2-buildenv
```

En revanche, si on voulait ajouter une lib, un outil à l'image, alors dans ce cas il suffirait de modifier le fichier Dockerfile, de reconstruire une image (avec le même nom ou pas) puis de refaire un `docker run`.

Histoire qu'on soit bien synchronisés, je te propose de quitter (exit) le container et de fermer l'autre terminal si besoin. On va s'intéresser maintenant au répertoire `bootstrap`.


<!-- ###################################################################### -->
### Support de Grub 2 et de multiboot 2 dans bootstrap
{: .no_toc }

Dans le répertoire /bootstrap on va :

* Renommer les fichiers existants en .bak. Il suffit d'appuyer sur F2 une fois que le nom d'un fichier est sélectionné puis de le renommer.
* Créer un fichier ``multiboot.asm``
* Créer un fichier ``multiboot_header.asm``

Voilà ce que cela donne chez moi

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-13.webp"
    alt="Explorateur VSCode : le dossier bootstrap contient multiboot_header.asm, multiboot.asm et les anciens fichiers renommés en .bak"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les anciens fichiers de bootstrap mis de côté, les deux nouveaux fichiers NASM créés</figcaption>
</figure>


Dans le fichier ``multiboot_header.asm``, colle les lignes suivantes :

```nasm
section .multiboot_header
header_start:
    dd 0xe85250d6                                                   ; magic number multiboot 2
    dd 0                                                            ; 32-bit protected mode of i386
    dd header_end - header_start                                    ; header length
    dd 0x100000000 - (0xe85250d6 + 0 + (header_end - header_start)) ; checksum

    ; insert optional multiboot tags here

    ; required end tag
    dw 0    ; type
    dw 0    ; flags
    dd 8    ; size
header_end:
```

Dans ``multiboot.asm`` colle ces lignes :

```nasm
MULTIBOOT_STACK_SIZE equ 0x4000                ; 16KB

section .bss
align 16
stack_bottom:
	resb MULTIBOOT_STACK_SIZE
stack_top:

global start									; entry point of the operating system
extern sos_main

section .text 									; once loaded by grub2 we are in protected mode, pagination is not set...
bits 32
start:
	mov esp, stack_top							; Set the stack

	push 0										; clear flags
	popf

	push ebx									; Push the pointer to the Multiboot information structure
	push eax									; Push the magic value

    call sos_main
	hlt											; We should never, ever come here

```
**Séquence explications :**

* Il faut relire la section 4.2.2 de l'article 1
* Initialement SOS était chargé par Grub 1 et était conforme aux spécifications multiboot 1. Dorénavant il est chargé par Grub 2 et est conforme aux [spécifications multiboot 2](https://www.gnu.org/software/grub/manual/multiboot2/multiboot.html#kernel_002ec){:target="_blank"}.
* multiboot.asm est l'équivalent de multiboot.S de SOS. Comme dans le code initial, on y retrouve une pile de 16 kB, on précise l'étiquette qui marque le début du code (`start`) et on déclare une fonction externe (`sos_main`) dont aura besoin l'éditeur de lien plus tard. Pour le reste, c'est du code à la syntaxe Intel qui sera compilé par NASM. Dans la section `.text` (là où on met du code, pas des données), comme avant, on initialise le pointeur de pile, on remet les flags à 0 et avant d'appeler la fonction C `sos_main`, on met sur la pile 2 paramètres importants qui nous ont été passés par Grub 2.
* Récapitulons. J'allume le PC. Grub 2 monte en mémoire et démarre. Il en profite pour initialiser tout un tas de trucs (c'est quasiment un OS avant l'OS). Quand il a terminé, le PC est en mode 32 bits protégé et Grub met de côté 2 paramètres via les registres `ebx` et `eax` avant de passer la main à `sos2`. Dans la fonction `sos_main` qui est écrite en C on récupèrera ces 2 paramètres. Cela nous permettra de vérifier qu'on a bien été invoqué par Grub 2 et on pourra vérifier tout un tas d'autres paramètres liés à la configuration du PC (taille mémoire par exemple).
* multiboot_header.asm c'est l'équivalent des lignes 24 à 42 du fichier multiboot.S de SOS. Il s'agit d'un entête qui possède un format bien précis et qui devra être placé dans les 32 premiers kB de l'image de SOS2 (voir les specs de multiboot 2).
* Pour sa part, multiboot.h n'a pas d'équivalent dans ce répertoire. On n'en a pas besoin ici.


<!-- ###################################################################### -->
### Adaptation de ``main.c``
{: .no_toc }

On n'a que 2 choses à faire :

1. Mettre dans le sous-répertoire `sos` une copie du fichier `multiboot2.h`
1. Inclure `multiboot2.h` dans le fichier `main.c` et ne plus tenir compte de l'ancien fichier /bootstrap/multiboot.h (qu'on a déjà renommé en .bak de toute façon)

Pour l'étape 1 je me suis déjà fait avoir en téléchargeant de mauvaises versions. Finalement, le plus sûr mais aussi le plus pénible, c'est d'aller sur [la page des spécifications de Grub 2](https://www.gnu.org/software/grub/manual/multiboot2/multiboot.html#multiboot2_002eh){:target="_blank"}, de sélectionner puis de copier (**CTRL + C**) le texte de multiboot2.h. C'est un peu la loose mais je n'ai pas trouvé mieux ni plus sûr jusqu'à maintenant.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-14.webp"
    alt="Page des spécifications de Grub 2 avec le code source de multiboot2.h sélectionné pour être copié"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le plus sûr pour récupérer multiboot2.h : le copier depuis la spécification</figcaption>
</figure>


Ensuite dans le répertoire `sos`, il faut créer un nouveau fichier `multiboot2.h` et y copier tout le texte en question. Quand je colle le texte, je colle 417 lignes. Quand je sauve `multiboot2.h`, la mise en forme du code fait que je me retrouve avec 381 lignes.

Comme c'est un point qui m'a fait perdre pas mal de temps je laisse ici une copie du `multiboot2.h` que j'utilise.

```c
/*   multiboot2.h - Multiboot 2 header file. */
/*   Copyright (C) 1999,2003,2007,2008,2009,2010  Free Software Foundation, Inc.
 *
 *  Permission is hereby granted, free of charge, to any person obtaining a copy
 *  of this software and associated documentation files (the "Software"), to
 *  deal in the Software without restriction, including without limitation the
 *  rights to use, copy, modify, merge, publish, distribute, sublicense, and/or
 *  sell copies of the Software, and to permit persons to whom the Software is
 *  furnished to do so, subject to the following conditions:
 *
 *  The above copyright notice and this permission notice shall be included in
 *  all copies or substantial portions of the Software.
 *
 *  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 *  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 *  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL ANY
 *  DEVELOPER OR DISTRIBUTOR BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
 *  WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR
 *  IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
 */

#ifndef MULTIBOOT_HEADER
#define MULTIBOOT_HEADER 1

/*  How many bytes from the start of the file we search for the header. */
#define MULTIBOOT_SEARCH                        32768
#define MULTIBOOT_HEADER_ALIGN                  8

/*  The magic field should contain this. */
#define MULTIBOOT2_HEADER_MAGIC                 0xe85250d6

/*  This should be in %eax. */
#define MULTIBOOT2_BOOTLOADER_MAGIC             0x36d76289

/*  Alignment of multiboot modules. */
#define MULTIBOOT_MOD_ALIGN                     0x00001000

/*  Alignment of the multiboot info structure. */
#define MULTIBOOT_INFO_ALIGN                    0x00000008

/*  Flags set in the ’flags’ member of the multiboot header. */

#define MULTIBOOT_TAG_ALIGN                  8
#define MULTIBOOT_TAG_TYPE_END               0
#define MULTIBOOT_TAG_TYPE_CMDLINE           1
#define MULTIBOOT_TAG_TYPE_BOOT_LOADER_NAME  2
#define MULTIBOOT_TAG_TYPE_MODULE            3
#define MULTIBOOT_TAG_TYPE_BASIC_MEMINFO     4
#define MULTIBOOT_TAG_TYPE_BOOTDEV           5
#define MULTIBOOT_TAG_TYPE_MMAP              6
#define MULTIBOOT_TAG_TYPE_VBE               7
#define MULTIBOOT_TAG_TYPE_FRAMEBUFFER       8
#define MULTIBOOT_TAG_TYPE_ELF_SECTIONS      9
#define MULTIBOOT_TAG_TYPE_APM               10
#define MULTIBOOT_TAG_TYPE_EFI32             11
#define MULTIBOOT_TAG_TYPE_EFI64             12
#define MULTIBOOT_TAG_TYPE_SMBIOS            13
#define MULTIBOOT_TAG_TYPE_ACPI_OLD          14
#define MULTIBOOT_TAG_TYPE_ACPI_NEW          15
#define MULTIBOOT_TAG_TYPE_NETWORK           16
#define MULTIBOOT_TAG_TYPE_EFI_MMAP          17
#define MULTIBOOT_TAG_TYPE_EFI_BS            18
#define MULTIBOOT_TAG_TYPE_EFI32_IH          19
#define MULTIBOOT_TAG_TYPE_EFI64_IH          20
#define MULTIBOOT_TAG_TYPE_LOAD_BASE_ADDR    21

#define MULTIBOOT_HEADER_TAG_END  0
#define MULTIBOOT_HEADER_TAG_INFORMATION_REQUEST  1
#define MULTIBOOT_HEADER_TAG_ADDRESS  2
#define MULTIBOOT_HEADER_TAG_ENTRY_ADDRESS  3
#define MULTIBOOT_HEADER_TAG_CONSOLE_FLAGS  4
#define MULTIBOOT_HEADER_TAG_FRAMEBUFFER  5
#define MULTIBOOT_HEADER_TAG_MODULE_ALIGN  6
#define MULTIBOOT_HEADER_TAG_EFI_BS        7
#define MULTIBOOT_HEADER_TAG_ENTRY_ADDRESS_EFI32  8
#define MULTIBOOT_HEADER_TAG_ENTRY_ADDRESS_EFI64  9
#define MULTIBOOT_HEADER_TAG_RELOCATABLE  10

#define MULTIBOOT_ARCHITECTURE_I386  0
#define MULTIBOOT_ARCHITECTURE_MIPS32  4
#define MULTIBOOT_HEADER_TAG_OPTIONAL 1

#define MULTIBOOT_LOAD_PREFERENCE_NONE 0
#define MULTIBOOT_LOAD_PREFERENCE_LOW 1
#define MULTIBOOT_LOAD_PREFERENCE_HIGH 2

#define MULTIBOOT_CONSOLE_FLAGS_CONSOLE_REQUIRED 1
#define MULTIBOOT_CONSOLE_FLAGS_EGA_TEXT_SUPPORTED 2

#ifndef ASM_FILE

typedef unsigned char           multiboot_uint8_t;
typedef unsigned short          multiboot_uint16_t;
typedef unsigned int            multiboot_uint32_t;
typedef unsigned long long      multiboot_uint64_t;

struct multiboot_header
{
  /*  Must be MULTIBOOT_MAGIC - see above. */
  multiboot_uint32_t magic;

  /*  ISA */
  multiboot_uint32_t architecture;

  /*  Total header length. */
  multiboot_uint32_t header_length;

  /*  The above fields plus this one must equal 0 mod 2^32. */
  multiboot_uint32_t checksum;
};

struct multiboot_header_tag
{
  multiboot_uint16_t type;
  multiboot_uint16_t flags;
  multiboot_uint32_t size;
};

struct multiboot_header_tag_information_request
{
  multiboot_uint16_t type;
  multiboot_uint16_t flags;
  multiboot_uint32_t size;
  multiboot_uint32_t requests[0];
};

struct multiboot_header_tag_address
{
  multiboot_uint16_t type;
  multiboot_uint16_t flags;
  multiboot_uint32_t size;
  multiboot_uint32_t header_addr;
  multiboot_uint32_t load_addr;
  multiboot_uint32_t load_end_addr;
  multiboot_uint32_t bss_end_addr;
};

struct multiboot_header_tag_entry_address
{
  multiboot_uint16_t type;
  multiboot_uint16_t flags;
  multiboot_uint32_t size;
  multiboot_uint32_t entry_addr;
};

struct multiboot_header_tag_console_flags
{
  multiboot_uint16_t type;
  multiboot_uint16_t flags;
  multiboot_uint32_t size;
  multiboot_uint32_t console_flags;
};

struct multiboot_header_tag_framebuffer
{
  multiboot_uint16_t type;
  multiboot_uint16_t flags;
  multiboot_uint32_t size;
  multiboot_uint32_t width;
  multiboot_uint32_t height;
  multiboot_uint32_t depth;
};

struct multiboot_header_tag_module_align
{
  multiboot_uint16_t type;
  multiboot_uint16_t flags;
  multiboot_uint32_t size;
};

struct multiboot_header_tag_relocatable
{
  multiboot_uint16_t type;
  multiboot_uint16_t flags;
  multiboot_uint32_t size;
  multiboot_uint32_t min_addr;
  multiboot_uint32_t max_addr;
  multiboot_uint32_t align;
  multiboot_uint32_t preference;
};

struct multiboot_color
{
  multiboot_uint8_t red;
  multiboot_uint8_t green;
  multiboot_uint8_t blue;
};

struct multiboot_mmap_entry
{
  multiboot_uint64_t addr;
  multiboot_uint64_t len;
#define MULTIBOOT_MEMORY_AVAILABLE              1
#define MULTIBOOT_MEMORY_RESERVED               2
#define MULTIBOOT_MEMORY_ACPI_RECLAIMABLE       3
#define MULTIBOOT_MEMORY_NVS                    4
#define MULTIBOOT_MEMORY_BADRAM                 5
  multiboot_uint32_t type;
  multiboot_uint32_t zero;
};
typedef struct multiboot_mmap_entry multiboot_memory_map_t;

struct multiboot_tag
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
};

struct multiboot_tag_string
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  char string[0];
};

struct multiboot_tag_module
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint32_t mod_start;
  multiboot_uint32_t mod_end;
  char cmdline[0];
};

struct multiboot_tag_basic_meminfo
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint32_t mem_lower;
  multiboot_uint32_t mem_upper;
};

struct multiboot_tag_bootdev
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint32_t biosdev;
  multiboot_uint32_t slice;
  multiboot_uint32_t part;
};

struct multiboot_tag_mmap
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint32_t entry_size;
  multiboot_uint32_t entry_version;
  struct multiboot_mmap_entry entries[0];
};

struct multiboot_vbe_info_block
{
  multiboot_uint8_t external_specification[512];
};

struct multiboot_vbe_mode_info_block
{
  multiboot_uint8_t external_specification[256];
};

struct multiboot_tag_vbe
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;

  multiboot_uint16_t vbe_mode;
  multiboot_uint16_t vbe_interface_seg;
  multiboot_uint16_t vbe_interface_off;
  multiboot_uint16_t vbe_interface_len;

  struct multiboot_vbe_info_block vbe_control_info;
  struct multiboot_vbe_mode_info_block vbe_mode_info;
};

struct multiboot_tag_framebuffer_common
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;

  multiboot_uint64_t framebuffer_addr;
  multiboot_uint32_t framebuffer_pitch;
  multiboot_uint32_t framebuffer_width;
  multiboot_uint32_t framebuffer_height;
  multiboot_uint8_t framebuffer_bpp;
#define MULTIBOOT_FRAMEBUFFER_TYPE_INDEXED 0
#define MULTIBOOT_FRAMEBUFFER_TYPE_RGB     1
#define MULTIBOOT_FRAMEBUFFER_TYPE_EGA_TEXT     2
  multiboot_uint8_t framebuffer_type;
  multiboot_uint16_t reserved;
};

struct multiboot_tag_framebuffer
{
  struct multiboot_tag_framebuffer_common common;

  union
  {
    struct
    {
      multiboot_uint16_t framebuffer_palette_num_colors;
      struct multiboot_color framebuffer_palette[0];
    };
    struct
    {
      multiboot_uint8_t framebuffer_red_field_position;
      multiboot_uint8_t framebuffer_red_mask_size;
      multiboot_uint8_t framebuffer_green_field_position;
      multiboot_uint8_t framebuffer_green_mask_size;
      multiboot_uint8_t framebuffer_blue_field_position;
      multiboot_uint8_t framebuffer_blue_mask_size;
    };
  };
};

struct multiboot_tag_elf_sections
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint32_t num;
  multiboot_uint32_t entsize;
  multiboot_uint32_t shndx;
  char sections[0];
};

struct multiboot_tag_apm
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint16_t version;
  multiboot_uint16_t cseg;
  multiboot_uint32_t offset;
  multiboot_uint16_t cseg_16;
  multiboot_uint16_t dseg;
  multiboot_uint16_t flags;
  multiboot_uint16_t cseg_len;
  multiboot_uint16_t cseg_16_len;
  multiboot_uint16_t dseg_len;
};

struct multiboot_tag_efi32
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint32_t pointer;
};

struct multiboot_tag_efi64
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint64_t pointer;
};

struct multiboot_tag_smbios
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint8_t major;
  multiboot_uint8_t minor;
  multiboot_uint8_t reserved[6];
  multiboot_uint8_t tables[0];
};

struct multiboot_tag_old_acpi
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint8_t rsdp[0];
};

struct multiboot_tag_new_acpi
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint8_t rsdp[0];
};

struct multiboot_tag_network
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint8_t dhcpack[0];
};

struct multiboot_tag_efi_mmap
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint32_t descr_size;
  multiboot_uint32_t descr_vers;
  multiboot_uint8_t efi_mmap[0];
};

struct multiboot_tag_efi32_ih
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint32_t pointer;
};

struct multiboot_tag_efi64_ih
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint64_t pointer;
};

struct multiboot_tag_load_base_addr
{
  multiboot_uint32_t type;
  multiboot_uint32_t size;
  multiboot_uint32_t load_base_addr;
};

#endif /*  ! ASM_FILE */

#endif /*  ! MULTIBOOT_HEADER */
```

Pour la seconde étape, il suffit d'ouvrir `main.c` et d'apporter les modifications ci-dessous :

```c
//#include <bootstrap/multiboot.h>
#include <sos/multiboot2.h>
```

Ceci dit, on devra revenir pour modifier le fichier `main.c`. En effet, ce dernier "cause" multiboot 1 alors que nous, on est dorénavant compatibles multiboot 2. Pas grave, on y reviendra en temps utile.


<!-- ###################################################################### -->
### Création d'un fichier ``grub.cfg``
{: .no_toc }

Il suffit de copier le code ci-dessous dans un fichier `grub.cfg` à déposer dans `target\iso\boot\grub\grub.cfg`

```text
set timeout=5
set default=0

menuentry "sos2" {
	multiboot2 /boot/sos2.bin
	boot
}
```
**Séquence explications :**

C'est assez classique, c'est le fichier qui explique à Grub 2 comment il doit se comporter et présenter les choses à l'écran. Par exemple, on lui dit de présenter son menu 5 secondes. On précise aussi que si rien n'est sélectionné il doit choisir l'option 0 (l'unique option du fichier en fait). Enfin on décrit l'entrée du menu. Elle s'appellera `sos2`, elle est conforme multiboot 2 et rattachée au fichier `/boot/sos2.bin`. C'est ce que l'on va retrouver un peu plus loin. Patience petit padawan...


<!-- ###################################################################### -->
### Création d'un fichier ``sos2.ld``
{: .no_toc }

Copie le code ci-dessous et mets-le dans un fichier `target\sos2.ld`. Je ne suis pas intimement persuadé que ce soit le meilleur endroit mais bon ce fichier n'est pas un morceau du kernel, c'est pas un driver ni un constituant du bootstrap. Comme en plus je souhaite limiter au maximum le nombre de fichiers à la racine du projet... Si besoin on pourra toujours le déplacer plus tard.

```text
ENTRY(start)

SECTIONS {
    . = 1M;

    .boot :
    {
        /* ensure that the multiboot header is at the beginning */
        *(.multiboot_header)
    }

    .text :
    {
        *(.text)
    }
}
```

**Séquence explications :**

Commence par relire l'annexe A.2 de l'article original. En tout cas, le fichier ci-dessus c'est l'équivalent du fichier `download\sos-code-article1\support\sos.lds` du projet SOS. Mouai... Et ? En fait on l'a dit un peu plus haut, il faut que le contenu de `multiboot_header.asm` soit dans les premiers 32 kB de l'image. Le fichier `sos2.ld` va expliquer à l'éditeur de liens (linker, LD pour les intimes) comment il doit organiser les choses.

En gros on lui dit quelque chose du style :

* De tous les symboles (start, sos-main...) que tu vas rencontrer, le point d'entrée, le début du début c'est le code qui se trouve au niveau de l'étiquette `start`.
* Ensuite, on te demande de charger le noyau à 1MB en mémoire
* En ce qui concerne la section `.boot` te prends pas la tête. Copie colle la section `.multiboot_header`. Il faut remarquer ici qu'on ne parle pas au linker en termes de fichiers, on lui parle en termes de section de code.
* Enfin on lui indique qu'en ce qui concerne la section `.text` (celle qui contient le code), il doit regrouper toutes les sections `.text` qu'il va rencontrer.

Le plus important bien sûr ce sont les instructions qui concernent la section `.boot`.

Voilà pour finir ce à quoi ressemble la partie `target` de l'arborescence de fichiers :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-15.webp"
    alt="Arborescence du dossier target avec iso/boot/grub/grub.cfg et le script de liens sos2.ld"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le script de Grub et celui du linker rangés dans target</figcaption>
</figure>


<!-- ###################################################################### -->
### Création d'un fichier Makefile
{: .no_toc }

Malheureusement on ne peut pas réutiliser tel quel le Makefile original qui se trouve dans `download\sos-code-article1\Makefile`. Il est très bien, il n'y a pas de soucis, mais :

* Le compilateur et le linker sont des outils qui par défaut génèrent dorénavant du code 64 bits
* L'assembleur n'est plus GAS mais NASM
* On n'utilise pas les mtools
* On utilise grub-mkrescue
* On souhaite regrouper tous les fichiers compilés dans un répertoire `build`
* On souhaite générer une image sos2.iso dans un répertoire `dist`
* ...

Oui on pourrait repartir du `Makefile` original et faire toutes les modifications ligne à ligne mais finalement je te propose de copier les lignes ci-dessous et de les coller dans un fichier `Makefile` qui doit se trouver à la racine du projet, à côté du fichier `.gitignore`.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-16.webp"
    alt="Explorateur VSCode du projet SOS2 avec le nouveau fichier Makefile à la racine"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le Makefile se place à la racine du projet</figcaption>
</figure>


```makefile
CC      = gcc
CFLAGS  = -Wall -nostdlib -nostdinc -ffreestanding -m32
LDFLAGS = --warn-common -melf_i386
PWD     := $(shell pwd)

ASM_SOURCE_FILES := $(shell find bootstrap -name *.asm)
ASM_OBJECT_FILES := $(patsubst bootstrap/%.asm, build/%.o, $(ASM_SOURCE_FILES))

SOS_C_SOURCE_FILES := $(shell find sos -name *.c)
SOS_C_OBJECT_FILES := $(patsubst sos/%.c, build/%.o, $(SOS_C_SOURCE_FILES))

DRIVERS_C_SOURCE_FILES := $(shell find drivers -name *.c)
DRIVERS_C_OBJECT_FILES := $(patsubst drivers/%.c, build/%.o, $(DRIVERS_C_SOURCE_FILES))

OBJECT_FILES := $(DRIVERS_C_OBJECT_FILES) $(SOS_C_OBJECT_FILES) ${ASM_OBJECT_FILES}
#$(info $$OBJECT_FILES : ${OBJECT_FILES})

SOS_BIN = target/iso/boot/sos2.bin
SOS_MULTIBOOT_ISO = dist/sos2.iso

sos2 : $(SOS_MULTIBOOT_ISO)

$(SOS_MULTIBOOT_ISO): $(SOS_BIN)
	grub-mkrescue -d /usr/lib/grub/i386-pc -o dist/sos2.iso target/iso

$(SOS_BIN) : $(OBJECT_FILES)
	mkdir -p dist
	$(LD) $(LDFLAGS) -T ./target/sos2.ld -o $(SOS_BIN) $^

$(ASM_OBJECT_FILES): build/%.o : bootstrap/%.asm
	mkdir -p $(dir $@) && \
	nasm -f elf32 $(patsubst build/%.o, bootstrap/%.asm, $@) -o $@

$(DRIVERS_C_OBJECT_FILES): build/%.o : drivers/%.c
	mkdir -p $(dir $@) && \
	$(CC) -I$(PWD) -c $(CFLAGS)  $(patsubst  build/%.o, drivers/%.c, $@) -o $@

$(SOS_C_OBJECT_FILES): build/%.o : sos/%.c
	mkdir -p $(dir $@) && \
	$(CC) -I$(PWD) -c $(CFLAGS)  $(patsubst  build/%.o, sos/%.c, $@) -o $@

.PHONY: clean
clean:
	$(RM) -rf dist
	$(RM) $(SOS_BIN)
	$(RM) build/*.o build/*~
```

**Séquence explications :**

Un fichier `makefile` c'est la recette qu'il faut suivre si on veut réussir son plat. Oublie les lignes qui sont après `.PHONY` et oublie aussi les premières lignes. Va directement à la ligne qui dit :

```makefile
sos2 : $(SOS_MULTIBOOT_ISO)
```

* Ça, ça veut dire que pour réussir le plat `sos2` il faut qu'on ait réussi préalablement `SOS_MULTIBOOT_ISO`
* Ok, mais pour réussir `SOS_MULTIBOOT_ISO` il faut faire quoi ? À la ligne juste en dessous on explique qu'il faut que `SOS_BIN` soit réussi et passer avec succès la commande `grub-mkrescue -d /usr/lib/grub/i386-pc -o dist/sos2.iso target/iso`
* OK, mais pour réussir `SOS_BIN` il faut faire quoi ? Je pense que tu commences à voir le pattern. Il faut réussir `OBJECT_FILES` et passer avec succès les 2 lignes de commandes (`mkdir` et `$(LD)...`)
* Je te laisse lire les autres règles de la recette. À un moment, au niveau le plus bas, le makefile explique comment compiler un fichier .c pour en faire un fichier .o et le mettre dans le répertoire `/build`. En remplaçant les variables de type `$(CC)` par leurs valeurs on retrouve les lignes de commandes qui s'affichent dans le terminal.

Cela dit, si on reprend la troisième ligne de la liste précédente, on peut se demander ce qu'est `OBJECT_FILES`, ou plus précisément ce qu'est la variable `$(OBJECT_FILES)`. Si on remonte un peu dans le fichier on voit une ligne du style :

```makefile
OBJECT_FILES := $(DRIVERS_C_OBJECT_FILES) $(SOS_C_OBJECT_FILES) ${ASM_OBJECT_FILES}
```

Autrement dit, `$(OBJECT_FILES)` c'est l'agglomération de 3 variables qui sont elles-mêmes définies encore un peu au-dessus et, en gros, `$(OBJECT_FILES)` c'est la liste de tous les fichiers compilés (.o).

Ok, ok mais justement est-ce qu'on peut revenir sur les lignes du type :

```makefile
ASM_SOURCE_FILES := $(shell find bootstrap -name *.asm)
ASM_OBJECT_FILES := $(patsubst bootstrap/%.asm, build/%.o, $(ASM_SOURCE_FILES))
```

1. La première ligne alimente la variable `ASM_SOURCE_FILES` avec la liste des fichiers de type `blablabla.asm` qui sont dans le répertoire `bootstrap`
1. La seconde est un peu plus subtile car elle met en œuvre la commande `patsubst` qui prend 3 arguments : `pattern`, `replacement` et `text`. En gros elle prend le 3e argument (`text`), elle y cherche des morceaux qui ressemblent au premier (`pattern`) et le cas échéant elle remplace alors le `pattern` par `replacement`. Dans ce cadre, le `%` joue le rôle de joker et prend la place d'une suite de un ou plusieurs caractères. En bref, la liste "`bootstrap/zoubida.asm bootstrap/marcel.asm`" est remplacée par "`build/zoubida.o build/marcel.o`"

Pour finir on a une autre recette (`clean`) qui n'a pas de dépendance mais qui est une suite de commandes à dérouler.

Avec tout ça normalement tu dois pouvoir comprendre comment le `makefile` est organisé. On voit aussi que si demain on a d'autres répertoires, d'autres fichiers à construire etc. nous n'aurons qu'à modifier le contenu du makefile.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

Tout est en place : l'image Docker, le bootstrap, `grub.cfg`, `sos2.ld` et le `Makefile`. Reste à lancer le premier `make`... et à réparer ce qui va casser. Dans la [partie 02]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0_02.md%}), SOS2 boote enfin sous QEMU et affiche la mémoire de la machine.




----

| Partie précédente | Partie suivante |
|:---|---:|
| [← Partie 00 : Contexte et installation]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0.md%}) | [Partie 02 : Premier boot et mémoire →]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0_02.md%}) |
