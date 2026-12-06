---
author: 40tude
lang: fr
layout: default
title: "Installer un Raspberry Pi en 2026"
description: "Checklist 2026 : Raspberry Pi OS Lite sur microSD avec Raspberry Pi Imager, sans écran, puis connexion SSH par clé depuis Windows 11 et PowerShell 7."
image: docs/05_linux/017_installation_raspberry_2026/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Linux"
# nav_order: 36
# It is better to not include mathjax by default
# math: mathjax
date:               2026-12-06 09:23:41
# last_modified_date is updated by tools/hooks/pre-commit
# last_modified_at (Google "dateModified") is copied from it at build time by _plugins/last_modified_at.rb: do not add it here
last_modified_date: 2026-12-06 10:33:06
---



# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Raspberry Pi OS Lite (64-bit), flashé avec Raspberry Pi Imager, sans écran ni clavier sur le Pi.
* Tout se règle dans Imager avant l'écriture : nom d'hôte, utilisateur, Wi-Fi, SSH.
* Connexion depuis Windows 11 avec `ssh rpi`, par **clé ed25519**, puis connexion par mot de passe désactivée.
* Une carte microSD et un lecteur USB 3 corrects font gagner beaucoup de temps.
* La version de 2020 (Raspbian, Etcher, PuTTY, VNC) de ce billet est toujours [là]({%link docs/05_linux/007_installation_raspberry/installation_raspberry.md%}).


<figure style="max-width: 600px; margin: auto; text-align: center;">
<img
    src="./assets/img00.webp"
    alt="Raspberry Pi Imager, écran Écriture terminée : Raspberry Pi 4, Raspberry Pi OS Lite 64-bit, nom d'hôte, localisation, compte, Wi-Fi et SSH configurés"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Raspberry Pi Imager : la carte est prête.</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 1. Identifier le modèle

- Pi 4 : 2 ports micro-HDMI, alim USB-C (5 V / 3 A), ports USB bleus (USB 3).
- Pi 3 : 1 port HDMI normal, alim micro-USB.
- Le mien : **Raspberry Pi 4 Model B Rev 1.5** (vérifié avec `cat /proc/device-tree/model`, voir l'étape 7).
- Il faut aussi une carte microSD (16 Go ou plus, classe A1 de préférence) et un lecteur de carte pour le PC.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 2. Image recommandée : Raspberry Pi OS Lite (64-bit)

C'est une Debian officiellement adaptée au Pi, sans interface graphique (Bookworm, ou Trixie / Debian 13 pour les versions récentes : vérifier avec `cat /etc/os-release`). Elle marche sur les Pi 3 et 4 et c'est la plus simple à prendre en main. Une Debian "pure" ou Ubuntu Server fonctionnent aussi, mais avec moins de confort côté matériel.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 3. Flasher la carte avec Raspberry Pi Imager

- Sous PowerShell :

```powershell
winget install RaspberryPiFoundation.RaspberryPiImager
```

- Dans Imager : Appareil = Raspberry Pi 4.

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img01.webp" alt="Raspberry Pi Imager 2.0.12, étape Appareil : Raspberry Pi 4 sélectionné parmi les Pi 5, 4, 3, 2 et 1" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>Choisir l'appareil.</figcaption>
</figure>

- OS = *Raspberry Pi OS (other) > Lite 64-bit*.

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img02.webp" alt="Raspberry Pi Imager, étape OS : Raspberry Pi OS Lite (64-bit), portage de Debian Trixie sans bureau, sélectionné" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>Choisir Raspberry Pi OS Lite (64-bit).</figcaption>
</figure>

- Insérer le lecteur USB avec la carte et la choisir.

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img03.webp" alt="Raspberry Pi Imager, étape Stockage : Generic STORAGE DEVICE USB Device de 31,4 Go sélectionné, disques système exclus" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>Choisir la carte microSD.</figcaption>
</figure>

- Personnaliser l'image avant d'écrire la carte (bouton **Edit settings**, ou étapes de l'assistant dans Imager 2.x). C'est l'étape la plus importante :
    - nom d'hôte, par ex. `rpi`
    - utilisateur et mot de passe (`philippe` et un mot de passe solide)
    - Wi-Fi (SSID, mot de passe, pays = FR), sauf si vous branchez un câble Ethernet
    - fuseau horaire Europe/Paris, clavier fr
    - Services : **activer SSH**. Par mot de passe pour commencer, ou directement en mode "clé publique" en collant le contenu de `rpi.pub` (voir l'étape 6)
    - Activer (ou non) Raspberry Pi Connect

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img04.webp" alt="Raspberry Pi Imager, Personnalisation : interrupteur Activer Raspberry Pi Connect désactivé" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>Dernière étape de la personnalisation : Raspberry Pi Connect.</figcaption>
</figure>

- Écrire l'image et aller prendre un café.

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img05.webp" alt="Raspberry Pi Imager, Écrire l'image : résumé avant écriture, nom d'hôte, localisation, compte, Wi-Fi et SSH à appliquer" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>Le résumé avant d'écrire.</figcaption>
</figure>

Mon débit est faible car la microSD n'est pas top, top.

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img06.webp" alt="Raspberry Pi Imager, écriture à 14 %, limitée par la vitesse du périphérique de stockage à 10 MB/s" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>10 MB/s en écriture.</figcaption>
</figure>

En plus le lecteur de la microSD est au format USB 2.0.

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img07.webp" alt="Raspberry Pi Imager, vérification à 32 % à 17 MB/s" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>17 MB/s en vérification.</figcaption>
</figure>

Ça va mieux avec un lecteur USB 3.1 et une nouvelle microSD UHS-I (voir [Un point sur les cartes microSD]({%link docs/99_divers/001_cartes_micro_sd/cartes_micro_sd.md%})).

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img08.webp" alt="Raspberry Pi Imager, vérification à 16 % à 82 MB/s avec le lecteur USB 3.1 et la nouvelle carte" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>82 MB/s en vérification avec le nouveau matériel.</figcaption>
</figure>

À la fin on voit l'écran **Écriture terminée** (voir l'image en haut de page). La carte est éjectée automatiquement.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 4. Premier démarrage

* Insérer la carte dans le bon sens, brancher l'alimentation (et l'Ethernet si vous l'utilisez).
* Attendre moins d'une minute.
* La LED verte (activité) doit clignoter.
    * Si la LED rouge clignote ou s'éteint, c'est que l'alimentation est trop faible.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 5. Trouver le Pi et s'y connecter depuis Win11 (PowerShell 7)

`WIN+X, I` pour ouvrir un terminal.

```powershell
ping rpi.local
```

<figure style="max-width: 700px; margin: auto; text-align: center;">
<img src="./assets/img09.webp" alt="PowerShell : ping rpi.local, quatre réponses sur une adresse IPv6 masquée, temps de 12 à 201 ms, 0 % de perte" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>Le Pi répond (adresse IPv6 masquée).</figcaption>
</figure>

```powershell
ssh philippe@rpi.local
```

- À la première connexion, SSH demande de valider l'empreinte du Pi : répondre `yes`.

<figure style="max-width: 700px; margin: auto; text-align: center;">
<img src="./assets/img10.webp" alt="PowerShell : ssh philippe@rpi.local, authenticité de l'hôte inconnue, empreinte ED25519 affichée, demande de confirmation yes/no" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>Première connexion : valider l'empreinte du Pi.</figcaption>
</figure>

- Si `rpi.local` ne répond pas, chercher l'adresse IP dans l'interface de la box (liste des appareils), puis lancer `ssh philippe@192.168.x.y`.
- Le client OpenSSH est déjà intégré à Windows 11.

<figure style="max-width: 700px; margin: auto; text-align: center;">
<img src="./assets/img11.webp" alt="PowerShell : empreinte acceptée, mot de passe saisi, bannière Debian 6.18.60 aarch64 et invite philippe@rpi" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>On est sur le Pi.</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 6. Se connecter par clé SSH (`ssh rpi`)

<!-- ###################################################################### -->
### 6.1 Générer la clé
{: .no_toc }

`WIN+X, I` pour ouvrir un terminal.

```powershell
ssh-keygen -t ed25519 -f $HOME\.ssh\rpi -C "philippe@rpi"
```

`-f` avec un chemin complet place directement `rpi` et `rpi.pub` dans `.ssh`. Une passphrase est recommandée (voir 6.5).

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img12.webp" alt="PowerShell : ssh-keygen -t ed25519, clés enregistrées dans C:\Users\phili\.ssh\rpi et rpi.pub, empreinte SHA256 et randomart" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>Génération de la paire de clés.</figcaption>
</figure>

{: .warning }
> Si, à la question de `ssh-keygen` sans `-f`, on tape juste un nom de fichier (`rpi` ici), c'est un chemin relatif au dossier courant (ici mon répertoire utilisateur, `C:\Users\phili` aka `$HOME`). Il faut alors déplacer les fichiers :
>
> ```powershell
> Move-Item $HOME\rpi, $HOME\rpi.pub $HOME\.ssh\
> ```


<!-- ###################################################################### -->
### 6.2 Copier la clé publique sur le Pi
{: .no_toc }

Depuis le terminal du PC :

```powershell
Get-Content $HOME\.ssh\rpi.pub | ssh philippe@rpi.local "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

Le mot de passe du Pi est demandé une dernière fois ("à l'amitié, l'amour, la joie"...).


<!-- ###################################################################### -->
### 6.3 Créer le fichier config
{: .no_toc }

Sur le PC, créer `$HOME\.ssh\config` (sans extension) :

```powershell
New-Item $HOME\.ssh\config
```

L'éditer (`edit $HOME\.ssh\config`) avec :

```text
Host rpi rpi.local
    HostName rpi.local
    User philippe
    IdentityFile ~/.ssh/rpi
    IdentitiesOnly yes
```

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img13.webp" alt="Éditeur edit dans le terminal : fichier config avec Host rpi rpi.local, HostName, User philippe, IdentityFile ~/.ssh/rpi et IdentitiesOnly yes" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>Le fichier config dans l'éditeur edit.</figcaption>
</figure>

- `Host rpi rpi.local` : le bloc s'applique aux deux noms, donc `ssh rpi` et `ssh philippe@rpi.local` utilisent tous les deux la clé `rpi`.
- `IdentitiesOnly yes` force SSH à n'utiliser que la clé `rpi`.


<!-- ###################################################################### -->
### 6.4 Tester
{: .no_toc }

```powershell
ssh rpi
```

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img14.webp" alt="PowerShell : copie de rpi.pub sur le Pi, création et édition du fichier config, puis ssh rpi ouvre une session sans mot de passe (adresse IPv6 masquée)" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>Copie de la clé, fichier config, puis ssh rpi.</figcaption>
</figure>

Quitter avec `exit`.

La connexion doit se faire sans mot de passe du Pi (seule la passphrase de la clé est demandée, si vous en avez mis une).


<!-- ###################################################################### -->
### 6.5 Optionnel : ne plus retaper la passphrase
{: .no_toc }

* À faire une seule fois.
* Dans un PowerShell **administrateur** (`WIN+X, A`) :

```powershell
Get-Service ssh-agent | Set-Service -StartupType Automatic
Start-Service ssh-agent
```

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img15.webp" alt="PowerShell administrateur : Get-Service ssh-agent passé en démarrage automatique, puis Start-Service ssh-agent" style="max-width: 100%; height: auto;" loading="lazy"/>
<figcaption>Démarrer ssh-agent (PowerShell administrateur).</figcaption>
</figure>

Puis dans un terminal **normal** :

```powershell
ssh-add $HOME\.ssh\rpi
```

Résultat attendu de la dernière commande :

```text
Identity added: C:\Users\phili\.ssh\rpi (philippe@rpi)
```


<!-- ###################################################################### -->
### 6.6 Désactiver la connexion par mot de passe
{: .no_toc }

Seulement une fois que `ssh rpi` fonctionne. Garder une session ouverte pendant le test.

Se connecter sur le Pi :

```powershell
ssh rpi
```

Une fois la session ouverte sur le Pi :

```bash
echo "PasswordAuthentication no" | sudo tee /etc/ssh/sshd_config.d/01-no-password.conf
sudo systemctl restart ssh
sudo sshd -T | grep -i passwordauth
```

Résultat attendu de la dernière commande :

```text
passwordauthentication no
```

Pourquoi `01-` : Imager crée souvent `50-cloud-init.conf` avec `PasswordAuthentication yes`. Les fichiers de `sshd_config.d` sont lus par ordre alphabétique et, pour sshd, la **première** valeur lue l'emporte. Un fichier nommé `no-password.conf` serait lu après `50-cloud-init.conf` et ignoré. Si l'ancien fichier existe, le supprimer : `sudo rm /etc/ssh/sshd_config.d/no-password.conf`.

Depuis un **autre** terminal du PC (`CTRL + SHIFT + '` dans Terminal Windows) :

```powershell
ssh rpi
```

Résultat attendu : connexion sans mot de passe (bannière Debian, puis invite `philippe@rpi`).

Depuis un **autre** terminal du PC :

```powershell
ssh -o PubkeyAuthentication=no philippe@rpi.local
```

Résultat attendu (cette commande interdit la clé, donc le refus prouve que le mot de passe est bien désactivé) :

```text
philippe@rpi.local: Permission denied (publickey).
```

Observé le 2026-12-02 : les deux résultats ci-dessus sont conformes. Noyau du Pi : `6.18.65+rpt-rpi-v8` (aarch64).

Remarque : `ssh philippe@rpi.local` (sans passer par l'alias) ne trouve la clé `rpi` que grâce à la ligne `Host rpi rpi.local` du fichier config (6.3). Sans elle, cette commande est refusée avec le même `Permission denied (publickey)`.


<!-- ###################################################################### -->
### 6.7 Sauvegarder les clés
{: .no_toc }

Copier `config`, `rpi` et `rpi.pub` dans le coffre-fort personnel OneDrive (Windows 11). Le déverrouiller d'abord (icône OneDrive ou explorateur), puis :

```powershell
$vault = "$env:OneDrive\Coffre-fort\.ssh"
New-Item -ItemType Directory -Force $vault | Out-Null
Copy-Item $HOME\.ssh\config, $HOME\.ssh\rpi, $HOME\.ssh\rpi.pub $vault
```

Restauration sur un nouveau PC : recopier les 3 fichiers du coffre-fort dans `$HOME\.ssh\`.

- La clé privée `rpi` ne doit jamais aller dans une note non chiffrée, ni dans un dépôt Git.
- `config` et `rpi.pub` ne sont pas secrets.


<!-- ###################################################################### -->
### 6.8 Si la carte est reflashée
{: .no_toc }

Le Pi change d'empreinte et SSH refuse la connexion ("REMOTE HOST IDENTIFICATION HAS CHANGED"). Effacer l'ancienne empreinte, puis recopier la clé publique (6.2) :

```powershell
ssh-keygen -R rpi.local
```




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 7. Une fois connecté

`CTRL + SHIFT + '` puis `ssh rpi`.

```bash
sudo apt update && sudo apt full-upgrade -y
cat /proc/device-tree/model   # exact Pi model
cat /etc/os-release           # OS version
```

- Réserver une IP fixe pour le Pi dans la box (bail DHCP).
- Optionnel : installer `unattended-upgrades` pour les mises à jour de sécurité automatiques.
- Optionnel : installer Tailscale pour accéder au Pi depuis l'extérieur de la maison.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 8. Fin de la récré

```bash
sudo poweroff    # shut down (same as sudo shutdown now)
sudo reboot      # restart
```

Avant de débrancher l'alimentation, attendre que la LED verte ne clignote plus.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliographie

* [Raspberry Pi Imager](https://www.raspberrypi.com/software/){:target="_blank"}
* [Un point sur les cartes microSD]({%link docs/99_divers/001_cartes_micro_sd/cartes_micro_sd.md%})
* [Installer Configurer Raspberry (version 2020)]({%link docs/05_linux/007_installation_raspberry/installation_raspberry.md%})
