---
layout: default
lang: en-US
title: "Linux Mint 21 - Install PowerShell"
description: "Install PowerShell on Linux Mint 21 in a few copy-paste lines, then launch it from a console and check the expected result."
image: docs/05_linux/003_linux_mint_21_install_powershell/assets/image-24.webp
parent: "Linux"
#math: mathjax
date: 2022-12-31 10:51:24
last_modified_date: 2023-01-12 00:20:34
---

# Linux Mint 21 - Install PowerShell

## Expected Result
<div align="center">
<img src="./assets/image-24.webp" alt="Linux Mint terminal: pwsh starts PowerShell 7.3.1, then get-Process lists the Linux processes" width="900" loading="lazy"/>
</div>

## How to

Copy & paste the lines below

```
sudo apt upgrade -y

sudo apt install dirmngr ca-certificates software-properties-common gnupg gnupg2 apt-transport-https curl -y

curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor | sudo tee /usr/share/keyrings/powershell.gpg > /dev/null

echo deb [arch=amd64,armhf,arm64 signed-by=/usr/share/keyrings/powershell.gpg] https://packages.microsoft.com/ubuntu/22.04/prod/ jammy main | sudo tee /etc/apt/sources.list.d/powershell.list

sudo apt update

sudo apt install powershell -y

```

In a console launch Powershell using the command below

```
pwsh
```
