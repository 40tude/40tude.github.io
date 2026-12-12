---
layout: default
lang: en-US
title: "Using C++ in Jupyter Notebooks on Windows"
description: "Run C++ in Jupyter notebooks on Windows 11 with the xeus-cling kernel, through WSL and Miniconda: install, run JupyterLab, and keep it up to date."
image: docs/06_programmation/cpp/026_cpp_jupyter/assets/img_00.webp
parent: "C++"
#math: mathjax
date: 2025-03-27 11:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Using C++ in Jupyter Notebooks on Windows

<div align="center">
<img src="./assets/img_00.webp" alt="The C++ logo, a white C with two plus signs on a blue hexagon" width="450"/>
</div>

I run WIN11 and I want to do some tests in C++ in Jupyter Notebooks. I cannot easily install the ``xeus-cling`` kernel with conda under the WIN11 host because it is based on cling + LLVM blah blah blah...

I could use a Docker image but here I will use WSL

## 1. Check

Open a win terminal with Powerhell

```powershell
wsl --list --verbose
```
You should see something similar to

<div align="center">
<img src="./assets/img_01.webp" alt="PowerShell running wsl --list --verbose: Ubuntu, docker-desktop-data and docker-desktop, all WSL version 2" width="900" loading="lazy"/>
</div>

If you don't see Ubuntu, activate WSL2 on your WIN11 host (shame on you if it was not yet activated 😁) and install Ubuntu.







## 2. Run Ubuntu

<div align="center">
<img src="./assets/img_02.webp" alt="Ubuntu 22.04.5 LTS welcome message in a WSL2 terminal" width="900" loading="lazy"/>
</div>







## 3. Install Miniconda in Ubuntu

```bash
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh
bash Miniconda3-latest-Linux-x86_64.sh
```

<div align="center">
<img src="./assets/img_03.webp" alt="Ubuntu terminal at the end of the Miniconda3 installation, Thank you for installing Miniconda3" width="900" loading="lazy"/>
</div>

### Keep in mind

At one point you will see a message saying something like :

If you'd prefer that conda's base environment not be activated on startup, run the following command when conda is activated:
* ``conda config --set auto_activate_base false``
You can undo this by running `conda init --reverse $SHELL`







## 4. Check conda

```bash
conda --version
```

If needed

```bash
export PATH="$HOME/miniconda3/bin:$PATH"
source ~/.bashrc
conda --version
```











## 5. Create conda virtual env & install

```bash
conda create -n cpp_jupyter -c conda-forge xeus-cling
conda activate cpp_jupyter
conda install -c conda-forge jupyterlab
```
For what I can remember
* I used ``conda init`` at one point
* I may have had to restart the terminal












## 6. Run Jupyterlab in Ubuntu

```bash
jupyter lab --no-browser --ip=0.0.0.0
```


<div align="center">
<img src="./assets/img_04.webp" alt="Terminal running jupyter lab --no-browser --ip=0.0.0.0, with the server URLs and token" width="900" loading="lazy"/>
</div>

Click on the line that says : `  http://127.0.0.1:8888/lab?token=cdbb449ab8b7f6f01e8cb8c8844cb4347b5c69c63dfe9940`

The browser should be opened on the WIN11 host

<div align="center">
<img src="./assets/img_05.webp" alt="JupyterLab Launcher in the Windows browser offering Python 3, C++11, C++14 and C++17 kernels" width="900" loading="lazy"/>
</div>

Select C++17 and live your live...

<div align="center">
<img src="./assets/img_06.webp" alt="dijkstra.ipynb in JupyterLab: a Hello from C++ test cell, then the Dijkstra algorithm code" width="900" loading="lazy"/>
</div>

In the notebook above I first make a simple test (Hello...) then run the Dijkstra [algorithm]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) (read this [page]({%link docs/06_programmation/cpp/002_dijkstra_en_cpp/dijkstra_en_cpp.md%})). Two points :
1. There is no ``main()`` [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure)
1. So far, the notebook and the ``test_dijkstra_03.txt`` file which is opened by the C++ code are both on the Ubuntu host










## What if...

I want to keep the Notebook on the WIN11 host ?

From the WIN11 host I can access my Ubuntu home directory via : `\\wsl.localhost\Ubuntu\home\philippe`

<div align="center">
<img src="./assets/img_07.webp" alt="File Explorer on the WSL path Linux, Ubuntu, home, philippe, with dijkstra.ipynb and test_dijkstra_03.txt selected" width="900" loading="lazy"/>
</div>

First (for testing purpose) I copy and paste both files (.ipynb and .txt files) in a new directory on the WIN11 host. Just to proove I'm not cheating I rename the Jupyter Notebook.

<div align="center">
<img src="./assets/img_08.webp" alt="File Explorer in OneDrive Documents Programmation cpp_jupyter dijkstra with dijkstra_win11.ipynb and test_dijkstra_03.txt" width="900" loading="lazy"/>
</div>

Then I ``File/Shut Down`` Jupyter because this instance is no longer useful. There is no need to `CTRL+C` in the terminal.

From the Ubuntu terminal I can access the files on the WIN11 host with :
``ls /mnt/c/Users/phili/OneDrive/Documents/Programmation/cpp_jupyter/dijkstra/``


<div align="center">
<img src="./assets/img_09.webp" alt="Ubuntu terminal listing the Windows folder through /mnt/c: dijkstra_win11.ipynb and test_dijkstra_03.txt" width="900" loading="lazy"/>
</div>

So, I move to the directory ``cd /mnt/c/Users/phili/OneDrive/Documents/Programmation/cpp_jupyter`` and run Jupyter from there :

<div align="center">
<img src="./assets/img_10.webp" alt="Ubuntu terminal in the /mnt/c cpp_jupyter folder launching jupyter lab --no-browser --ip=0.0.0.0" width="900" loading="lazy"/>
</div>

This is exactly exactly what I want :

* On the left hand side I see the directories and below I clicked on ``dijkstra`` to show the files
* I can edit/copy/debug/create...
* Thsi is similar to the Docker experience

<div align="center">
<img src="./assets/img_11.webp" alt="JupyterLab opened on dijkstra_win11.ipynb stored on the Windows host" width="900" loading="lazy"/>
</div>


### Idea
* From the home directory on Ubuntu launch VSCode (``code .``)
* Open the ``.bashrc`` file
* Add the line below
    * ``alias jupytercpp='cd "/mnt/c/Users/phili/OneDrive/Documents/Programmation/cpp_jupyter" && jupyter lab --no-browser --ip=0.0.0.0'``
* Save and exit from VSCode
* `source ~/.bashrc`
* Now I can run Jupyter from the right directory by invoking `jupytercpp`







## What is next ?
* I'm starting to learn Rust (👍)
* Obviously the next step is to follow a similar process the kernel `evcxr_jupyter`
* Find here [checklist for Rust]({%link docs/06_programmation/rust/001_rust_jupyter/rust_jupyter.md%})




## How to update ?

### Update of JupyterLab

* Make sure JupyterLab server is closed
* Under the Ubuntu session

```bash
conda activate multi_jupyter # the env named cpp_jupyter above
conda update -n base -c defaults conda
conda update -c conda-forge jupyterlab
jupyter lab --version
```

### Update of the C++ Kernel

Check latest version on this [page](https://anaconda.org/conda-forge/xeus-cling)

#### Check current version
* In the terminal

```bash
conda list xeus-cling
```


#### Update C++ Kernel

```bash
conda update -c conda-forge xeus-cling
```