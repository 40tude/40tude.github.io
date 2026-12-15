# Skill refresh-article

Skill Claude Code qui met un ancien article au goût du jour : il aligne la forme sur `assets/_article_template.md`, corrige la langue, commite et donne un avis. Créé le 2026-12-09.

## Table des matières

- [Utilisation](#utilisation)
- [Ce que fait le skill](#ce-que-fait-le-skill)
- [Ce qu'il ne fait pas](#ce-quil-ne-fait-pas)
- [Fichiers](#fichiers)
- [Améliorer le skill](#améliorer-le-skill)
- [Pourquoi un skill et pas un agent](#pourquoi-un-skill-et-pas-un-agent)
- [Historique des passages](#historique-des-passages)


## Utilisation

Dans Claude Code, depuis la racine du dépôt :

```text
/refresh-article docs/03_maths/004_equation_de_bernoulli/004_equation_de_bernoulli.md
```

Ou simplement : "mets à jour l'article X". Un article par passage, un commit par article (`docs(<scope>): refresh to article template`). Rien n'est poussé : je relis le diff, puis je pousse.

Les suites à donner sont dans les issues : `gh issue list --label refresh`. Un commit qui les traite ferme l'issue avec `Closes #<n>` dans le corps du message. Labels complémentaires : `series-split`, `content-outdated`.


## Ce que fait le skill

* **Front matter** : complète les clés du template (`published`, `author`, `lang`, `twitter.card`...), dans l'ordre du template. Ne touche jamais `date` ni `last_modified_date`.
* **Titre et chapeau** : `# {{ page.title }}` + `{{ page.description }}` en `.lead`.
* **Séparateurs** : 3 lignes `<!-- ### -->` avant `##`, 1 ligne avant `###`, 1 ligne `<!-- --- -->` avant `####`. Ajoute `{: .no_toc }` sous `###` et plus. Fait par `scripts/separators.py`.
* **Images** : bloc `<figure>` du snippet `fig` (`max-width: 100%`), légende `<figcaption>` toujours présente, `alt` vérifié. La première image (hero) n'est pas lazy, toutes les autres oui.
* **Vidéos** : bloc `<figure>` + `<div>` du snippet `vid`, `loading="lazy"`. Une vidéo placée trop tôt est signalée, pas déplacée.
* **Liens** : `{:target="_blank"}` partout (externes et `{%link%}`), sauf ancres internes.
* **Langue** : orthographe, grammaire, typographie, sans changer le ton. Maths : `\ln`, `\cdot`, `\mathrm{d}t`.
* **Issue GitHub** (une par article, en anglais, label `refresh`) : ce qui a été fait, les suites à donner en cases à cocher, les points signalés et l'avis. Claude montre le brouillon et ne crée l'issue qu'après mon OK. Dans le chat, juste un résumé et le lien.


## Ce qu'il ne fait pas

* N'ajoute pas de section absente (TL;DR, TOC, conclusion, prologue) : il les suggère dans l'avis.
* Ne réécrit pas de paragraphe sans demander.
* Ne convertit pas les `.png` en `.webp` (le choix de qualité me revient) : il les signale.
* Ne renomme pas les sections (une section "Liens" reste "Liens").
* Ne pousse pas.


## Fichiers

```text
.claude/skills/refresh-article/
    SKILL.md            déroulé d'un passage (lire, éditer, vérifier, commiter, avis)
    checklist.md        toutes les règles appliquées, avec les blocs de référence
    lessons.md          leçons des passages précédents, pas encore dans checklist.md
    scripts/
        separators.py   pose les séparateurs et les {: .no_toc } (idempotent)
```

Le skill renvoie vers les sources existantes au lieu de les recopier : `assets/_article_template.md`, `CLAUDE.md`, `_notes/edition.md` (vidéo, image, liens, front matter) et `tools/alt_text/INSTRUCTIONS.md` (rédaction des `alt`).

Les snippets VS Code de référence sont `fig` et `vid` (`%APPDATA%\Code\User\snippets\markdown.json`). Le snippet `img` (ancien format `<div align="center">`) est à supprimer.


## Améliorer le skill

* À la fin d'un passage, Claude propose une leçon (deux au plus) seulement s'il y a vraiment quelque chose à apprendre. Je dis oui ou non.
* Une leçon acceptée va dans `lessons.md`. Si elle revient, elle devient une règle dans `checklist.md` et quitte `lessons.md`.
* Une nouvelle règle de mise en forme (nouveau snippet, nouveau choix de style) : la mettre d'abord dans le template ou dans `edition.md`, puis dans `checklist.md`.


## Pourquoi un skill et pas un agent

* Un skill tourne dans la conversation : je peux valider ou corriger en cours de route, et discuter de l'avis à la fin.
* Un agent tourne isolé et ne rend qu'un rapport : pratique pour traiter beaucoup d'articles d'un coup, mais il commiterait sans contrôle.
* Piste pour plus tard : un agent en lecture seule qui classe les articles par "dette" (pas de `lang`, ancien format d'image, liens sans `target`...) pour choisir le prochain article à traiter.


## Historique des passages

| Date | Article | Commit | Issue | Remarques |
|---|---|---|---|---|
| 2026-12-09 | bernoulli | `f522d0f9` | #43 | Erreur corrigée : `dy` dans l'exemple, `u = 1/h` au lieu de `1/y`. Lien Verhulst mort remplacé par Wikipédia. |
| 2026-12-09 | rust-fp | `11890807` | #44 | Erreur corrigée : boucle démarrant à `len()-2`, "greater than or equal". `book_cover.png` à convertir. |
| 2026-12-09 | pourcentages | `4141af8d` | #45 | 25 images converties en `<figure>`. Intégrales sans `dt`, "Surface Rouge" au lieu de "Verte", `S_{10-3}`. |
| 2026-12-12 | algorithmie | `7804101e` | #90 | Modifs de l'auteur commitées avant (`7a420562`). Erreur corrigée : priorité des opérateurs dans le code Ruby. `fortytude-title` sans point, `#ANCHOR` résolu. |
| 2026-12-13 | alimentation-sport | `2d5d640b` | #91 | Hero ajouté par l'auteur intégré au commit. NBSP + accents NFD (WordPress). Pas d'erreur de contenu ; nutrition simplifiée signalée. |
| 2026-12-13 | sucre | `ddde9cb7` | #92 | 18 vidéos converties (titres via oEmbed), 2 embeds bloqués (403). Lien OMS mort remplacé. Dates INSERM/coût obésité signalées. |
| 2026-12-13 | equa-diff | `d90e8b55` | #94 | Lancé par split-article. 18 alts réécrits. Erreurs corrigées : 0.1x0.1, signe J.A du lagrangien EM, `=` et `-` manquants (Maxwell). |
| 2026-12-13 | interets-composes | `f44c6e14` | #95 | Lancé par split-article. 22 légendes réécrites (copie des alts). Erreur corrigée : "récupérer 4 516 €" (c'est le gain). Insécables FR conservées. |
| 2026-12-13 | nmap | `3bb7c4fb` | #96 | Lancé par split-article. 11 alts précisés, 10 légendes réécrites (copie des alts). 7 blocs de code sans langage passés en `text`. |
| 2026-12-13 | sos-2-ep0 | `0ac04c0f` | #97 | Lancé par split-article. 41 images en `<figure>` avec légendes. Erreurs corrigées : `--rm`, `bochs.c`, `sos2.bin` (x2). `.gitignore.txt` du script signalé. |
| 2026-12-13 | dette-france | `77a7fa67` | #98 | Lancé par split-article. 64 liens ciblés, fragments `#:~:text=` retirés, ~50 corrections FR. Signalés : somme 89 vs 99 %, "loi TEPA dès 2018". |
| 2026-12-13 | windows-10-debloat | `5707fa16` | #99 | Lancé par split-article. 122 images en `<figure>` avec légendes. Erreurs corrigées : CTRL+SHIFT+ESC, tiret de `Checkpoint-Computer`, 4 ancres cassées. Autoliens `<url>` convertis. |
| 2026-12-13 | crible-eratosthene | `2a7129e3` | #100 | Lancé par split-article. 53 blocs de code typés (`nasm` au lieu de `bash`). Erreurs corrigées : `stdlio.h`, tableau static en BSS (pas le tas), 2^32-1, démonstration ("composé", `<`), `(100-5)/3`. |
| 2026-12-13 | course-a-pied | `eba0cd6f` | #101 | Lancé par split-article. 31 images en `<figure>`, 11 vidéos (1 en 401). Erreur corrigée : "cadence" (min/km) devient "allure". Hero resté lazy (img1 sous `## Introduction`) : règle hero revue (nombre de mots), 52 articles corrigés (`c1165667`). |
| 2026-12-14 | 50-percent-dev | `06478023` | #102 | Lancé par split-article. 6 images en `<figure>`, alts réécrits (copies des légendes), titres vidéo vides remplis. Deux conclusions `07` : la première retirée au choix de l'auteur (`66b2a5ee`). |
| 2026-12-14 | power-laws | `50c02d30` | #103 | Lancé par split-article. 13 figures (alts, légendes, héros eager), titre de la vidéo Veritasium corrigé. Erreurs corrigées : $$120\,000^{0.75}$$ et régression Kleiber (C = 3.4, pas 0.8). b de Gutenberg-Richter incohérent, signalé. |
| 2026-12-14 | ms-rust | `1ceeec54` | #104 | Lancé par split-article. Hero img00 en `<figure>`, `author` ajouté, cibles sur les liens History, titre réel de la vidéo RustConf. Aucune erreur de contenu. |
| 2026-12-14 | premier-contact | `56e381db` | #105 | Lancé par split-article. Légendes vidéo réécrites (copie des titres YouTube), ~20 corrections FR (cou-de-pied, après-midi...). Liens de navigation de la série laissés sans cible. Aucune erreur de fond. |
| 2026-12-14 | sos-2-ep1 | `d02b2508` | #107 | Lancé par split-article. 12 images en `<figure>` avec légendes, 58 NBSP du script du linker retirés. Erreurs corrigées : `sos.elf`, `mke2fs.conf`, `sources.list`, chemin `sos-code-article2`. Décision auteur : tous les liens en nouvel onglet (leçon premier-contact retirée). |
| 2026-12-14 | ollama | `25aaff91` | #108 | Lancé par split-article. Article récent passé à travers le backfill : 25 alt réécrits, `max-width` sur 32 figures, targets sur les liens internes. Aucune erreur de fond. |
| 2026-12-14 | gradient-descent-nd | `ac8c47eb` | #109 | Lancé par split-article. 8 images en `<figure>`, vidéo Flatland au format standard, ~15 corrections EN. Erreur corrigée : 3e composante de X^T e = 21.5 (pas 18), gradient et w mis à jour recalculés ; `N = 4` devient `N + 1 = 4`. |
| 2026-12-14 | architecture-rt-cvi | `c7b362b2` | #112 | Lancé par split-article. 7 images en `<figure>` (hero hoteuir), ~45 corrections FR, `<b>` parasites retirés de deux blocs de code, lien CVI mort remplacé par ni.com/cvi. Erreur corrigée : StartCallback envoie à la cible, pas à l'hôte. |
| 2026-12-14 | zx6r-000 | `ddd961be` | #113 | Lancé par split-article. Déjà aligné le 12/12 mais absent de l'historique : séparateurs, 11 NBSP WordPress, 8 corrections FR. Lecteur tutoyé partout ensuite (`5cbbe3a2`, choix de l'auteur pour la catégorie moto). Aucune erreur de fond. |
| 2026-12-14 | rsv4-001 | `2c9c6e55` | #118 | Lancé par split-article. Déjà aligné le 12/12, absent de l'historique : 11 corrections FR, lecteur tutoyé, lien https. Aucune erreur de fond. Article à un seul `##` : 3 intertitres ajoutés pour le split (accord auteur). |
| 2026-12-15 | gauss | `7ea9752a` | #119 | Lancé par split-article. 8 images en `<figure>`, 16 NBSP WordPress, ~35 corrections FR. Erreurs corrigées : tableau nabla `\partial y` au lieu de `\partial z` (3 lignes), facteur `1/ΔV` manquant dans « la divergence c'est la limite du flux ». `Div.webp` faux (div = 1 en x = 1 au lieu de 2), signalé. |
| 2026-12-15 | premiere-fois-circuit | `39d8b030` | - | Lancé par split-article. 12 images en `<figure>`, ~90 corrections FR, titre raccourci (92 vers 73 caractères). Alt de img04 faux (alpha est plus petit que bêta), sortie de piste sans regarder derrière explicitée (règle de l'auteur). |
| 2026-12-15 | first-track-day | `b5d654cc` | - | Lancé par split-article. 12 images en `<figure>`, sections passées en `##` comme en FR. Erreurs corrigées : sigles FR (PMSA, PV, PC, PS) restés dans le texte, alt de img04_us, « 100% throttle at the AP » contradictoire. Le PDF dit TP au lieu de PP, signalé. |
| 2026-12-15 | gradient-descent | `6df31932` | #120 | Sous le seuil de split (3 263 mots), gardé entier et retiré de #93. 10 images en `<figure>`. Erreurs corrigées avant (`4d5a8293`) : démonstration de la règle de mise à jour, valeurs des pas 10 et 15, légende du seuil. Réponses repliées du Q&A ajoutées ensuite (`ec6b2165`). |
