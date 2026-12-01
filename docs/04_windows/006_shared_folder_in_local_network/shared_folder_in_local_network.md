---
layout: default
lang: en-US
title: "Shared folders in local network"
description: "Share Public folders between Windows 11, Windows 10 and Linux PCs at home, without NAS, cloud or email: private network, sharing and discovery options."
image: docs/04_windows/006_shared_folder_in_local_network/assets/image-40.webp
parent: "Windows"
#math: mathjax
date: 2023-01-09 11:59:50
last_modified_date: 2023-01-12 00:20:10
---

# Shared folders in local network

## Introduction
In a personal context, we have several networked PCs. We want to implement Public directories on each machine to be able to share documents without having to go through the NAS, the cloud, or emails. PCs run Win11 22H2, Win10 22H2 and Linux

## Check that the network is private - PowerShell

* Open an elevated Terminal (AKA run as **Administrator)**
* **WIN + X,  I**
  + This means press 'WIN' key and 'x' key simultaneously. Then press 'i' key.
  + I will not list that step in the next PowerShell sections.
* Get-NetConnectionProfile
* Note the InterfaceIndex (third line).
  + It will be useful if you need to set the network private

```
PS C:\Users\phili> Get-NetConnectionProfile

Name                     : Livebox-AAE0
InterfaceAlias           : Ethernet
InterfaceIndex           : 21
NetworkCategory          : Private
DomainAuthenticationKind : None
IPv4Connectivity         : Internet
IPv6Connectivity         : Internet
```



## Check that the network is private - Win11

* **WIN + I**
  + This means press 'WIN' key and 'i' key simultaneously

<div align="center">
<img src="./assets/image-40.webp" alt="Windows 11 Settings, System page of the PC 5PRO-PHILIPPE, with Network and Internet in the left menu" width="900" loading="lazy"/>
</div>


* Network and Internet (on the left hand side)
* Properties

<div align="center">
<img src="./assets/image-41.webp" alt="Windows 11 Network and Internet page, the Ethernet Properties link framed in red shows Private network" width="900" loading="lazy"/>
</div>





## Check that the network is private - Win10

* **WIN + I**
  + This means press 'WIN' key and 'i' key simultaneously

<div align="center">
<img src="./assets/Win10-System.webp" alt="Windows 10 Settings home page with the Network and Internet tile in the top right corner" width="900" loading="lazy"/>
</div>


* Network and Internet
* Check the status of the network at the top of the window

<div align="center">
<img src="./assets/image-47_1.webp" alt="Windows 10 network status page, the Livebox Wi-Fi network shown as a private network, framed in red" width="900" loading="lazy"/>
</div>




## 2 - Set the network to private - PowerShell

* If needed

```
PS C:\Users\phili> Set-NetConnectionProfile -InterfaceIndex 21 -NetworkCategory Private
```

* Double check the updated network category calling Get-NetConnectionProfile.

## 3.1 - Set the sharing and discovery option correctly - Win11

* Reach the Network and Internet settings
  + **WIN + I**
  + Network and Internet
* Select Advanced parameters

<div align="center">
<img src="./assets/image-42.webp" alt="Windows 11 Network and Internet page with Advanced network settings framed in red at the bottom" width="900" loading="lazy"/>
</div>


* Select Advanced Sharing Parameters

<div align="center">
<img src="./assets/image-43.webp" alt="Windows 11 Advanced network settings, Advanced sharing settings framed in red under Other settings" width="900" loading="lazy"/>
</div>


There are 3 sections on the next page. Unfold each of them and copy the setting here-below.

### 1 - Private Networks

<div align="center">
<img src="./assets/image-44.webp" alt="Windows 11 advanced sharing settings for private networks: network discovery and file and printer sharing turned on" width="900" loading="lazy"/>
</div>


Network discovery is mandatory since we want our PC to be visible for the other PC.

### 2 - Publics Networks

<div align="center">
<img src="./assets/image-45.webp" alt="Windows 11 advanced sharing settings for public networks: network discovery and file and printer sharing turned off" width="900" loading="lazy"/>
</div>


Nothing is shared on public network.

### 3 - All Networks

<div align="center">
<img src="./assets/image-46.webp" alt="Windows 11 settings for all networks: public folder sharing on, 128-bit encryption, password protected sharing off" width="900" loading="lazy"/>
</div>


The last parameter should be set if and only if you want to ask the users to enter their Id and Password otherwise leave it unset. In my case I do not set the parameter since the public directories are supposed to be shared between all the members of the private network. If we want to share specific directory with specific people, we can easily, do it with others means.




## Set the sharing and discovery option correctly - Win10

* Reach the Network and Internet settings
  + **WIN + I**
  + Network and Internet
* Select Network and Sharing

<div align="center">
<img src="./assets/Win10-Partage-1.webp" alt="Windows 10 network status page with Network and Sharing Center framed in red" width="900" loading="lazy"/>
</div>


* Left hand side
* Select Modify advanced sharing parameters

<div align="center">
<img src="./assets/Win10-Centre-Reseau.webp" alt="Windows 10 Network and Sharing Center, Change advanced sharing settings link framed in red on the left" width="900" loading="lazy"/>
</div>


There are 3 sections on the next page. Unfold each of them and copy the setting here-below.

### 1 - Private Networks

<div align="center">
<img src="./assets/Win10-Private.webp" alt="Windows 10 advanced sharing settings, private profile: network discovery and file and printer sharing turned on" width="900" loading="lazy"/>
</div>


Network discovery is mandatory since we want our PC to be visible for the other PC.

### 2 - Public Networks

<div align="center">
<img src="./assets/Win10-Public.webp" alt="Windows 10 advanced sharing settings, guest or public profile: network discovery and file and printer sharing turned off" width="900" loading="lazy"/>
</div>


Nothing is shared on public network.

### 3 - All Networks

<div align="center">
<img src="./assets/Win10-All.webp" alt="Windows 10 settings for all networks: public folder sharing on, 128-bit encryption, password protected sharing off" width="900" loading="lazy"/>
</div>


The last parameter should be set if and only if you want to ask the users to enter their Id and Password otherwise leave it unset. In my case I do not set the parameter since the public directories are supposed to be shared between all the members of the private network. If we want to share specific directory with specific people, we can easily, do it with others means.











## Use cases

Repeat the process on the other PC and you should be good to go.

In the example below, SURF-PHILIPPE is a remote PC and 5PRO-PHILIPPE is my local machine.

First, note that there is a 'Public' directory under Users in your local machine

<div align="center">
<img src="./assets/image-48.webp" alt="File Explorer on the local C: drive, Users folder containing the phili and Public folders" width="900" loading="lazy"/>
</div>


The 'Public' directory is pre-populated with sub-directories whose names help to dispatch the kind of documents to be shared. Obviously, there is no restriction, and you can add your own subdirectories.

<div align="center">
<img src="./assets/image-49.webp" alt="Public folder of the local machine with its Documents, Images, Musique, Telechargements and Videos subfolders" width="900" loading="lazy"/>
</div>


Now, if I browse the local network and reach the PC named SURF-PHILIPPE. I'm asked an ID and password. I type one letter in the ID and click OK. In fact, to access the Public directory, the ID is not mandatory.

<div align="center">
<img src="./assets/image-51.webp" alt="Windows Security dialog asking for network credentials, user name and password, to connect to a remote PC" loading="lazy"/>
</div>


I can now reach the 'Users' directory...

<div align="center">
<img src="./assets/image-47.webp" alt="File Explorer, Network, SURF-PHILIPPE: the remote PC exposes a shared Users folder" width="900" loading="lazy"/>
</div>


and I the 'Public' sub-directory. For example, I can visit the Public Documents sub-directory.

<div align="center">
<img src="./assets/image-50.webp" alt="Public Documents folder of the remote PC SURF-PHILIPPE, containing a shared text file" width="900" loading="lazy"/>
</div>



## Linux

To learn more about the use case with a Linux remote PC you should [read that page]({%link docs/05_linux/006_shared_folder_in_windows_home_network/shared_folder_in_windows_home_network.md%}).

