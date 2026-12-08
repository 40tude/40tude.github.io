---
published: true
author: 40tude
lang: en-US
layout: default
title: "Install VirtualBox"
description: "Install VirtualBox and its Extension Pack on Windows, then run Linux Mint from an ISO in a virtual machine. A short checklist."
image: docs/04_windows/021_virtual_box/assets/img00.webp
twitter:
  card: summary_large_image
parent: "Windows"
# It is better to not include mathjax by default
# math: mathjax
date: 2022-12-07 11:45:02
# last_modified_date is updated by tools/hooks/pre-commit
# last_modified_at (Google "dateModified") is copied from it at build time by _plugins/last_modified_at.rb: do not add it here
last_modified_date: 2026-12-08 11:01:13
---

# Install VirtualBox
{: .no_toc }

{{ page.description }}
{: .lead }

<!-- The first img is NOT lazy -->
<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img00.webp"
    alt="The VirtualBox logo: a blue and white cube on a pedestal, labeled Oracle and VirtualBox"
    style="max-width: 100%; height: auto;"
/>
<figcaption>A whole Linux machine, safely packed in a box on our Windows PC.</figcaption>
</figure>

Running Linux Mint in VirtualBox is just an example. Of course, we can install any other ISO.

{: .note }
> This checklist dates from December 2022 (VirtualBox 7.0, Linux Mint 21, Windows 10). The steps are still the same today, only the version numbers change.

## Checklist

* Download VirtualBox for Windows [on this page](https://www.virtualbox.org/wiki/Downloads){:target="_blank"}
* Download the VirtualBox Extension Pack from [the same page](https://www.virtualbox.org/wiki/Downloads){:target="_blank"}
* Install VirtualBox on Windows
* Launch VirtualBox

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/image-4.webp"
    alt="VirtualBox Manager window (French UI), Tools section with the Install and Uninstall buttons on the right"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The Tools palette: the green "+ Install" button adds the Extension Pack.</figcaption>
</figure>

* In the Tools palette, on the right-hand side, click on the green "+ Install" button and install the Extension Pack
* Download a Mint 21 `.iso` file [from here](https://www.linuxmint.com/download.php){:target="_blank"}
    * Obviously, this could be any other ISO (Windows, Debian...)
* In VirtualBox, press **CTRL + N** to create a new VM, select the previous `.iso` file, etc.
* Run the VM
    * We will tune the details later
* We may have some issues with the screen resolution, but install the OS first
* Once installed, reboot the VM
* Once logged in, open the CD and install the Guest Additions (VBox_GAs stands for VirtualBox Guest Additions, see below)

<figure style="max-width: 400px; margin: auto; text-align: center;">
<img src="./assets/InstallCD.webp"
    alt="Mint 21 VM desktop in VirtualBox showing the VBox_GAs_7.0.4 Guest Additions CD icon"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The Guest Additions CD, mounted on the VM desktop.</figcaption>
</figure>

* Once the Guest Additions are installed, we can set the resolution

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/SetResolution.webp"
    alt="VirtualBox Virtual Screen menu (French UI) listing resolutions from 640x480 to 1920x1200 and scale factors"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>With the Guest Additions, the VM resolution can be picked from the View menu.</figcaption>
</figure>

* Voilà!

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/Mint21.webp"
    alt="Linux Mint 21 VM in VirtualBox at full resolution, with a terminal open on the desktop"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Linux Mint 21 up and running in its VirtualBox window.</figcaption>
</figure>
