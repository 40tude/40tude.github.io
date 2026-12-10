# Ollama lab: run local LLMs on Windows 11 in one script

Two PowerShell scripts that go with the article [Running Local LLMs on Windows 11](https://www.40tude.fr/docs/09_ml_ai/005_ollama/ollama.html):

* `Install-OllamaLab.ps1` installs Ollama and two models (`qwen3.5:9b`, `gemma4:e4b`), creates a 64k context variant of each model, then benchmarks the four models.
* `Remove-OllamaLab.ps1` removes everything the first script added, and nothing else.

You don't need to read the article first: follow the checklist, it takes a coffee (or two) to download the models. Read the article afterward to understand what you see.




## Checklist

### 1. Check the prerequisites

- [ ] Windows 10 or 11.
- [ ] **PowerShell 7**. Windows PowerShell 5.1 (the blue one, preinstalled) is **not** supported. To check, open a terminal and type `$PSVersionTable.PSVersion`: the major version must be 7. To install it:

  ```powershell
  winget install Microsoft.PowerShell
  ```

  Then open **PowerShell 7** (`pwsh`) from the Start menu, and use it for all the next steps.
- [ ] **20 GB of free disk space** on the drive of your user profile (usually `C:`).
- [ ] An **NVIDIA GPU** is strongly recommended. Without it, everything still works, but on the CPU, and it is slow (count several minutes per answer).
- [ ] A good Internet connection: about 13 GB to download. Plug in an Ethernet cable if you can.
- [ ] No need to be administrator.

### 2. Download the scripts

In PowerShell 7, copy and paste these lines. They create a folder `ollama-lab` in your user folder and download the two scripts into it:

```powershell
New-Item -ItemType Directory -Force "$HOME\ollama-lab" | Set-Location
$base = "https://raw.githubusercontent.com/40tude/40tude.github.io/master/docs/09_ml_ai/005_ollama/assets/scripts"
Invoke-WebRequest "$base/Install-OllamaLab.ps1" -OutFile Install-OllamaLab.ps1
Invoke-WebRequest "$base/Remove-OllamaLab.ps1" -OutFile Remove-OllamaLab.ps1
```

- [ ] **Read the scripts before running them.** Never run a script found on the Internet without knowing what it does. They are commented, and the first lines of each file explain what it does.

### 3. Install and benchmark

```powershell
.\Install-OllamaLab.ps1
```

The script:

1. checks the free disk space and the GPU,
2. installs Ollama if it is missing (the Ollama icon appears in the taskbar),
3. downloads the models (this is the long part),
4. creates the 64k context variants `qwen3.5-9b-64k` and `gemma4-e4b-64k`,
5. sends the same prompt to the four models and displays a summary table.

`qwen3.5:9b` thinks a lot before answering: count a few minutes per answer, even with a good GPU. This is one of the findings of the article.

At the end, the results are in the `results` folder:

```powershell
Get-ChildItem .\results
```

- `bench_<date>.log`: the answers and the statistics of each model.
- `bench_<date>.csv`: the summary table, to open in Excel.

### 4. Play

While the models are installed, try for example:

```powershell
ollama run gemma4-e4b-64k                    # chat in the terminal, /bye to exit
ollama ps                                    # in a second terminal: CPU/GPU split, context
ollama launch claude --model gemma4-e4b-64k  # Claude Code driven by the local model (Claude Code must be installed)
```

You can replay the benchmark at any time, with another prompt if you want:

```powershell
.\Install-OllamaLab.ps1 -BenchOnly
.\Install-OllamaLab.ps1 -BenchOnly -Prompt "Explain Rust ownership in 5 lines"
```

### 5. Clean up

First, see what would be removed, without removing anything:

```powershell
.\Remove-OllamaLab.ps1 -WhatIf
```

Then remove it for real (the script asks for confirmation):

```powershell
.\Remove-OllamaLab.ps1
```

- If `Install-OllamaLab.ps1` installed Ollama, Ollama is uninstalled with its models and its data.
- If Ollama was already there, it is kept, with the models you had before. Only the models added by the script are removed.

Finally, delete the folder:

```powershell
Set-Location $HOME
Remove-Item -Recurse -Force "$HOME\ollama-lab"
```




## Options

| Script                  | Option          | Effect                                                                              |
|-------------------------|-----------------|-------------------------------------------------------------------------------------|
| `Install-OllamaLab.ps1` | `-Models`       | Models to install and benchmark, e.g. `-Models qwen2.5:3b,gemma4:e4b`               |
|                         | `-ContextSize`  | Context of the variants, 65536 by default                                           |
|                         | `-Prompt`       | Prompt sent to every model                                                          |
|                         | `-MaxTokens`    | Maximum tokens per answer (thinking included), 8192 by default                      |
|                         | `-BenchOnly`    | No installation, no download: only the benchmark                                    |
|                         | `-SkipBench`    | Install everything, but no benchmark                                                |
| `Remove-OllamaLab.ps1`  | `-WhatIf`       | Show what would be removed, remove nothing                                          |
|                         | `-All`          | Remove Ollama and **all** its models, even the ones you had before the script       |
|                         | `-RemoveResults`| Also delete the `results` folder                                                    |




## Troubleshooting

| Symptom | What to do |
|---------|------------|
| `... cannot be run because it contained a "#requires" statement ...` | You are in Windows PowerShell 5.1. Open PowerShell 7 (`pwsh`), see step 1. |
| `... cannot be loaded because running scripts is disabled on this system` | Run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`, then try again. |
| `... is not digitally signed` | The files were downloaded with a browser. Run `Get-ChildItem *.ps1 \| Unblock-File`, then try again. |
| `Not enough free space` | Free some space, or install fewer models: `.\Install-OllamaLab.ps1 -Models gemma4:e4b` |
| The download stops or fails | Run `.\Install-OllamaLab.ps1` again: the downloads resume where they stopped. |
| `The Ollama server does not answer` | Start the Ollama app from the Start menu, wait 10 seconds, then run the script again. |
| `ollama` is not recognized after the installation | Close the terminal, open a new one, `Set-Location $HOME\ollama-lab`, then run the script again. |
| Very slow answers | No NVIDIA GPU, or a model larger than the VRAM. Check the `Processor` column of the summary. |
