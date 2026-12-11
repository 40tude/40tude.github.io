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

La numérotation permet plus ou moins de fixer un ordre de priorité/facilité

* 000 - Pareto et 50%-1%
* 010 - GPG & Pass

* 100 - ?????????

* 200 - IA et ML - Relire les notes OneNote de préparation certification Architect IA

* 300 - ?????????

* 400 - 52 nuances de physique

* 500 - SOS Chapitres IV et suivants
  * Faire un driver de carte réseau avec Claude?

* 600 - ?????????

* 700 - ?????????

* 800 - Faire un billet sur le portage de WP vers markdown

* 900 - ?????????

---



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TODO
* Passer le contenu de TODO.md (ce fichier) en autant d'issue que nécessaires
  * Comment traiter les idée de billets ou les idée tout court. Des issues aussi ou bien y a de meilleures pratiques ?
* Modifier le skill refresh-article pour qu'à la fin il crée une issue par article avec son avis, les chaoses à faire etc.
* A la fin de sa tache, le skill refresh article rédige une issue sur github
* Relire Ollama et enlever la banner "under construction"
* Ajouter sur HOME
  * un lien sur une page avec les 20 derniers articles rédigés
  * un lien sur une page avec les 20 derniers articles modifiés (PAS SÛR)
* Voir ces histoires de MàJ du thème et la comparaison de certains fichiers (just-the-docs.js).
  * Comment on fait la MàJ? Quelle est la version de Just the docs, celle que j'utilise...
  * Voir exploitation.md
* Faire plus de liens sur la page docs\06_programmation\001_computer_science_vocabulary\computer_science_vocabulary.md
* Mettre à jour la page : Knee to knee
* Mettre à jour la page : 022_compile_cpp_code_with_vscode
* Liens `NOT YET TRANSFERED` (2026-11-29) : remplacés par un lien vers l'article quand il existe, sinon par du texte simple (ils créaient des URL en 404 dans la Search Console). Articles de l'ancien site jamais transférés, à réécrire un jour peut-être puis à relier :
    * RSV4 sur circuit : roulages et stages 2023 (LFG 13 et 14/05, Le Vigeant 27-28/05, H2S 07-08/06, DRRS 23-24/08), roulage LFG du 30/04/23
    * ZX6R sur circuit (« Kawette »)
    * Course à pied, installation d'un Raspberry en ligne de commande, Win 11 + clé USB en français
    * Reste un commentaire HTML `(NOT YET TRANSFERED)` dans `first_track_day.md` (premier stage DRRS 2019). Invisible sur le site, mais Google a quand même vu l'URL (404 en juillet 2026)
* Voir les histoires de plugins
    * Plugins maison dans `_plugins/` : ça marche déjà (`last_modified_at.rb`, `cip_nav.rb`), car le site est construit par GitHub Actions
    * Ruby est installé en local (WSL, voir [exploitation.md](exploitation.md#build-local-wsl))
    * Reste : un plugin sous forme de gem demande `Gemfile` + `_config.yml` (`bundle install`)
* Performance : suite possible, voir « Pistes restantes » dans [exploitation.md](exploitation.md#pistes-restantes)
    * Façade YouTube

* SEO - 42 articles sans image de partage (moyen)
  * Ils n'ont aucune image utilisable. Il y a deux solutions :
    1. une image par défaut pour tout le site (le logo 40tude, par exemple) : une ligne dans `_config.yml` ;
    1. une vraie image par article : plus long.


```markdown
published: true
author: 40tude
lang: fr
layout: default
title: "La formule d'Euler"
description: "Comprendre la formule d'Euler, e^(iπ) = -1, avec un niveau de terminale : on part tout doucement pour finir par saisir ce qu'elle veut dire. Article en PDF."
image: "docs/03_maths/003_equations_differentielles_premier_ordre/assets/img00.webp"
twitter:
  card: summary_large_image
parent: "Maths"
#nav_order: 2
math: mathjax
date: 2016-04-15 22:29:19
# last_modified_date is updated by tools/hooks/pre-commit
# last_modified_at (Google "dateModified") is copied from it at build time by _plugins/last_modified_at.rb: do not add it here
last_modified_date: 2026-12-03 11:33:19
```


```text


Divers (4)
005_2017_alimentation_sport
006_a_propos_sucre
009_el_capitan_hibernate
010_changement_batterie_mac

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
  001_parcours_repertoire_recursif,
  003_sqlite_et_cvi,
  12_clang_pour_generer_du_code_assembleur,
  13_top_50_fonctions_cvi

  C++ :
    CodinGame :
    004_codingame,
    006_codingame_medium

    Langage et outils :
    009_rvalue_references_move_semantics,
    010_compiler_llvm_clang_libcabi_libc,
    015_the_rule_of_the_big_three...,
    017_clang_format,
    018_clang_tidy,
    020_bonnes_pratiques

    Design patterns :
    012_design_patterns_strategy,
    013_design_patterns_observer,
    014_design_patterns_decorator

  Rust :
  DONE - 010_codingame_setup (images trop petites)


Snowboard (4)
DONE - 07_echauffements_du_mardi_matin
DONE - 08_premier_tire_fesses_en_snowboard
DONE - 10_le_ollie
DONE - 11_le_fakie

Windows (3)
DONE - 001_finalize_windows_11_installation : images trop petites ou trop allongées.
DONE - 014_raccourcis_powershell_windows_terminal
DONE - 023_virtualbox


Moto (2)
DONE - 002_feuille_sessions
DONE - 003_checklist_roulage

Maths (4)
DONE - 003_equations_differentielles_premier_ordre
DONE - 011_le_nombre_e
DONE - 012_formule_deuler
DONE - 015_moins_par_moins_egale_plus : sa seule image, negative2.webp, est trop petite (300 x 168).


```

* SEO - Le taux de clic (le vrai levier, après le 28/12)
  * Au bilan du 28, si les 5 pages retitrées progressent, on applique la même méthode aux 10 pages suivantes qui ont le plus d'impressions et le moins de clics. C'est là qu'est le gros du potentiel : 112 000 impressions pour 686 clics sur 3 mois.


* SEO - Les liens entrants (hors code)
  * Partager les articles Rust sur Reddit et users.rust-lang.org. Ça reste le levier le plus puissant, et les grandes cartes d'aperçu fonctionnent maintenant.

* SEO - À regarder un jour : le rapport Core Web Vitals de Search Console. Pas encore ouvert, et le travail de performance de novembre devrait y apparaître.

* SEO - Bilan du 28/12 dans Search Console
  * Résultat de la validation des 404 (lancée le 29/11) : les URL redirigées doivent être passées dans « Page with redirect ». Il restera en 404 les URL spam, `/blog/zx6r...`, `/rsv4...` et `gradient_descent.xlsx` : c'est voulu, une validation « Failed » est donc normale.
  * Sitemaps : statut « Success », lu après le 01/12 (nouvelles adresses des catégories).




<!-- ###################################################################### -->
### Voir Claude/WIN/Lenteur clic droit Explorer Windows 11
* Créer un skill `refresh-article`
* Revoir CLAUDE.md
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
* Sécurité - Vérifier que la chaîne de certificats de 40tude.fr ne contient pas de clé ECDSA P-256 (Apple bloquera les CA P-256 au 15 mars 2027, d'après la veille crypto)
  * Fait le 2026-12-11 : chaîne 100 % RSA. Feuille `www.40tude.fr` RSA 2048 (Let's Encrypt YR1, expire le 10/03/2027), intermédiaire YR1 RSA 2048, ISRG Root YR RSA 4096 (signée par ISRG Root X1).
  * GitHub Pages renouvelle le certificat tous les ~3 mois, le type de clé peut changer : revérifier vers mars 2027.
  * Commande : `"" | openssl s_client -connect www.40tude.fr:443 -servername www.40tude.fr -showcerts`, puis `openssl x509 -noout -text` sur chaque certificat. Chercher `NIST CURVE: P-256` ou `prime256v1` (`rsaEncryption` = OK). Ou dans Edge : cadenas > certificat > Détails > Clé publique.

* Relire ollama et enlever la banner "under construction"
  * faire un bench automatisé
  * faire un test ou le modele tournectoute la nuit pour optimiser un truc
* Revoir l'article ms-rust et la méthodologie
* Découper les articles Rust qui sont trop longs à lire

* Relire et améliorer les pages snowboard (c'est la saison)
  * Échauffements : l'article utilise toujours l'image de la catégorie (docs/08_snowboard/assets/img_02.webp) comme image de partage. C'est le seul sans image à lui.
  * Traversées : les 2 vidéos YouTube qui n'existent plus sont toujours là, avec leur commentaire TODO.

* Perfs : FCP bimodal sur l'article en mobile (voir « Pistes restantes »)

* Revoir ces histoires de permalink. C'est pas clair pour moi
  * Doc Jekyll : <https://jekyllrb.com/docs/permalinks/#front-matter>
  * Fait le 2026-12-01 : une seule règle pour toutes les catégories et sous-catégories (minuscules, `_`, slash final), 12 permalinks créés ou corrigés, 11 redirections des anciennes adresses, 12 `# permalink` commentés supprimés. Le hook pre-commit garde désormais les dates `1964`. Voir [exploitation.md](exploitation.md#permalinks).

* SEO - Les anciennes URL WordPress
  * Quelques anciennes URL ont un équivalent sur le nouveau site, par exemple /a-tour-of-c/ et /how-to-use-vcpkg.../. Deux options : un plugin (`Gemfile` et `_config.yml`), ou de petites pages de redirection, sans rien toucher à la config.
  * Redirection aussi de 09_machine_learning, renommé en 09_ml_ai
  * Fait le 2026-12-01 : 14 petites pages dans `redirects/` (11 WordPress + 3 ML). Les 13 URL spam (cialis, viagra...), `/blog/zx6r...`, `/rsv4...` et `gradient_descent.xlsx` restent en 404. Les liens externes ne pointent vers aucune ancienne URL. Voir [exploitation.md](exploitation.md#redirections-des-anciennes-url).
  * Validate Fix : pas nécessaire, une validation était déjà en cours depuis le 29/11. Bilan le 28/12 (voir TODO).

* SEO - Les pages coding interview non indexées
  * Fait le 2026-12-01 : page par chapitre, table des matières complète sur la page de la série, liens Précédent / Suivant ajoutés au build par `_plugins/cip_nav.rb`. Voir [exploitation.md](exploitation.md#indexation-google).
  * Google en juge une dizaine trop minces. Pistes de départ :
    * Une vraie page d'index pour la série. Un sommaire avec un lien vers chacun des ~19 chapitres et chacun de leurs problèmes, une phrase par problème. C'est le plus rentable : une seule page à écrire, et chaque problème reçoit un lien interne.
    * Des liens « Précédent / Suivant » en bas de chaque problème, au moins dans un même chapitre.
    * Une introduction par chapitre : quand utiliser la recherche binaire, ses variantes, ses pièges. Elle pourrait servir de page d'index de chapitre et renvoyer vers ses problèmes.

* SEO - Les 30 images sans alt
  * Elles étaient surtout dans 2 articles : git_survival_guide (14) et bayses (10). Le reste se comptait à l'unité : traits_02 à 04, suspensions, why_rust_in_2025, bonus_31. Probablement les cas laissés volontairement par l'agent : images décoratives, ou cas douteux.

* Textes alternatifs vides : 2041 images ont alt="" et 23 n'ont pas d'attribut alt. Seules 368 ont un vrai texte. Cela pénalise Google Images et l'accessibilité. C'est un gros chantier, à commencer par les articles les plus lus.

* SEO
    * Pas sûr de comprendre grand-chose au sujet
    * En plus je suis pas intéressé par le sujet

* Est ce que ça vaut le coup d'installer Ruby pour faire tourner en local ?
  * Quel intérêt ?
  * Installer Ruby dans Docker ? On ne fait rien ?
  * Faire dans tous les cas une checklist et la garder dans exploitation.md
  * Fait : Ruby dans WSL, voir [exploitation.md](exploitation.md#build-local-wsl)
* Est ce que toutes les pages ont un frontmatter avec `lang: fr` ou `lang: en-US`?
* Ajouter une `description:` aux 312 articles qui n'en avaient pas (2026-11-30, un commit par catégorie, dates de mise à jour conservées grâce au hook)
* Voir les histoires de balise `rel="canonical"`
* Sur la page de garde
  * Créer une section/table "10 derniers articles mis à jour"
  * Ajouter une section/table "5 articles au hasard" (dans 5 catégories différentes)
* Dans la home page faire apparaître la catégorie (avec un lien) et la date de dernière mise à jour ?
* 07_moto/500_stage_de_radigues… : le champ image: utilise des \ au lieu de /, donc l'image de l'accueil est cassée.
* 03_maths/010_onde_stationaire… : la première image est une URL externe, et l'accueil la transforme en chemin local cassé.
* Optimiser le site pour la vitesse (just-the-docs.js = 1.6s je vois pas quoi faire)
  * Fait en nov. 2026 : recherche différée, vignettes, icônes SVG, lightbox `defer`, CSS maison dans le thème. Banc de mesure, commandes et acronymes dans [exploitation.md](exploitation.md#performance)
* Voir ces histoires de Warning "Node.js 20 is deprecated" dans GitHub Actions
  * Le fix et les explications dans [exploitation.md](exploitation.md#warning-nodejs-20-is-deprecated-dans-github-actions)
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
