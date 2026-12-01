---
layout: default
lang: en-US
title: "Install Virtual Box"
description: "Install VirtualBox and its Extension Pack on Windows, then run Linux Mint from an ISO in a virtual machine. A short checklist."
image: docs/04_windows/021_virtual_box/assets/image-4.webp
parent: "Windows"
#math: mathjax
date: 2022-12-07 11:45:02
last_modified_date: 2022-12-08 11:53:53
---

# Install Virtual Box

Running Linux Mint in Virtual Box is just an example.  
Of course, you can install any other ISO

## Checklist
* Download Virtual Box for Windows [on this page](https://www.virtualbox.org/wiki/Downloads)
* Download the VirtualBox Extension Pack on [the same page](https://www.virtualbox.org/wiki/Downloads)
* Install Virtual Box on Windows
* Launch Virtual Box

<div align="center">
&nbsp;
<img src="./assets/image-4.webp" alt="Gestionnaire de machines Oracle VM VirtualBox, menu Outils avec les boutons Install et Uninstall" width="600" loading="lazy"/>
&nbsp;
</div>


* In the Tools palette, on the right-hand side, click on the green "+ Install" button and install the Extension Pack
* Download a Mint 21 .iso file [from here](https://www.linuxmint.com/download.php).
    * Obviously, this could be any other ISO (Windows, Debian...)
* In VirtualBox press **CTRL + A** to add a new VM, select the previous .iso file etc.
* Run the VM
    * You will tune the details later
* You may have some issues with the screen resolution but install the OS first
* Once installed reboot the VM
* Once logged in, open the CD and install the Guest Additions (VBox_GAs stands for VirtualBox Guess Additions. See below)

<div align="center">
&nbsp;
<img src="./assets/InstallCD.webp" alt="Bureau de la VM Mint21 dans VirtualBox avec le CD VBox_GAs_7.0.4 des Guest Additions" width="400" loading="lazy"/>
&nbsp;
</div>

* Once installed, you can set the resolution

<div align="center">
&nbsp;
<img src="./assets/SetResolution.webp" alt="Menu Écran virtuel de VirtualBox listant les résolutions, de 640x480 à 1920x1200, et les facteurs d'échelle" width="600" loading="lazy"/>
&nbsp;
</div>

* Voilà !

<div align="center">
&nbsp;
<img src="./assets/Mint21.webp" alt="VM Linux Mint 21 dans VirtualBox à la bonne résolution, un terminal ouvert sur le bureau" width="900" loading="lazy"/>
&nbsp;
</div>