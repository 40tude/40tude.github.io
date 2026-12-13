---
published: true
author: 40tude
lang: fr
layout: default
title: "SOS2 Episode 0 - 02"
description: "SOS2, épisode 0, partie 02 : premier make, boot sous QEMU, infos mémoire via multiboot 2, puis exploration des sections ELF du noyau avec readelf."
image: docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/assets/image-26.webp
twitter:
  card: summary_large_image
parent: "Simple OS"
nav_order: 2.2
#math: mathjax
date:               2025-02-12 00:24:00
last_modified_date: 2026-12-13 19:17:47
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


## Épisode 0, partie 02
{: .no_toc .fs-5 }


{: .note }
> Cet épisode 0 de la série SOS2 est découpé en **3 parties**. On y fait redémarrer, avec des outils d'aujourd'hui, le code du premier article de la série SOS publiée en 2004 dans GNU Linux Magazine France.
>
> * [Partie 00]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0.md%}) : le contexte, l'objectif, l'installation des outils et la création des répertoires du projet.
> * [Partie 01]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0_01.md%}) : l'environnement de compilation sous Docker, le passage à Grub 2 et multiboot 2, le script du linker et le Makefile.
> * [Partie 02]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0_02.md%}) **(tu es ici)** : la création de l'image ISO, le premier boot sous QEMU, l'affichage des informations mémoire et l'exploration des sections du binaire.
>
> La série continue ensuite avec l'[Episode 1]({%link docs/02_simple_os/001_sos_2_le_retour_20_ans_apres_episode_1/sos_2_le_retour_20_ans_apres_episode_1.md%}).


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-26.webp"
    alt="Fenêtre QEMU lancée avec 512 Mo : SOS2 affiche le magic number, le chargeur GRUB 2.06-13+deb12u1, mem_lower 639 KB et mem_upper 523136 KB"
    style="max-width: 100%; height: auto;"
/>
<figcaption>SOS2 affiche aussi le nom du chargeur de démarrage</figcaption>
</figure>


Dans la [partie précédente]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0_01.md%}), on a construit l'image Docker `sos2-buildenv`, réécrit le bootstrap en NASM pour Grub 2 et multiboot 2, et préparé `grub.cfg`, `sos2.ld` et le `Makefile`. On lance maintenant le premier `make` et, après quelques corrections, SOS2 va booter sous QEMU.







<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 4 - Création de l'image

Je vais te calmer tout de suite... Ça va partir en vrille direct mais c'est normal car on l'a dit un peu plus haut, le `main.c` du noyau "parle" multiboot 1 alors qu'on est passé en multiboot 2. Les structures de données ne sont plus les mêmes etc.

On lance le container avec l'une des 2 lignes ci-dessous selon qu'on est sous WIN11 ou Linux :

* `docker run --rm -it -v $pwd/:/root/env sos2-buildenv`
* `docker run --rm -it -v $(pwd):/root/env sos2-buildenv`

Et on lance la construction du projet : `make sos2`

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-17.webp"
    alt="Terminal du container : make sos2 compile drivers/bochs.c et affiche un warning misleading-indentation sur la macro BOCHS_PRTHEX"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Premier make : un warning dans bochs.c</figcaption>
</figure>


Pour le premier warning à la ligne 52 de `bochs.c` je te propose de faire un **CTRL + click** sur `drivers/bochs.c` dans le terminal puis de mettre la macro sur une même ligne. On passe donc de :

```c
#define BOCHS_PRTHEX(q) \
  ({ unsigned char r; if ((q) >= 10) r='a'+(q)-10; \
     else r='0'+(q); sos_bochs_putchar(r); })
```

À :

```c
#define BOCHS_PRTHEX(q) \
  ({ unsigned char r; if ((q) >= 10) r='a'+(q)-10; else r='0'+(q); sos_bochs_putchar(r); })
```

Quand c'est fait on relance un `make`. Pour le coup il y a moins d'erreurs et c'est `main.c` qui pose problème. Si on lit les messages d'erreur (il faut lire les messages d'erreurs...) a priori le compilateur ne connait pas `multiboot_info_t`.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-18.webp"
    alt="Sortie de make sos2 : erreurs dans sos/main.c, type multiboot_info_t inconnu aux lignes 35 et 36"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>main.c parle encore multiboot 1 : le compilateur ne connaît pas multiboot_info_t</figcaption>
</figure>


Allez, **CTRL + click** sur `sos/main.c:35:3`, on va aller voir ce qui se passe. Voilà ce que je vois :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-19.webp"
    alt="Code de main.c dans VSCode où multiboot_info_t et MULTIBOOT_BOOTLOADER_MAGIC sont soulignés en rouge comme inconnus"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les symboles multiboot 1 inconnus, vus depuis l'éditeur</figcaption>
</figure>


On voit qu'il y a aussi un problème avec `MULTIBOOT_BOOTLOADER_MAGIC` qu'il ne connait pas. Je propose de commenter (**CTRL + /**) **toute et rien que** la fonction `sos_main(...)` existante et de copier le code ci-dessous à sa suite :

```c
void sos_main(unsigned long magic, unsigned long addr) {
  sos_bochs_setup();
  sos_x86_videomem_setup();
  sos_x86_videomem_cls(SOS_X86_VIDEO_BG_BLUE);

  if (magic == MULTIBOOT2_BOOTLOADER_MAGIC) {
    sos_x86_videomem_printf(0, 0,
                            SOS_X86_VIDEO_FG_YELLOW | SOS_X86_VIDEO_BG_BLUE,
                            "Valid magic number   : 0x%x", (unsigned)magic);

  } else {
    sos_x86_videomem_printf(0, 0,
                            SOS_X86_VIDEO_FG_YELLOW | SOS_X86_VIDEO_BG_BLUE,
                            "Invalid magic number : 0x%x", (unsigned)magic);
  }

  sos_bochs_putstring("Message in a bochs");

  for (;;)
    continue;

  return;
}
```

En fait il y a très peu de modifications. Cela dit, du point de vue de la rédaction de ce billet c'est plus simple pour moi de montrer le code modifié plutôt que d'expliquer les changements à appliquer :

* Au lieu de comparer `magic` à `MULTIBOOT_BOOTLOADER_MAGIC` on le compare dorénavant à `MULTIBOOT2_BOOTLOADER_MAGIC` qui est défini dans le fichier `sos/multiboot2.h`
* On n'utilise plus les structures de type `multiboot_info_t` et pour l'instant, on n'affiche pas d'information sur la mémoire.
* Si on reçoit en paramètre la bonne valeur de `magic` on confirme à l'écran que SOS2 a été chargé par Grub 2.

On relance un `make` dans le terminal. "Nom de Zeus, Marty ça sent bon... Y a plus d'erreur !"

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-20.webp"
    alt="Sortie de make sos2 sans erreur : édition de liens de sos2.bin puis création de dist/sos2.iso par grub-mkrescue et xorriso"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Plus d'erreur : sos2.bin est lié et l'image ISO est créée</figcaption>
</figure>


En plus, dans un nouveau répertoire `dist` on retrouve une image `sos2.iso`

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-22.webp"
    alt="Explorateur VSCode : le nouveau dossier dist contient l'image sos2.iso"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'image sos2.iso apparaît dans le répertoire dist</figcaption>
</figure>


On ne quitte pas le terminal docker. On en ouvre un nouveau dans lequel on tape :

```powershell
qemu-system-i386 -cdrom ./dist/sos2.iso
```

Le menu Grub 2 apparaît à l'écran de la machine virtuelle et sos2 est bien l'option par défaut.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-23.webp"
    alt="Fenêtre QEMU affichant le menu GNU GRUB 2.06 avec sos2 comme seule entrée, sélectionnée par défaut"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le menu de Grub 2 propose sos2 par défaut</figcaption>
</figure>


Si on ne fait rien pendant 5 secondes, la machine virtuelle boote sur sos2 et on obtient un message à l'écran. A priori `main.c` a reçu la bonne valeur dans le paramètre `magic`. Le graaal !

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-21.webp"
    alt="Fenêtre QEMU : écran bleu de SOS2 qui affiche Valid magic number : 0x36d76289"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>SOS2 a bien été chargé par Grub 2 : le magic number est valide</figcaption>
</figure>


Avant de faire le ménage dans les fichiers générés, je te propose d'utiliser ton gestionnaire de fichiers favori et d'aller te promener dans `dist/sos2.iso`. Par exemple, voilà ce que je vois :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-27.webp"
    alt="Explorateur Windows dans le dossier boot de l'image ISO montée, avec le dossier grub et le fichier sos2.bin de 9 Ko"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>À l'intérieur de l'image ISO : le noyau sos2.bin et les fichiers de Grub</figcaption>
</figure>


On comprend bien que l'image iso c'est la concaténation de `sos2.bin`, de `grub.cfg` et de tout un ensemble de fichiers qui sont apportés par Grub 2. Il faut prendre le temps d'aller visiter le sous-répertoire `grub` ci-dessus. Il y a de tout : polices, locales, des tonnes de fichiers .mod etc.

On ferme la machine virtuelle, on retourne dans le terminal du container qui s'appelle docker et on lance la commande suivante :

```bash
root@74879c3dbefe:~/env# make clean
```

Normalement le projet est nettoyé.

* Le répertoire `dist` et son image iso ont disparu.
* Il n'y a plus de fichiers compilés dans le répertoire `build`
* Le fichier `sos2.bin` a disparu lui aussi.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 5 - Afficher les informations mémoire

Pour être tout à fait raccord avec l'épisode 1, il faut que SOS2 affiche les informations concernant la mémoire de la machine dans laquelle il s'exécute.

Je te propose de commenter la précédente fonction `sos_main(...)` et de rajouter le code ci-dessous à sa suite :

```c
void sos_main(unsigned long magic, unsigned long addr) {
  sos_bochs_setup();
  sos_x86_videomem_setup();
  sos_x86_videomem_cls(SOS_X86_VIDEO_BG_BLUE);

  int line = 0;
  line++;
  if (magic == MULTIBOOT2_BOOTLOADER_MAGIC) {
    sos_x86_videomem_printf(line, 0,
                            SOS_X86_VIDEO_FG_YELLOW | SOS_X86_VIDEO_BG_BLUE,
                            "Valid magic number   : 0x%x", (unsigned)magic);

  } else {
    sos_x86_videomem_printf(line, 0,
                            SOS_X86_VIDEO_FG_YELLOW | SOS_X86_VIDEO_BG_BLUE,
                            "Invalid magic number : 0x%x", (unsigned)magic);
  }

  struct multiboot_tag *tag;
  for (tag = (struct multiboot_tag *)(addr + 8);
       tag->type != MULTIBOOT_TAG_TYPE_END;
       tag = (struct multiboot_tag *)((multiboot_uint8_t *)tag +
                                      ((tag->size + 7) & ~7))) {

    switch (tag->type) {
    case MULTIBOOT_TAG_TYPE_BASIC_MEMINFO:
      line++;
      sos_x86_videomem_printf(
          line, 0, SOS_X86_VIDEO_FG_YELLOW | SOS_X86_VIDEO_BG_BLUE,
          "mem_lower            : %d KB",
          ((struct multiboot_tag_basic_meminfo *)tag)->mem_lower);

      line++;
      sos_x86_videomem_printf(
          line, 0, SOS_X86_VIDEO_FG_YELLOW | SOS_X86_VIDEO_BG_BLUE,
          "mem_upper            : %d KB",
          ((struct multiboot_tag_basic_meminfo *)tag)->mem_upper);
      break;
    }
  }

  sos_bochs_putstring("Message in a bochs");

  for (;;)
    continue;

  return;
}

```

Ce code utilise une partie de ce qui est expliqué sur la page des [spécifications de multiboot 2](https://www.gnu.org/software/grub/manual/multiboot2/multiboot.html){:target="_blank"}. Cette dernière a l'air austère mais franchement, elle se lit bien.

Oui, je sais, dans le code il y a une boucle `for` avec un `switch` qui ne comporte qu'un seul `case`. Pas la peine de râler ni de lever les yeux au ciel. On va se servir du `case` dans 2 minutes...

Quand le fichier `main.c` est sauvegardé

1. On relance un `make` dans le terminal du container
1. On relance un `qemu-system-i386 -cdrom .\dist\sos2.iso` dans le terminal powershell

Voilà ce que j'obtiens :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-24.webp"
    alt="Fenêtre QEMU : SOS2 affiche le magic number valide, mem_lower 639 KB et mem_upper 129920 KB avec la mémoire par défaut"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>SOS2 affiche les informations mémoire transmises par Grub 2</figcaption>
</figure>


Si maintenant je relance un boot avec la ligne ci-dessous

```powershell
qemu-system-i386 -m 512M -cdrom .\dist\sos2.iso
```

Voilà ce que je vois :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-25.webp"
    alt="Fenêtre QEMU : SOS2 affiche le magic number valide, mem_lower 639 KB et mem_upper 523136 KB"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Avec 512 Mo de RAM, mem_upper suit</figcaption>
</figure>


La machine virtuelle a dorénavant 512 MB de RAM et cette information est passée à SOS2 par l'intermédiaire de la multiboot info data structure (`multiboot_tag` dans le code de `main.c`)

**Séquence explications :**

Comme on peut le voir dans les [specs multiboot 2](https://www.gnu.org/software/grub/manual/multiboot2/multiboot.html){:target="_blank"}, la multiboot info data structure peut être parcourue comme une liste chainée dont chaque maillon possède un tag, une taille et des informations spécifiques au tag en question.

Du coup dans la boucle `for`, en fonction de la nature du tag, on exécute tel ou tel `case`.

Bien sûr le type de chaque tag est dans le fichier multiboot2.h. Par exemple si le type du tag vaut `MULTIBOOT_TAG_TYPE_END` c'est qu'on est arrivé au bout de la "chaine". Sinon s'il vaut `MULTIBOOT_TAG_TYPE_BASIC_MEMINFO` c'est que le tag est un pointeur sur une structure de type `multiboot_tag_basic_meminfo` dont on peut extraire les 2 valeurs etc.

Cet hiver ça vaudra peut-être le coup de revenir sur la boucle `for`. Faut pas se laisser impressionner par les expressions du style `((tag->size + 7) & ~7))`. C'est juste des histoires de programmeurs. En effet, les tags sont à des adresses mémoires qui sont des multiples de 8 et `size` c'est la taille réelle, utile, du tag. Du coup il faut faire un peu d'arithmétique pour trouver l'adresse du prochain tag.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 6 - Aller plus loin...

Pour te donner envie d'aller lire la spec je te propose d'ajouter le code ci-dessous à l'intérieur de la boucle `for` :

```c
case MULTIBOOT_TAG_TYPE_BOOT_LOADER_NAME:
      line++;
      sos_x86_videomem_printf(line, 0,
                              SOS_X86_VIDEO_FG_YELLOW | SOS_X86_VIDEO_BG_BLUE,
                              "Boot loader name     : %s",
                              ((struct multiboot_tag_string *)tag)->string);
      break;

```

Quand le fichier `main.c` est sauvegardé :

1. Relance un `make` dans le terminal du container
1. Relance un `qemu-system-i386 -m 512M -cdrom .\dist\sos2.iso` dans le terminal powershell

Voilà alors ce que j'obtiens :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-26.webp"
    alt="Fenêtre QEMU lancée avec 512 Mo : SOS2 affiche le magic number, le chargeur GRUB 2.06-13+deb12u1, mem_lower 639 KB et mem_upper 523136 KB"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>SOS2 affiche aussi le nom du chargeur de démarrage</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 7 - Optionnel, uniquement si tu es joueur


<!-- ###################################################################### -->
### 7.1 Placement en mémoire
{: .no_toc }

L'objectif est de comprendre un peu mieux à quoi sert le fichier `sos2.ld`. Voilà l'organisation d'un programme en mémoire. Dans les adresses les plus basses on retrouve le code puis directement au-dessus les variables initialisées, les variables non initialisées, le tas (qui grandit vers le haut) et tout en haut, la pile qui grandit vers le bas.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-35.webp"
    alt="Schéma d'un programme en mémoire, des adresses basses aux hautes : text, données initialisées, bss, tas, pile, puis arguments et variables d'environnement"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Organisation classique d'un programme en mémoire</figcaption>
</figure>


Donc... Même si je n'ai pas une idée simple pour déterminer à quelle adresse mémoire est placé le début du code noyau de SOS2, je peux approximer cette dernière en utilisant l'adresse d'une variable initialisée. En effet celle-ci sera placée après le code exécutable et donc son adresse sera obligatoirement supérieure à l'adresse de départ du code. Si ce dernier est court, la section `.text` sera courte et on devrait retrouver nos petits.

Je propose d'écrire une nouvelle version de la fonction `sos_main(...)`. Ce noyau ne fait qu'afficher l'adresse de la variable `bob` qui est initialisée et qui, bien sûr, contient [la valeur 42](https://fr.wikipedia.org/wiki/La_grande_question_sur_la_vie%2C_l%27Univers_et_le_reste){:target="_blank"}.

```c
void sos_main(unsigned long magic, unsigned long addr) {
  sos_bochs_setup();
  sos_x86_videomem_setup();
  sos_x86_videomem_cls(SOS_X86_VIDEO_BG_BLUE);

  int bob = 42;
  sos_x86_videomem_printf(0, 0, SOS_X86_VIDEO_FG_YELLOW | SOS_X86_VIDEO_BG_BLUE,
                          "Adr of an initilized variable    : 0x%x",
                          (unsigned)(&bob));

  for (;;)
    continue;

  return;
}
```

Ensuite, on ne change rien. On garde `sos2.ld` en l'état avec son point de chargement à 1MB. Voir ci-dessous :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-31.webp"
    alt="Fichier sos2.ld dans VSCode avec ENTRY(start) et le point de chargement . = 1M avant les sections .boot et .text"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Point de départ : noyau chargé à 1 Mo</figcaption>
</figure>


Je passe les détails mais voilà ce que l'on voit à l'exécution. Bonne nouvelle 0x104BF4 c'est bien au-delà de 1MB. Le noyau semble avoir été chargé à l'adresse 1MB.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-32.webp"
    alt="Fenêtre QEMU : SOS2 affiche l'adresse d'une variable initialisée, 0x104bf4, au delà de 1 Mo"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'adresse de bob confirme un chargement au-delà de 1 Mo</figcaption>
</figure>


Maintenant, on recompile et on relance le noyau mais en ayant modifié `sos2.ld` de la façon suivante (voir le `. = 3M;`) :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-33.webp"
    alt="Fichier sos2.ld modifié dans VSCode avec le point de chargement . = 3M"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On déplace le point de chargement à 3 Mo</figcaption>
</figure>


Bingo ! L'adresse de la variable `bob` est dorénavant 0x304BF4 ce qui la situe au-delà des 3MB. Le noyau semble donc bien avoir été chargé à l'adresse 3MB.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-34.webp"
    alt="Fenêtre QEMU : l'adresse de la variable initialisée vaut maintenant 0x304bf4, au delà de 3 Mo"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>bob suit le noyau : chargement au-delà de 3 Mo</figcaption>
</figure>


Pour information, sur [OS Dev.org](https://wiki.osdev.org/Memory_Map_%28x86%29){:target="_blank"} on retrouve le mapping de la mémoire d'un PC quand il est encore en mode réel. Vu le monde qu'il y a on comprend l'intérêt qu'il y a à placer rapidement le PC en mode protégé et à placer le noyau de l'OS au-delà de 1MB (0x100000)

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-36.webp"
    alt="Tableau d'OSDev de l'espace d'adressage en mode réel, du vecteur d'interruptions à 0x0 jusqu'au BIOS à 0xFFFFF, avec 640 Kio de mémoire basse"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>En mode réel, la mémoire basse d'un PC est déjà bien occupée</figcaption>
</figure>


<!-- ###################################################################### -->
### 7.2 Les différentes sections
{: .no_toc }

On ne touche pas au code, mais sur docker, au prompt, on invoque la commande suivante :

```bash
readelf -a ./target/iso/boot/sos2.bin
```

Voilà ce que je vois

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-1_2023_12.webp"
    alt="Sortie de readelf : 11 sections de sos2.bin dont .boot à 0x300000, .rodata, .eh_frame, .text, .data et .bss"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les sections du binaire sos2.bin vues par readelf</figcaption>
</figure>


On retrouve en partie ce dont il est question dans l'annexe A.1 de l'article initial. L'autre truc, c'est que si on remonte un peu dans le texte qui est à l'écran, on peut voir ceci :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-2_2023_12.webp"
    alt="En-tête ELF de sos2.bin affiché par readelf : classe ELF32, machine Intel 80386, point d'entrée 0x300ee0"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>sos2.bin est bien un ELF32, avec son point d'entrée au-delà de 3 Mo</figcaption>
</figure>


C'est rassurant, sos2.bin est bien un code au format ELF32. De plus on apprend que le "Entry point" se situe à l'adresse 0x300EE0 (au-delà des 3M donc). Enfin si on descend on peut voir que le point d'entrée `start` est effectivement à l'adresse 0x300EE0 :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-3.webp"
    alt="Table des symboles de readelf où le symbole start est à l'adresse 0x300ee0, à côté de sos_main et des fonctions sos_bochs"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le symbole start se trouve bien au point d'entrée</figcaption>
</figure>


Histoire de "jouer" avec l'organisation de notre binaire (``sos2.bin``) je te propose de modifier `sos2.ld` comme suit :

* On repasse à 2M
* On renomme la section .boot

```text
ENTRY(start)

SECTIONS {
    . = 2M;

    .zoubida :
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

Je fais court :

* ``make clean``
* ``make``
* ``qemu-system-i386 -cdrom ./dist/sos2.iso`` (côté PowerShell pour se rassurer)
* ``readelf -a ./target/iso/boot/sos2.bin`` (côté Docker)

Voilà ce que je vois :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-4_2023_12.webp"
    alt="Sortie de readelf : la première section s'appelle maintenant .zoubida et commence à 0x200000, suivie de .rodata, .eh_frame et .text"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La section renommée .zoubida reste en tête du binaire</figcaption>
</figure>


On retrouve une section `.zoubida` en tête. C'est normal c'est la première du fichier `sos2.ld` et c'est ce que l'on veut. En effet elle contient le code étiqueté `.multiboot_header` qui doit absolument être dans les premiers 32k du binaire si on veut qu'il soit retrouvé par Grub 2 (voir les specs de Grub2). Donc, le truc à comprendre c'est que dans le fichier sos2.ld, ce qui compte, c'est l'ordre et qu'on a une certaine liberté en ce qui concerne les noms de section.

Par contre on observe que des sections ont été rajoutées. Là aussi, il en est question dans l'annexe A.1 de l'article original :

* `.text` : code
* `.data` : variables initialisées
* `.rodata` : variables initialisées en lecture seule
* `.bss` : variables non initialisées
* `.symtab` : table des symboles

Par contre il y a des sections avec des noms de l'espace... `.shstrtab` (contient les noms de sections ?), `.comment`(?), `.eh_frame` (ça me fait penser aux exceptions C++, bizarre on est en C ANSI classique).

Afin de supprimer la section ``.eh_frame`` je te propose d'ajouter `-fno-asynchronous-unwind-tables` à `CFLAGS` dans le fichier `Makefile` :

```bash
CFLAGS  = -Wall -nostdlib -nostdinc -ffreestanding -m32 -fno-asynchronous-unwind-tables
```

Si on compile et qu'on liste les sections voilà ce que je vois (`.eh_frame` a disparu, il n'y a plus que 10 sections de 0 à 9) :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-5_2023_12.webp"
    alt="readelf -S sur sos2.bin : plus que 10 sections numérotées de 0 à 9, la section .eh_frame a disparu"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Avec -fno-asynchronous-unwind-tables, la section .eh_frame disparaît</figcaption>
</figure>


On peut aller plus loin et se rapprocher de l'organisation du fichier `sos.lds` de l'article. N'oublie pas, tu as accès à ce fichier, il est dans `download\sos-code-article1\support\sos.lds`. Je te propose de modifier ``sos2.ld`` comme suit :

```text
ENTRY(start)

SECTIONS {
    . = 2M;

    .zoubida :
    {
      /* ensure that the multiboot header is at the beginning */
      *(.multiboot_header)
    }

    .text ALIGN(4096) :
    {
      *(.text)
    }

    .data . :
    {
      *(.data*)
    }

    .rodata . :
    {
      *(.rodata*)
    }

    .bss SIZEOF(.rodata) + ADDR(.rodata) :
    {
      *(.bss)
    }

    /DISCARD/ :{
      *(.comment)
    }
}
```

J'ai gardé ``zoubida``. C'est cadeau, ça me fait plaisir...

Sinon on aligne la section ``.text`` et on force l'ordre des sections ``.data``, ``.rodata`` etc.

Après faut aller potasser la syntaxe du script attendu par ``ld``. Voir les liens à la fin de cette section.

C'est presque évident mais "`.text ALIGN(4096) :`" veut dire qu'il faut que la section `.text` commence au début d'une page.

De même, le second "`.`" de "`.data . :`" demande à ce que la section `.data` commence là où se termine la précédente section. Personnellement je comprends les "`.`" comme "les adresses de là où on est au moment où on les lit".

Je passe les détails mais à la fin voilà ce que l'on peut voir dans le terminal :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-6_2023_12.webp"
    alt="readelf -S final : 9 sections, .zoubida à 0x200000 puis .text alignée sur 0x201000, suivie de .data, .rodata et .bss"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Sections réordonnées et .text alignée sur une page</figcaption>
</figure>


<!-- ---------------------------------------------------------------------- -->
#### À lire
{: .no_toc }

* [https://www.cs.princeton.edu/courses/archive/spring09/cos217/lectures/02_SimplePrograms.pdf](https://www.cs.princeton.edu/courses/archive/spring09/cos217/lectures/02_SimplePrograms.pdf){:target="_blank"}
* [https://man7.org/linux/man-pages/man5/elf.5.html](https://man7.org/linux/man-pages/man5/elf.5.html){:target="_blank"}
* /DISCARD/ : [https://sourceware.org/binutils/docs/ld/Output-Section-Discarding.html](https://sourceware.org/binutils/docs/ld/Output-Section-Discarding.html){:target="_blank"}

Bon, allez, on va siffler la fin de la récré car sinon on va y passer la nuit. Je te propose de passer dans le terminal du container, de faire un `make clean` suivi d'un `exit`, de repasser sur ton terminal puis de mettre tout ça sur [GitHub](https://github.com/40tude/sos2/tree/main){:target="_blank"} à partir de VSCode.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

Si on prend un peu de recul, à part `main.c` on n'a touché aucun des fichiers du répertoire `sos`. Même chose pour les répertoires `drivers` et `hwcore`. Oui, bien sûr, on a touché au répertoire `bootstrap` mais bon, au final, on peut attaquer dans la joie et la bonne humeur les autres épisodes de la série. On a une toolchain moderne, solide, indépendante de l'OS qui l'héberge... Et nom de Zeus, réalise qu'on a fait un peu de bouche à bouche à un code qui a 20 ans et zou il est reparti. Moi, perso, je trouve ça vraiment trop cool.

Maintenant, ce qui m'excite le plus, c'est d'attaquer le second épisode de la série qui traite de la segmentation mémoire et des interruptions. J'ai hâte de voir comment l'adaptation va se passer. Cela fera sans doute l'objet d'un second billet de blog.

*Allez, à plus et la suite au prochain épisode...*


<!-- ###################################################################### -->
### PS-1 : Warnings lors du make sos2
{: .no_toc }

Si on lit attentivement tous les messages lors d'un make sos2, on peut voir les lignes suivantes :

```bash
ld: warning: build/multiboot_header.o: missing .note.GNU-stack section implies executable stack
ld: NOTE: This behaviour is deprecated and will be removed in a future version of the linker
ld: warning: target/iso/boot/sos2.bin has a LOAD segment with RWX permissions
```

Google est notre ami... Pour y remédier je propose de faire 2 choses.

1 - Modifier le fichier ``sos2.ld`` comme ci-dessous :

```text
ENTRY(start)

SECTIONS {
    . = 2M;

    .zoubida :
    {
      /* ensure that the multiboot header is at the beginning */
      *(.multiboot_header)
    }

    .text : ALIGN(CONSTANT(MAXPAGESIZE))
    {
      *(.text)
    }

    .data : ALIGN(CONSTANT(MAXPAGESIZE))
    {
      *(.data*)
    }

    .rodata : ALIGN(CONSTANT(MAXPAGESIZE))
    {
      *(.rodata*)
    }

    .bss : ALIGN(CONSTANT(MAXPAGESIZE))
    {
      *(.bss)
    }

    /DISCARD/ :{
      *(.comment)
    }
}
```

On ne retrouve pas les `__b_load` et autres qu'il y avait dans le fichier `sos.lds` car ces symboles étaient utilisés dans `multiboot.S` ou `sos_bsect.lds` (cas de `__b_load` par exemple). Comme ils ne sont pas utilisés jusqu'à présent dans sos2, autant ne pas charger sos2.ld inutilement.

2 - Rajouter la ligne ci-dessous tout en bas des fichiers `multiboot.asm` et `multiboot_header.asm`.

```nasm
section .note.GNU-stack noalloc noexec nowrite progbits             ; https://wiki.gentoo.org/wiki/Hardened/GNU_stack_quickstart
                                                                    ; https://stackoverflow.com/questions/73435637/how-can-i-fix-usr-bin-ld-warning-trap-o-missing-note-gnu-stack-section-imp
```

Par exemple, voilà ce à quoi ressemble la fin de `multiboot_header.asm`

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/image-37.webp"
    alt="Fin du fichier multiboot_header.asm dans VSCode avec la ligne section .note.GNU-stack noalloc noexec nowrite progbits"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>La section .note.GNU-stack ajoutée à la fin de multiboot_header.asm</figcaption>
</figure>


<!-- ---------------------------------------------------------------------- -->
#### À lire
{: .no_toc }

* [https://osdev.org/Linker_Scripts](https://osdev.org/Linker_Scripts){:target="_blank"} à propos du warning RWX permissions et de la solution
* [https://www.redhat.com/en/blog/linkers-warnings-about-executable-stacks-and-segments](https://www.redhat.com/en/blog/linkers-warnings-about-executable-stacks-and-segments){:target="_blank"}


<!-- ###################################################################### -->
### PS-2
{: .no_toc }

* À l'attention des développeurs du soi-disant "éditeur" de WordPress... Je vous hais d'une force messieurs... Vous ne pouvez pas imaginer.
* 02 01 2025 : qu'est ce que je suis content d'avoir quitté Wordpress et d'éditer les pages du site sous VSCode en markdown 😁




----

| Partie précédente | Partie suivante |
|:---|---:|
| [← Partie 01 : Docker, Grub 2 et Makefile]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0_01.md%}) | [Retour à la partie 00 : Contexte et installation ↺]({%link docs/02_simple_os/000_sos_2_le_retour_20_ans_apres_episode_0/sos_2_le_retour_20_ans_apres_episode_0.md%}) |
