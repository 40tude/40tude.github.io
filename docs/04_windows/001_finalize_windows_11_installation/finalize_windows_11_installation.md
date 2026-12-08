---
layout: default
lang: en-US
title: "Finalize Windows 11 installation"
description: "After a fresh Windows 11 install: the software I add from the command line with Chocolatey or winget, Nerd Fonts, Oh My Posh, and a monthly update routine."
parent: "Windows"
nav_order: 3
#math: mathjax
date: 2023-11-05 11:44:55
last_modified_date: 2026-12-08 10:13:52
image: docs/04_windows/001_finalize_windows_11_installation/assets/img00.webp
---



# Finalize Windows 11 installation

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="A monitor showing a terminal next to the Windows logo, surrounded by app icons: Chrome, VS Code, Git, Linux, PowerShell, Docker, Python, Office, USB key and SumatraPDF"
    style="max-width: 100%; height: auto;"
/>
<figcaption>A fresh Windows 11 is only the starting point: the rest comes from the command line.</figcaption>
</figure>

## Prelude

First, read this page: [Install Windows 11 with a USB key]({% link docs/04_windows/000_install_windows_11_with_a_usb_key/install_windows_11_with_a_usb_key.md %}){:target="_blank"}

* Indeed, below, I assume [Chocolatey](https://chocolatey.org/){:target="_blank"} is up and running
* [winget](https://learn.microsoft.com/en-us/windows/package-manager/winget/){:target="_blank"} ships with Windows 11 (it is part of the "App Installer"), so there is nothing to install. For each software, I give the `choco` command and, when it exists, the `winget` equivalent. Pick **one** of the two, not both.
* Most of the software installations are done in Windows Terminal using CLI

## Installations

### Open an Admin Terminal

`WIN + X, A` then:

```powershell
Set-ExecutionPolicy RemoteSigned
Update-Help
```

### Chrome

To tell the truth, in 2026 I no longer use Chrome, only Edge.

```powershell
choco install googlechrome -y
# or
winget install --id Google.Chrome -e
```

### MesloLGM Nerd Font

* [https://www.nerdfonts.com/font-downloads](https://www.nerdfonts.com/font-downloads){:target="_blank"}

* Download Meslo, unzip, select the fonts, right click, install

* Once Oh My Posh is installed (see below), this one-liner does the same job:

```powershell
oh-my-posh font install meslo
```

* Within Windows Terminal, go to Settings, select MesloLGM Nerd Font

### Oh My Posh

* [Read this page]({%link docs/04_windows/016_oh_my_posh/Oh_My_Posh.md%}){:target="_blank"} (FR).

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force; Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://ohmyposh.dev/install.ps1'))
# or
winget install --id JanDeDobbeleer.OhMyPosh -e --source winget
```

Later, to update Oh My Posh, use the same command (or `winget upgrade --id JanDeDobbeleer.OhMyPosh` if you installed it with winget).

### VS Code

```powershell
choco install vscode -y
# or
winget install --id Microsoft.VisualStudioCode -e
```


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img01.webp"
    alt="The blue Windows 11 logo: a four-pane window next to the Windows 11 wordmark"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Halfway there: the editor is in place, now the developer tools.</figcaption>
</figure>


### Git

```powershell
choco install git -y
# or
winget install --id Git.Git -e

Update-SessionEnvironment                   # update environment variables (choco only, otherwise open a new terminal)
git config --global user.name "Xxxx YYYYY"
git config --global user.email xxx.yyy@gmail.com
git config --global core.editor "code --wait"
git config --list
```

### Windows Subsystem for Linux

```powershell
wsl --install
```

* Reboot the host

### PowerShell (!= Windows PowerShell)

* If the difference between both is not yet clear, read [this page]({%link docs/04_windows/027_powershell_101/powershell_101.md%}){:target="_blank"}, this may help.

```powershell
choco install powershell-core -y
# or
winget install --id Microsoft.PowerShell -e

Update-Help
```

* In order to see the Oh My Posh prompt, I had to copy the content of `Microsoft.PowerShell_profile.ps1` into `profile.ps1`

* In `%USERPROFILE%/Documents` check `PowerShell` and `WindowsPowerShell` directories

### PowerToys

```powershell
choco install powertoys -y
# or
winget install --id Microsoft.PowerToys -e
```

* Reboot the host

### Docker

```powershell
choco install docker-desktop -y
Update-SessionEnvironment
# or
winget install --id Docker.DockerDesktop -e
```

### Anaconda

* In 2026, I no longer use Anaconda (too heavy, invasive...). I now use [uv]({%link docs/06_programmation/python/005_uv/uv.md%}){:target="_blank"}.

* [https://www.anaconda.com/download](https://www.anaconda.com/download){:target="_blank"}

* Download, install. Or, from the terminal:

```powershell
winget install --id Anaconda.Anaconda3 -e
```

* Open Anaconda PowerShell Prompt

```powershell
conda update conda
conda update -n base --all
```

* [Read this page]({%link docs/04_windows/002_prompt_anaconda_win_term/prompt_anaconda_win_term.md%}){:target="_blank"} to add Anaconda Prompt within Windows Terminal

### Microsoft 365

* Connect to your Microsoft account

* Select "Install Software"

* OfficeSetup.exe...

### Rufus

```powershell
choco install rufus.portable -y
# or
winget install --id Pbatard.Rufus -e
```

* With choco, when needed, type `rufusp` in a terminal or **WIN + R** then `rufusp`

* If needed, visit: `C:\ProgramData\chocolatey\bin`

* [https://github.com/pbatard/rufus](https://github.com/pbatard/rufus){:target="_blank"}

### Adobe Acrobat Reader DC → Sumatra

```powershell
choco install sumatrapdf.portable -y
# or
winget install --id SumatraPDF.SumatraPDF -e
```

* Edge or Chrome might be OK

* Install Sumatra Portable Version
  + When needed, type `sumatrapdf-64` in a terminal or **WIN + R** then `sumatrapdf-64`

  + If needed, visit: `C:\ProgramData\chocolatey\bin`

  + [https://github.com/sumatrapdfreader/sumatrapdf](https://github.com/sumatrapdfreader/sumatrapdf){:target="_blank"}

### Choco survival guide

* `Update-SessionEnvironment` comes with Chocolatey

```powershell
choco search vscode
choco install vscode -y
choco list
choco outdated
choco upgrade all -y
choco uninstall vscode
```

### Winget survival guide

* No admin terminal required: winget asks for elevation (UAC) when an installer needs it
* Use `--id <Id> -e` (exact match) to make sure we install the right package and not a look-alike

```powershell
winget search vscode
winget show --id Microsoft.VisualStudioCode
winget install --id Microsoft.VisualStudioCode -e
winget list
winget upgrade                              # list the available upgrades
winget upgrade --all
winget uninstall --id Microsoft.VisualStudioCode -e
winget export -o apps.json                  # save the list of installed apps
winget import -i apps.json                  # reinstall them on a new PC
```

{: .warning }
> `winget list` and `winget upgrade --all` see **every** application installed on the PC, including the ones installed with Chocolatey or by hand. If an application was installed with choco, let choco update it. Otherwise the two package managers end up fighting over the same software.

## TO DO

```powershell
choco install filezilla -y
choco install gpu-z -y
choco install cpu-z.portable -y
# or
winget install --id TimKosse.FileZilla.Client -e
winget install --id TechPowerUp.GPU-Z -e
winget install --id CPUID.CPU-Z -e
```

* Anaconda or Miniconda (`winget install --id Anaconda.Miniconda3 -e`)

## Keep everything up to date

Windows Update takes care of Windows. It does **not** take care of the software we installed above. The simplest way not to forget is to add a recurring TODO in your calendar:

* Every month, the day after the second Tuesday ([Patch Tuesday](https://learn.microsoft.com/en-us/windows/deployment/update/release-cycle){:target="_blank"}, the day Microsoft releases its monthly Windows updates)
* First, let Windows Update do its job and reboot
* Then, open an admin terminal (`WIN + X, A`) and run:

```powershell
choco upgrade all -y
winget upgrade --all --accept-package-agreements --accept-source-agreements
```

* It takes a few minutes, and the whole PC is up-to-date.

## What is next?

* When possible install software using choco or winget
* Select [portable version](https://en.wikipedia.org/wiki/Portable_application){:target="_blank"} of the software when it is available
