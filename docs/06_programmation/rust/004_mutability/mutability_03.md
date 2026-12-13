---
published: true
lang: fr
layout: default
title: "Bindings en Rust : Bien Plus Que de Simples Variables - 03"
description: "Rust, épisode 3 : la règle d'ownership, move contre copie, le trait Copy, et pourquoi le nouveau propriétaire peut rendre un binding mutable."
image: docs/06_programmation/rust/004_mutability/assets/ownerhip_rule.webp
parent: "Rust"
#math: mathjax
nav_order: 106
date               : 2025-04-25 11:00:00
last_modified_date : 2026-12-12 22:16:39
---

# Bindings en Rust : Bien Plus Que de Simples Variables
{: .no_toc }

Ownership, move et copie
{: .lead }

The English version of this page is available [here]({%link docs/06_programmation/rust/004_mutability/mutability_03_us.md%})

Cet article est le troisième épisode d'une série de 4. Si besoin, commence par l'[épisode 1]({%link docs/06_programmation/rust/004_mutability/mutability.md%}). La liste des épisodes est à la [fin de la page](#les-episodes).

## TL;DR
{: .no_toc }
* **Ownership rule** : Each concrete instance has a single owner at any given time and is automatically dropped when that owner goes out of scope.
* Pour un type qui n'implémente pas le trait ``Copy`` (``String``, ``Vec<T>``...), ``x = y`` est un **move** : après ça, ``y`` n'est plus utilisable.
* Passer un ``Vec<T>`` à une [fonction]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) ne fait transiter par la stack que sa structure de contrôle, quelle que soit la quantité de données.
* Le nouveau propriétaire fait ce qu'il veut : il peut requalifier le binding en ``mut``. C'est exactement ce que fait ``fn fill_vec(mut vec: Vec<i32>)``.

## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}

## Où en est-on ?

Pour rappel, voici le code de l'exercice ``move_semantics3.rs`` de Rustlings qui nous sert de fil rouge :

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

Dans les épisodes [1]({%link docs/06_programmation/rust/004_mutability/mutability.md%}) et [2]({%link docs/06_programmation/rust/004_mutability/mutability_02.md%}) on n'a étudié que la première ligne de la fonction ``move_semantics3()``. On en a conclu que `vec0` est un binding immutable qui lie le nom ``vec0`` à l'état complet d'une instance concrète d'un type ``Vec<i32>``, que la mutabilité est une propriété du binding et qu'un ``Vec<T>`` est fait d'une structure de contrôle (PLC) sur la stack et de données sur le heap.



## Seconde ligne de code

Tiens, voilà la ligne qui nous intéresse :

```rust
let vec1 = fill_vec(vec0);
```

Et je la met en regard de la fonction `fill_vec()`

```rust
fn fill_vec(vec: Vec<i32>) -> Vec<i32> {...}
```

Maintenant, afin de pouvoir avancer, je te redonne **LA** ownership rule de Rust :

<!-- {: .warning }
**Each value has a single owner at any given time and is automatically dropped when that owner goes out of scope.**  -->

{: .note-title }
> Ownership Rule
>
> Each value has a single owner at any given time and is automatically dropped when that owner goes out of scope.

Alors celle-là, tu l'imprimes et tu l'affiches dans tes toilettes...

<div align="center">
<img src="./assets/ownerhip_rule.webp" alt="Rust ownership rule" width="225" loading="lazy"/>
</div>

Compte tenu de ce que l'on a dit à propos des états et des instances concrètes, moi je garde en tête :

**Each concrete instance has a single owner at any given time and is automatically dropped when that owner goes out of scope.**

Concernant l'affichage dans tes toilettes, je te laisse gérer.

On va pas y passer 3H mais bon, certains mots sont importants.

**1. Each value has a single owner at any given time** : Ça, ça veut dire que lors de la compilation, l'analyse de code statique va suivre la trace de quel binding est propriétaire de quelle instance concrète et siffler la fin de la récréation si on essaie d'avoir 2 bindings sur la même instance. Attention on parle bien du propriétaire. J'ai une Ferrari. Même si je te la prête j'en reste le propriétaire. Par contre si je te la donne... "Donner c'est donner, reprendre c'est voler." Tu deviens le nouveau propriétaire et je n'ai plus aucun droit dessus.

Attention... Il y a donc une subtilité dans le code précédent et tu vas voir que ça va beaucoup mieux en le lisant. En effet, lors de l'[appel]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) `fill_vec(vec0)` qu'est-ce qui se passe ? On fait un passage par valeur? Un passage par référence ? On donne ou on prête le binding ``vec0`` à la fonction ? Oui, tu as raison, ça "ressemble" bigrement à un passage par valeur. Tout se passe comme si on écrivait :

```rust
vec = vec0
```

Autrement dit, on va donner le binding `vec0` à la fonction ``fill_vec()``.

**2. and is automatically dropped when that owner goes out of scope** : Un scope c'est juste une zone de code entre 2 accolades ``{`` et ``}``.

Illustrons ça à l'aide de l'ensemble du code de la fonction ``move_semantics3()`` qui se trouve dans la section `#[test]`.

```rust
fn move_semantics3() {
    let vec0 = vec![22, 44, 66];
    let vec1 = fill_vec(vec0);
    assert_eq!(vec1, [22, 44, 66, 88]);
}
```

Pas d'embrouille. On garde en tête qu'on vient de dire que le binding `vec0` a été donné lors de l'appel à à ``fill_vec()``. Pour l'instant, on a pas encore les connaissances nécessaires et donc je peux pas dire grand chose dessus.

Par contre, au retour de la fonction `fill_vec()`, ce qui est sûr, c'est que le binding ``vec1`` est le propriétaire d'un état. Là, ce que je peux dire c'est qu'à la dernière ligne, là où il y a l'accolade fermante, le binding `vec1` sort du scope. Et là, automatiquement, c'est même pas à moi de le faire, l'instance concrète à laquelle était lié ``vec1`` sera supprimée de la mémoire.

Afin que ce soit bien clair, l'instance concrète qui va être droppée (supprimée de la mémoire) c'est le ``Vec<i32>`` qui contient les valeurs ``[22, 44, 66, 88]``.


***Du coup, qu'est-ce qui va se passer sur la seconde ligne ?***

* le binding ``vec0`` est cédé par valeur à la fonction `fill_vec()` (c'est faux mais on y revient dans 2 min.)
* le binding ``vec0`` cesse d’être propriétaire
* le binding ``vec`` de ``fill_vec()`` devient propriétaire
* le binding ``vec0`` est invalidé. Il reste accessible mais on a une erreur de compilation si on tente de l'utiliser
* Au retour de la fonction `fill_vec()`, le binding immutable ``vec1`` relie le nom `vec1` à l'état de l'instance d'un type ``Vec<i32>``.
* `vec1` est propriétaire de l'instance en question













<!-- {: .important }
**À cet instant, concernant le binding il faut garder en tête :**
1. Il associe un nom à l'état d'une instance d'un type ``<T>``
1. Il ajoute des propriétés
    * de mutability
    * de ownership
    * ...
1. Lors de la compilation, via une analyse statique du code, le compilateur s'assure que les propriétés des bindings sont respectées. -->

{: .important-title }
> À cet instant, concernant le binding il faut garder en tête
> 1. Il associe un nom à l'état d'une instance d'un type ``<T>``
> 2. Il ajoute des propriétés
> * de mutabilité
> * de ownership
> * ...
> 3. L'analyse statique du code s’assure que les propriétés des bindings sont respectées.










## Etude de la fonction fill_vec()

```rust
fn fill_vec(vec: Vec<i32>) -> Vec<i32> {
    vec.push(88);
    vec
}
```

* La signature de la fonction indique qu'elle a en [paramètre]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) un binding ``vec`` qui est lié à l'état d'une instance d'un type ``Vec<i32>``
* La fonction retourne un binding qui est lié à l'état d'une instance d'un type `Vec<i32>`

La question qu'on peut se poser c'est comment, au moment de l'appel de la fonction, le ownership du binding ``vec0`` est-il passé à ``vec``. Là, ça va parce qu'on a 3 valeurs qui se battent en duel, mais si on avait un vecteur de 1 GB de données, on aurait un problème. Non?

Je te laisse réfléchir... Ayé?

Rappelle-toi Barbara, ce qui circule par la stack c'est pas le jeu de données lui même. Ici on a que `[22, 44, 66]` mais en fait, grâce au [principe d'indirection]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#indirection) et au pointeur de la structure de contrôle, peu importe la quantité de valeurs dans le vecteur. Seule la structure de contrôle (PLC) qui contient 3 valeurs de type simple va transiter par la stack. Pour te donner un ordre d'idée on peut assimiler ces 3 données à 3 entiers 64 bits. C'est hyper rapide et surtout, c'est indépendant du nombre de valeur dans le vecteur.

Par contre il faut garder en tête que c'est pas une **copie** de ``vec0`` dans ``vec`` sur mais un **move** (d'où le nom de l'exercice. Malins les mecs...).

***Attends, attends... Tu peux revenir sur ton histoire de move. T'es allez un peu vite.*** Pas de problème. Si je fais une copie de variables de type simple (trivially copyable, int, float... mais pas un ``Vec<T>``) le code ci-dessous fonctionne comme attendu :

```rust
fn main() {
    let mut my_int1 = 42;
    let my_int2 = my_int1;
    my_int1+=1;
    let my_int3 = my_int1;

    assert_eq!(my_int1, 43);
    assert_eq!(my_int2, 42);
    assert_eq!(my_int3, 43);
}
```
C'est peut être un détail pour vous mais pour moi ça veut dire beaucoup...🎹 Je copie ``my_int1`` dans ``my_int2`` et regardes, après la copie, je peux encore incrémenter ``my_int1`` et copier sa nouvelle valeur dans ``my_int3``. Un comportement normal quoi!

OK... Essayons de faire la même chose avec un type de données "pas simple" (``Vec<T>``, ``String``...) :

```rust
fn main() {
    let my_string1 = String::from("Zoubida");
    let mut my_string2 = my_string1; // my_string1 is no longer available
    my_string2.push_str(" for ever");
    let my_string3 = my_string2; // my_string2 is no longer available

    //assert_eq!(my_string1, "Zoubida"); // would panic
    //assert_eq!(my_string2, "Zoubida for ever"); // would panic
    assert_eq!(my_string3, "Zoubida for ever");
}
```

Tel quel, le code fonctionne mais si par malheur tu supprimes les commentaires des ``assert``, là le compilateur te saute à la gorge et tu meurs dans d'affreuses douleurs, oublié de tous. Par exemple, si je supprime le 1er commentaire voilà ce que je lis :

```rust
Compiling playground v0.0.1 (/playground)
error[E0382]: borrow of moved value: `my_string1`
 --> src/main.rs:7:5
  |
2 |     let my_string1 = String::from("Zoubida");
  |         ---------- move occurs because `my_string1` has type `String`, which does not implement the `Copy` trait
3 |     let mut my_string2 = my_string1; // my_string1 is no longer available
  |                          ---------- value moved here
...
7 |     assert_eq!(my_string1, "Zoubida"); // would panic
  |     ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ value borrowed here after move
  |
  = note: this error originates in the macro `assert_eq` (in Nightly builds, run with -Z macro-backtrace for more info)
help: consider cloning the value if the performance cost is acceptable
  |
3 |     let mut my_string2 = my_string1.clone(); // my_string1 is no longer available
  |                                    ++++++++

For more information about this error, try `rustc --explain E0382`.
error: could not compile `playground` (bin "playground") due to 1 previous error

```

Lis les messages du compilateur. Personne ne le fera à ta place et les gars se sont fait suer pour trouver un moyen de nous aider alors utilisons ce qu'ils mettent à notre disposition...

En plus c'est hyper clair. Le compilateur nous dit qu'à la ligne 3 il y a eu un move du binding ``my_string1`` vers le binding ``my_string2`` car le binding ``my_string1`` est lié à l'état d'une instance de type String et que ce type de donnée n'implémente pas de fonction qui permettrait de le copier (il n'implémente pas le trait Copy). Du coup, comme on peut pas faire de copie (mais uniquement un move) on a pas le droit, ni d'avoir faim ni d'avoir froid, certes, mais surtout, on a pas le droit d'utiliser le binding ``my_string1`` dans le ``assert`` pour le comparer à "Zoubida".

Histoire de te prouver que j'essaie d'être honnête... Bien sûr qu'il est possible de faire une copie explicite d'une String. Il faut utiliser ``.clone()``. Le truc ici c'est que comme le trait Copy n'est pas implémenté, par défaut on fait des ``.move()``.

En fait, à la fin de la ligne 3, tout se passe comme si ``my_string1`` n'était plus utilisable (c'est le cas) et que `my_string2` avait remplacé `my_string1`.

Il faut peut être retenir que :

| Opération | Syntaxe | Effet                          |
|-----------|---------|--------------------------------|
| Copie     | `x = y` | x et y sont utilisables         |
| Move      | `x = y` | x est utilisable, y n'est plus utilisable |



Ces histoires de move étant couvertes, je reviens au code de la fonction

```rust
fn fill_vec(vec: Vec<i32>) -> Vec<i32> {
    vec.push(88);
    vec
}
```

Il faut remarquer que lorsqu'on arrive dans le scope de la fonction ``fill_vec`` le binding ``vec0`` n'est plus propriétaire. Le nouveau propriétaire c'est ``vec``.

***Ah OK, ça y est je comprends. Après on fait un push, on retourne et c'est terminé.*** Oui, presque, mais entre temps on a une erreur de compilation à gérer. Un truc du style :

```rust
error[E0596]: cannot borrow `vec` as mutable, as it is not declared as mutable
 --> exercises\06_move_semantics\move_semantics3.rs:3:5
  |
3 |     vec.push(88);
  |     ^^^ cannot borrow as mutable
  |
help: consider changing this to be mutable
  |
2 | fn fill_vec(mut vec: Vec<i32>) -> Vec<i32> {
  |             +++

For more information about this error, try `rustc --explain E0596`.
error: could not compile `exercises` (bin "move_semantics3") due to 1 previous error

```

Bon là, bien sûr, personne ne lit et tout le monde râle... Faisons quand même l'effort de lire. Bon, alors, ça dit quoi ?
<!-- C'est vrai que depuis quelques années, dans le monde C++, que ce soit gcc, clang et même MSVC tout le monde fait des efforts. Y a pas de raison pour qu'il en soit différemment avec Rust. -->

Le compilateur indique clairement ce qui lui pose problème : `^^^ cannot borrow as mutable` et il nous indique que c'est ``vec`` le responsable. Cerise sur le gâteau il nous donne même la solution. Il dit `consider changing this to be mutable`. Et comme si c'était pas suffisant il donne enfin la solution `fn fill_vec(mut vec: Vec<i32>) -> Vec<i32> {` avec des petits `+++` comme dans un ``diff`` pour nous indiquer ce qu'il faut ajouter. C'est y pas mignon?

Sérieux, on atteint presque le Nirvana. À part le mot ``borrow``, il a tout bon. En gros ce qu'il est en train de dire c'est que ``vec`` étant un binding immutable, il n'autorise pas l’[invocation]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) de la [méthode]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) ``.push()`` dessus. En effet cette dernière tente de modifier l'état de l'instance concrète en y ajoutant la valeur 88.

***Ben qu'est ce qu'on fait alors?*** Lis je te dis... Le compilateur nous a donné la solution. Il faut re-qualifier le binding ``vec``. Rappelle toi par défaut tout est immutable. Donc dans la signature :

```rust
fn fill_vec(vec: Vec<i32>) -> Vec<i32>

```
Le paramètre ``vec`` est immutable. On doit donc modifier la signature comme le compilateur nous le propose :

```rust
fn fill_vec(mut vec: Vec<i32>) -> Vec<i32>

```

***Attends... Y a un truc que je comprends pas... On avait un vecteur non modifiable au début. On le passe à une fonction. Et zou il peut devenir modifiable... C'est pas très secure tout ça. Non?***

Revenons en arrière, au moment de l'appel. Qu'est ce qui se passe précisément... Rappelle-toi la règle du ownership : **Each value has a single owner at any given time and is automatically dropped when that owner goes out of scope.** (Each concrete instance has a single owner at any given time and is automatically dropped when that owner goes out of scope.)

Afin de respecter cette règle on a expliqué que ``vec0`` était "moved" et plus utilisable après l'appel de la fonction. Donc, pas d'angoisse, ``vec0`` n'étant plus utilisable personne ne peut vider ton compte en banque ou usurper ton identité numérique. Le côté "secure", c'est bon, c'est réglé.

Ensuite, et ça c'est important de le réaliser. C'est pas les données ou les zones mémoires qui sont mutables ou immutables. Ce sont les bindings (la mutabilité est une propriété du binding). Typiquement les données alloués sur le heap au moment de la création de ``vec0`` étaient "physiquement" mutables. Par contre le compilateur a surveillé la mutabilité du binding ``vec0``, il a vu qu'on avait rien fait d'illicite et c'est passé. Ensuite, on move le binding de ``vec0`` à ``vec``. OK très bien. Mais si je te donne ma Ferrari. Rien ne t'empêche d'y rajouter un crochet de caravane ou de la repeindre en jaune. Tu es le nouveau propriétaire, tu fais ce que tu veux. Autrement dit, il n'est pas interdit lors du transfer du binding de ``vec0`` à ``vec`` de le requalifier en mutable. Nous aurons alors le droit de modifier l'état de l'instance concrète à l'autre bout du binding.

Encore une fois, ces histoires de mutabilité, c'est une propriété du binding pas des données du binding. Par contre, c'est un contrat qu'on signe avec le compilateur et qu'on s'engage à respecter. Si je dis que ``vec`` est immutable dans la signature j'ai pas le droit de modifier l'état de l'instance de type ``Vec<i32>`` (et réciproquement si je qualifie le binding avec ``mut``). C'est le compilateur et en particulier le borrow checker de Rust qui est chargé de faire respecter la loi et on s'autorise à dire qu'il est aussi conciliant que le Juge Dredd.


<div align="center">
<img src="./assets/juge_dredd.webp" alt="Rust ownership rule with Judge Dredd" width="225" loading="lazy"/>
</div>








## La solution avec les commentaires associés

```rust
//`vec0` is a mutable binding that links the name ``vec0`` to the complete state of a concrete instance of type ``Vec<i32>``.
// On the heap, the data pointed to by ptr are not copied (and are mutable)
// The `mut` keyword allows the function to modify state of the local concrete instance of type Vec<i32>
// This is possible because fill_vec owns vec_in exclusively
// vec_in is a mutable binding to Vec<i32>, not a mutable Vec<i32> itself
// In the function signature, `mut` works just like it would in: let mut vec_in = ...
fn fill_vec(mut vec_in: Vec<i32>) -> Vec<i32> {
    vec_in.push(88); // the state is modified because the data are modified
    vec_in           // vec_in is moved to the caller
}

// fn main() {
    // vec0 is a immutable binding
    // A binding associates a name to a value + rules of ownership & borrowing
    // mutability is a property of the binding NOT a property of the value (nor the name)
    // The term binding in Rust represents a strong contract with the compiler, not just a “classic” variable.
    // Here, this means you cannot call vec0.push(...) or reassign vec0
    // However, the Vec internally holds a pointer to heap-allocated memory, which is mutable by nature
    // Rust allows the ownership of vec0 to be transferred (moved), even if the binding is not mutable

    let vec0 = vec![22, 44, 66]; // immutable binding: cannot change vec0 or call vec0.push(...)
                                 // but the heap memory behind it is mutable
                                 // On the heap, data pointed by ptr are mutable
    let vec1 = fill_vec(vec0);   // vec0 is moved into fill_vec
                                 // vec0 is no longer usable after this point

    assert_eq!(vec1, [22, 44, 66, 88]);
// }


```

Ici, pour modifier le vecteur, la fonction ``fill_vec()`` en devient propriétaire puis le rend. Dans l'[épisode 4]({%link docs/06_programmation/rust/004_mutability/mutability_04.md%}) on verra comment prêter un binding sans le céder : les références, les emprunts et les durées de vie.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Les épisodes de la série
{: .no_toc #les-episodes}
* [Épisode 1]({%link docs/06_programmation/rust/004_mutability/mutability.md%}) : binding plutôt que variable, mutabilité du binding
* [Épisode 2]({%link docs/06_programmation/rust/004_mutability/mutability_02.md%}) : passage de paramètres, stack, heap et état d'une instance
* [Épisode 3]({%link docs/06_programmation/rust/004_mutability/mutability_03.md%}) : ownership, move et copie
* [Épisode 4]({%link docs/06_programmation/rust/004_mutability/mutability_04.md%}) : références, emprunts et durées de vie
