---
published: true
author: 40tude
lang: fr
layout: default
title: "Nmap sous Windows : auditer son réseau domestique, dedans et dehors - 02"
description: "Un script PowerShell pour automatiser l'audit Nmap mensuel du réseau domestique, dedans et dehors, avec ndiff et un rappel dans le calendrier."
image: docs/04_windows/028_nmap_windows/assets/img12.webp
twitter:
  card: summary_large_image
parent: "Windows"
# nav_order: 36
date:               2026-11-16 12:02:00
# last_modified_date is updated by .git/hooks/pre-commit
last_modified_date: 2026-12-13 18:24:29
---





# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }






## Épisode 02
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **3 épisodes**. Ma box me protège-t-elle vraiment ? On audite le réseau domestique avec Nmap sous Windows 11, d'abord de l'intérieur, puis depuis Internet, comme le ferait un attaquant.
>
> * [Épisode 00]({%link docs/04_windows/028_nmap_windows/nmap_windows.md%}) : installer Nmap, inventorier le réseau local, chercher les services et les failles connues, puis comprendre ce que la box protège vraiment.
> * [Épisode 01]({%link docs/04_windows/028_nmap_windows/nmap_windows_01.md%}) : scanner son adresse publique depuis la 4G, en IPv4 puis en IPv6, déjouer les pièges (anti-scan de la box, proxy de l'opérateur) et corriger dans la box.
> * [Épisode 02]({%link docs/04_windows/028_nmap_windows/nmap_windows_02.md%}) **(tu es ici)** : la conclusion de la série, puis un script PowerShell et un rappel dans le calendrier pour l'audit mensuel.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Vu de l'extérieur, la box protège bien. La menace la plus probable est déjà dans la maison.
* Le script `Invoke-NmapAudit.ps1` lance l'audit interne, externe IPv4 ou IPv6 en une commande, garde les 2 derniers et les compare avec `ndiff`.
* Un script téléchargé se lit avant de se lancer : `Unblock-File`, stratégie `RemoteSigned`, jamais `Bypass`.
* Un rappel mensuel dans le calendrier, avec la procédure dans la description : une vingtaine de minutes par mois.



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img12.webp"
    alt="Événement Google Agenda récurrent le deuxième lundi du mois, rappel par e-mail la veille, procédure dans la description"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Un rappel mensuel, avec la procédure dans la description</figcaption>
</figure>







<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}

- TOC
{:toc}



Dans l'[épisode précédent]({%link docs/04_windows/028_nmap_windows/nmap_windows_01.md%}), on a scanné l'adresse publique de la maison depuis la 4G du téléphone, en IPv4 puis en IPv6. Au passage, on a croisé l'anti-scan de la box, l'interface d'administration de la Livebox joignable depuis Internet et le proxy transparent de l'opérateur mobile. Il est temps de conclure, puis de transformer tout ça en routine mensuelle.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

Pour répondre à ma question de départ : oui, derrière ta box, tu es relativement protégé. Mais "relativement" fait beaucoup de travail dans cette phrase.

Vu de l'extérieur, la box ne laisse passer que ce qu'on lui a demandé de laisser passer. Le problème, c'est qu'au fil des années, on lui demande des choses : une redirection de port pour un jeu, l'UPnP activé par défaut, une DMZ "juste pour tester", l'IPv6 qui arrive sans qu'on s'en rende compte… Le scan externe depuis le téléphone prend dix minutes et permet de vérifier que la porte est bien fermée.

Vu de l'intérieur, c'est une autre histoire. La menace la plus probable n'enfonce pas la porte, elle est déjà dans la maison : un PC qui a ouvert la mauvaise pièce jointe, une caméra à 15 euros qui discute avec un serveur à l'autre bout du monde. Le scan interne te montre ce que cette machine pourrait atteindre.

Du coup, une petite alarme mensuelle dans le calendrier avec, dans la description, la procédure à suivre (passer par le téléphone, le nom du script à lancer…). Un petit script PowerShell qui lance l'audit, garde uniquement les 2 derniers et lance `ndiff`. On devrait être bon. Le script et le mode d'emploi sont dans le bonus, à la fin du billet.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliographie

* [Nmap, page de téléchargement](https://nmap.org/download.html){:target="_blank"}
* [Nmap, guide de référence (man page)](https://nmap.org/book/man.html){:target="_blank"}
* [NSE, la liste des scripts](https://nmap.org/nsedoc/){:target="_blank"}
* [ndiff](https://nmap.org/ndiff/){:target="_blank"}
* [Npcap](https://npcap.com/){:target="_blank"}
* [WSL, modes réseau (dont `mirrored`)](https://learn.microsoft.com/en-us/windows/wsl/networking){:target="_blank"}
* [scanme.nmap.org](http://scanme.nmap.org/){:target="_blank"}, la cible autorisée pour s'entraîner
* [PowerShell, les stratégies d'exécution](https://learn.microsoft.com/fr-fr/powershell/module/microsoft.powershell.core/about/about_execution_policies){:target="_blank"}



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Bonus : un script pour l'audit mensuel

Pas besoin d'être expert en PowerShell pour suivre cette partie. Il suffit de faire les étapes dans l'ordre.


<!-- ###################################################################### -->
### Ce que fait le script
{: .no_toc }

Le script **Invoke-NmapAudit.ps1** (disponible plus bas) fait en une commande ce qu'on a fait à la main dans ce billet :

* **Audit interne** (par défaut) : il trouve tout seul ton réseau local (`192.168.1.0/24` par exemple) et lance `nmap -sV -T4`.
* **Audit externe IPv4** (`-External -PublicIP`) : il scanne les 65 535 ports TCP de ton adresse publique avec `nmap -Pn -sT -p-`. Il utilise `-sT`, la connexion complète, pour ne pas se faire piéger par l'anti-scan de la box.
* **Audit externe IPv6** (`-External -PublicIPv6`), si tu as l'IPv6 : il scanne les 1000 ports les plus courants de la box et des appareils que tu lui indiques avec `nmap -6 -Pn -sT`.
* **Sécurité** : avant tout scan externe, il vérifie que tu n'es **pas** sur le réseau de la maison (en IPv4 comme en IPv6), et il s'arrête si c'est le cas.
* **Rangement** : les résultats vont dans `$HOME\nmap-audits\internal`, `\external` (IPv4) ou `\external6` (IPv6). Ces dossiers sont créés automatiquement s'ils n'existent pas. Le script ne garde que les **2 derniers audits** de chaque type, c'est tout ce qu'il faut pour comparer.
* **Comparaison** : à la fin, il lance `ndiff` entre les deux derniers audits, affiche le résultat et l'enregistre dans un fichier `.diff.txt`. Au tout premier lancement, il n'y a rien à comparer et il le dit.

Le script ne modifie rien sur ton réseau ni sur ta box. Il lance Nmap, range des fichiers et en supprime d'anciens, uniquement dans ses propres dossiers.


<!-- ###################################################################### -->
### Étape 1 : créer le dossier et y mettre le script
{: .no_toc }

On met tout au même endroit : le script et ses résultats. Dans un terminal PowerShell (**pas besoin d'être administrateur** pour cette étape) :

```powershell
# Create the folder (no error if it already exists)
New-Item -ItemType Directory -Path "$HOME\nmap-audits" -Force
```

`$HOME`, c'est ton dossier personnel, par exemple `C:\Users\toto`. Le dossier sera donc `C:\Users\toto\nmap-audits`.

Ensuite, télécharge le script : clic droit sur ce lien [Invoke-NmapAudit.ps1](./assets/Invoke-NmapAudit.ps1){:target="_blank"}, "Enregistrer le lien sous…", et choisis le dossier `nmap-audits` qu'on vient de créer.

Tu peux aussi le faire en ligne de commande :

```powershell
# Download the script into the audit folder
Invoke-WebRequest -Uri "https://www.40tude.fr/docs/04_windows/028_nmap_windows/assets/Invoke-NmapAudit.ps1" -OutFile "$HOME\nmap-audits\Invoke-NmapAudit.ps1"
```


<!-- ###################################################################### -->
### Étape 2 : la sécurité, parce que le script vient du web
{: .no_toc }

Bonne question à se poser : **ne jamais lancer un script téléchargé sans savoir ce qu'il fait**. Y compris le mien. Il y a trois choses à faire.

**1. Lire le script.** Il fait moins de 250 lignes, avec des commentaires. Ouvre-le avec le Bloc-notes ou l'excellent MS Edit :

```powershell
edit "$HOME\nmap-audits\Invoke-NmapAudit.ps1"
# notepad "$HOME\nmap-audits\Invoke-NmapAudit.ps1"
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img11.webp"
    alt="Relecture du script Invoke-NmapAudit.ps1 dans Edit"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On lit le script avant de le lancer</figcaption>
</figure>


Ce qu'il faut y retrouver : des appels à `nmap` et `ndiff`, des appels à `curl.exe -4 ifconfig.me` et `curl.exe -6 ifconfig.me` (pour vérifier ton adresse publique en mode externe), des créations de dossiers et des suppressions de fichiers `audit_*` dans `nmap-audits`. Rien d'autre. Si tu ne comprends pas un passage, colle le script dans Claude et demande-lui de te l'expliquer ligne par ligne.

**2. Débloquer le script.** Windows marque les fichiers téléchargés comme "venant d'Internet". Avec la stratégie par défaut (`RemoteSigned`), PowerShell refuse de lancer un script téléchargé qui n'est pas signé. Une fois que tu l'as lu et que tu es d'accord avec ce qu'il fait, retire cette marque :

```powershell
Unblock-File -Path "$HOME\nmap-audits\Invoke-NmapAudit.ps1"
```

**3. Vérifier la stratégie d'exécution.**

```powershell
Get-ExecutionPolicy
```

* `RemoteSigned` : parfait, rien à faire.
* `Restricted` : aucun script n'est autorisé. Passe en `RemoteSigned` pour ton compte uniquement :

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

Surtout pas de `Bypass` ou de `Unrestricted` "pour que ça marche". `RemoteSigned` autorise tes propres scripts et ceux que tu as explicitement débloqués, et c'est tout.


<!-- ###################################################################### -->
### Étape 3 : lancer l'audit interne
{: .no_toc }

Depuis la maison, dans un **PowerShell administrateur** (WIN + X puis A) :

```powershell
& "$HOME\nmap-audits\Invoke-NmapAudit.ps1"
```

Le `&` au début dit à PowerShell "exécute ce fichier". Il faut le mettre parce que le chemin est entre guillemets. Si tu oublies d'être administrateur, le script s'arrête tout de suite avec un message clair.

Si la détection automatique du réseau se trompe (VPN, plusieurs cartes réseau…), indique-le toi-même :

```powershell
& "$HOME\nmap-audits\Invoke-NmapAudit.ps1" -Network 192.168.1.0/24
```

Compte quelques minutes. Au premier lancement, le script te dit qu'il n'a rien à comparer. C'est normal, la comparaison commence le mois suivant.

L'audit interne ne se fait qu'en IPv4, même si tu as l'IPv6. Ce n'est pas un oubli : tes appareils ont tous aussi une adresse IPv4, donc l'inventaire est complet. Et un réseau IPv6 local contient des milliards de milliards d'adresses, impossible à balayer une par une.


<!-- ###################################################################### -->
### Étape 4 : lancer l'audit externe
{: .no_toc }

1. À la maison, relève ton adresse publique : `curl.exe -4 ifconfig.me`
1. Sur le téléphone, **coupe le Wi-Fi** (garde les données mobiles) et active le partage de connexion
1. Sur le PC, coupe le Wi-Fi de la maison et connecte-toi au partage de connexion du téléphone
1. Vérifie que `curl.exe -4 ifconfig.me` affiche une **autre** adresse que celle relevée à la maison
1. Dans un PowerShell administrateur :

```powershell
& "$HOME\nmap-audits\Invoke-NmapAudit.ps1" -External -PublicIP 83.x.x.x
```

Remplace `83.x.x.x` par ton adresse. Le scan des 65 535 ports prend plusieurs minutes en 4G. Si tu sors encore par la box (Wi-Fi de la maison oublié sur le PC **ou** sur le téléphone), le script le voit et s'arrête avec le message "you are still on the home network".


<!-- ---------------------------------------------------------------------- -->
#### Et si tu as l'IPv6 ?
{: .no_toc }

Alors cette étape est **indispensable** en IPv6 aussi. En IPv6, il n'y a pas de NAT : chaque appareil de la maison a sa propre adresse publique. Seul le pare-feu IPv6 de la box le protège. Scanner l'IPv4 ne dit rien sur l'IPv6.

**À la maison, relève les adresses IPv6** de la box et des appareils importants (PC, NAS, caméra…) :

* Dans l'interface de la box, la liste des appareils connectés
* ou avec `ipconfig` sur chaque PC : prends la ligne "Adresse IPv6", **pas** "Adresse IPv6 temporaire". L'adresse temporaire change toutes les quelques heures, elle ne servirait à rien le mois suivant.

Les bonnes adresses commencent par `2` ou `3` (par exemple `2a01:…` chez Orange). Celles en `fe80::` sont locales, inutiles ici.

**Depuis le partage de connexion**, vérifie que ta connexion mobile supporte l'IPv6 : `curl.exe -6 ifconfig.me` doit répondre une adresse. Puis :

```powershell
# IPv6 only
& "$HOME\nmap-audits\Invoke-NmapAudit.ps1" -External -PublicIPv6 2a01:xxxx::1, 2a01:xxxx::abcd

# IPv4 and IPv6 in one go
& "$HOME\nmap-audits\Invoke-NmapAudit.ps1" -External -PublicIP 83.x.x.x -PublicIPv6 2a01:xxxx::1, 2a01:xxxx::abcd
```

Les adresses sont séparées par des virgules. En IPv6, le script ne scanne que les 1000 ports les plus courants de chaque appareil, sinon ce serait interminable en 4G. Il s'arrête si ta connexion mobile n'a pas l'IPv6, ou si ton adresse IPv6 actuelle est sur le même réseau que les cibles (tu es encore à la maison).

Ce qu'il faut voir dans le résultat : des ports `filtered` partout sur les appareils. Un appareil derrière la box qui a un port `open` en IPv6, c'est le signal d'alarme : le pare-feu IPv6 de la box le laisse passer. Sauf si ce sont 21, 80, 443 ou 554 : vérifie d'abord avec une adresse qui n'existe pas, comme expliqué dans "[Et l'IPv6 ?]({%link docs/04_windows/028_nmap_windows/nmap_windows_01.md%}#et-lipv6-)", que ce n'est pas le proxy de l'opérateur mobile.


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img11a.webp"
    alt="Audit externe IPv4 lancé avec Invoke-NmapAudit.ps1 : quelques ports open, durée de 1697 secondes"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Premier audit externe : près d'une demi-heure en 4G</figcaption>
</figure>

Bien voir le 1697 secondes tout en bas… Donc pas de panique si ça prend du temps.


<!-- ###################################################################### -->
### Étape 5 : lire le résultat
{: .no_toc }

* **"No difference since the previous audit."** : rien n'a changé. Parfait.
* **Des différences** : elles s'affichent avec des `-` (avant) et des `+` (maintenant). Relis la section "[Suivre le réseau dans le temps]({%link docs/04_windows/028_nmap_windows/nmap_windows.md%}#suivre-le-réseau-dans-le-temps)" pour les interpréter. Le plus souvent, c'est du bruit : un téléphone absent, un libellé de version qui change. Ce qui compte, c'est un **nouveau port ouvert sur un appareil stable**, un **appareil inconnu**, et en externe, **n'importe quel nouveau port `open`**.

Dans le doute, colle le contenu du fichier `.diff.txt` dans Claude.

Si tu veux garder plus d'historique, par exemple les 12 derniers mois, ajoute `-Keep 12`.


<!-- ###################################################################### -->
### Étape 6 : ajouter un rappel dans le calendrier
{: .no_toc }

Crée un événement récurrent, le second lundi du mois par exemple, et colle le texte ci-dessous dans la description. Assure-toi que ton calendrier garde bien la mise en page du message collé. Ce n'est pas le cas avec Google Calendar.

```text
Audit réseau mensuel (Nmap)

1. Audit interne, à la maison
   - PowerShell administrateur (WIN + X puis A)
   - & "$HOME\nmap-audits\Invoke-NmapAudit.ps1"

2. Relever les adresses publiques, à la maison
   - IPv4 : curl.exe -4 ifconfig.me
   - IPv6 (si tu l'as) : adresses de la box et des appareils
     (ipconfig, ligne "Adresse IPv6", pas "temporaire")
     Elles changent rarement : note-les ici une fois pour toutes
     Box : 2a01:…
     NAS : 2a01:…

3. Audit externe, depuis le téléphone
   - Téléphone : couper le Wi-Fi, garder les données mobiles
   - Activer le partage de connexion du téléphone
   - PC : couper le Wi-Fi de la maison, se connecter au téléphone
   - curl.exe -4 ifconfig.me doit afficher une AUTRE adresse
   - IPv6 : curl.exe -6 ifconfig.me doit répondre (sinon pas d'IPv6 en 4G)
   - IPv4 seule :
     & "$HOME\nmap-audits\Invoke-NmapAudit.ps1" -External -PublicIP <IPv4>
   - IPv4 et IPv6 :
     & "$HOME\nmap-audits\Invoke-NmapAudit.ps1" -External -PublicIP <IPv4> -PublicIPv6 <box>, <appareil1>

4. Lire les différences
   - Nouvel appareil inconnu ? Nouveau port ouvert ?
   - IPv6 : un port open sur un appareil derrière la box = alerte
   - Les fichiers sont dans $HOME\nmap-audits\internal, \external et \external6

5. Rebrancher le Wi-Fi de la maison (PC et téléphone)
```

Une vingtaine de minutes par mois, café compris.


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img12.webp"
    alt="Événement Google Agenda récurrent le deuxième lundi du mois, rappel par e-mail la veille, procédure dans la description"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Un rappel mensuel, avec la procédure dans la description</figcaption>
</figure>




----

| Épisode précédent | Épisode suivant |
|:---|---:|
| [← Épisode 01 : Le réseau vu de l'extérieur]({%link docs/04_windows/028_nmap_windows/nmap_windows_01.md%}) | [Retour à l'épisode 00 : Le réseau vu de l'intérieur ↺]({%link docs/04_windows/028_nmap_windows/nmap_windows.md%}) |
