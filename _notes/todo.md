# TODO

Idées de billets et TODO du site : dans les [issues GitHub](https://github.com/40tude/40tude.github.io/issues) depuis le 2026-12-11. Ce fichier garde seulement les notes perso (PAS TOUCHE) et l'ancien DONE.

Filtres utiles :
- [Idées de billets](https://github.com/40tude/40tude.github.io/issues?q=is%3Aissue+is%3Aopen+label%3Aidea) (label `idea`)
- Labels du site : `site`, `seo`, `perf`, `content`, `refresh`
- [Milestones](https://github.com/40tude/40tude.github.io/milestones) : les échéances datées (bilan Search Console, certificat TLS)
- `gh issue list` en ligne de commande

<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table des matières

- [PAS TOUCHE](#pas-touche)
- [DONE](#done)

---



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## PAS TOUCHE
* L'article : `docs/04_windows/030_onedrive_and_dev_projects`
  * les images (attention aux fichiers personnels visibles), les pistes Node/.NET/CMake/Jekyll à vérifier, puis published: true.
* Les migrations au fil de l'eau, avec prompt_python.md ou prompt_rust.md. Les prochains candidats côté Python sont py-flashcards-2, qui a encore un .venv dans OneDrive, et claude_docker.
* Le **26 décembre** : le rappel dans mon agenda pour supprimer `_migration_backups`.
* Tout est consigné dans `git_dirs_NEVER_TOUCH\README.md`.
  * Il note aussi deux problèmes connus, pour plus tard :
    * les logs `rust-analyzer` qui réapparaissent dans les projets ;
    * `launch.json` qui pointe encore vers `${workspaceFolder}/target`.
* Plus tard : revenir sur PowerToys





---


<!-- ###################################################################### -->
## DONE
* Créer un skill `refresh-article`
* Revoir CLAUDE.md. Allèger et simplifier à cause des nouvelles versions

* Sécurité - Chaîne de certificats sans clé ECDSA P-256 : [#68](https://github.com/40tude/40tude.github.io/issues/68) (revérification : [#67](https://github.com/40tude/40tude.github.io/issues/67))

* Relire Ollama et enlever la banner "under construction" : [#77](https://github.com/40tude/40tude.github.io/issues/77)
* Revoir l'article ms-rust et la méthodologie
* Découper les articles Rust qui sont trop longs à lire

* Relire et améliorer les pages snowboard (c'est la saison)
  * Échauffements : l'article utilise toujours l'image de la catégorie (docs/08_snowboard/assets/img_02.webp) comme image de partage. C'est le seul sans image à lui.
  * Traversées : les 2 vidéos YouTube qui n'existent plus sont toujours là, avec leur commentaire TODO.

* Perfs : FCP bimodal sur l'article en mobile (voir « Pistes restantes »)

* Permalinks : [#69](https://github.com/40tude/40tude.github.io/issues/69)

* SEO - Les anciennes URL WordPress : [#70](https://github.com/40tude/40tude.github.io/issues/70)

* SEO - Les pages coding interview non indexées : [#71](https://github.com/40tude/40tude.github.io/issues/71)

* SEO - Les 30 images sans alt : [#72](https://github.com/40tude/40tude.github.io/issues/72)

* Textes alternatifs vides (2041 images) : [#72](https://github.com/40tude/40tude.github.io/issues/72)

* SEO
    * Pas sûr de comprendre grand-chose au sujet
    * En plus je suis pas intéressé par le sujet

* Ruby en local (WSL) : [#76](https://github.com/40tude/40tude.github.io/issues/76)
* Est ce que toutes les pages ont un frontmatter avec `lang: fr` ou `lang: en-US`?
* Ajouter une `description:` aux 312 articles : [#73](https://github.com/40tude/40tude.github.io/issues/73)
* Voir les histoires de balise `rel="canonical"`
* Sur la page de garde
  * Créer une section/table "10 derniers articles mis à jour"
  * Ajouter une section/table "5 articles au hasard" (dans 5 catégories différentes)
* Dans la home page faire apparaître la catégorie (avec un lien) et la date de dernière mise à jour ?
* 07_moto/500_stage_de_radigues… : le champ image: utilise des \ au lieu de /, donc l'image de l'accueil est cassée.
* 03_maths/010_onde_stationaire… : la première image est une URL externe, et l'accueil la transforme en chemin local cassé.
* Optimiser le site pour la vitesse : [#74](https://github.com/40tude/40tude.github.io/issues/74)
* Warning "Node.js 20 is deprecated" dans GitHub Actions : [#75](https://github.com/40tude/40tude.github.io/issues/75)
* Ordonner les articles Rust (pas envie de faire des sous catégories)
* Pages en anglais avec lang=en avant le Head
    * Voir `_layouts\default.html`. Si just the docs le modifie, récupérer la nouvelle version depuis `https://github.com/just-the-docs/just-the-docs/blob/main/_layouts/default.html`
* Mettre les liens des urls dans les billets en gras (règle dans `_sass/custom/custom.scss`)
* S'assurer que Google indexe bien le site
    * Y a toujours des soucis avec les vieilles pages pirates mais les bonnes pages sont bien indexées
* Liens LinkedIn Youtube Github dans le footer de la navbar
* Voir dans le repo GitHub si y a pas des articles à rapatrier
    * Notes de maths : Loi binomiale, Équation canonique
* Lightbox pour zoomer sur les images
    * On peut cliquer sur toutes les images et zoomer sur PC et téléphone
* Ajouter un espace pour les discussions
* Rapatrier la page Git Survival de GitHub ici
* Rapatrier la page install Linux Mint qui est sur GitHub
* Faire une feuille Sessions.pdf pour docs\07_moto\002_feuille_sessions\feuille_sessions.md
* Faire une checklist.pdf
* Page 404
* Centrer les vidéos
* Remplacer les CTRL + A par **CTRL + A** (vérifier ALT et WIN)
* Mettre à jour la façon d'écrire LaTeX partout sur le site : `$$\mathrm{\LaTeX}$$`
* Snowboard, ajouter des photos et des vidéos
* Voir cette histoire de pull request de la part de Just The Docs
* robots.txt : vérifier dans Google Search Console > Paramètres
* sitemap : fix url in _config.yml + modify _includes\head_custom.html
* Test du site avec outils Google : Google Search Console, PageSpeed Insights
* Ajouter un indicateur de durée de lecture en haut des pages
* Installer Google Analytics
* Configurer le site pour supporter les simples $ pour les équations
    * Impossible : <https://github.com/just-the-docs/just-the-docs/discussions/1593>
* Comment faire des liens (ancres) au sein d'une même page en markdown
* Correcteur ortho FR dans VScode
* Voir comment permettre le téléchargement de fichiers pdf, zip, xlsx...
* Porter les pages de SOS pour tester les outils de récupération du site WP
* Back to Top
* First et last Edit en bas de page
