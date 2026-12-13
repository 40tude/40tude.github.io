---
lang: fr
layout: default
title: "Exécuter une commande PowerShell au démarrage"
description: "Lancer une commande PowerShell à chaque ouverture de session avec le Planificateur de tâches. Ici, afficher au hasard une page about_ de l'aide."
image: docs/04_windows/009_cde_powershell_au_demarrage/assets/image-10.webp
parent: "Windows"
#math: mathjax
date: 2023-02-08 09:17:37
last_modified_date: 2023-02-08 09:18:44
---

# Exécuter une commande PowerShell au démarrage

## Intro
Je souhaite afficher aléatoirement l'un des "about_*" de la documentation PowerShell à chaque fois que je me logue sur mon PC portable. Comme il a fallu que je cherche un peu voilà ce que j'ai dû faire.

## Recette

* **WIN + R**
* taskschd.msc

<div align="center">
<img src="./assets/image-10.webp" alt="Boîte de dialogue Exécuter avec la commande taskschd.msc pour ouvrir le Planificateur de tâches" loading="lazy"/>
</div>


* Clic droit sur "Bibliothèque du Planificateur de tâches
* Choisir l'option "Créer une tâche..."

<div align="center">
<img src="./assets/image-11.webp" alt="Clic droit sur Bibliothèque du Planificateur de tâches, menu avec l'option Créer une tâche" loading="lazy"/>
</div>


* Onglet Général
* Il faut donner un nom à la tâche

<div align="center">
<img src="./assets/image-12.webp" alt="Propriétés de la tâche BCR-Task, onglet Général, exécutée avec le compte phili seulement s'il est connecté" loading="lazy"/>
</div>


* Onglet Déclencheurs
* Clic sur le bouton nouveau
* Je souhaite que le script se déroule à chaque fois que je déverrouille le PC. C'est l'option que je choisi dans la liste. Je précise aussi l'utilisateur

<div align="center">
<img src="./assets/image-13.webp" alt="Fenêtre Modifier le déclencheur : lancer la tâche au déverrouillage de la station de travail pour un utilisateur spécifique" loading="lazy"/>
</div>


* Onglet Actions
* C'est là que j'ai perdu le plus de temps. Je ne souhaitais pas lancer un script mais juste une commande.
* Je choisi "Lancer un Programme"
* Je retrouve PowerShell sur le disque dur. En cas de soucis, je lance une console PowerShell et j'exécute cette commande. Je peux alors retrouver le chemin vers pwsh.exe.

```powershell
get-process pwsh | ls | Format-List
```
<div align="center">
<img src="./assets/image-14.webp" alt="Fenêtre Modifier une action : démarrer le programme pwsh.exe de PowerShell 7 avec des arguments -Command" loading="lazy"/>
</div>


* Pour les paramètres, dans une console j'exécute cette commande

```powershell
Get-Help pwsh -ShowWindow
```

* La commande que je souhaite lancer est celle-ci

```powershell
Get-Random -InputObject (Get-Help about*) | Get-Help -ShowWindow
```

* Finalement voilà ce que je saisis dans le champ arguments de la boite de dialogue précédente

```powershell
-Command "& {Get-Random -InputObject (Get-Help about*) | Get-Help -ShowWindow}" -NoExit
```

* Comme je suis sur portable, dans l'onglet Conditions je m'assure que la case de la catégorie Alimentation est décochée.

<div align="center">
<img src="./assets/image-15.webp" alt="Onglet Conditions de BCR-Task, la case Ne démarrer la tâche que si l'ordinateur est relié au secteur est décochée" loading="lazy"/>
</div>


* Je ne crois pas avoir changé quoique ce soit dans l'onglet Paramètres

<div align="center">
<img src="./assets/image-16.webp" alt="Onglet Paramètres de BCR-Task laissé par défaut : exécution à la demande autorisée, arrêt après 3 jours" loading="lazy"/>
</div>


## Next ?
La prochaine étape pourrait être d'automatiser je genre de tâche avec script PowerShell.

