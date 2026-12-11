# TODO

Depuis le 11/12/26 on trace tout sur le repo (il est grand temps)

Idées de billets et TODO du site : dans les [issues GitHub](https://github.com/40tude/40tude.github.io/issues) depuis le 2026-12-11. Ce fichier garde seulement les notes perso (PAS TOUCHE) et l'ancien DONE.

## Filtres utiles
- [Idées de billets](https://github.com/40tude/40tude.github.io/issues?q=is%3Aissue+is%3Aopen+label%3Aidea) (label `idea`)
- Labels du site : `site`, `seo`, `perf`, `content`, `refresh`
- [Milestones](https://github.com/40tude/40tude.github.io/milestones) : les échéances datées (bilan Search Console, certificat TLS)
- `gh issue list` en ligne de commande
- [Project 40tude.fr](https://github.com/users/40tude/projects/1) : le tableau Todo / In Progress / Done


## Commandes utiles

Créer une issue en ligne de commande (depuis le repo, titre en anglais). `--project` l'ajoute aussi au tableau. `--body` est facultatif.

```powershell
# Idée de billet
gh issue create --title "Article idea: visit the mines of Moria" --label "idea,content" --project "40tude.fr" --body "Notes, links, outline..."

# Site
gh issue create --title "Home page: link to the 30 latest written articles" --label "site,enhancement" --project "40tude.fr" --body "Add a link on the home page to a page listing the 30 latest written articles."

# Avec une échéance : ajouter --milestone "Search Console review"
# Fermer depuis un commit : mettre "closes #N" dans le message
```



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## PHILIPPE - À TRIER
* L'article : `docs/04_windows/030_onedrive_and_dev_projects`
  * les images (attention aux fichiers personnels visibles), les pistes Node/.NET/CMake/Jekyll à vérifier, puis published: true.
* Les migrations au fil de l'eau, avec prompt_python.md ou prompt_rust.md. Les prochains candidats côté Python sont py-flashcards-2, qui a encore un .venv dans OneDrive, et claude_docker.
* Le **26 décembre** : le rappel dans mon agenda pour supprimer `_migration_backups`.
* Tout est consigné dans `git_dirs_NEVER_TOUCH\README.md`.
  * Il note aussi deux problèmes connus, pour plus tard :
    * les logs `rust-analyzer` qui réapparaissent dans les projets ;
    * `launch.json` qui pointe encore vers `${workspaceFolder}/target`.
* Plus tard : revenir sur PowerToys
