# Skill split-article

Skill Claude Code qui découpe un article de plus de ~3 000 mots en série d'épisodes. Créé le 2026-12-13. Suivi des articles à découper : issue #93 (label `series-split`).


## Utilisation

```text
/split-article docs/03_maths/020_equa_diff_in_physics/equa_diff_in_physics.md
```

Un article par passage. Si l'article n'a jamais été rafraîchi, le skill lance d'abord `/refresh-article` (commit séparé). Rien n'est poussé.


## Conventions

* Mêmes répertoire et assets. Le fichier d'origine garde son nom et devient l'épisode 00 (pas de lien externe cassé). Les suivants : `<slug>_01.md`, `<slug>_02.md`...
* Article déjà épisode d'une série : sous-épisodes (`errors_06.md` -> `errors_06_01.md`), titres `- 06.00`, `- 06.01`.
* Paire bilingue : découpée aux mêmes endroits, un commit par langue.
* En haut : callout `{: .note }` qui liste les épisodes, "(vous êtes ici)".
* TL;DR par épisode seulement si l'article d'origine en avait un.
* En bas : `## À suivre`, puis tableau Précédent / Suivant. Pas de "précédent" sur l'épisode 00 ; le dernier renvoie à l'épisode 00.
* `nav_order` +.1, +.2 ; `date` +1 min par épisode ; `image:` de l'article d'origine dans tous les épisodes.

Détail complet : `.claude/skills/split-article/checklist.md`.


## Fichiers

```text
.claude/skills/split-article/
    SKILL.md            déroulé d'un passage
    checklist.md        toutes les règles, avec les blocs de référence
    lessons.md          leçons des passages précédents, pas encore dans checklist.md
```


## Historique des passages

| Date | Scope | Épisodes | Commit | Remarque |
|---|---|---|---|---|
| 2026-12-13 | equa-diff | 5 (4337, 3360, 3345, 2247, 2882) | `17fac950` | Refresh avant (`d90e8b55`, #94). Ép. 00 > 4 000 mots (section insécable). Héros dupliqués dans le corps. |
| 2026-12-13 | interets-composes | 5 (2225, 3994, 2434, 3989, 3393) | `ccfac8cd` | Refresh avant (`f44c6e14`, #95). Ép. 01 et 03 proches de 4 000 mots à cause de l'enchaînement. |
| 2026-12-13 | nmap | 3 (3326, 3251, 1933) | `548462d5` | Refresh avant (`3bb7c4fb`, #96). Ép. 02 court : conclusion + bonus en fin de série. 4 renvois internes liés. |
| 2026-12-13 | sos-2-ep0 | 3 (2474, 3042, 3234) | `81c8ac6d` | Refresh avant (`0ac04c0f`, #97). Déjà épisode 0 de SOS2 : parties `_01`, `_02`, encadré renvoyant à l'Episode 1. Pas de héros en partie 00 (logo juste dessous). |
| 2026-12-13 | dette-france | 3 (1652, 2706, 2729) | `ea57997d` | Refresh avant (`77a7fa67`, #98). 3 et non 2 : avec 2, un épisode > 4 000 mots. Ép. 02 sans figure : héros = img_02. |
| 2026-12-13 | windows-10-debloat | 3 (3349, 3396, 2750) | `8f61b2f4` | Refresh avant (`5707fa16`, #99). 3 et non 2 à cause d'un bug de `words2read` (alt des `<img>` multi-lignes comptés : 8 928 au lieu de 6 089, corrigé depuis). Mots réels : 2 476, 2 118, 1 995. 4 ancres internes reliées entre épisodes. |
| 2026-12-13 | crible-eratosthene | 2 (2618, 3568) | `7f7ab1dd` | Refresh avant (`2a7129e3`, #100). Une seule figure : héros de l'ép. 01 = img1. Conclusion écrite ensuite à la demande (`3bdae81c`). |
| 2026-12-13 | course-a-pied | 2 (3719, 1852) | `d9a8d0ed` | Refresh avant (`eba0cd6f`, #101). Déséquilibré : "Courir en 5/5" est un seul `##` de ~3 350 mots. Ép. 00 sans copie de héros, img1 rendue eager (`0d00b821`). |
| 2026-12-14 | 50-percent-dev | 2 (1448, 2994) | `b217de2c` | Refresh avant (`06478023`, #102). Coupe données / conséquences, ép. 00 < 2 000 mots. Conclusion en double retirée ensuite (`66b2a5ee`). Ép. 01 sans copie de héros, img05 eager. |
| 2026-12-14 | power-laws | 2 (2080, 2850) | `5dde4817` | Refresh avant (`50c02d30`, #103). Coupe exemples / théorie après « The General Recipe ». Héros ép. 01 = img08. TL;DR ép. 01 garde les 7 puces d'origine. |
| 2026-12-14 | ms-rust | 2 (2155, 2573) | `4f3aca1a` | Refresh avant (`1ceeec54`, #104). Coupe utilisateur / mainteneur avant `## 6`. Ép. 01 sans figure : image et héros reprennent img36_02. Ancre de `ms_rust_history.md` corrigée. |
| 2026-12-14 | premier-contact | 2 (2220, 2111) | `5d6a1398` | Refresh avant (`56e381db`, #105). Article d'une série à fichiers nommés : liste de série en ép. 00, Précédent/Suivant en fin d'ép. 01. Nouvelle règle : `image:` d'origine dans tous les épisodes (ligne du front matter seulement). Appliquée d'abord aussi aux héros (`a50fcd9c`), corrigé ensuite. Séries précédentes alignées, sauf crible. |
| 2026-12-14 | sos-2-ep1 | 2 (2293, 2667) | `e4c09ce5` | Refresh avant (`d02b2508`, #107). Parties 00/01 comme l'Episode 0, coupe avant « Follow the white rabbit ». Ligne de série retirée de l'encadré par l'auteur (`4b2b7c26`) : l'article a déjà sa liste. Liens entre parties sans cible, seule exception avec #82. |
| 2026-12-14 | ollama | 2 (1669, 2492) | `dc5a1eff` | Refresh avant (`25aaff91`, #108). Coupe sur l'échec Claude Code, avant « A New Hope ». 5 renvois « below/later » redirigés vers l'ép. 01. Héros ép. 01 : img31. |
| 2026-12-14 | gradient-descent-nd | 2 (2253, 2411) | `9eed64c2` | Refresh avant (`ac8c47eb`, #109). Coupe après la question du zigzag, avant Feature Normalization. Héros ép. 01 : img32. Corps parle d'« Episode 1/2 » pour les articles 1D/2D, collision avec Episode 00/01 (suivi #109). |
| 2026-12-14 | doc | 7 (1788, 2885, 1917, 2415, 3187, 1734, 1583) | `f6a9c996` | Re-découpage d'une série déjà en 5 épisodes, traitée comme un seul article. Réorganisation préalable en 3 parties (`e9e67fcd`) : callout par partie, section « How This Series Is Organized », Part 1.5 fondue dans la Part 1, exercice `self`/`&self` ajouté. Cible = temps affiché (code compris), pas words2read. Affiche en héros partout (choix auteur). Exemples Cargo renumérotés. Pas de refresh-article. |
| 2026-12-14 | errors | 13 (2280, 1701, 1503, 1752, 1760, 1824, 2083, 1687, 1898, 1459, 1794, 1799, 1476) | `2c2dfb14` | Re-découpage d'une série de 7 épisodes, traitée comme un seul article. Réorganisation préalable en 3 parties (`a8573c90`) : callout, « How This Series Is Organized », TL;DR par épisode, exercices Experimentation et Production ajoutés. Cible = temps affiché (10 à 24 min), mesuré sur le HTML construit. Ép. 06 et 07 = un seul `##` chacun. Héros img00 partout. Pas de fichier de code à renuméroter (dépôt externe). Solutions des exercices : #111. |
| 2026-12-14 | traits | 10 (3111, 2064, 1803, 1590, 1553, 1285, 1463, 2711, 2117, 1521) | `1065480d` | Re-découpage d'une série de 5 épisodes, traitée comme un seul article. Réorganisation préalable en 3 parties (`94c6f395`) : callout, « How This Series Is Organized », jalons de fin de partie, conclusion ajoutée (aucune avant), remarque « pas de piste orange ». 6 `###` de Blanket Implementation promus en `##` pour couper (section unique de ~31 min). Cible = temps affiché (12 à 23 min). Affiche en héros partout. Code dans un dépôt externe numéroté par démo : rien à renuméroter. Pas de refresh-article. |
| 2026-12-14 | architecture-rt-cvi | 2 (3223, 3691) | `10bdb067` | Refresh avant (`c7b362b2`). Coupe hôte / cible avant « Le code de la cible temps réel ». Héros ép. 01 : runontarget. Article chargé en code : temps affiché supérieur à words2read. |
| 2026-12-14 | zx6r-000 | 2 (2810, 2229) | `9b1468c2` | Refresh avant (`ddd961be`). Coupe recherche / visite avant « La première visite ». Ép. 01 sans figure : héros img00. « Suite au prochain épisode » final = billet suivant du blog, laissé. Passage au « tu » (`5cbbe3a2`). |
| 2026-12-14 | rsv4-001 | 2 (2860, 1578) | `aa8d00f3` | Refresh avant (`2c9c6e55`, #118). Article à un seul `##` : 3 intertitres ajoutés (accord auteur), coupe avant « Premier tour de la miss ». Héros ép. 01 : img10. « Un peu plus haut » devenu lien vers l'ép. 00. |
| 2026-12-15 | gauss | 2 (2596, 1696) | `52c8e542` | Refresh avant (`7ea9752a`, #119). Coupe par sujet avant « Passage d'une équation à l'autre » (coupe équilibrée possible après « À propos »). Ép. 01 : seule figure (setup) proche du haut, rendue eager sans copie. « La suite au prochain épisode » en fin de démonstration, signalé. |
| 2026-12-15 | premiere-fois-circuit | 5 (3028, 4555, 4166, 2186, 3691) | `089e3169` | Refresh avant (`39d8b030`). Ép. 00 réécrit : version condensée relue par l'auteur, le détail passe en ép. 01 à 04. Ép. 01 et 02 au-dessus de 4 000 mots, voulu. Version US à faire. |
| 2026-12-15 | first-track-day | 5 (3019, 3844, 3910, 1936, 3501) | `dc12894d` | Refresh avant (`b5d654cc`). Même plan que la FR, ép. 00 traduit du condensé FR. Section « What about logistics? » propre à la version US. |
