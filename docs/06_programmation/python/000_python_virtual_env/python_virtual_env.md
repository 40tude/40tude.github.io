---
layout: default
lang: en-US
title: "Python virtual env"
description: "Python virtual environments with venv on Windows, as I understood them: create, activate and use one in a terminal and in VS Code."
image: docs/06_programmation/python/000_python_virtual_env/assets/image-9.webp
parent: "Python"
#math: mathjax
date: 2022-12-08 11:30:39
last_modified_date: 2023-01-12 00:11:51
---

# Python virtual env

# Intro
I'm getting started with Pyton and little bit confused with venv so I want to write black on white what I understood so far. I use Windows 10 22H2 but the process should be similar on other Windows versions or OSes. I suppose Python 3 is installed, up and working.

## In a terminal

* ``mkdir my_project``
* ``cd ./my_project``
    * Type "cd my" then strike TAB
* ``py -m venv .\PrjVEnv``
    * This may take few seconds
    * This creates, among other things, a subdirectory named ``./PrjVEnv``
    * Most of the time you will see : ``py -m venv .venv``

* ``ls``  
Just to check that the ``./PrjVEnv`` subdirectory has been created

* ``code .``  
Don't forget the dot  
This launches VSCode "in" the current directory

<div align="center">
&nbsp;
<img src="./assets/image-9.webp" alt="PowerShell creating the My Project folder, py -m venv PrjVEnv to create the virtual environment, then code ." width="900" loading="lazy"/>
&nbsp;
</div>








## In VSCode

* **CTRL + SHIFT + P**
* Python: Select Interpreter
    * If needed start to type "Python" then the different options should be listed.

<div align="center">
&nbsp;
<img src="./assets/image-10.webp" alt="VS Code command palette with Python: Select Interpreter" width="900" loading="lazy"/>
&nbsp;

</div>


* ``Python 3.10.7 ('PrjVEnv':venv)./PrjVEnv/Scripts/python.exe``
    * Or, if you run another Python version pick the one listed with the "('PrjVEnv':venv)"
    * This is the interpreter running within the context of the Python Virtual Environment

<div align="center">
&nbsp;
<img src="./assets/image-11.webp" alt="VS Code interpreter picker with Python 3.10.8 from the PrjVEnv venv marked Recommended" width="900" loading="lazy"/>
&nbsp;
</div>


* **CTRL + SHIFT + ù**
    * To open a new Terminal within VSCode

<div align="center">
&nbsp;
<img src="./assets/image-12.webp" alt="VS Code terminal where the PrjVEnv activation script runs, the prompt now starts with (PrjVEnv)" width="900" loading="lazy"/>
&nbsp;
</div>


* ``python -m pip install numpy``  
This installs the lib needed by the project

<div align="center">
&nbsp;
<img src="./assets/image-13.webp" alt="VS Code terminal in the PrjVEnv venv: python -m pip install numpy installs numpy 1.23.5" width="900" loading="lazy"/>
&nbsp;
</div>

Done!


## Just to make sure...

* Enter some code

```python
import numpy as np

def MyFunction():
  A = np.array([0, 1, 2, 3])
  print(A.shape, A.size)

if __name__ == '__main__':
  MyFunction()
```

* **CTRL + S**
  Save the code

* Set a breakpoint

<div align="center">
&nbsp;
<img src="./assets/image-15.webp" alt="main.py importing numpy, with a breakpoint on line 5 inside MyFunction" width="900" loading="lazy"/>
&nbsp;
</div>


* F5
  Select "Debug the currently active Python file"

<div align="center">
&nbsp;
<img src="./assets/image-14.webp" alt="VS Code debug configuration picker with Python File, Debug the currently active Python file" width="900" loading="lazy"/>
&nbsp;
</div>


* F10
  To step over the breakpoint when you reach it
* Inspect the variables etc.

<div align="center">
&nbsp;
<img src="./assets/image-16.webp" alt="Debug session paused on line 6, the Locals view shows A as array([0, 1, 2, 3])" width="900" loading="lazy"/>
&nbsp;
</div>


* F5
  To let the code ends

<div align="center">
&nbsp;
<img src="./assets/image-17.webp" alt="VS Code terminal in the PrjVEnv venv showing the program output (4,) 4" width="900" loading="lazy"/>
&nbsp;
</div>


* If additional libs are needed, as before, add them from the VSCODE console
* ``python -m pip install scipy``
  For example

Voilà, I hope this helps.

