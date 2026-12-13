---
published: true
author: 40tude
lang: fr
layout: default
title: "Nmap sous Windows : auditer son réseau domestique, dedans et dehors - 01"
description: "Scanner son IP publique depuis la 4G comme un attaquant : ports ouverts, anti-scan de la box, IPv6 et proxy transparent de l'opérateur mobile."
image: docs/04_windows/028_nmap_windows/assets/img08a.webp
twitter:
  card: summary_large_image
parent: "Windows"
# nav_order: 36
date:               2026-11-16 12:01:00
# last_modified_date is updated by .git/hooks/pre-commit
last_modified_date: 2026-12-13 18:24:29
---





# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }






## Épisode 01
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **3 épisodes**. Ma box me protège-t-elle vraiment ? On audite le réseau domestique avec Nmap sous Windows 11, d'abord de l'intérieur, puis depuis Internet, comme le ferait un attaquant.
>
> * [Épisode 00]({%link docs/04_windows/028_nmap_windows/nmap_windows.md%}) : installer Nmap, inventorier le réseau local, chercher les services et les failles connues, puis comprendre ce que la box protège vraiment.
> * [Épisode 01]({%link docs/04_windows/028_nmap_windows/nmap_windows_01.md%}) **(tu es ici)** : scanner son adresse publique depuis la 4G, en IPv4 puis en IPv6, déjouer les pièges (anti-scan de la box, proxy de l'opérateur) et corriger dans la box.
> * [Épisode 02]({%link docs/04_windows/028_nmap_windows/nmap_windows_02.md%}) : la conclusion de la série, puis un script PowerShell et un rappel dans le calendrier pour l'audit mensuel.






<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Pour savoir ce que voit Internet, il faut scanner l'IP publique **depuis l'extérieur**, par exemple via le partage 4G/5G d'un téléphone. Ne pas oublier IPv6.
* La box a une protection anti-scan : un résultat bizarre se revérifie avec `-sT`, quelques minutes plus tard.
* Le script `ssl-cert` identifie un service à son certificat. Ici, c'est l'interface d'administration de la Livebox, joignable depuis Internet.
* Depuis la 4G, l'opérateur peut répondre "open" à la place de la cible (21, 80, 443, 554…). Avant de croire un port ouvert, scanner une adresse qui n'existe pas.
* Pour corriger, direction l'interface de la box : redirections de ports, DMZ, UPnP, pare-feu IPv6, administration à distance.



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img08a.webp"
    alt="nmap -Pn -T4 -p- sur l'IP publique : ports 80 et 443 open, 5 ports closed, tout le reste filtered"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Scan complet des 65 535 ports TCP depuis l'extérieur</figcaption>
</figure>







<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}

- TOC
{:toc}



Dans l'[épisode précédent]({%link docs/04_windows/028_nmap_windows/nmap_windows.md%}), on a installé Nmap sous Windows 11 et audité le réseau de l'intérieur : inventaire des appareils, services, failles connues et suivi dans le temps avec `ndiff`. On a aussi vu que la box protège bien par défaut, sauf pour les exceptions qu'on lui a demandées. Reste à le vérifier pour de vrai : sortir de la maison et scanner son adresse publique, comme le verrait Internet.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Partie 2 : le réseau vu de l'extérieur

Scanner depuis chez toi ne montre pas ce que voit Internet. Pour ça, il faut scanner ton adresse IP publique depuis une **autre** connexion. Deux solutions simples :

* partager la connexion 4G ou 5G de ton téléphone avec ton PC
* louer un petit serveur virtuel (VPS) pour quelques euros par mois

Je pars sur la première option, c'est gratuit et on a tous un téléphone dans la poche.


<!-- ###################################################################### -->
### Récupérer tes adresses publiques
{: .no_toc }

Depuis chez toi, connecté normalement, note :

* **Ton adresse IPv4 publique**. Elle est affichée dans l'interface de ta box, ou tu peux la demander à un site comme `ifconfig.me` :

```powershell
curl.exe -4 ifconfig.me
```

<figure style="max-width: 703px; margin: auto; text-align: center;">
<img src="./assets/img07a.webp"
    alt="curl.exe -4 ifconfig.me renvoie l'adresse IPv4 publique, partiellement floutée"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'adresse IPv4 publique, telle qu'Internet la voit</figcaption>
</figure>

Avec une IPv4 dynamique, l'adresse peut changer. Il faut penser à refaire ce relevé juste avant le scan.

* **L'adresse IPv6 de la box** et celles de quelques appareils importants : PC, NAS, caméra… Tu les trouves avec `ipconfig` sur chaque machine (prends la ligne "Adresse IPv6", pas "Adresse IPv6 temporaire"), ou dans la liste des appareils de la box.

```powershell
curl.exe -6 ifconfig.me
```


<!-- ---------------------------------------------------------------------- -->
#### Remarque
{: .no_toc }

Si tu obtiens ceci :

```powershell
curl.exe -6 ifconfig.me
curl: (6) Could not resolve host: ifconfig.me
```

Le message est trompeur. Le DNS fonctionne et `ifconfig.me` a bien une adresse IPv6. Le vrai problème, c'est que ton PC n'a **pas d'adresse IPv6 globale**. Dans ce cas, Windows ne renvoie même pas les adresses IPv6 des sites, et `curl` conclut qu'il ne trouve pas l'hôte.

Pour le vérifier :

```powershell
Get-NetIPAddress -AddressFamily IPv6 | Select-Object InterfaceAlias, IPAddress
Get-NetRoute -AddressFamily IPv6 -DestinationPrefix '::/0'
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img07b.webp"
    alt="Le PC n'a que des adresses IPv6 fe80:: et aucune route par défaut"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le PC n'a que des adresses fe80:: et aucune route ::/0</figcaption>
</figure>


Si tu ne vois que des adresses commençant par `fe80::` (adresses locales au lien) et aucune route `::/0`, il y a deux suspects :

* **La box** ne distribue pas d'IPv6. Sur une Livebox Orange, regarde dans l'interface d'administration (`http://192.168.1.1`), menu Réseau, onglet IPv6. La case "Activer la connectivité IPv6" doit être cochée et un préfixe doit être affiché.


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img07c.webp"
    alt="Livebox, menu Réseau, onglet IPv6 : case Activer la connectivité IPv6 cochée et préfixe affiché"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Côté box, l'IPv6 est bien activé</figcaption>
</figure>


* **La carte réseau du PC** a l'IPv6 désactivé. Vérifie avec :

```powershell
Get-NetAdapterBinding -ComponentID ms_tcpip6 | Select-Object Name, Enabled
```
<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img07d.webp"
    alt="Get-NetAdapterBinding : IPv6 à False sur la carte Wi-Fi, à True sur la carte Ethernet"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Côté PC, c'est la carte Wi-Fi qui a l'IPv6 désactivé</figcaption>
</figure>

Si la carte utilisée (ici `Wi-Fi`) affiche `False`, c'est elle qui bloque. Pour la réactiver, dans un terminal administrateur :

```powershell
Enable-NetAdapterBinding -Name 'Wi-Fi' -ComponentID ms_tcpip6
```

C'est mon cas : la Livebox a bien l'IPv6 activé, mais il est désactivé sur la carte Wi-Fi de mon PC. Je ne vais pas l'activer maintenant : **dans la suite, je reste en IPv4**. Si tu as l'IPv6 chez toi, note quand même les adresses : la logique du scan reste la même. J'ai finalement fait le test IPv6 un peu plus tard, tout est raconté dans la partie "Et l'IPv6 ?" plus bas.


<!-- ###################################################################### -->
### Se placer à l'extérieur
{: .no_toc }

Coupe le Wi-Fi de la maison sur ton PC, puis connecte-le au partage de connexion de ton téléphone. C'est indispensable : si tu restes sur ton réseau, la box répond "de l'intérieur" et le résultat est complètement faussé.

Attention au piège : le **téléphone** ne doit pas être connecté au Wi-Fi de la maison non plus. Sinon il partage ce Wi-Fi au lieu de la 4G/5G, et tu sors toujours par la box (sur les Samsung, c'est l'option "Partage Wi-Fi" du point d'accès). Coupe le Wi-Fi du téléphone, garde les données mobiles, et vérifie depuis le PC que `curl.exe -4 ifconfig.me` n'affiche **plus** l'adresse publique de la maison.

Si tu fais aussi l'IPv6, vérifie que ta connexion mobile en a bien une. C'est généralement le cas chez les opérateurs français. Une fois sur le partage de connexion, un `curl.exe -6 ifconfig.me` qui répond te le confirme.

<figure style="max-width: 482px; margin: auto; text-align: center;">
<img src="./assets/img08.webp"
    alt="Le PC connecté au partage de connexion 4G/5G du téléphone"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Se placer à l'extérieur avec le partage de connexion du téléphone</figcaption>
</figure>


<!-- ###################################################################### -->
### Lancer les scans
{: .no_toc }

Toujours dans un PowerShell administrateur. L'option `-Pn` est importante : une box bien configurée ne répond pas au `ping`, et sans cette option Nmap la croirait éteinte et s'arrêterait là.

```powershell
# Replace with your real public addresses
$ip4 = "83.x.x.x"

# Quick scan of the 1000 most common TCP ports
nmap -Pn -T4 $ip4

# Full scan of all 65535 TCP ports (takes longer)
nmap -Pn -T4 -p- $ip4

# Identify services on the ports found open (example ports)
nmap -Pn -sV -p 80,443,8080 $ip4

# Most common UDP ports (slow)
nmap -Pn -sU --top-ports 50 $ip4

# IPv6 only if you have it: the box itself, then a device behind it
nmap -6 -Pn -T4 2a01:xxxx::1
nmap -6 -Pn -T4 2a01:xxxx::abcd
```

Le scan des 65 535 ports peut prendre un moment sur une connexion mobile. Va te faire un café.



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img08a.webp"
    alt="nmap -Pn -T4 -p- sur l'IP publique : ports 80 et 443 open, 5 ports closed, tout le reste filtered"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Scan complet des 65 535 ports TCP depuis l'extérieur</figcaption>
</figure>

Ce que je lis dans ce résultat :

* **Le nom de la machine.** Nmap affiche le nom inverse de l'adresse, du genre `lfbn-xxx.abo.wanadoo.fr`. Rien de secret, mais ça dit à n'importe qui que c'est une ligne Orange, et même à peu près dans quelle région.
* **`Host is up` malgré `-Pn`.** La box ne répond pas au ping, mais elle répond sur certains ports. Nmap en déduit qu'il y a bien quelqu'un.
* **65 528 ports `filtered`.** C'est l'essentiel : sur presque tous les ports, la box ne répond rien. C'est ce qu'on veut.
* **5 ports `closed`** (53, 113, 1990, 8883, 60000). La box répond "il n'y a rien ici" au lieu de se taire. Ce n'est pas dangereux, mais elle se montre. Ils sont probablement liés aux services d'Orange (DNS, ident, gestion à distance, MQTT…). Je ne peux pas les régler et je les laisse.
* **2 ports `open`** (80 et 443). C'est ce qui doit retenir l'attention. Un serveur web répond depuis Internet. Soit c'est voulu (un NAS ou un serveur que je publie volontairement), soit c'est l'interface de la box ou une redirection oubliée.
* **La durée.** Le scan complet a pris un peu plus de 3 minutes en 4G. C'est raisonnable.

Les 2 ports ouverts sont à vérifier tout de suite avec :

```powershell
nmap -Pn -sV -p 80,443 $ip4
```

Je vois :

```powershell
nmap -Pn -sV -p 80,443 $ip4
Starting Nmap 7.993 ( https://nmap.org ) at 2026-11-17 11:30 +0100
Nmap scan report for lfbn-xxx.abo.wanadoo.fr (83.x.x.x)
Host is up (0.028s latency).

PORT    STATE SERVICE    VERSION
80/tcp  open  http?
443/tcp open  ssl/https?

Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
Nmap done: 1 IP address (1 host up) scanned in 133.08 seconds
```

Cela veut dire que Nmap n'a pas réussi à identifier ces services. Le `?` après `http` et `ssl/https` veut dire qu'il devine d'après le numéro du port : il a trouvé du TLS sur 443, mais aucune signature connue. Il faut donc regarder directement ce qui répond.

```powershell
curl.exe -v --max-time 10 "http://$ip4"
```

```text
* Established connection to 83.x.x.x (83.x.x.x port 80) from 10.x.x.x port 1131
…
curl: (52) Empty reply from server
```

La connexion TCP aboutit puis le serveur la ferme sans rien répondre. Sur 443, c'est pareil : la négociation TLS va jusqu'au bout, ensuite le serveur ferme proprement sans envoyer de page. Quelque chose écoute bien, mais refuse de parler à un inconnu.


<!-- ---------------------------------------------------------------------- -->
#### Remarque : des résultats qui changent d'une minute à l'autre
{: .no_toc }

En relançant un scan juste après, je trouve 443 en `filtered`. Ensuite, avec un scan en connexion complète (`-sT`, comme le ferait un navigateur), 80 et 443 redeviennent `open` :

```powershell
nmap -Pn -sT -p 80,443 --reason $ip4
```

```text
PORT    STATE SERVICE REASON
80/tcp  open  http    syn-ack
443/tcp open  https   syn-ack
```

L'explication la plus probable : la box a une protection anti-scan. Après une rafale de paquets SYN (le scan par défaut de Nmap en administrateur), elle ignore temporairement l'adresse qui scanne. Une vraie connexion, elle, passe. Morale : si un résultat te paraît bizarre, relance avec `-sT` et attends quelques minutes entre deux scans complets.


<!-- ---------------------------------------------------------------------- -->
#### Identifier le service avec son certificat
{: .no_toc }

Sur 443, le serveur présente son certificat pendant la négociation TLS, avant toute authentification. Nmap sait le lire :

```powershell
nmap -Pn -sT -p 443 --script ssl-cert $ip4
```

```text
443/tcp open  https
| ssl-cert: Subject: commonName=xxxxxx-Livebox Fibre-xxxxxxxxxxxx/organizationName=Orange/countryName=FR
| Subject Alternative Name: IP Address:192.168.1.1
| Issuer: commonName=Orange Devices Generic27 CA/organizationName=Orange/countryName=FR
| Not valid before: 2021-01-11T22:41:36
|_Not valid after:  2036-01-11T22:41:36
```

Plus de doute : c'est **la Livebox elle-même**. Le certificat est émis par Orange, au nom de la Livebox, pour l'adresse `192.168.1.1`. C'est celui de son interface d'administration. Ce n'est ni une redirection oubliée ni un appareil de mon réseau.

Le risque est limité, puisque la box ferme la connexion sans rien afficher. Mais l'interface d'administration de la box est joignable depuis Internet, et ce n'est pas idéal : il suffirait d'une faille dans ce service pour que ça devienne un problème. Prochaine étape : vérifier dans l'interface de la Livebox si l'accès à distance est activé (voir plus bas).

Au passage, le certificat donne le modèle de la box et son numéro de série (masqué ici). N'importe qui peut le lire de la même façon.


<!-- ###################################################################### -->
### Et l'IPv6 ?
{: .no_toc }

Plus haut, j'avais dit que je restais en IPv4. Ayé, j'ai trouvé deux minutes pour faire le test en IPv6 avec le PC Windows. Je vais être honnête : je ne l'ai pas réussi du premier coup. Voilà tout ce que j'ai fait, erreurs comprises, parce qu'elles sont instructives.


<!-- ---------------------------------------------------------------------- -->
#### Premier essai : je scanne mon propre PC
{: .no_toc }

Comme l'IPv6 était désactivé sur la carte Wi-Fi du PC, j'ai branché un câble réseau sur la box pour récupérer une adresse IPv6 sur la carte Ethernet. Ensuite, comme pour l'IPv4 : Wi-Fi du téléphone coupé, partage de connexion activé, PC connecté au téléphone en Wi-Fi. Et j'ai scanné l'adresse IPv6 que `ipconfig` me donnait :

```powershell
nmap -6 -Pn -T4 2a01:xxxx:xxxx:xxxx:xxxx:xxxx:xxxx:6969
```

```text
Nmap scan report for 2a01xxxx….ipv6.abo.wanadoo.fr (2a01:xxxx:xxxx:xxxx:xxxx:xxxx:xxxx:6969)
Host is up (0.000084s latency).
Not shown: 996 closed tcp ports (reset)
PORT     STATE SERVICE
135/tcp  open  msrpc
445/tcp  open  microsoft-ds
2179/tcp open  vmrdp
5357/tcp open  wsdapi
```

Au premier coup d'œil, c'est la panique : SMB (445) ouvert sur Internet ! En réalité, ce scan ne veut rien dire :

* **La latence : 84 microsecondes.** À travers la 4G, on est à quelques dizaines de millisecondes. Ici, les paquets ne sont jamais sortis du PC.
* **Les ports** sont ceux de Windows lui-même (RPC, partage de fichiers, Hyper-V, découverte du réseau). Le pare-feu Windows ne filtre pas ce qu'une machine s'envoie à elle-même.
* **L'adresse** était celle de la carte Ethernet du PC, encore branchée à la box. Windows a vu que c'était la sienne et il se répond à lui-même.

Et débrancher le câble n'aurait pas suffi. Dès que le PC quitte la maison, cette adresse n'existe plus, et le scan dirait "filtered" partout simplement parce qu'il n'y a plus personne. **La machine qu'on scanne doit rester à la maison, et celle qui scanne doit en être sortie.** Ce ne peut pas être la même.


<!-- ---------------------------------------------------------------------- -->
#### La bonne configuration
{: .no_toc }

Il faut donc deux machines :

* **La cible : le portable sous Linux**, rallumé et branché **par câble** sur la box. Il reste à la maison et reçoit une adresse IPv6 publique.
* **Le scanneur : le PC Windows**, câble **débranché**, connecté en Wi-Fi au partage de connexion du téléphone. Wi-Fi du téléphone est coupé pour sortir par la 4G/5G.

Sur le portable Linux, `ip -6 addr show scope global` affiche deux adresses en `2a01:…`. Celle marquée `temporary` sert aux connexions sortantes et change régulièrement. L'autre est stable. Les deux font l'affaire pour le test.

Je lance le scan depuis le PC Windows :

```text
setup_target: failed to determine route to 2a01:xxxx:xxxx:xxxx:xxxx:xxxx:xxxx:c918
WARNING: No targets were specified, so 0 hosts scanned.
```

Cette fois, Nmap n'a même pas essayé : le PC n'a aucune route IPv6 pour sortir. Normal, je l'avais écrit moi-même plus haut : **l'IPv6 est désactivé sur la carte Wi-Fi**, et c'est justement par le Wi-Fi que le PC passe par le téléphone. Dans un PowerShell administrateur :

```powershell
# Enable IPv6 on the Wi-Fi adapter
Enable-NetAdapterBinding -Name 'Wi-Fi' -ComponentID ms_tcpip6

# Check: must show an address that is NOT the home prefix
curl.exe -6 ifconfig.me
```

Si `curl.exe -6` échoue alors que l'IPv6 est activé sur la carte, c'est la connexion mobile qui n'en fournit pas. Sur un Samsung, ça se règle dans Paramètres > Connexions > Réseaux mobiles > Noms des points d'accès : le protocole APN doit être sur `IPv4/IPv6`.


<!-- ---------------------------------------------------------------------- -->
#### Le résultat… et le piège de l'opérateur
{: .no_toc }

Cette fois, ça passe :

```text
nmap -6 -Pn -T4 2a01:xxxx:xxxx:xxxx:xxxx:xxxx:xxxx:c918
Nmap scan report for 2a01xxxx….ipv6.abo.wanadoo.fr (2a01:xxxx:xxxx:xxxx:xxxx:xxxx:xxxx:c918)
Host is up (0.035s latency).
Not shown: 996 filtered tcp ports (no-response)
PORT    STATE SERVICE
21/tcp  open  ftp
80/tcp  open  http
443/tcp open  https
554/tcp open  rtsp
```

La latence de 35 ms confirme qu'on passe bien par la 4G. Les 996 ports `filtered` montrent que le pare-feu IPv6 de la box fait son travail. Mais 4 ports ouverts ? Un portable Linux qui serait serveur FTP et serveur vidéo RTSP, ça m'étonne beaucoup.

21, 80, 443 et 554, c'est exactement la liste des ports que certains opérateurs mobiles interceptent avec un **proxy transparent**. C'est un équipement de l'opérateur qui répond "ouvert" à la place de la cible. Pour en avoir le cœur net, je scanne une adresse qui **n'existe pas** dans mon préfixe :

```powershell
nmap -6 -Pn -T4 --reason -p 21,80,443,554 2a01:xxxx:xxxx:xxxx::dead:beef
```

```text
Host is up, received user-set (0.025s latency).

PORT    STATE SERVICE REASON
21/tcp  open  ftp     syn-ack ttl 61
80/tcp  open  http    syn-ack ttl 61
443/tcp open  https   syn-ack ttl 61
554/tcp open  rtsp    syn-ack ttl 61
```

Une machine fantôme avec 4 ports ouverts : c'est donc bien l'opérateur qui répond. Le `ttl 61` le confirme. Un équipement réseau part en général de 64 et chaque routeur retire 1 au passage. La réponse provient de 3 sauts seulement (chez l'opérateur mobile) et pas de ma box à l'autre bout d'Internet.

Conclusion pour l'IPv6 : **le portable Linux est protégé par le pare-feu IPv6 de la box.** Pour les ports 21, 80, 443 et 554, Nmap ne peut rien dire depuis cette connexion mobile, puisque ses paquets n'atteignent jamais la cible. Pour les tester vraiment, il faudrait scanner depuis un autre point d'Internet : un VPN activé sur le PC, la box d'un ami, le bureau…

Et retiens la méthode, elle sert partout : **avant de croire un port `open` vu de l'extérieur, scanne une adresse qui n'existe pas.** Si elle a les mêmes ports ouverts, c'est le réseau qui te ment, pas la cible.

Ça m'oblige aussi à relire honnêtement la partie IPv4 : les ports 80 et 443 "ouverts" de la Livebox sont peut-être, eux aussi, d'abord une réponse du proxy. Cela pourrait expliquer les résultats qui changent d'une minute à l'autre. En revanche, le certificat lu sur 443 est bien celui de la Livebox : derrière le proxy, c'est bien elle qui répond. La conclusion sur l'interface d'administration joignable depuis Internet tient donc toujours. Si tu veux vérifier chez toi, fais le même test en IPv4 sur une adresse publique au hasard (`nmap -Pn --reason -p 21,80,443,554 1.2.3.4`) et compare les TTL.


<!-- ---------------------------------------------------------------------- -->
#### Je garde l'IPv6 sur le Wi-Fi
{: .no_toc }

Le test terminé, je me suis posé la question : je remets le Wi-Fi du PC en IPv4 seul, ou non ? Je le **garde en IPv6**, pour plusieurs raisons :

* **C'est la configuration normale de Windows.** Microsoft déconseille de désactiver l'IPv6, certains composants du système comptent dessus. La carte Ethernet l'avait déjà, c'était la carte Wi-Fi qui faisait exception (un vieux réglage dont je ne me souviens même plus).
* **Le désactiver sur un seul PC ne protège pas la maison.** Le portable Linux, les téléphones, la TV et la box ont tous de l'IPv6. Ce qui les protège, c'est le pare-feu IPv6 de la box, et le test vient de montrer qu'il fait son travail.
* **Mon PC est protégé deux fois** : par le pare-feu de la box, puis par le pare-feu Windows, qui fonctionne aussi bien en IPv6 qu'en IPv4. Sur un Wi-Fi public (hôtel, gare), c'est le profil "Public" du pare-feu Windows qui s'applique en IPv6 comme en IPv4.
* **Ça peut être un peu plus direct** vers les gros services (Google, Microsoft, Netflix…), sans NAT au milieu. Je ne verrai sans doute pas la différence, mais ça ne coûte rien.

Si le test avait montré un vrai port ouvert sur le portable Linux, la bonne réaction n'aurait pas été de couper l'IPv6 sur le PC, mais de corriger le pare-feu IPv6 dans l'interface de la box. C'est la suite.


<!-- ###################################################################### -->
### Corriger dans l'interface de la box
{: .no_toc }

Pour chaque port ouvert que tu n'as pas voulu, va vérifier dans l'interface de la box :

* les **redirections de ports** : supprime celles qui ne servent plus
* la **DMZ** : désactive-la
* l'**UPnP** : coupe-le si tu n'en as pas besoin
* le **pare-feu IPv6** : règle-le pour bloquer les connexions entrantes
* l'**administration à distance** et les **services de partage de fichiers** : désactive-les

Les menus changent d'une box à l'autre, mais on retrouve à peu près toujours ces rubriques dans une section "Réseau", "Pare-feu" ou "NAT/PAT".

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img10.webp"
    alt="Livebox, onglet UPnP : service UPnP IGD activé, aucune redirection en cours"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Les réglages à vérifier dans l'interface de la box</figcaption>
</figure>

Ensuite, refais le scan externe pour confirmer que les corrections ont bien été prises en compte.


<!-- ---------------------------------------------------------------------- -->
#### Mon cas
{: .no_toc }

J'ai fait le tour des onglets de la Livebox :

* **NAT/PAT** : aucune redirection de port.
* **DMZ** : désactivée.
* **Accès à distance** : je n'ai trouvé aucune option qui permette de fermer les ports 80 et 443 vus de l'extérieur. C'est un service de la box elle-même, sans doute utilisé par Orange (application, assistance). Il ferme la connexion à tout inconnu. Je le constate, je ne peux pas le régler, je vis avec.
* **UPnP** : "Activer le service UPnP IGD" est coché.

Pour l'UPnP, je le **garde**. Je l'avoue, c'est surtout par flemme. Si j'avais un peu de temps et si j'étais un gars sérieux, je ferais ça :

1. Décocher l'UPnP IGD
1. Attendre quelques minutes (l'anti-scan…) puis refaire le scan externe, pour vérifier que rien n'a bougé côté Internet
1. Vivre quelques jours comme ça : visio, jeux en ligne, consoles, NAS, appareils connectés…
1. Si rien ne casse, le laisser désactivé. Si un appareil en a vraiment besoin, créer une redirection de port à la main pour lui seul plutôt que de laisser n'importe quel appareil du réseau ouvrir des ports tout seul

Pourquoi ça vaut le coup ? Parce que l'UPnP, c'est exactement le scénario de la partie "[Pourquoi l'intérieur compte quand même]({%link docs/04_windows/028_nmap_windows/nmap_windows.md%}#pourquoi-lintérieur-compte-quand-même)" : un appareil infecté derrière la box peut demander lui-même l'ouverture d'un port, sans rien te demander. Et ça, le scan externe ne le verra que le jour où ça arrive.


<!-- ###################################################################### -->
### Deux précautions
{: .no_toc }

* Ne scanne que **ta propre** adresse. Je sais, je me répète.
* Évite les scans trop agressifs (`-T5`, scans massifs en boucle) sur le réseau mobile, ton opérateur pourrait couper ta connexion. Les réglages ci-dessus suffisent largement. Et attends quelques minutes entre deux scans complets, sinon la protection anti-scan de la box peut fausser les résultats.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

Le diagnostic est fait, à l'intérieur comme à l'extérieur. Mais un audit ne vaut que s'il est refait de temps en temps. L'[épisode 02]({%link docs/04_windows/028_nmap_windows/nmap_windows_02.md%}) conclut la série et propose un script PowerShell qui fait tout ça en une commande, plus un rappel mensuel dans le calendrier.





----

| Épisode précédent | Épisode suivant |
|:---|---:|
| [← Épisode 00 : Le réseau vu de l'intérieur]({%link docs/04_windows/028_nmap_windows/nmap_windows.md%}) | [Épisode 02 : L'audit mensuel →]({%link docs/04_windows/028_nmap_windows/nmap_windows_02.md%}) |
