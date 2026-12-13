---
published: true
author: 40tude
lang: fr
layout: default
title: "Changement de batterie Mac"
description: "kernel_task à 400 % après un changement de batterie sur un MacBook Pro 2011 sous El Capitan : la manip en mode recovery pour corriger le problème."
image: docs/99_divers/010_changement_batterie_mac/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Divers"
# nav_order: 3
#math: mathjax
date: 2016-06-04 00:02:09
last_modified_date: 2026-12-13 15:36:51
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="Batterie de remplacement pour MacBook Pro 15 pouces 2011, vue de biais sous film plastique, avec sa nappe de connexion"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Une batterie de remplacement pour MacBook Pro 15 pouces (A1382)</figcaption>
</figure>

Symptômes : MacBook Pro 15'4 A1382 A1286 Core i7 (Début 2011. Fin 2011. Mi 2012). En fait kernel_task est à 400 % ou un truc comme ça dans le moniteur système. Je ne peux rien faire. Cela dit, quand je remets la batterie originale tout fonctionne bien.

Sous El Capitain, boot en mode recovery (`CMD+R` au boot) puis pour désactiver le system integration protection, dans un shell, taper :

```bash
csrutil disable
```

Boot en mode normal puis dans un shell, taper :

```bash
system_profiler -detailLevel mini | grep "Model Identifier:"
Model Identifier: MacBookPro8.2
```

Bien sûr, la réponse dépend du modèle (moi j'ai un MacBook Pro Early 2011)

Dans le shell taper :

```bash
cd /System/Library/Extensions/IOPlatformPluginFamily.kext/Contents/PlugIns/ACPI_SMC_PlatformPlugin.kext/Contents/Resources
```

Enfin saisir :

```bash
sudo mv MacBookPro8_2.plist MacBookPro8_2.old
```

Boot en mode recovery (CMD+R au boot) puis ré-activer le system integration protection en tapant dans un shell :

```bash
csrutil enable
```

Dernier reboot. Normalement c'est bon.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img01.webp"
    alt="Kit de batterie de remplacement Lizone pour MacBook Pro 15 pouces : la batterie, sa boite et deux tournevis"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Un kit de remplacement générique : batterie et tournevis fournis</figcaption>
</figure>


