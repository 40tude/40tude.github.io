# Sécurité et vulnérabilités

Alertes Dependabot, PR de sécurité, vérifications à la main. Tout ce qui touche aux dépendances vulnérables du site et des outils.

En bref :

* Une alerte sur `Gemfile.lock` concerne le **site publié** : à traiter dans la journée.
* Une alerte sur `tools/perf` ou `tools/thumbnails` concerne un **outil local**, jamais publié : pas d'urgence.
* Le geste de base : **fusionner la PR Dependabot**, puis **`git pull`** sur le PC. L'alerte se ferme toute seule au scan suivant.
* « No security update is needed as X is no longer vulnerable » n'est **pas** une erreur : le correctif est déjà dans `master`. Attendre, ne rien faire.

## Table des matières

- [Ce qui est surveillé](#ce-qui-est-surveillé)
- [Vocabulaire](#vocabulaire)
- [Cycle de vie d'une alerte](#cycle-de-vie-dune-alerte)
- [Les messages de la page d'une alerte](#les-messages-de-la-page-dune-alerte)
- [Procédures](#procédures)
  - [A. Alerte reçue par mail](#a-alerte-reçue-par-mail)
  - [B. Alerte vue sur le site GitHub](#b-alerte-vue-sur-le-site-github)
  - [C. Après la fusion : mettre à jour le PC](#c-après-la-fusion--mettre-à-jour-le-pc)
  - [D. Une alerte qui ne se ferme pas](#d-une-alerte-qui-ne-se-ferme-pas)
  - [E. Trier les PR Dependabot en attente](#e-trier-les-pr-dependabot-en-attente)
  - [F. PR Dependabot npm (tools/perf)](#f-pr-dependabot-npm-toolsperf)
- [Vérifier soi-même](#vérifier-soi-même)
- [Historique](#historique)

---

## Ce qui est surveillé

| Fichier                                 | Publié ? | Suivi par Dependabot                  | Urgence      |
|-----------------------------------------|----------|---------------------------------------|--------------|
| `Gemfile.lock` (Jekyll, Just the Docs)  | Oui      | Oui, quotidien (`bundler`)            | Dans la journée |
| `tools/perf/package-lock.json`          | Non      | Oui, hebdo, groupé en une PR (`npm`)  | Quand c'est pratique |
| `tools/thumbnails/package-lock.json`    | Non      | Non, à la main                        | Quand c'est pratique |
| `.github/workflows/pages.yml` (actions) | -        | Non, voir `exploitation.md`           | Quand GitHub prévient |

Réglages dans `.github/dependabot.yml`.

Subtilité : pour `bundler`, `allow: dependency-type: direct` limite les **PR de version** aux gems listées dans le `Gemfile` (`jekyll`, `just-the-docs`). Les **alertes de sécurité**, elles, couvrent aussi les dépendances *transitives*. C'est le cas de `addressable` : je ne l'ai jamais demandée, c'est `jekyll` qui la tire (`addressable (~> 2.4)` dans `Gemfile.lock`).

## Vocabulaire

* **Alerte** (onglet *Security*, *Dependabot*) : « telle version de tel paquet dans tel fichier est vulnérable ». Numérotée (`#107`).
* **Advisory** (`GHSA-xxxx-xxxx-xxxx`, parfois un `CVE-...`) : la fiche publique de la faille. Plusieurs alertes peuvent pointer vers des advisories différentes sur le même paquet.
* **Affected versions** : les versions vulnérables, par exemple `>= 2.9.1, <= 2.9.2`.
* **Patched version** : la première version corrigée, par exemple `2.10.0`.
* **PR de sécurité** : PR ouverte par Dependabot pour corriger une alerte. Titre typique : `chore(deps): bump addressable from 2.9.1 to 2.10.0`.
* **PR de version** : PR ouverte par Dependabot pour suivre les nouvelles versions, sans faille derrière.

## Cycle de vie d'une alerte

```text
Advisory publiée
   -> Dependabot scanne Gemfile.lock : alerte "Open"
   -> Dependabot ouvre une PR de sécurité (seul, ou via le bouton)
   -> je fusionne la PR dans master
   -> Dependabot rescanne master (quelques minutes, parfois quelques heures)
   -> alerte "Closed" (motif : Fixed)
```

Une seule PR peut fermer plusieurs alertes sur le même paquet (« fix 2 Dependabot alerts on addressable »).

## Les messages de la page d'une alerte

| Message                                                               | Ce que ça veut dire                                                                 | Quoi faire |
|-----------------------------------------------------------------------|-------------------------------------------------------------------------------------|------------|
| *Create Dependabot security update* (bouton)                          | Aucune PR n'existe encore                                                           | Cliquer    |
| *Creating a security update for X* (rond qui tourne)                  | Dependabot prépare la PR                                                            | Attendre, recharger la page |
| *Review security update* (bouton) ou lien vers une PR                 | La PR existe                                                                        | L'ouvrir et la fusionner |
| *No security update is needed as X is no longer vulnerable*           | Le fichier de `master` contient déjà une version corrigée (PR déjà fusionnée)       | Rien. L'alerte se ferme au prochain scan. **Ne pas** cliquer *Try again* |
| *Dependabot cannot update X to a non-vulnerable version*              | Une autre gem bloque la montée de version                                           | Voir [D](#d-une-alerte-qui-ne-se-ferme-pas) |
| Alerte *Closed* avec *Fixed*                                          | Terminé                                                                             | Rien |

## Procédures

### A. Alerte reçue par mail

Mail, titre typique : `[40tude] A security advisory on addressable affects at least one of your repositories`

1. Dans le mail, cliquer sur le lien en bas. Il mène par exemple à `https://github.com/40tude/40tude.github.io/security/dependabot/107`
2. Lire la ligne sous le titre : `On addressable (RubyGems) Gemfile.lock`. Le fichier dit si c'est le site (`Gemfile.lock`) ou un outil (`tools/...`). Voir [Ce qui est surveillé](#ce-qui-est-surveillé).
3. Suivre le tableau [Les messages de la page d'une alerte](#les-messages-de-la-page-dune-alerte).
4. Le plus souvent : *Create Dependabot security update*, puis *Review security update*, puis sur la PR *Merge pull request*, puis *Confirm merge*.
5. Le push sur `master` relance `pages.yml` : le site est reconstruit avec la version corrigée. Vérifier dans l'onglet *Actions* que le run est vert.
6. [C. Mettre à jour le PC](#c-après-la-fusion--mettre-à-jour-le-pc).

Astuce : souvent, Dependabot a **déjà** ouvert la PR tout seul (mail séparé « Bump X from ... to ... »). Aller d'abord voir l'onglet *Pull requests*.

### B. Alerte vue sur le site GitHub

1. Sur le dépôt, onglet *Security* (*Security & quality*).
2. Catégorie *Dependabot* : liste des alertes ouvertes.
3. Pour chaque alerte, mêmes étapes que [A](#a-alerte-reçue-par-mail), à partir du point 2.
4. Commencer par l'onglet *Pull requests* : une PR Dependabot ouverte corrige peut-être déjà plusieurs alertes d'un coup.

### C. Après la fusion : mettre à jour le PC

La PR a été fusionnée **sur GitHub**. La copie locale, elle, a encore l'ancien `Gemfile.lock`. Si je l'oublie, mon prochain commit part d'une base en retard (et le build local WSL tourne avec l'ancienne gem).

```powershell
cd C:\Users\phili\OneDrive\Documents\40tude.github.io
git pull                                     # fetch the merged Dependabot commit
Select-String -Path Gemfile.lock -Pattern 'addressable \('   # check the new version

# Local WSL build only: install the new gem version
wsl -d Ubuntu-26.04 -- bash tools/local/jekyll-local.sh install
```

Si `git pull` refuse (« Your local changes would be overwritten ») : commiter ou mettre de côté (`git stash`) mes modifications, `git pull`, puis `git stash pop`.

### D. Une alerte qui ne se ferme pas

1. Vérifier que la version corrigée est bien dans `master` : sur GitHub, ouvrir `Gemfile.lock` et chercher le paquet. Ou en local après `git pull` (voir [C](#c-après-la-fusion--mettre-à-jour-le-pc)).
2. Si la version est bonne : attendre. Le scan peut prendre quelques heures. Le message *No security update is needed* le confirme.
3. Toujours ouverte le lendemain : onglet *Insights*, *Dependency graph*, *Dependabot*, puis *Check for updates* sur la ligne `Gemfile.lock`. Ça force un nouveau scan.
4. Si la version est mauvaise et que Dependabot ne sait pas faire la PR (une autre gem bloque) : faire la mise à jour à la main, dans WSL, puis commiter `Gemfile.lock`. Prudence : `Gemfile*` est dans la liste « Do not touch without asking » de `CLAUDE.md`, tester le build local avant de pousser.

```powershell
# Update a single gem in Gemfile.lock, from the repo root (Ruby lives in WSL)
wsl -d Ubuntu-26.04 -- bash -lc "export BUNDLE_PATH=~/.gems BUNDLE_APP_CONFIG=~/.bundle; bundle update --conservative addressable"
git diff Gemfile.lock
```

5. Dernier recours, et seulement si la faille ne me concerne pas : *Dismiss alert*, avec un motif (*Vulnerable code is not actually used*, *Risk is tolerable*...). Écrire pourquoi dans le commentaire.

### E. Trier les PR Dependabot en attente

Ça arrive à tout le monde : Dependabot ouvre des PR, je ne regarde pas l'onglet *Pull requests* pendant une semaine, et j'en retrouve dix. Pas de panique, la plupart sont **déjà inutiles**.

Routine, une fois par semaine (ou dès qu'un mail Dependabot arrive) :

1. Lister les PR ouvertes :

```powershell
gh pr list --author "app/dependabot"
```

2. Pour chacune, une seule question : **`master` contient-il déjà la version proposée (ou plus récente) ?** Onglet *Files changed* de la PR, comparer avec le même fichier dans `master`.
   * Oui : la PR est **obsolète**. La fermer.
   * Non, et le fichier est `Gemfile.lock` : **fusionner** (site publié), puis [C](#c-après-la-fusion--mettre-à-jour-le-pc).
   * Non, et le fichier est sous `tools/` : fusionner quand c'est pratique (voir [F](#f-pr-dependabot-npm-toolsperf)).
   * PR en conflit mais encore utile : commentaire `@dependabot rebase`.
3. Plusieurs PR qui touchent le même `package.json` avec la même montée de version (par exemple dix PR « Bump X and lighthouse », toutes en `lighthouse 12.8.2 -> 13.6.0`) : une seule suffit, ou aucune si `master` l'a déjà.

Fermer toutes les PR Dependabot de `tools/perf` d'un coup, une fois vérifié qu'elles sont obsolètes :

```powershell
# Close every open Dependabot PR that targets tools/perf
gh pr list --author "app/dependabot" --state open --json number,title --jq '.[] | select(.title | test("/tools/perf")) | .number' |
    ForEach-Object { gh pr close $_ --comment "Obsolete: master already has this update." }
```

Ensuite : `npm audit --prefix tools/perf` doit afficher `found 0 vulnerabilities`.

Pourquoi ça arrive : avant le regroupement dans `.github/dependabot.yml` (nov. 2026), Dependabot ouvrait **une PR par alerte**. Une montée de Lighthouse corrigeait tout d'un coup, mais les dix PR restaient ouvertes. Depuis, `open-pull-requests-limit: 1` et les `groups` évitent la rafale.

### F. PR Dependabot npm (tools/perf)

Le banc de mesure `tools/perf` utilise Lighthouse (Node.js), qui tire des dizaines de dépendances. C'est de là que venaient les alertes Dependabot de nov. 2026, pas du site lui-même (le `Gemfile.lock` était propre).

* `.github/dependabot.yml` regroupe toutes les mises à jour npm de `tools/perf` en **une seule PR par semaine** (une pour la sécurité, une pour les versions). Une rafale d'alertes = une PR, pas dix.
* Ces paquets ne sont **jamais publiés** sur le site (`tools/` est exclu dans `_config.yml`). Une alerte là-dessus ne met pas le site en danger : pas d'urgence, fusionner quand c'est pratique.
* Après la fusion, `Measure-Perf.ps1` voit que `package-lock.json` a changé et relance `npm ci` tout seul au prochain lancement.
* Lighthouse 13 demande Node.js 22.19 ou plus : `node --version`, sinon `winget upgrade OpenJS.NodeJS.LTS`.
* `tools/thumbnails` (sharp) n'est pas suivi par Dependabot. Mettre à jour à la main de temps en temps : changer la version de `sharp` dans `tools/thumbnails/package.json`, puis `npm install --prefix tools/thumbnails` (met à jour le `package-lock.json`), commit.

## Vérifier soi-même

Sans attendre GitHub, après un `git pull` :

```powershell
# npm tools (never published)
npm audit --prefix tools/perf
npm audit --prefix tools/thumbnails

# Ruby gems of the site, in WSL (bundler-audit installed once with: gem install bundler-audit)
wsl -d Ubuntu-26.04 -- bash -lc "bundle-audit check --update"

# Open Dependabot alerts, from the GitHub CLI
gh api "repos/40tude/40tude.github.io/dependabot/alerts?state=open" --jq '.[] | "#\(.number) \(.dependency.package.name) \(.dependency.manifest_path) \(.security_advisory.severity)"'

# Open Dependabot PRs
gh pr list --author "app/dependabot"
```

Rien affiché par `gh api` = aucune alerte ouverte.

À propos de Ruby : le site est construit par GitHub Actions avec Ruby `3.3` (`ruby-version` dans `pages.yml`), et en local avec le Ruby de WSL. Une alerte Dependabot ne demande **jamais** de changer la version de Ruby : seule la version de la gem dans `Gemfile.lock` compte.

## Historique

### 2026-12-02 : addressable (#107 et une autre alerte)

* Advisory : ReDoS dans les templates d'URI de `addressable`, versions `>= 2.9.1, <= 2.9.2`, corrigée en `2.10.0`. Touche surtout MRI Ruby 3.2 et TruffleRuby (le build utilise Ruby 3.3).
* 06:42 UTC : Dependabot ouvre la PR #40 (`addressable` 2.9.1 -> 2.10.0, `public_suffix` 7.0.5 -> 7.1.0), seul `Gemfile.lock` change.
* L'après-midi, sur la page de l'alerte : d'abord *Creating a security update*, puis *No security update is needed as addressable is no longer vulnerable*. Normal : la PR existait déjà, puis a été fusionnée.
* 17:18 UTC : PR #40 fusionnée. Les alertes se ferment au scan suivant.
* Rien de cassé : aucun changement de version de Ruby, `Gemfile` intact.
* Au passage : 10 PR npm `tools/perf` (#19 à #28, toutes Lighthouse 12.8.2 -> 13.6.0) encore ouvertes depuis le 2026-11-25, alors que la PR #30 avait déjà monté Lighthouse en 13.6.0. `npm audit` sur `master` : 0 vulnérabilité. Toutes fermées le 2026-12-02, voir [E](#e-trier-les-pr-dependabot-en-attente).
