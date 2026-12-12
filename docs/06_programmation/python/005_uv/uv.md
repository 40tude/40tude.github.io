---
published: true
lang: en-US
layout: default
title: "UV Python Package Manager: The Essentials"
description: "uv, the fast Python package and project manager: install, create and activate a virtual environment, add packages, and the essential commands."
image: docs/06_programmation/python/005_uv/assets/img00.webp
twitter:
  card: summary_large_image
parent: Python
#math: mathjax
date               : 2025-10-29 17:00:00
last_modified_date : 2026-12-12 22:16:39
---

<div align="center">
<img src="./assets/img00.webp" alt="Glowing purple troll-like character holding a UV capsule, under the title UV Package Manager, Python logos around" width="450"/><br/>
<span>UV Python Package Manager: The Essentials</span>
</div>




# UV Python Package Manager: The Essentials

I just get rid of `Conda` and switch to `uv`. Conda was great at the beginning because it's an all in one solution. I recommend it to beginners who just want to quickly write `data = pd.read_csv...`. You know the song. However conda is huge, heavy and slow. In addition while learning Rust I discovered the Cargo way of doing and I like it a lot. For example I was never using Anaconda application (not even sure of its name) but only the CLI. I should have use mini conda more often. I don't know.

You can read these posts here:
* [Install Under Linux]({%link docs/05_linux/012_install_config_mint/install_config.md%}#install-anaconda)
* [Anaconda prompt in Terminal Windows]({%link docs/04_windows/002_prompt_anaconda_win_term/prompt_anaconda_win_term.md%})





## TL;DR

```powershell
uv init prj_51 --python 3.12
cd prj_51
code .
uv add numpy
# write code...
uv run main.py

# Out of VScode
uv run main.py
```


<!-- ```powershell
uv venv my_project # Create
./my_project/Scripts/Activate.ps1 # Activate
uv pip install pandas numpy scikit-learn matplotlib # Install
deactivate # Deactivate
``` -->

* I use Windows 11 and VSCode
* [Read the doc](https://docs.astral.sh/uv/)
* Your project lives in `Documents` or on the Desktop? Then it is probably in OneDrive. Read [Python Projects in OneDrive: Think Twice](#python-projects-in-onedrive-think-twice) before going further.




## Install

```powershell
winget install astral-sh.uv
uv --version
```

## Update

```powershell
winget upgrade astral-sh.uv
uv --version
```

<!--

## Create a new virtual environment

```powershell
uv venv test_env
```

## Activate the environment (PowerShell)

```powershell
.test_env\Scripts\Activate.ps1
```

The prompt should change to show `(test_env)`

## Install a few packages

```powershell
uv pip install pandas numpy requests
```

## Verify

```powershell
python -c "import pandas; print(pandas.__version__)"
```

## Deactivate

```powershell
deactivate
```


## Essential `uv` commands

```powershell
# Create a directory and an environment with a specific Python version
uv venv my_project --python 3.12

# Install packages
uv pip install package_01 package_02

# Install from requirements.txt
uv pip install -r requirements.txt

# List installed packages
uv pip list

# Uninstall
uv pip uninstall package_name

# Sync (install exactly what’s in requirements.txt)
uv pip sync requirements.txt

# Update
uv self update
``` -->




## Episode IV: A New Hope


```powershell
uv init prj_51
cd prj_51
code .
```
Once in VSCode, press `CTRL + ù` to open a new terminal.


```powershell
uv run main.py
```

A `.venv` is created

<div align="center">
<img src="./assets/img08.webp" alt="Terminal in prj_51: uv run main.py creates the .venv with CPython 3.14.0, then ls shows .venv and uv.lock" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>




```powershell
uv add numpy
```

<div align="center">
<img src="./assets/img09.webp" alt="Terminal running uv add numpy, which installs numpy 2.3.4" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

Now `pyproject.toml` looks like this:

```toml
[project]
name = "prj-51"
version = "0.1.0"
description = "Add your description here"
readme = "README.md"
requires-python = ">=3.14"
dependencies = [
    "numpy>=2.3.4",
]
```



And the code looks like that:




```python
# main.py

import numpy as np

def main():
    # Create a simple 2D NumPy array
    # (Think of it as a small matrix)
    arr = np.array([[1, 2, 3],
                    [4, 5, 6]])

    # Print the array
    print("Hello NumPy!")
    print("Here is your array:")
    print(arr)

    # Compute and print the sum of all elements
    print("Sum of all elements:", np.sum(arr))

    # Compute the mean (average) value
    print("Mean value:", np.mean(arr))


if __name__ == "__main__":
    main()
```

In VSCode console

```powershell
uv run main.py
```




<div align="center">
<img src="./assets/img10.webp" alt="uv run main.py prints Hello NumPy!, a 2 by 3 array, sum of all elements 21 and mean value 3.5" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>



Let's leave VSCode and let's go back in Powershell

```powershell
uv run main.py
```

<div align="center">
<img src="./assets/img11.webp" alt="The same uv run main.py output in a PowerShell tab: array, sum 21 and mean 3.5" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

Now, if you don't want to use `uv run main.py` but you prefer to call `python main.py` the `.venv` must be activated manually.

```powershell
.venv\Scripts\activate
python main.py
```


<div align="center">
<img src="./assets/img12.webp" alt="After activating .venv, python main.py gives the same NumPy output, the prompt showing prj-51 3.14.0" width="450" loading="lazy"/><br/>
<!-- <span>Optional comment</span> -->
</div>

When we are done:

```powershell
deactivate
```

In practice, we rarely need to activate anything by hand. `uv run` finds the environment by itself, and the VSCode terminal activates the interpreter of the project as soon as it opens.



### There is a smell of rust in the air...

`uv` was created by the same team that made Ruff, and they clearly drew inspiration from the [Rust]({%link docs/06_programmation/rust/index.md%}) ecosystem:

| Rust (Cargo) | Python (uv) |
|--------------|-------------|
| `cargo new` | `uv init` |
| `cargo add` | `uv add` |
| `Cargo.toml` | `pyproject.toml` |
| `Cargo.lock` | `uv.lock` |
| `cargo build` | `uv build` |
| `cargo run` | `uv run` |

#### Why this inspiration?

The Rust ecosystem is renowned for having one of the best package manager among modern languages. Python has needed this for a long time!

Before `uv`, we had:
- `pip` (installer)
- `venv` (virtual environments)
- `setuptools` / `poetry` / `pipenv` (project management)
- `pyenv` (Python versions)

`uv` unifies all of this into a single fast tool with the same philosophy as Cargo.



#### The difference

Unlike Rust, where Cargo is the official tool, `uv` is a third-party tool that aims to modernize the Python ecosystem.






## Python Projects in OneDrive: Think Twice

Before going further, one question: **where** did you run `uv init`? If the answer is somewhere under `Documents`, `Desktop` or `Pictures`, there is a good chance the project lives in OneDrive. On many Windows 11 machines, the backup of these folders is turned on during the setup, and we do not always notice. Let's check, from the project folder:

```powershell
$env:OneDrive                                                   # empty: OneDrive is not configured
$env:OneDrive -and (Get-Location).Path -like "$env:OneDrive*"   # True: we are in OneDrive
```

If the answer is `True`, please take the next few minutes seriously. This is not a detail, and nothing will warn you.


### A `.venv` Is Not "Just a Folder"
{: .no_toc }

`uv` is so fast that we forget what it does on disk. I measured it on a fresh project, Python 3.12, adding packages one step at a time:

| Packages added                | Files in `.venv` | Size   |
|-------------------------------|-----------------:|-------:|
| `numpy`                       |              976 |  41 MB |
| `+ pandas matplotlib`         |            4,465 | 131 MB |
| `+ scikit-learn`              |            7,417 | 263 MB |

More than **7,000 files** for a modest data science project. And that is only `.venv`. Add `__pycache__` (one per package folder, rewritten each time the code changes), `.mypy_cache`, `.pytest_cache` and `.git`.

OneDrive watches every one of these files. Every `uv add`, every `uv sync`, every change of Python version rewrites hundreds or thousands of them in a second or two. For a sync client, this is a storm. And since `uv` does it so quickly, we never see it coming.


### What It Costs
{: .no_toc }

* **A slower machine, and not where we would expect it.** On my PC, the symptom was the first right-click in File Explorer taking **10 seconds**. I would never have linked it to Python.
* **Storage.** Each `.venv` counts against the OneDrive quota (5 GB on the free plan). Multiply 263 MB by the number of projects.
* **A backup of nothing useful.** A `.venv` cannot be restored on another machine: `pyvenv.cfg` holds the absolute path of the interpreter (`home = C:\Users\<me>\AppData\Roaming\uv\python\...`). What really matters is `pyproject.toml` and `uv.lock`, a few KB. With them, `uv sync` rebuilds the exact same environment in seconds. We upload hundreds of MB to protect files that are worth nothing.


### The Fixes That Do Not Work
{: .no_toc }

* **A symlink or a junction** from `.venv` to a folder outside OneDrive. It looks right in File Explorer. It is not: OneDrive follows the link and uploads what is behind it. I tested it, and found on onedrive.live.com a `.venv` created a week earlier.
* **A setting in `pyproject.toml`.** There is none. `uv` only reads the environment variable `UV_PROJECT_ENVIRONMENT`, and one global value would make every project share (and overwrite) the same venv.
* **Excluding the folder in OneDrive.** With a personal account, inside a backed-up folder like `Documents`, this option does not exist.


### What To Do
{: .no_toc }

Two ways out:

1. **Keep the code outside OneDrive** (`C:\Users\<me>\dev`, for example). Simple and effective. The price: only what was pushed to GitHub is safe. Uncommitted work is backed up by nobody.
1. **Keep the sources in OneDrive and tell each tool to write elsewhere.** This is what I do: a small `uv` [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) in the PowerShell profile sets `UV_PROJECT_ENVIRONMENT` per project, `pyproject.toml` moves the mypy and pytest caches, one environment variable moves `__pycache__`, and `git init --separate-git-dir` moves `.git`. The day-to-day commands (`uv add`, `uv run`, `git push`) stay exactly the same.

Everything is explained, tested and scripted (new projects **and** migration of existing ones) in [OneDrive and Dev Projects: Keep .git, .venv and target Out of the Sync]({%link docs/04_windows/030_onedrive_and_dev_projects/onedrive_and_dev_projects.md%}#the-python-case).

{: .important }
> If your Python projects are already in OneDrive, read that post before the next `uv sync`. It explains how to move `.venv`, the caches and `.git` out of the sync without losing anything.








## VSCode setup
Optional because VSCode may ask you the question when the project is loaded.

1. Open a Python project in VSCode
1. Press `Ctrl+Shift+P` → “Python: Select Interpreter”
1. Choose the interpreter inside the `.\Scripts\python.exe` folder






<!-- ## What if
I have a directory, few `.py` files

```powershell

cd my_project
uv venv
.venv\Scripts\activate
code .
uv pip install -r requirements.txt # or uv pip install numpy
```
-->


































<!--

## Check list to take off

1. **Create a new project named `my_project`, in a new directory and a new environment**

   ```powershell
   uv venv my_project --python 3.12
   ```

   <div align="center">
   <img src="./assets/img01.webp" alt="uv venv my_project --python 3.12 creates a virtual environment with CPython 3.12.12" width="450" loading="lazy"/><br/>
   <span>Optional comment</span>
   </div>

2. **Move into the project directory**

   ```powershell
   cd my_project
   ```

3. **Activate the virtual environment (using our PowerShell helper)**

   ```powershell
   Set-Env .
   ```

   The prompt should now show `(my_project_312)` at the beginning.

<div align="center">
<img src="./assets/img02.webp" alt="cd my_project then Set-Env activates it, the prompt now starts with (my_project)" width="450" loading="lazy"/><br/>
<span>Optional comment</span>
</div>


4. **Open the project in VSCode**

   ```powershell
   code .
   ```

5. **In VSCode:**

   * Press **Ctrl + Shift + P** → type **“Python: Select Interpreter”**
   * Choose the one located in
     `Python 3.12.12 (my_project) .\Scripts\python.exe`

<div align="center">
<img src="./assets/img03.webp" alt="VS Code interpreter picker with Python 3.12.12 (my_project) marked Recommended" width="450" loading="lazy"/><br/>
<span>Optional comment</span>
</div>




6. **Install required packages (example: NumPy)**

Open a terminal in VSCode (CTRL + ù with FR keyboard)

   ```powershell
   uv pip install numpy
   ```

<div align="center">
<img src="./assets/img04.webp" alt="uv pip install numpy in the my_project environment installs numpy 2.3.4" width="450" loading="lazy"/><br/>
<span>Optional comment</span>
</div>




7. **Verify installation**

   ```powershell
   python -c "import numpy; print(numpy.__version__)"
   ```

<div align="center">
<img src="./assets/img05.webp" alt="python -c import numpy and print its version, output 2.3.4" width="450" loading="lazy"/><br/>
<span>Optional comment</span>
</div>




8. **Start coding**

```python
# main.py

import numpy as np

# Create a simple 2D NumPy array
# (Think of it as a small matrix)
arr = np.array([[1, 2, 3],
                [4, 5, 6]])

# Print the array
print("Hello NumPy!")
print("Here is your array:")
print(arr)

# Compute and print the sum of all elements
print("Sum of all elements:", np.sum(arr))

# Compute the mean (average) value
print("Mean value:", np.mean(arr))
```

9. **Run**

<div align="center">
<img src="./assets/img06.webp" alt="python main.py in my_project prints Hello NumPy!, the array, sum 21 and mean 3.5" width="450" loading="lazy"/><br/>
<span>Optional comment</span>
</div>




9. **(Optional) Deactivate the environment when done**

   ```powershell
   deactivate
   ```


 -->




























