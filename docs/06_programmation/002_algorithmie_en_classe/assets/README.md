# Exécuter un notebook Jupyter (`.ipynb`)


<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Dans JupyterLab (online)

De loin le plus simple et à privilégier.

1. Téléchargez le notebook `.ipynb`
1. Ouvrez `https://jupyter.org/`
1. Cliquez sur `Try` (en haut)
1. Cliquez sur `JupyterLab`
1. Cliquez sur la flèche ⬆️ (`Upload Files`) puis sélectionnez le notebook `.ipynb`
1. Jupyter va demander de choisir un kernel. Choisissez `Pyodide` par exemple
1. Exécutez les différentes cellules avec `Shift + Entrée`




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Dans VS Code (Windows)

Ces instructions partent de zéro : aucun outil n'est supposé installé, même pas VS Code. Seul prérequis : un PC sous Windows 11 avec une connexion Internet.

À la fin, vous aurez :

- `uv` : un outil qui installe Python et les bibliothèques nécessaires
- VS Code : l'éditeur dans lequel on ouvre le notebook
- Un environnement Python propre au dossier, avec `numpy`, `matplotlib`, `scipy` et `ipykernel`

Deux possibilités : la méthode rapide, où un script fait tout, ou la méthode manuelle (étapes 1 à 9), pour comprendre ce qui se passe ou si le script échoue.















<!-- ###################################################################### -->
<!-- ###################################################################### -->
### Méthode rapide (script)

Le script `setup_notebook.ps1` télécharge le notebook dans un dossier de `$env:TEMP` (par exemple `$env:TEMP\second_degre`), installe `uv` et VS Code s'ils sont absents, crée l'environnement Python, installe les extensions puis ouvre le notebook dans VS Code. Il réalise les étapes 1 à 7 de la méthode manuelle.

1. Téléchargez le script `setup_notebook.ps1` depuis l'article (il arrive dans le dossier `Téléchargements`)
   - Ne faites pas confiance au script. **Lisez-le**. Il est abondamment commenté (en anglais) et vous pourrez vérifier que vous ne courez aucun risque.
2. Ouvrez un terminal (`WIN+X`, puis `I`)
3. Le script a besoin de PowerShell 7. S'il n'est pas installé (la commande `pwsh --version` n'est pas reconnue), saisissez la commande suivante :

   ```powershell
   winget install --id Microsoft.PowerShell -e
   ```

   Ensuite, fermez et rouvrez un terminal (`WIN+X`, puis `I`).

4. Lancez le script :

   ```powershell
   pwsh -ExecutionPolicy Bypass -File "$HOME\Downloads\setup_notebook.ps1"
   ```

   `-ExecutionPolicy Bypass` est nécessaire : par défaut, Windows refuse d'exécuter un script téléchargé depuis Internet.

5. Quand VS Code s'ouvre, passez directement à l'étape 8 (choisir le kernel).

Le script peut être relancé sans risque : ce qui est déjà installé est sauté.













<!-- ###################################################################### -->
<!-- ###################################################################### -->
### Méthode manuelle (lignes de commande)

- Comptez 10 à 15 minutes la première fois.
- Rien de mal ne peut arriver. Dans le pire des cas, supprimez le dossier où vous vous trouvez et recommencez.


<!-- ###################################################################### -->
#### 1. Récupérer le notebook

1. Ouvrez un terminal (`WIN+X`, puis `I`)
2. Créez un dossier dans un répertoire temporaire

   ```powershell
   cd $env:TEMP
   New-Item -ItemType Directory pour_test
   cd ./pour_test/
   ```

3. Téléchargez le notebook `.ipynb` depuis l'article et déposez-le dans le répertoire `pour_test/`


<!-- ###################################################################### -->
#### 2. Installer `uv` (si pas présent)

Dans le terminal, saisissez la commande suivante :

```powershell
winget install --id astral-sh.uv -e
```

<!-- ###################################################################### -->
#### 3. Installer VS Code (si pas présent)

Dans le terminal, saisissez la commande suivante :

```powershell
winget install --id Microsoft.VisualStudioCode -e
```

<!-- ###################################################################### -->
#### 4. Fermer puis rouvrir le terminal

**Important** : les commandes `uv` et `code` ci-dessous ne sont reconnues que dans un **nouveau** terminal.

1. Fermez le terminal.
2. Ouvrez un terminal et allez dans le dossier du notebook
   1. `WIN+X`, puis `I`
   2. `cd $env:TEMP\pour_test`
3. Vérifiez que `uv` et VS Code sont installés :

   ```powershell
   uv --version
   code --version
   ```

<!-- ###################################################################### -->
#### 5. Créer l'environnement Python du notebook

Dans le terminal, saisissez les commandes suivantes :

```powershell
uv venv
uv pip install ipykernel numpy matplotlib scipy
```

- `uv venv` crée un sous-dossier `.venv` qui contient un Python isolé. Si Python n'est pas installé sur la machine, `uv` le télécharge tout seul.
- `uv pip install ...` installe dans le sous-dossier `.venv` les bibliothèques utilisées par le notebook. `ipykernel` est indispensable : c'est lui qui permet à VS Code d'exécuter le code du notebook.
- Il y a sans doute dans cette liste plus de bibliothèques que n'en demande le notebook. C'est voulu : elles serviront pour les notebooks suivants et vous n'aurez pas à revenir sur cette étape.




<!-- ###################################################################### -->
#### 6. Installer les extensions VS Code Python et Jupyter

Dans le terminal, saisissez les commandes suivantes :

```powershell
code --install-extension ms-python.python
code --install-extension ms-toolsai.jupyter
```



<!-- ###################################################################### -->
#### 7. Ouvrir le notebook dans VS Code

Dans le terminal, saisissez la commande suivante :

```powershell
code .
```

Il y a bien un espace puis un point (`.`) après le mot `code`.

1. Si VS Code demande **Faites-vous confiance aux auteurs des fichiers de ce dossier ?**, répondez **Oui**.
2. Dans le panneau de gauche, cliquez sur le fichier `.ipynb` du notebook.




<!-- ###################################################################### -->
#### 8. Choisir le bon kernel

C'est l'étape où l'on se trompe le plus souvent.

1. En haut à droite du notebook, cliquez sur **Select Kernel** (ou **Sélectionner un noyau**).
2. Choisissez **Python Environments...**
3. Choisissez l'entrée qui contient **`.venv`** (par exemple `.venv (Python 3.x.x)`).

Ne choisissez **PAS** un autre Python (par exemple un « Python 3.14 » global) : il ne contient pas les bibliothèques installées à l'étape 5, et VS Code affichera un message indiquant qu'il manque des composants (`ipykernel`, `numpy`, `matplotlib`...).

<!-- Si `.venv` n'apparaît pas dans la liste : `Ctrl + Shift + P`, tapez `Developer: Reload Window`, validez, puis recommencez. -->



<!-- ###################################################################### -->
#### 9. Exécuter le notebook

- Cliquez sur **Run All** (ou **Exécuter tout**) en haut du notebook,
- ou exécutez les cellules une par une avec `Shift + Entrée`.



<!-- ###################################################################### -->
### Les fois suivantes

Tout est déjà installé. Il suffit de :

1. Ouvrez un terminal et allez dans le dossier du notebook :
   - `cd $env:TEMP\<nom_du_notebook>` si vous avez utilisé le script (par exemple `cd $env:TEMP\second_degre`),
   - `cd $env:TEMP\pour_test` en méthode manuelle.
2. Tapez `code .`
3. Ouvrez le notebook. VS Code se souvient normalement du kernel `.venv`.




<!-- ###################################################################### -->
### En cas de problème

| Symptôme | Solution |
|---|---|
| `winget` n'est pas reconnu | Mettez à jour **Programme d'installation d'application** (App Installer) depuis le Microsoft Store, puis rouvrez le terminal. |
| `uv` ou `code` n'est pas reconnu | Fermez et rouvrez le terminal (étape 4). |
| VS Code dit qu'il manque `ipykernel` ou une bibliothèque | Mauvais kernel sélectionné. Reprenez l'étape 8 et choisissez `.venv`. |
| `ModuleNotFoundError: No module named 'numpy'` (ou `matplotlib`, `scipy`) | Idem : vérifiez le kernel. Sinon relancez `uv pip install ipykernel numpy matplotlib scipy` dans le dossier du notebook. |
| `.venv` absent de la liste des kernels | Vérifiez que VS Code a été ouvert avec `code .` **dans le dossier du notebook**, puis `Developer: Reload Window`. |
| Les extensions ne s'installent pas en ligne de commande | Dans VS Code, ouvrez l'onglet Extensions (`Ctrl + Shift + X`), cherchez **Python** puis **Jupyter** (éditeur : Microsoft) et installez-les. |



<!-- ###################################################################### -->
<!-- ###################################################################### -->
### Désinstaller

1. Supprimez le dossier du notebook (le sous-dossier `.venv` part avec).
2. Dans un terminal, saisissez les 4 commandes suivantes, dans cet ordre :
   - les deux premières suppriment les versions de Python téléchargées par `uv` et son cache,
   - les deux dernières désinstallent VS Code et `uv`.

   **Attention** : si `uv` était déjà installé avant de suivre ce guide, ou si vous voulez le garder, ne lancez aucune des commandes qui commencent par `uv`, ni sa désinstallation. `uv python uninstall --all` supprimerait aussi les versions de Python que vous utilisiez déjà. De même, si VS Code était déjà là ou si vous voulez le garder, ne lancez pas sa désinstallation.

   ```powershell
   uv python uninstall --all
   uv cache clean
   winget uninstall --id Microsoft.VisualStudioCode -e
   winget uninstall --id astral-sh.uv -e
   ```

3. Si vous avez installé PowerShell 7 pour la méthode rapide et ne voulez pas le garder : `winget uninstall --id Microsoft.PowerShell -e`.
4. (Facultatif) VS Code laisse ses réglages et ses extensions dans `$env:APPDATA\Code` et `$HOME\.vscode`. Supprimez ces deux dossiers pour un nettoyage complet.
