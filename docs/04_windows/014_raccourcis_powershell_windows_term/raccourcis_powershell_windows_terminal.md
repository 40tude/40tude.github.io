---
published: true
author: 40tude
lang: fr
# lang: en-US
layout: default
title: "Raccourcis Clavier PowerShell & Windows Terminal"
description: "Les raccourcis que j'utilise dans PowerShell et Windows Terminal : mode Quake, historique, cd -, chemins avec espaces. Un tableau à garder sous le coude."
image: docs/04_windows/014_raccourcis_powershell_windows_term/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Windows"
# nav_order: 36
# It is better to not include mathjax by default
# math: mathjax
date: 2023-01-13 09:05:51
# last_modified_date is updated by tools/hooks/pre-commit
# last_modified_at (Google "dateModified") is copied from it at build time by _plugins/last_modified_at.rb: do not add it here
last_modified_date: 2026-12-08 10:36:49
---

# Raccourcis Clavier PowerShell & Windows Terminal

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="Deux officiers en uniforme dans un bunker, l'un tape sur le clavier d'un vieux terminal à écran vert pendant que l'autre lui montre l'écran avec un crayon"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Taper plus vite que son ombre : l'affaire de quelques raccourcis bien choisis.</figcaption>
</figure>

|Keys | Action |
|:------- | :---------- |
| WIN + ² | Mode Quake (WIN + ² pour sortir) |
| ``cd -`` | Retourne au précédent répertoire |
| ``Get-H#`` | Le # retrouve dans l'historique la dernière commande qui commençait par 'Get-H' |
| ⬆️⬇️ | Circule dans l'historique |
| ``h`` ou ``Get-History`` | Affiche l'historique |
| ``ls C:\Program Files`` | Ne fonctionne PAS |
| ``ls C:\Program` Files`` | Fonctionne - ` du ALT GR + 7 |
| ``ls "C:\Program Files"`` | Fonctionne |
| ``ls 'C:\Program Files'`` | Fonctionne |
| TAB et SHIFT TAB | Complétion des commandes et des paramètres |
| WIN + X, A | Lance en mode Admin |
| WIN + X, i | Lance en mode User |
| ALT + ENTER | Full screen sans titre de fenêtre (ALT + ENTER pour sortir) |
| CTRL + L | Clear screen |
| SHIFT + ENTER n'importe où sur la ligne | Ajoute et passe à la ligne dessous |
| CTRL + ENTER n'importe où sur la ligne | Ajoute et passe à la ligne dessus |
| SHIFT + DROIT ou SHIFT + GAUCHE | Sélection |
| SHIFT + HOME | Sélection jusqu'au début |
| SHIFT + End | Sélection jusqu'en fin de ligne |
| CTRL + A | Sélectionne toute la ligne |
| Premier clic DROIT | Copie la sélection = CTRL + C |
| Second clic DROIT | Colle la sélection = CTRL + V |
| CTRL + DROIT ou CTRL GAUCHE | Circule de mot en mot |
| CTRL + HOME | Supprime jusqu’au début |
| CTRL + END | Supprime jusqu'à la fin |
| CTRL + SUPP | Supprime jusqu'au prochain espace |
| CTRL + DEL | Supprime jusqu'au précédent espace |
| END | Va à la fin |
| HOME | Va au début |


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img01.webp"
    alt="Illustration rétro d'un clavier coloré relié à un écran cathodique qui affiche un smiley, sur un fond de vagues et de flèches"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Avec les bons raccourcis, le clavier redevient un ami.</figcaption>
</figure>
