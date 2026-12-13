---
published: true
author: 40tude
lang: fr
layout: default
title: "Mac (El Capitan) configurer le mode hibernate"
description: "Activer le mode hibernate sur un Mac sous El Capitan : désactiver le SIP en mode recovery, puis pmset. La méthode en mode télégraphique."
image: docs/99_divers/009_el_capitan_hibernate/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Divers"
nav_order: 3
#math: mathjax
date: 2016-06-15 19:30:51
last_modified_date: 2026-12-13 15:19:14
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="Describe the image here"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>I'm a legend</figcaption>
</figure>

Sous El Capitan je n'arrivais pas à mettre le Mac en mode hibernate. En fait les modifs que je tentais de faire étaient bloquées par le ``SIP`` qu'il faut désactiver. Bref, voici la méthode en mode télégraphique :

1. Reboot du Mac en mode recovery (**⌘R**jusqu'à ce que la pomme soit à l'écran)
2. Dans une console taper :
   ```bash
    csrutil disable; reboot
   ```
3. Quand la session est ouverte, dans une console taper :
   ```bash
   sudo pmset -a hibernatemode 25
4. Normalement quand on ferme l'écran au bout de quelques secondes, la led s'éteint. Dans mon cas (16Go de RAM) je retrouve un fichier ``/private/var/vm/sleepimage`` de 8Go

