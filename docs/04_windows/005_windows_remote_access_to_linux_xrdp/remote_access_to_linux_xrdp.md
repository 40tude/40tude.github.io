---
layout: default
lang: en-US
title: "Remote access to Linux with XRDP"
description: "Open a graphical session on a Linux box from Windows Remote Desktop with XRDP: install, SSL key group, firewall port 3389, and connection."
image: docs/04_windows/005_windows_remote_access_to_linux_xrdp/assets/image-5.webp
parent: "Windows"
#math: mathjax
date: 2022-12-07 23:52:50
last_modified_date: 2022-12-29 09:45:02
---

# Remote access to Linux with XRDP

## On the Linux Workstation

Open a console

```bash
sudo apt install xrdp -y
sudo systemctl start xrdp
sudo systemctl enable xrdp
sudo systemctl status xrdp

```

[XRDP](https://github.com/neutrinolabs/xrdp) use ``/etc/ssl/private/ssl-cert-snakeoil.key`` which can be read by the members of the "ssl-cert" group.


```bash
sudo adduser xrdp ssl-cert
sudo systemctl restart xrdp

```

Port 3389 must be open on the firewall

```bash
sudo ufw status
sudo ufw allow 3389/tcp
sudo ufw status
```

We need to know the IP address of the Linux box

```bash
ifconfig
```

The 3 lines below might be useful if you plan some testing over ssh or with Putty

```bash
sudo apt install openssh-server
sudo ufw allow 22
sudo systemctl status ssh
```






## On the Windows Workstation

### Linux PC

* Make sure to **log out** from the Linux session

### Windows PC

* Open Remote Access
* Enter the IP address of the Linux box
* In the name field, you may enter your login and save the parameters of the session

<div align="center">
<img src="./assets/image-5.webp" width="450" alt="Windows Remote Desktop Connection dialog with the Linux box IP 192.168.1.44 and the user name philippe filled in" loading="lazy"/>
</div>


On the screen of the remote Linux Workstation

* Type in your password

<div align="center">
<img src="./assets/image-7.webp" width="450" alt="XRDP login window for Mint21-Testing, session Xorg, username philippe, waiting for the password" loading="lazy"/>
</div>


You should then access your Linux login screen. If not, double check, you don't have an open session with the same username on the Linux PC.

<div align="center">
<img src="./assets/image-6.webp" width="450" alt="Linux Mint login screen for the user Philippe, displayed inside the remote desktop window" loading="lazy"/>
</div>


You may need to adjust the zoom. If so, right click in the tittle bar

<div align="center">
<img src="./assets/image-8.webp" alt="Right-click menu of the remote desktop title bar, Zoom submenu open with 150 percent highlighted" width="450" loading="lazy"/>
</div>

Voilà!