# TODO

Idées de billets, choses à faire, choses faites.

<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table des matières

- [Idées de billets](#idées-de-billets)
- [TODO](#todo-1)
- [DONE](#done)

---

<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Idées de billets

* GPG & Pass
* Pareto et 50%-1%
* SOS Chapitres IV et suivants
  * Faire un driver de carte réseau avec Claude?
* IA et ML - Relire les notes OneNote de préparation certification Architect IA
* 52 nuances de physique
* Faire un billet sur le portage de WP vers markdown
* Mettre à jour la page : 022_compile_cpp_code_with_vscode
* Mettre à jour la page : Knee to knee

---

<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## MAINTENANCE & BUGS
* Lorem ipsum dolor, sit amet consectetur adipisicing elit. Necessitatibus commodi repudiandae natus consectetur tempora fugiat sequi animi maiores aut iusto, facilis non consequuntur veniam officia, corrupti perferendis molestiae. Nulla, molestias!



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TODO
* Revoir ces histoires de permalink. C'est pas clair pour moi
* Liens `NOT YET TRANSFERED` (2026-11-29) : remplacés par un lien vers l'article quand il existe, sinon par du texte simple (ils créaient des URL en 404 dans la Search Console). Articles de l'ancien site jamais transférés, à réécrire un jour peut-être puis à relier :
    * RSV4 sur circuit : roulages et stages 2023 (LFG 13 et 14/05, Le Vigeant 27-28/05, H2S 07-08/06, DRRS 23-24/08), roulage LFG du 30/04/23
    * ZX6R sur circuit (« Kawette »)
    * Course à pied, installation d'un Raspberry en ligne de commande, Win 11 + clé USB en français
    * Reste un commentaire HTML `(NOT YET TRANSFERED)` dans `first_track_day.md` (premier stage DRRS 2019), sans effet sur le site
* Voir les histoires de plugins
    * Ça va être chaud
    * Faut installer Ruby même si on a un plugin sous forme de gem
    * Faut l'installer avec Bundle etc.
* Performance : suite possible, voir « Pistes restantes » dans [exploitation.md](exploitation.md#pistes-restantes)
    * Façade YouTube
    * `defer` sur `lunr.min.js` et `just-the-docs.js`


* SEO - 42 articles sans image de partage (moyen)
  * Ils n'ont aucune image utilisable. Il y a deux solutions :
    1. une image par défaut pour tout le site (le logo 40tude, par exemple), ce qui demande une ligne dans _config.yml, que je ne touche pas sans ton accord ;
    1. une vraie image par article, plus long.

```text
Maths (4)
003_equations_differentielles_premier_ordre
011_le_nombre_e
012_formule_deuler
015_moins_par_moins_egale_plus : sa seule image, negative2.webp, est trop petite (300 x 168).

Windows (3)
001_finalize_windows_11_installation : images trop petites ou trop allongées.
014_raccourcis_powershell_windows_terminal
023_virtualbox

Linux (9)
001_format_use_usb_key_linux_cli
005_enable_automatic_update : images trop petites.
008_install_rpi0_from_rpi
009_rpi_lag_video_youtube_1080p
010_minibian_raspberry_pi_zero_w
011_debian_8_vmware_12
013_linux_from_scratch
015_install_clang

Programmation (19)

  Général :
  002_algorithmie_en_classe

  C :
  001_parcours_repertoire_recursif, 003_sqlite_et_cvi, 12_clang_pour_generer_du_code_assembleur, 13_top_50_fonctions_cvi

  C++ :
  CodinGame : 004_codingame, 006_codingame_medium
  Langage et outils : 009_rvalue_references_move_semantics, 010_compiler_llvm_clang_libcabi_libc, 015_the_rule_of_the_big_three..., 017_clang_format, 018_clang_tidy, 020_bonnes_pratiques
  Design patterns : 012_design_patterns_strategy, 013_design_patterns_observer, 014_design_patterns_decorator
  Rust : 010_codingame_setup (images trop petites)

Moto (2)
002_feuille_sessions
003_checklist_roulage

Snowboard (4)
07_echauffements_du_mardi_matin
08_premier_tire_fesses_en_snowboard
10_le_ollie
11_le_fakie

Divers (4)
005_2017_alimentation_sport
006_a_propos_sucre
009_el_capitan_hibernate
010_changement_batterie_mac
```

* SEO - Le taux de clic (le vrai levier, après le 28/12)
  * Au bilan du 28, si les 5 pages retitrées progressent, on applique la même méthode aux 10 pages suivantes qui ont le plus d'impressions et le moins de clics. C'est là qu'est le gros du potentiel : 112 000 impressions pour 686 clics sur 3 mois.


* SEO - Les liens entrants (hors code)
  * Partager les articles Rust sur Reddit et users.rust-lang.org. Ça reste le levier le plus puissant, et les grandes cartes d'aperçu fonctionnent maintenant.

* SEO - À regarder un jour : le rapport Core Web Vitals de Search Console. On ne l'a pas ouvert hier, et le travail de performance de novembre devrait y apparaître.




<!-- ###################################################################### -->
### Voir Claude/WIN/Lenteur clic droit Explorer Windows 11
* L'article : `C:\Users\phili\OneDrive\Documents\40tude.github.io\docs\04_windows\030_onedrive_and_dev_projects`
  * les images (attention aux fichiers personnels visibles), les pistes Node/.NET/CMake/Jekyll à vérifier, puis published: true.
* Les migrations au fil de l'eau, avec prompt_python.md ou prompt_rust.md. Les prochains candidats côté Python sont py-flashcards-2, qui a encore un .venv dans OneDrive, et claude_docker.
* Le **26 décembre** : le rappel dans ton agenda pour supprimer _migration_backups.
* Tout est consigné dans git_dirs_NEVER_TOUCH\README.md.
  * It also records two known issues for later:
    * the `rust-analyzer` logs that reappear inside projects
    * `launch.json` which still points to `${workspaceFolder}/target`.
* Plus tard : revenir sur PowerToys



---

<!-- ###################################################################### -->
<!-- ###################################################################### -->
* Articles sans image (ni `image:`, ni `<img`, ni `![]()`) : l'accueil affiche le logo (80, liste du 2026-11-30)
    * Série A tour of C++ : 42 pages (`06_programmation/cpp/a_tour_cpp/`)
    * `03_maths`
        * Equation différentielle du 1er ordre : `03_maths/003_equations_differentielles_premier_ordre/003_equations_differentielles_premier_ordre.md`
        * Une définition du nombre e : `03_maths/011_le_nombre_e/le_nombre_e.md`
        * La formule d'Euler : `03_maths/012_formule_deuler/formule_deuler.md`
    * `04_windows`
        * Raccourcis PowerShell & Windows Terminal : `04_windows/014_raccourcis_powershell_windows_term/raccourcis_powershell_windows_terminal.md`
        * VirtualBox : `04_windows/023_virtualbox/virtualbox.md`
    * `05_linux`
        * Format and use USB key : `05_linux/001_format_use_usb_key_linux_cli/001_format_use_usb_key_linux_cli.md`
        * Installer un Raspberry Pi Zero en ligne de commande : `05_linux/008_install_rpi0_from_rpi/install_rpi0_from_rpi.md`
        * Raspberry lag vidéo YouTube 1080p : `05_linux/009_rpi_lag_video_youtube_1080p/rpi_lag_video_youtube_1080p.md`
        * Minibian sur Raspberry Pi Zero : `05_linux/010_minibian_raspberry_pi_zero_w/minibian_raspberry_pi_zero_w.md`
        * Installer une Debian dans VMWare Workstation 12 Player : `05_linux/011_debian_8_vmware_12/debian_8_vmware_12.md`
        * Linux from Scratch : `05_linux/013_linux_from_scratch/linux_from_scratch.md`
        * Installer LLVM et Clang sous Debian : `05_linux/015_install_clang/install_clang.md`
    * `06_programmation`
        * Algorithmie en première S : `06_programmation/002_algorithmie_en_classe/algorithmie_en_classe.md`
        * Parcours récursifs de répertoires en C ANSI : `06_programmation/c/001_parcours_repertoire_recursif/parcours_repertoire_recursif.md`
        * SQLite et CVI : `06_programmation/c/003_sqlite_et_cvi/sqlite_et_cvi.md`
        * Clang pour générer du code assembleur : `06_programmation/c/12_clang_pour_generer_du_code_assembleur/clang_pour_generer_du_code_assembleur.md`
        * Les fonctions les plus utilisées dans les exemples CVI : `06_programmation/c/13_top_50_fonctions_cvi/top_50_fonctions_cvi.md`
        * CodinGame, puzzles en C++ : `06_programmation/cpp/004_codingame/codingame.md`
        * CodinGame, puzzles moyens en C++ : `06_programmation/cpp/006_codingame_medium/codingame_medium.md`
        * rvalue references et move semantics : `06_programmation/cpp/009_rvalue_references_move_semantics/rvalue_references_move_semantics.md`
        * Compiler llvm, clang, libc++abi et libc++ : `06_programmation/cpp/010_compiler_llvm_clang_libcabi_libc/compiler_llvm_clang_libcabi_libc.md`
        * C++ Design Patterns - Strategy : `06_programmation/cpp/012_design_patterns_strategy/design_patterns_strategy.md`
        * C++ Design Patterns - Observer : `06_programmation/cpp/013_design_patterns_observer/design_patterns_observer.md`
        * C++ Design Patterns - Decorator : `06_programmation/cpp/014_design_patterns_decorator/design_patterns_decorator.md`
        * The rule of the big three (and a half) - Source code : `06_programmation/cpp/015_the_rule_of_the_big_three_and_a_half_source_code/the_rule_of_the_big_three_and_a_half_source_code.md`
        * clang-format : `06_programmation/cpp/017_clang_format/clang_format.md`
        * clang-tidy : `06_programmation/cpp/018_clang_tidy/clang_tidy.md`
        * Bonnes pratiques C++ : `06_programmation/cpp/020_bonnes_pratiques/bonnes_pratiques.md`
    * `07_moto`
        * Feuille de sessions : `07_moto/002_feuille_sessions/feuille_sessions.md`
        * Checklist pour les roulages : `07_moto/003_checklist_roulage/checklist_roulage.md`
    * `08_snowboard`
        * Échauffements pour le Snowboard : `08_snowboard/07_echauffements_du_mardi_matin/echauffements.md`
        * Premier tire-fesses en snowboard : `08_snowboard/08_premier_tire_fesses_en_snowboard/premier_tire_fesses_en_snowboard.md`
        * Le Ollie en snowboard : `08_snowboard/10_le_ollie/ollie.md`
        * Le Fakie en Snowboard : `08_snowboard/11_le_fakie/le_fakie.md`
    * `99_divers`
        * 2017 - alimentation et sport : `99_divers/005_2017_alimentation_sport/2017_alimentation_sport.md`
        * À propos du sucre : `99_divers/006_a_propos_sucre/a_propos_sucre.md`
        * Mac (El Capitan) configurer le mode hibernate : `99_divers/009_el_capitan_hibernate/el_capitan_hibernate.md`
        * Changement de batterie Mac : `99_divers/010_changement_batterie_mac/changement_de_batterie_mac.md`

<!-- ###################################################################### -->
## DONE
* SEO - Les anciennes URL WordPress (décision déjà prévue le 28/12)
  * Quelques anciennes URL ont un équivalent sur le nouveau site, par exemple /a-tour-of-c/ et /how-to-use-vcpkg.../. Les rediriger récupérerait les liens externes qui pointent encore dessus. Ça passe soit par un plugin (Gemfile et _config.yml, à ton accord), soit par de petites pages de redirection, sans rien toucher à la config.
  * redirection aussi de 09_machine_learning qui a été renommée en 09_ml_ai
  * Fait le 2026-12-01 : 14 petites pages dans `redirects/` (11 WordPress + 3 ML). Les 13 URL spam (cialis, viagra...), `/blog/zx6r...`, `/rsv4...` et `gradient_descent.xlsx` restent en 404. Les liens externes ne pointent vers aucune ancienne URL. Mode d'emploi : `exploitation.md`, section SEO, Redirections.
  * Reste : **Validate Fix** sur Not found (404) dans Search Console, une fois en ligne.

* SEO
  * Les pages coding interview non indexées (moyen)
  * Google en juge une dizaine trop minces. Pistes :
    * Une vraie page d'index pour la série. Un sommaire avec un lien vers chacun des ~19 chapitres et chacun de leurs problèmes, une phrase par problème. C'est le plus rentable : une seule page à écrire, et chaque problème reçoit un lien interne.
    * Des liens « Précédent / Suivant » en bas de chaque problème, au moins dans un même chapitre.
    * Une introduction par chapitre : quand utiliser la recherche binaire, ses variantes, ses pièges. Elle pourrait servir de page d'index de chapitre et renvoyer vers ses problèmes.

* SEO
  * 1. Les 30 images sans alt (rapide)
  * Elles sont surtout dans 2 articles : git_survival_guide (14) et bayses (10). Le reste se compte à l'unité : traits_02 à 04, suspensions, why_rust_in_2025, bonus_31. Ce sont probablement les cas que l'agent a laissés volontairement : images décoratives, ou cas douteux qu'il a dû signaler dans son rapport. Je peux les passer en revue et trancher image par image.

* Textes alternatifs vides : 2041 images ont alt="" et 23 n'ont pas d'attribut alt. Seules 368 ont un vrai texte. Cela pénalise Google Images et l'accessibilité. C'est un gros chantier, à commencer par les articles les plus lus.

* SEO
    * Pas sûr de comprendre grand-chose au sujet
    * En plus je suis pas intéressé par le sujet

* Est ce que ça vaut le coup d'installer Ruby pour faire tourner en local ?
  * Quel interret?
  * Installer Ruby dans Docker? On fait rien?
  * Faire dans tous les cas une checklist et la garder dans exploitation.md
* Est ce que toutes les pages ont un frontmatter avec `lang: fr` ou `lang: en-US`?
* Ajouter une `description:` aux 312 articles qui n'en avaient pas (2026-11-30, un commit par catégorie, dates de mise à jour conservées grâce au hook)
* Voir les histoires de balise `rel="canonical"`
* Sur la page de garde
  * Créer une section/table "10 derniers articles mis à jour" (on garde 10 ou on passe à 5, voir dessous)
  * Ajouter une section/table "5 articles au hasard" (dans 5 catégories différentes)
* Dans la home page faire apparaître la catégorie (avec un lien) et la date de dernière mise à jour ?
* 07_moto/500_stage_de_radigues… : le champ image: utilise des \ au lieu de /, donc l'image de l'accueil est cassée.
* 03_maths/010_onde_stationaire… : la première image est une URL externe, et l'accueil la transforme en chemin local cassé.
* Optimiser le site pour la vitesse (just-the-docs.js = 1.6s je vois pas quoi faire) Fait en nov. 2026 : recherche différée, vignettes, icônes SVG, lightbox `defer`, CSS maison dans le thème. Banc de mesure, commandes et acronymes dans [exploitation.md](exploitation.md#performance)
* Voir ces histoire de Warning "Node.js 20 is deprecated" dans GitHub Actions Voir le fix et les explication dans [exploitation.md](exploitation.md)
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
* implement 404 page
* Sur la 1re page, la liste des 10 derniers billets mis à jour
* Centrer les vidéos
* Remplacer les CTRL + A par **CTRL + A** (vérifier ALT et WIN)
* Mettre à jour la façon d'écrire LaTeX partout sur le site : `$$\mathrm{\LaTeX}$$`
* Page Linux Mint à rapatrier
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
* Voir les histoires de permalinks : <https://jekyllrb.com/docs/permalinks/#front-matter>
* Back to Top
* First et last Edit en bas de page
