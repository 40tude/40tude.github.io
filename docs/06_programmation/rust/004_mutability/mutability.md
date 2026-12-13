---
published: true
lang: fr
layout: default
title: "Bindings en Rust : Bien Plus Que de Simples Variables - 01"
description: "Rust, épisode 1 : parler de binding plutôt que de variable, immutable n'est pas const, où placer mut. Exemple tiré de l'exercice Rustlings move_semantics3."
image: docs/06_programmation/rust/004_mutability/assets/stack_heap.webp
parent: "Rust"
#math: mathjax
nav_order: 104
date               : 2025-04-25 11:00:00
last_modified_date : 2026-12-12 22:16:39
---

# Bindings en Rust : Bien Plus Que de Simples Variables
{: .no_toc }

Binding plutôt que variable, et mutabilité du binding
{: .lead }

The English version of this page is available [here]({%link docs/06_programmation/rust/004_mutability/mutability_us.md%})

Cet article est le premier épisode d'une série de 4. La liste des épisodes est à la [fin de la page](#les-episodes).

## TL;DR
{: .no_toc }
Dans un contexte Rust, je pense qu'il est préférable de ne plus parler de variables mais uniquement de bindings. En effet un binding est plus riche qu'une variable classique.
1. Il associe un nom à l'état d'une instance d'un type ``<T>``
1. Il ajoute des propriétés
    * de mutability
    * de ownership
    * de borrowing
    * de lifetime
1. L'analyse statique du code s’assure que les propriétés des bindings sont respectées.

Dans cet épisode :
* Par défaut, en Rust, tout est immutable. Et *immutable* ce n'est pas *constant* (``const``).
* ``mut`` qualifie le binding, pas le type : on écrit ``fn fill_vec(mut vec: Vec<i32>)`` et pas ``fn fill_vec(vec: mut Vec<i32>)``.
* Un ``Vec<T>`` est fait de 2 morceaux : une structure de contrôle sur la stack et les données sur le heap.

À garder sous le coude pour toute la série :
* ``blablabla`` est un **binding** mutable/immutable qui lie le nom ``blablabla`` à l'**état** d'une instance concrète d'un type `<T>`.
* **Ownership rule** : Each concrete instance has a single owner at any given time and is automatically dropped when that owner goes out of scope.
* **Reference rule** : At any given time you can have **either** one mutable reference (writer) or multiple immutable references (readers).
* Compilers makes sure the good things happen — the logical errors are on you.

## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}

## Introduction

<!-- ### Exercice move_semantics3.rs de Rustlings  -->

Comme beaucoup de ceux qui débutent avec Rust, j'ai installé [Rustlings](https://github.com/rust-lang/rustlings). Voici le code de l'exercice ``move_semantics3.rs``.

```rust
// TODO: Fix the compiler error in the function without adding any new line.
fn fill_vec(vec: Vec<i32>) -> Vec<i32> {
    vec.push(88);
    vec
}

fn main() {
    // You can optionally experiment here.
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn move_semantics3() {
        let vec0 = vec![22, 44, 66];
        let vec1 = fill_vec(vec0);
        assert_eq!(vec1, [22, 44, 66, 88]);
    }
}
```

Perds pas de temps. Copie-colle le code ci-dessus dans la page de l'excellent [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024) et appuie sur ``Test``. Tu devrais voir un message qui ressemble à ça :


```rust
Compiling playground v0.0.1 (/playground)
error: expected type, found keyword `mut`
 --> src/main.rs:1:18
  |
1 | fn fill_vec(vec: mut Vec<i32>) -> Vec<i32> {
  |                  ^^^ expected type

error[E0423]: expected value, found macro `vec`
 --> src/main.rs:2:5
  |
2 |     vec.push(88);
  |     ^^^ not a value

error[E0423]: expected value, found macro `vec`
 --> src/main.rs:3:5
  |
3 |     vec
  |     ^^^ not a value

For more information about this error, try `rustc --explain E0423`.
error: could not compile `playground` (bin "playground") due to 3 previous errors

```

Bref, ça passe pas à la compilation et le but de l'exercice, c'est justement de corriger le code afin de satisfaire le compilateur.

### Note
Quand je dis que "ça passe pô à la compilation" c'est un abus de langage. En fait, quand on "compile" voici les grandes étapes et les différents outils mis à contribution. Dans ce qui suit, je vais continuer à dire "ça passe pas à la compilation" mais maintenant on est d'accord sur ce que cela sous-entend. J'ai mis en gras 2 des étapes dont on va avoir l'occasion de reparler.

| Étape                         | Description rapide |
|:-------------------------------|:-------------------|
| Parsing / Lexing               | Le code source est découpé (tokens) puis organisé |
| AST Construction               | Construction d'un arbre syntaxique abstrait (AST) |
| Name Resolution                | Résolution des chemins (``foo::bar``), variables, modules |
| Type Checking                  | Chaque [expression]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions), [fonction]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure), variable est strictement typée |
| Trait Resolution               | Les contraintes de trait sont vérifiées |
| **Lifetime Analysis**          | Analyse des durées de vie (``'t``, etc.) pour les références |
| **Borrow Checking**            | S'assure qu'il n'y a pas de conflits de mutabilité ou d'aliasing |
| Const Evaluation               | Les ``const`` sont calculées pour validation |
| MIR Construction               | Rust transforme le code en une représentation intermédiaire optimisée pour les analyses (le MIR) |
| MIR Optimizations              | Rust optimise le MIR avant de le descendre en LLVM (low level virtual machine, voir clang par ex.) |
| Code Generation (LLVM IR)      | Rust génère le code intermédiaire LLVM |
| LLVM Optimizations             | LLVM optimise encore plus |
| Machine Code                   | Le code binaire est produit |

OK... Revenons sur le code. Dans la section ``test`` on crée un vecteur `vec0` qu'on passe comme [argument]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) à une fonction ``fill_vec()``. Cette dernière retourne un vecteur ``vec1`` qui n'est autre que le précédent auquel on a ajouté la valeur 88 (voir la ligne ``assert``).

De son côté la fonction ``fill_vec()`` possède un [paramètre]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) ``vec`` qui est un vecteur de ``i32`` et elle retourne un vecteur de ``i32``. Dans le corps de la fonction il y a un ``.push(88)`` qui modifie le contenu du vecteur.



Voici la solution que j'ai proposé :

```rust
// TODO: Fix the compiler error in the function without adding any new line.
fn fill_vec(mut vec: Vec<i32>) -> Vec<i32> {
    //      ^^^----- Do you see the `mut` here?
    vec.push(88);
    vec
}

fn main() {
    // You can optionally experiment here.
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn move_semantics3() {
        let vec0 = vec![22, 44, 66];
        let vec1 = fill_vec(vec0);
        assert_eq!(vec1, [22, 44, 66, 88]);
    }
}
```
Dans la signature de la fonction ``fill_vec()`` j'ai rajouté un `mut` devant le paramètre ``vec``.

***Ok, super... Et?*** Hé bien maintenant il va falloir expliquer ce qui se passe et cela va nous permettre de revenir sur pas mal de sujets.




















## Mutabilité du binding

On s'intéresse à la première ligne de code

```rust
let vec0 = vec![22, 44, 66];
```

Ici `vec0` est un **binding** immmutable qui lie le nom ``vec0`` à l'état complet d'une instance concrète de type ``Vec<i32>``

***Hep, hep, hep. Tu peux reprendre? Ça y est, tu m'as perdu... Je vois ce qu'est un vecteur de ``i32``. C'est un tableau dont la taille peut varier et qui contient des entiers codés sur 32 bits. Par contre binding... Pourquoi tu dis pas simplement qu'on déclare une variable ``vec0`` ?***

En fait, si on était dans un autre langage de programmation, C++ par exemple, oui, on dirait que la ligne correspond à la déclaration de la variable ``vec0``. Après ça, j'expliquerai que, en gros, on associe au nom `vec0` (qu'on va manipuler dans le programme) une zone mémoire qui contient des valeurs.

En Rust la notion de binding va plus loin :
1. Il y a toujours l'association d'un nom à une valeur. On verra plus loin que c'est plutôt l'association d'un nom à l'état d'une instance mais bon c'est pas important pour l'instant.
2. Qu'on enrichi de propriétés supplémentaires. Exemples : Qui est propriétaire? Peut-on modifier? Peut-on prêter? Pendant combien de temps?...
3. Ces propriétés sont utilisées au moment de la compilation (pas lors de l'exécution) pour prouver que le code gère correctement la mémoire (lecture, écriture, libération, accès concurrents...)

Un binding c'est donc un engagement fort (un contrat). On le signe avec notre sang auprès du compilateur et ce dernier refusera de compiler notre code si on ne respecte pas notre parole. Comme tu le vois, en Rust l'ambiance est assez sympa, mais bon, c'est pour notre bien.

Ceci étant posé, je propose qu'à partir de maintenant on commence à utiliser le mot binding au lieu du mot variable.

Maintenant, il faut le savoir, mais en Rust, par défaut, **tout est immutable**. Là, où par exemple en C++, tout est mutable par défaut.

```cpp
// code C++
int       x = 42; // pas const par défaut
const int y = 42; // une constante

```

En Rust, c'est le contraire :

```rust
let mut x = 42;   // binding mutable
let     y = 42;   // binding immutable par défaut
const   MAX_SCORE: u32  = 42; // une constante
                              // pour montrer que les constantes existent dans Rust


```


{: .note-title }
>Pourquoi Rust parle de "Immutable" et pas de "Constant"?
>
> En Rust, les variables sont **immutable par défaut** (j'utilise exprès le mot utilisé dans la documentation US), et le contraire de *mutable* c'est *immutable*—**pas** *constant*. C'est intentionnel.
>
>`let` crée un **binding**, qui lie un nom à une valeur. Par défaut ce lien est **immutable**.
>
>Utiliser `mut` permet de changer la valeur à laquelle réfère le binding.
>
>C'est différent de décalrer une **constante**, avec le mot clé `const`.
>
>Une `const` dans Rust est:
>* Evaluée à la compilation
>* Remplacée par sa valeur quand elle est utilisée
>* Jamais modifiable, pas même si on ajoute `mut`
>* Pas attachée à un emplacement mémoire comme un binding
>
>Donc même si les bindings immutables et les constantes ne peuvent pas être modifiées, ce sont des **concepts differents**:
>
>* `immutable` précise si un binding peut être réassigné ou non
>* `const` définit à la compilation une valeur qui est embarquée dans le binaire
>
>C'est pourquoi Rust parle de **immutabe** au lieu de constance qui il est question de variables. Ils peuvent sembler proches mais ils servent des objectifs différents.


Ok,  revenons sur le sujet. Concernant le code précédent, c'est pas mieux ou moins bien en C++ c'est juste une philosophie différente. En C++ il faut que je précise si je veux qu'une variable soit constante. En Rust il faut que je précise si je veux qu'un binding soit mutable. Du point de vue de la sécurité/sûreté il y a sans doute un avantage à ce que tout soit constant par défaut. C'est vrai que si on peut éviter de casser une fusée au décollage en écrivant un 1 là où il ne faut pas, c'est pas plus mal. Pour le reste, je suis certains que si demain on pouvait ré-écrire les specifications ISO du C++ c'est le choix que l'on ferait (C date de 72 et C++ de 85 alors que Rust ne date que de 2006).

Maintenant qu'on a parlé de binding et de non mutabilité par défaut, si je reviens sur la 1ere ligne de code :

```rust
let vec0 = vec![22, 44, 66];
```

`vec0` est bien un binding immutable sur un ``Vec<i32>``.

***Heu.. Attends... C'est le binding qui est immutable? C'est pas le contenu du vecteur? T'es sûr de ton coup?***







### Test de mutabilité du binding

{: .note }
Utilise le [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024). Fais des tests, plante tout, lis les messages du compilateur, "perd du temps" à essayer de comprendre ce qui se passe. Personne ne peut le faire à ta place et c'est plus rentable que de regarder des shorts de chattons sur YouTube.

OK... "You talkin to me?". Tu le prends sur ce ton? Allez, sors si t'es un homme. On va aller faire un test dehors. Copie-colle le code ci-dessous dans [Rust Playground](https://play.rust-lang.org/?version=stable&mode=debug&edition=2024) et appuie sur ``Run`` (CTRL+ENTER). C'est le même code qu'avant sauf que j'ai tout mis dans la fonction ``main()`` et, pour te faire plaisir, j'ai aussi ajouté un ``mut`` devant `Vec<i32>` dans la signature de la fonction `fill_vec()`.

```rust
fn fill_vec(vec: mut Vec<i32>) -> Vec<i32> {
    vec.push(88);
    vec
}

fn main() {
    let vec0 = vec![22, 44, 66];
    let vec1 = fill_vec(vec0);
    assert_eq!(vec1, [22, 44, 66, 88]);
}
```


Si tu tente d'exécuter le code, voilà le message du compilateur :

```rust
Compiling playground v0.0.1 (/playground)
error: expected type, found keyword `mut`
 --> src/main.rs:1:18
  |
1 | fn fill_vec(vec: mut Vec<i32>) -> Vec<i32> {
  |                  ^^^ expected type

error[E0423]: expected value, found macro `vec`
 --> src/main.rs:2:5
  |
2 |     vec.push(88);
  |     ^^^ not a value

error[E0423]: expected value, found macro `vec`
 --> src/main.rs:3:5
  |
3 |     vec
  |     ^^^ not a value

For more information about this error, try `rustc --explain E0423`.
error: could not compile `playground` (bin "playground") due to 3 previous errors

```

En gros... Il dit que sur la première ligne du code il y a une erreur de [syntaxe]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic). En effet, après les 2 points qui suivent le nom du paramètre `vec`, il attend un type et qu'il a lu `mut`. Maintenant, si tu modifies le code comme ci-dessous (dans la signature de `fill_vec()`, `mut` est passé devant le nom du binding `vec`) tout devrait bien se passer.


```rust
fn fill_vec(mut vec: Vec<i32>) -> Vec<i32> {
    vec.push(88);
    vec
}

fn main() {
    let vec0 = vec![22, 44, 66];
    let vec1 = fill_vec(vec0);
    assert_eq!(vec1, [22, 44, 66, 88]);
}

```

Je suis toujours scotché sur la première ligne de code. Je ne souhaite donc pas pour l'instant parler d'[appel]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) de fonction etc. Mais bon, le petit test qu'on vient de faire confirme ce que je disais. La mutabilité est une propriété du binding, ce n'est pas une propriété des données (`[22, 44, 66]`) et encore moins du nom (`vec0`).

***Ok... La mutabilité est associée au binding... Mais alors les données sont modifiables? Je comprends rien!***





### Un premier détour pour comprendre ce qui se passe en mémoire

Bouge pas. On va devoir faire un détour afin de comprendre ce qui se passe en mémoire. Cela devrait nous permettre de réaliser que dans cette dernière, physiquement, toutes les zones sont potentiellement mutables. Ce qui nous sauve c'est que dans le code on annonce ce que l'on veut (mutable, immutable) et qu'ensuite, le compilateur, aka Vinz Clortho le Maître des Clés de Gozer, veille au grain et autorise (ou non) que telle ou telle zone soit modifiée.

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/o1T-D_37qz0?si=SJxX45O-FpypvG-1&amp;start=14" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/o1T-D_37qz0"
    title=""
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;"></figcaption>
</figure>

Allez, c'est parti, je t'explique et ça tombe bien car le type de données ``Vec<T>`` (vecteur contenant des données de type ``T`` : `i32`, `f64`...) est intéressant. En effet, même si dans le code on le manipule comme une entité unique, il est constitué de 2 parties :
1. il y a d'un côté une structure de contrôle. Je la nomme PLC. C'est pas le terme officiel. Je crois avoir lu "structure ``Vec<T>``", "représentation interne" ou "méta-données".
1. et de l'autre le jeu de données (`[22, 44, 66]` dans notre exemple). Là, je crois que le terme officiel c'est tout simplement "buffer".

**La structure de contrôle PLC contient 3 champs :**
1. **P** : l'adresse où sont stockées en mémoire les données (`[22, 44, 66]`). C'est un pointeur.
1. **L** : la longueur actuelle du vecteur (3 dans notre exemple)
1. **C** : la capacité du vecteur (10 par exemple). Si tel était le cas, le vecteur contiendrait 3 éléments de type ``i32`` et il aurait la possibilité d'en recevoir 7 de plus avant de devoir être redimensionné.

**Le jeu de données :**
* C'est une zone mémoire qui contient les 3 entiers 32 bits : `[22, 44, 66]`

De plus, les 2 composants du type de données ``Vec<T>`` sont stockés dans 2 zones de mémoire différentes :
1. La structure de contrôle (PLC) est sur la stack
1. Le jeu de données est sur le heap

Si tu veux, tu peux imaginer qu'en mémoire la situation ressemble à ça :

<div align="center">
<img src="./assets/stack_heap.webp" alt="Rust stack heap" width="900" loading="lazy"/>
</div>

***Ok... Mais pourquoi un vecteur est découpé en 2 morceaux ? Et tu n'as toujours pas répondu : les données sont modifiables ou pas ?***

Pour répondre à ces deux questions il va falloir faire un second détour, par le passage de paramètres, la stack et le heap. C'est le programme de l'[épisode 2]({%link docs/06_programmation/rust/004_mutability/mutability_02.md%}).





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Les épisodes de la série
{: .no_toc #les-episodes}
* [Épisode 1]({%link docs/06_programmation/rust/004_mutability/mutability.md%}) : binding plutôt que variable, mutabilité du binding
* [Épisode 2]({%link docs/06_programmation/rust/004_mutability/mutability_02.md%}) : passage de paramètres, stack, heap et état d'une instance
* [Épisode 3]({%link docs/06_programmation/rust/004_mutability/mutability_03.md%}) : ownership, move et copie
* [Épisode 4]({%link docs/06_programmation/rust/004_mutability/mutability_04.md%}) : références, emprunts et durées de vie
