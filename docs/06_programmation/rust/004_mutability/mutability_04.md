---
published: true
lang: fr
layout: default
title: "Bindings en Rust : Bien Plus Que de Simples Variables - 04"
description: "Rust, épisode 4 : références mutables, règle des références, reborrow implicite, durées de vie (lifetimes) et variations autour de mut."
image: docs/06_programmation/rust/004_mutability/assets/klingon.webp
parent: "Rust"
#math: mathjax
nav_order: 107
date               : 2025-04-25 11:00:00
last_modified_date : 2026-12-12 22:16:39
---

# Bindings en Rust : Bien Plus Que de Simples Variables
{: .no_toc }

Références, emprunts et durées de vie
{: .lead }

The English version of this page is available [here]({%link docs/06_programmation/rust/004_mutability/mutability_04_us.md%})

Cet article est le quatrième et dernier épisode d'une série de 4. Si besoin, commence par l'[épisode 1]({%link docs/06_programmation/rust/004_mutability/mutability.md%}). La liste des épisodes est à la [fin de la page](#les-episodes).

## TL;DR
{: .no_toc }
* Pour prêter un binding sans en céder la propriété on passe une référence : ``&vec0`` pour lire, ``&mut vec0`` pour modifier.
* **Reference rule** : At any given time you can have **either** one mutable reference (writer) or multiple immutable references (readers).
* Après l'[appel]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke), ``vec0`` est de nouveau utilisable : c'est le reborrow implicite.
* Le binding et la référence ont chacun leur mutabilité : ``mut s: &str`` n'a rien à voir avec ``s: &mut String``.
* Quand une [fonction]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) retourne une référence, il faut parfois annoter les durées de vie pour que le compilateur puisse prouver qu'elle restera valide.

## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}

## Où en est-on ?

Dans les épisodes précédents on a vu qu'un binding lie un nom à l'état d'une instance concrète et qu'il porte des propriétés de mutabilité ([épisodes 1]({%link docs/06_programmation/rust/004_mutability/mutability.md%}) et [2]({%link docs/06_programmation/rust/004_mutability/mutability_02.md%})) et de ownership ([épisode 3]({%link docs/06_programmation/rust/004_mutability/mutability_03.md%})). Pour modifier un vecteur, la fonction ``fill_vec()`` de l'exercice Rustlings en devenait propriétaire (move) puis le rendait. Dans cet épisode on change d'exemple pour voir comment prêter un binding plutôt que le donner.



## Mutabilité des références

<!-- ### Exercice "Shift 0 to the end" de Coding Interview Patterns (Bonus p 5)  -->

Si tu ne l'as pas déjà fait, je te conseille vivement la lecture de ce bouquin

<div align="center">
<img src="./assets/coding_interview_patterns.webp" alt="Coding Interview Patterns" width="225" loading="lazy"/>
</div>

Je te passe les détails mais dans un des bonus du Chapitre 1 qui traite des "Two Pointers" il y a un exercice où on nous demande de regrouper à la fin d'un vecteur tous les zéros qu'on a pu trouver. Tu peux jeter un oeil sur ce puzzle [ici en Rust](https://github.com/40tude/rust_coding_interview) ou [là en Python](https://github.com/40tude/py_coding_interview).

Ci-dessous une solution en Rust

* Dans la fonction ``main()`` on créé un binding `vec0` qui lie le nom ``vec0`` à l'état complet d'une instance concrète de type ``Vec<i32>``.
* Tu remarques qu'au moment de sa création on donne au binding (``let mut vec0``) la propriété `mut`. On peut donc modifier l'état du vecteur.
* De manière très originale il y a ensuite une fonction nommée `shift_zeros_to_the_end()` à qui on passe en [argument]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) un truc à base de `vec0` (on y revient dans 2 minutes)
* Contrairement à ``fill_vec()``, la fonction ne retourne rien.
* Par contre, "Abracadabra !", sur la dernière ligne le ``assert`` nous permet de vérifier que les 0 ont bien été repoussés au fond du binding ``vec0``

```rust
fn main(){
    let mut vec0 = vec![1, 0, 5, 0, 3, 12];
    shift_zeros_to_the_end(&mut vec0);
    assert_eq!(vec0, [1, 5, 3, 12, 0, 0]);
}

fn shift_zeros_to_the_end(nums_in: &mut Vec<i32>){
    let mut left = 0;
    for right in 0..nums_in.len(){
        if nums_in[right] != 0 {
            nums_in.swap(left, right);
            left += 1;
        }
    }
}
```

* La signature de la fonction `shift_zeros_to_the_end()` indique qu'elle attend en [paramètre]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) un binding nommé ``nums_in`` qui est lié à, je sais pas trop quoi, à base de ``Vec<i32>``
* Le code n'a aucune importance ici
* Faut juste remarquer qu'une fois dans le corps de la fonction, on utilise ``nums_in`` comme un vecteur mutable (on peut échanger le contenu de 2 cellules par exemple)
* À la fin, tout se passe comme si la fonction ne retournait rien

Compte tenu de tout ce que l'on a déjà expliqué on va se permettre d'accélérer un peu et de focaliser notre attention uniquement sur 2 lignes
* `shift_zeros_to_the_end(&mut vec0);`
* `fn shift_zeros_to_the_end(nums_in: &mut Vec<i32>)`



### À propos de `shift_zeros_to_the_end(&mut vec0);`
Pour rappel dans le premier code, dans ``main()`` on avait une ligne du style

```rust
    let vec1 = fill_vec(vec0);

```
Ici on a une ligne du genre

```rust
    shift_zeros_to_the_end(&mut vec0);
```
C'est pas mieux ou moins bien. Le truc c'est qu'au retour de la fonction, on a pas de nouveau binding. On continue d'utiliser le binding original (`vec0`). Par contre il faut donner les moyens à la fonction `shift_zeros_to_the_end()` de pouvoir modifier l'état de l'instance concrète du type. Autrement dit, je t'ai prêté ma Ferrari et je te permets d'y faire le ménage.

L'idée, c'est que cette façon d'exprimer les choses traduit peut être bien notre intention ("tiens machin, vlà les clés, pense à passer l'aspirateur avant de me la rendre") mais bon, c'est un peu chaud au niveau des écritures (il y a même un petit côté Klingon...).

<div align="center">
<img src="./assets/klingon.webp" alt="Klingon" width="225" loading="lazy"/>
</div>

En fait ici, on ne veut pas céder la propriété du binding, on veut juste le prêter momentanément (le temps que le fonction `shift_zeros_to_the_end()` modifie l'état de l'instance concrète). Ça, en Rust cela se fait en passant comme argument, non pas le binding (si on le passe, il est moved et on le perd) mais une référence sur le binding.

Si je reprends l'ALU (arithmetic logic unit) du Problème à trois corps de l'épisode 2, j'utilise une seule feuille dans le classeur où j'écris un entier (les coordonnées) qui va permettre au récipiendaire de retrouver mon binding dans la plaine. En faisant comme ça, il sait où le trouver et il peut travailler dessus. Quand il a terminé le cavalier revient à vide (pas de valeur retournée). C'est le signal pour moi que je peux continuer mon travail mais en utilisant la version modifiée de mon binding original. Tout se passe donc bien comme si j'avais prêté le binding.

Du point de vu de la [syntaxe]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#syntax-difference-between-syntax-and-semantic), pour passer une référence sur un binding plutôt qu'un binding lui même on utilise la notation ``&my_binding``.

***Ben alors pourquoi dans le code je vois écrit ``&mut vec0`` ?*** T'es un grand garçon... Je te laisse réfléchir... Ayé? Non? Toujours pas ? Ok, qu'est ce qui se passe si dans la fonction ``main()`` on écrit une ligne du type :

```rust
    shift_zeros_to_the_end(&vec0);
```
C'est quoi la philosophie, l'état d'esprit de Rust (par rapport au C++ par exemple). Soit un peu à ce qu'on fait... On en a parlé dans l'épisode 1. Oui, très bien...

**Par défaut tout est immutable**. Et donc si on écrit la ligne de code précédente on dit au compilateur qu'on souhaite prêter la Ferrari mais on interdit toute modification. Et bien sûr ça ne va pas passer à la compilation car le compilateur va détecter que la signature de la fonction ``shift_zeros_to_the_end(nums_in: &mut Vec<i32>)`` n'est pas respectée (il y a un `&mut` qui traîne).

De plus, même sans parler de la signature du récipiendaire, Rust demande à ce j'exprime explicitement les autorisations de modifier que je donne. Comme je veux prêter le binding ``vec0``  je vais passer une référence et comme je veux permettre la modification de ce à quoi il fait référence, je dois écrire `shift_zeros_to_the_end(&mut vec0)`.

***C'est pas un peu dangereux?...Qu'est-ce qui se passe si on donne à plusieurs références susceptibles de modifier le même binding...*** Bravo, je suis fier de toi. Tu commences à raisonner comme le borrow checker de Rust. Je pense même que tu peux répondre à ta question. Qu'est-ce qui serait acceptable de ton point de vue? Oui, encore bravo, il y a une règle qui dit :

{: .note-title }
> Reference Rule
>
> At any given time you can have **either** one mutable reference (writer) or multiple immutable references (readers).


En français dans le texte cela veut dire que lors de l'analyse statique de code on va suivre les prêts et que lors de l'exécution du programme il ne nous sera permis d'avoir qu'une seule référence susceptible de modifier l'instance concrète sur laquelle elle pointe, ou alors, d'avoir plusieurs références susceptible de lire le contenu d'une même instance concrète. Entre pratique, cela signifie qu'on ne peut pas avoir un writer et 2 readers. C'est soit un writer soit 2 readers (fromage ou dessert mais pas les 2).

***Heu... Si je donne un ``&mut``, pourquoi je peux encore utiliser ``vec0`` après ? Il aurait dû être "consommé" et ne plus être disponible. Non ?***
Alors là... Tu vas pouvoir te la pêter au prochain repas de famille... En fait, quand on prête un binding ``vec0`` en tant que ``&mut vec0``, Rust réalise ce qu'on appelle un **reborrow implicite**:
* pendant l'appel à ``shift_zeros_to_the_end(&mut vec0)``, l'accès exclusif au contenu est transféré temporairement à la fonction
* à la sortie de la fonction, le reborrow se termine, et le binding ``vec0`` redevient accessible et utilisable normalement dans ``main()``
* contrairement à un move, ``vec0`` n'est pas perdu après l'appel. Il retrouve simplement ses droits d'usage initiaux.


**Notes :**
Je te confirme
* c'est ``&mut`` et pas ``mut&``
* pour une référence mutable tu verras `ma_fonction(&mut bob)` avec un espace
    * ``&mut`` est un opérateur composé en Rust
    * ``&mut`` est un seul "mot-clé logique", qui se lit "référence mutable à"
* pour une référence immutable tu verras surtout `ma_fonction(&bob)` sans un espace alors que ``shift_zeros_to_the_end(& vec0)`` est tout aussi licite mais pas ou très peu utilisé (je sais pas pourquoi, ça doit être historique)







### À propos de `fn shift_zeros_to_the_end(nums_in: &mut Vec<i32>)`

Ca va aller vite. Très vite. Car dorénavant, on est fort, très fort...

La fonction possède un seul paramètre qui est un binding immutable qui lie le nom ``nums_in`` à l'état d'une instance concrète de type ``&mut Vec<i32>``. Il est très important de voir ici que le binding est immutable mais que l'instance concrète à laquelle le nom ``num_in`` est liée est, elle modifiable.

***Quoi, quoi, quoi... J'ai rien compris.*** Dans l'épisode 3 on avait

```rust
fn fill_vec(mut vec_in: Vec<i32>) -> Vec<i32>{...}
```
Et on disait dans les commentaires : `vec0` is a mutable binding that links the name ``vec0`` to the complete state of a concrete instance of type ``Vec<i32>``.

Ici il n'y a pas de `mut` devant ``nums_in`` donc `nums_in` est un binding immutable. Ensuite le binding associe le nom `nums_in` à quoi? À l'état d'une instance concrète du type ``&mut Vec<i32>``. Dans le cas d'un type référence (mutable ou pas) sur un machin, une instance concrète c'est la référence elle même. Donc, je répète : ``nums_in`` est un binding immutable qui relie le nom ``nums_in`` à une instance concrète de type ``&mut Vec<i32>``.

Le binding n'est pas modifiable mais l'état de ``Vec<i32>`` est modifiable à travers la référence.





### La solution avec les commentaires associés
```rust

// the function use a immutable binding that links the name nums_in to the state of an instance of type ``&mut Vect<i32>``
// The binding nums_in is immutable, but it holds a mutable reference
// This means we can mutate the Vec it points to, but we cannot reassign nums_in itself
// nums_in cannot be reassigned to point to another Vec
// but the Vec it refers to can be mutated (e.g. via push, swap, etc.)
fn shift_zeros_to_the_end(nums_in: &mut Vec<i32>){
    let mut left = 0;
    for right in 0..nums_in.len(){
        if nums_in[right] != 0 {
            nums_in.swap(left, right);
            left += 1;
        }
    }
}

fn main(){
    let mut vec0 = vec![1, 0, 5, 0, 3, 12]; // vec0 is a mutable binding so it can be passed as &mut
    shift_zeros_to_the_end(&mut vec0);      // we pass a mutable reference to allow the function to mutate the Vec
    assert_eq!(vec0, [1, 5, 3, 12, 0, 0]);  // values have been rearranged in-place
}

```




### Petite question à 1 million de dollars...

<div align="center">
<img src="./assets/qui_veut_gagner_des_milions.webp" alt="qui veut gagner des millions" width="225" loading="lazy"/>
</div>

Qu'est qui se passe si la fonction ``main()`` ressemble à ça :

```rust
fn main(){
    let vec0 = vec![1, 0, 5, 0, 3, 12];
    shift_zeros_to_the_end(&mut vec0);
    assert_eq!(vec0, [1, 5, 3, 12, 0, 0]);
}
```
Oui bravo... Ça passe pas à la compile...

Oui mais pourquoi ? Oui, encore bravo! On crée un binding immutable ``vec0`` qu'on passe ensuite comme une référence mutable à la fonction `shift_zeros_to_the_end()`. Le compilateur nous fait remarquer à juste titre qu'il faut pas le prendre pour un débile, qu'il a vu nos manigances et qu'en conséquence il arrête la compile. Grand prince, il nous indique une solution qui consiste à ajouter un mut devant ``vec0``.





<!-- {: .important }
**À cet instant, concernant le binding il faut garder en tête :**
1. Il associe un nom à l'état d'une instance d'un type ``<T>``
1. Il ajoute des propriétés
    * de mutability
    * de ownership
    * de borrowing
    * ...
1. Lors de la compilation, via une analyse statique du code, le compilateur s'assure que les propriétés des bindings sont respectées. -->

{: .important-title }
> À cet instant, concernant le binding il faut garder en tête
> 1. Il associe un nom à l'état d'une instance d'un type ``<T>``
> 2. Il ajoute des propriétés
> * de mutabilité
> * de ownership
> * de borrowing
> * ...
> 3. L'analyse statique du code s’assure que les propriétés des bindings sont respectées.

















### Pour le plaisir...🎹

Le code ci-dessous montre 2 implémentations possibles.

Soit on passe le binding par référence soit on le move. Elles font toutes les deux le job.

On peut toutefois remarquer que dans la version ``_byref`` on ne pousse sur la stack qu'un pointeur sur le binding (8 bytes sur un OS 64 bits).

Dans la version `_bymove` on pousse sur la stack la structure de contrôle qui comprend un pointeur, une longueur et une capacité. Tous les 3 sont codés avec 8 octets sur un OS 64 bits. Au final on pousse 24 octets sur la stack.

Si la fonction doit être appelée de très nombreuses fois par seconde il est sans doute préférable d'utiliser la version ``_byref``. Mais bon, avant d'aller plus loin il faut mesurer (faire un bench).

Sinon, personnellement je préfère la version ``_byref`` car je trouve que c'est celle qui exprime le mieux mon intention.

```rust
fn shift_zeros_to_the_end_byref(nums_in: &mut Vec<i32>){
    let mut left = 0;
    for right in 0..nums_in.len(){
        if nums_in[right] != 0 {
            nums_in.swap(left, right);
            left += 1;
        }
    }
}

fn shift_zeros_to_the_end_bymove(mut nums_in: Vec<i32>) -> Vec<i32>{
    let mut left = 0;
    for right in 0..nums_in.len(){
        if nums_in[right] != 0 {
            nums_in.swap(left, right);
            left += 1;
        }
    }
    nums_in
}

fn main(){
    let mut vec0 = vec![1, 0, 5, 0, 3, 12];
    shift_zeros_to_the_end_byref(&mut vec0);
    assert_eq!(vec0, [1, 5, 3, 12, 0, 0]);

    let vec1 = vec![1, 0, 5, 0, 3, 12];
    let vec2 = shift_zeros_to_the_end_bymove(vec1);
    assert_eq!(vec2, [1, 5, 3, 12, 0, 0]);
}
```

## La propriété durée de vie des bindings (lifetime)

On va partir d'un problème simple de comparaison de longueur de chaînes de caractères. Ci-dessous un exemple de code qui fonctionne.

```rust
fn longest(s1: String, s2: String) -> String {
    if s1.len() > s2.len() { s1 } else { s2 }
}

fn main() {
    let s1 = String::from("to infinity");
    let result;

    {
        let s2 = String::from(", and beyond!");
        result = longest(s1, s2);
        println!("Longest: {}", result);
    }
    println!("Longest: {}", result);
}

```
Il n'y a pas de piège ou de choses compliquées que nous n'aurions pas vu.
* ``s1`` est un binding immutable qui lie le nom ``s1`` à l'état d'une instance concrète de type String.
* On commence à créer un binding immutable qui lie le nom `result` à l'état d'une instance concrète de type "je sais pas encore, on verra plus tard"
* On crée un scope artificiel avec 2 accolades. Ce sera surtout utile dans le dernier exemple. Là, c'est juste pour que les codes des exemples soient très similaires
* ``s2`` est un binding immutable qui lie le nom ``s2`` à l'état d'une instance concrète de type String.
* On appelle une fonction `longest` à qui ont passe les 2 bindings
* Le binding de retour de la fonction `longest` est moved dans `result` (c'est à ce moment là que le compilateur en déduit que `result` sera un lien avec l'état d'une instance d'un type String)
* On affiche
* On sort du scope artificiel
* On affiche

Concernant la fonction `longest` elle reçoit 2 bindings immutables sur des types String (bon je fais court, t'as compris) et elle retourne un binding de type String.
* Le truc à noter c'est que dans Rust les `if` sont des [expressions]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions), pas des [statements]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#statement)
* Dit autrement, un `if` retourne une valeur et c'est justement ce qui est fait dans la seule ligne de code
* Note aussi qu'il n'y a pas de `;` en bout de ligne car la valeur du ``if`` c'est le binding de retour

Tout va bien et à l'affichage on voit

```
Longest: , and beyond!
Longest: , and beyond!

```


Maintenant, imagine que pour une raison ou pour une autre on nous demande de réécrire la fonction `longest()` de telle sorte qu'elle prenne en paramètre des bindings dont l'extrémité du lien est une string slice (``&str`` pour les intimes)

Voilà par exemple code qui semble pas trop mal...Je ne commente pas c'est presque un copié-collé du code précédent.

```rust
fn longest(s1: &str, s2: &str) -> &str {
    if s1.len() > s2.len() { s1 } else { s2 }
}

fn main() {
    let s1 = String::from("to infinity");
    let result;

    {
        let s2 = String::from(", and beyond!");
        result = longest(&s1, &s2);
        println!("Longest: {}", result);
    }
    println!("Longest: {}", result);
}

```
Y a juste un petit détail, trois fois rien... Ça passe pas à la compilation et voilà le message affiché :

```rust
Compiling playground v0.0.1 (/playground)
error[E0106]: missing lifetime specifier
 --> src/main.rs:1:35
  |
1 | fn longest(s1: &str, s2: &str) -> &str {
  |                ----      ----     ^ expected named lifetime parameter
  |
  = help: this function's return type contains a borrowed value, but the signature does not say whether it is borrowed from `s1` or `s2`
help: consider introducing a named lifetime parameter
  |
1 | fn longest<'a>(s1: &'a str, s2: &'a str) -> &'a str {
  |           ++++      ++           ++          ++

For more information about this error, try `rustc --explain E0106`.
error: could not compile `playground` (bin "playground") due to 1 previous error
```

Je te laisse lire... Ayé?

Le compilateur nous dit que la fonction retourne une référence, que c'est bien gentil mais que bon, lui, il aimerait être sûr à 100% que la référence qui va être retournée sera une référence sur une donnée qui, au moment du retour sera toujours une donnée valide. Comme il n'arrive pas à s'en sortir tout seul il nous demande d'annoter la signature de la fonction avec les durées de vie des bindings concernés.

Il nous donne même un exemple qui est juste. En effet, la fonction retourne selon les cas, soit ``s1`` soit ``s2``. Donc le binding retourné et les paramètres doivent avoir les mêmes durées de vie.

Aie confiance, crois en moi 🎹 Copie-colle le code ci-dessous. Ça devrait passer

```rust
fn longest<'t>(s1: &'t str, s2: &'t str) -> &'t str {
    if s1.len() > s2.len() { s1 } else { s2 }
}

fn main() {
    let s1 = String::from("to infinity");
    let result;

    {
        let s2 = String::from(", and beyond!");
        result = longest(&s1, &s2);  // OK s1 and s2 are still living
        println!("Longest: {}", result);
    }                               // <- s2 goes out of scope

    // println!("Longest: {}", result);       // NOK result is s2 dependant
}
```
Voici ce qui se passe dans la signature :
* ``<'t>`` : ça introduit un paramètre de durée de vie ``t`` qui sera utilisé pour lier entre elles les durées de vie des paramètres et des valeurs de retour
* ``s1 : &'t str`` : Le premier paramètre ``s1`` est une string slice qui doit vivre au moins aussi longtemps que ``t``
* ``s2 : &'t str`` : Le second paramètre ``s2`` est une string slice qui doit vivre au moins aussi longtemps que ``t``
* ``-> &'t str`` : La fonction retourne une string slice qui doit vivre au moins aussi longtemps que ``t``

À l'exécution, dans la console, on voit ``Longest: , and beyond!``

Maintenant pour vraiment comprendre ces histoires de durées de vie des bindings, supprime le dernier commentaire. Pour le coup ça ne compile plus et on a le message suivant :

```rust
Compiling playground v0.0.1 (/playground)
error[E0597]: `s2` does not live long enough
  --> src/main.rs:11:31
   |
10 |         let s2 = String::from(", and beyond!");
   |             -- binding `s2` declared here
11 |         result = longest(&s1, &s2);  // OK s1 and s2 are still living
   |                               ^^^ borrowed value does not live long enough
12 |         println!("Longest: {}", result);
13 |     }                               // <- s2 goes out of scope
   |     - `s2` dropped here while still borrowed
14 |
15 |     println!("Longest: {}", result);       // NOK result is s2 dependant
   |                             ------ borrow later used here

For more information about this error, try `rustc --explain E0597`.
error: could not compile `playground` (bin "playground") due to 1 previous error

```

Tu commences à avoir l'habitude maintenant. Je te laisse lire...

Le compilateur est vraiment fort (moi perso je suis bluffé).
* À la ligne 10 il pointe la déclaration de ``s2`` (vérifie mais la ligne 10 est dans le scope artificiel qui commence à la ligne 9 et s'arrête à la ligne 13)
* Il repère bien qu'à la ligne 11 on emprunte le binding ``s2``
* Enfin il indique juste en dessous de la seconde accolade du scope artificiel que ``s2`` n'existe plus
* Du coup il pointe du doigt la ligne 15, il sort la règle en aluminium et il nous en file un coup sur les doigts car il est maintenant capable de nous prouver que nous ne respectons pas le contrat que nous avions signé avec lui.
    * On avait annoté la signature de la fonction avec les durées de vies
    * On avait promis, juré craché que ``s1``, ``s2`` et ``result`` avaient la même lifetime ``t``
    * Et pourtant... Et pourtant dans le code, le compilateur est capable de prouver que le binding ``s2`` n'a pas la même lifetime que le binding ``result``



<!-- {: .important }
**À cet instant, concernant le binding il faut garder en tête :**
1. Il associe un nom à l'état d'une instance d'un type ``<T>``
1. Il ajoute des propriétés
    * de mutability
    * de ownership
    * de borrowing
    * de lifetime
1. Lors de la compilation, via une analyse statique du code, le compilateur s'assure que les propriétés des bindings sont respectées. -->


{: .important-title }
> À cet instant, concernant le binding il faut garder en tête
> 1. Il associe un nom à l'état d'une instance d'un type ``<T>``
> 2. Il ajoute des propriétés
> * de mutabilité
> * de ownership
> * de borrowing
> * de lifetime
> 3. L'analyse statique du code s’assure que les propriétés des bindings sont respectées.

## Variations autour de la mutabilité

***On a vu des signatures du style ``(mut nums_in: Vec<i32>) -> Vec<i32>`` et ``(nums_in: &mut Vec<i32>)``. Ça aurait un sens d'écrire un truc du style ``(mut nums_in: &Vec<i32>)`` ou ``(mut str_in: &mut Vec<i32>)``, et à quoi ça pourrait servir?***

Tiens, fais toi plaisir. Tu as tous les éléments pour analyser la situation. Attache toi à chaque fois à bien faire la difference entre la mutabilité du binding et la mutabilité de la référence passée. Prends ton temps, on est pas pressé.

```rust

// The binding str_in associates the name str_in with the state of a concrete instance of type reference to a String.
// str_in is a not mutable binding; it cannot be reassigned to an other &String.
// The reference to the String is also not mutable; the content of the String cannot be modified through this reference.
fn dont_change(str_in: &String){
    println!("{}", str_in); // Reads and prints the string. Cannot modify
}

// The binding str_in associates the name str_in with the state of a concrete instance of type mutable reference to a String.
// str_in is a not table binding; it cannot be reassigned to another &mut String.
// The reference to the String is mutable. The content of the string can be modified using this reference
fn change(str_in: &mut String){
    str_in.push_str(" power!"); // Appends text to the original String
}

// The binding str_in associates the name str_in with the state of a concrete instance of type reference to a string slice (&str)
// str_in is a mutable binding; it can be reassigned to another string slice (&str)
// we cannot modify the data pointed to by the slice
fn change_view(mut str_in: &str) {
    str_in = &str_in[1..3];   // Rebinds str_in to a substring of the original
                              // This is NOT a let. This is an reassignment
    println!("{:?}", str_in); // Prints the new slice
}



// The binding str_in associates the name str_in with the state of a concrete instance of type &mut String.
// str_in is a mutable binding; it can be reassigned to another mutable reference to a String.
// The reference itself is mutable: the content of the String can be modified through this reference.

// The binding other associates the name other with the state of a concrete instance of type &mut String.
// other is a not mutable binding; it cannot be reassigned to an other mutable reference to a String.
// The reference itself is mutable: the content of the String can be modified through this reference.

// We need to annotate the lifetime because we manipulate two mutable references.
fn change_and_reassign<'a>(mut str_in: &'a mut String, other: &'a mut String) {
    // Modify the original String
    str_in.push_str(" modified");
    println!("After modification                         : {}", str_in);

    // Reassign str_in to point to another mutable String
    str_in = other;
    str_in.push_str(" changed");
    println!("After reassignment and second modification : {}", str_in);
}


fn main() {
    // Create a mutable String binding
    let mut my_str = String::from("Banana");

    // Pass an immutable reference to a function that reads the string
    dont_change(&my_str);

    // Pass a mutable reference to allow the function to modify the String
    change(&mut my_str);
    println!("{}", my_str); // Print my_str once modified String

    // Pass an immutable reference (as a slice) to a function that creates a view into the string
    change_view(&my_str);



    let mut my_str = String::from("hello");
    let mut another_str = String::from("world");

    // Pass two mutable references
    change_and_reassign(&mut my_str, &mut another_str);

    // After the function, let's print the original variables
    println!("my_str      : {}", my_str);
    println!("another_str : {}", another_str);

}
```
Je te laisse lire les commentaires des 3 premières fonctions. Normalement il ne devrait pas y avoir de problème.

Bonne nouvelle, tu viens de voir la propriété "lifetime" des bindings. Tu as donc tout ce qu'il faut pour te faire les dents sur la fonction `change_and_reassign()`.





## Conclusion
Voilà, on est arrivé au bout de la série. Bravo d'avoir tenu jusque-là.

Pour le reste, concernant le **binding** j'espère t'avoir convaincu que :
1. Il associe un nom à l'état d'une instance d'un type ``<T>``
    * Je dis état plutôt que valeur car ça marche mieux avec les ``Vec<T>``, les String...
    * Pense au hash code si besoin
1. Il ajoute des propriétés
    * de mutability
    * de ownership
    * de borrowing
    * de lifetime
1. Lors de l'analyse statique différents outils (lifetime checker, borrow checker...) s'assurent que les propriétés des bindings sont respectées.

Je propose qu'à partir de maintenant, dans le cadre de Rust, je ne parle plus de variables mais uniquement de bindings.

En effet, de mon point de vue le mot “variable” est hérité et plus approprié aux langages impératifs classiques (C, C++, Python...), où une variable c'est :
* un nom
* qui référence une case mémoire
* dans laquelle la valeur peut changer

Si on parle de binding (et qu'on garde constamment en tête binding = nom + valeur + ownership + mutability  + borrowing + lifetime) on est plus à même de se poser les bonnes questions ou de raisonner sur un message du compilateur. Un binding en Rust est un contrat de possession et d’usage.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Les épisodes de la série
{: .no_toc #les-episodes}
* [Épisode 1]({%link docs/06_programmation/rust/004_mutability/mutability.md%}) : binding plutôt que variable, mutabilité du binding
* [Épisode 2]({%link docs/06_programmation/rust/004_mutability/mutability_02.md%}) : passage de paramètres, stack, heap et état d'une instance
* [Épisode 3]({%link docs/06_programmation/rust/004_mutability/mutability_03.md%}) : ownership, move et copie
* [Épisode 4]({%link docs/06_programmation/rust/004_mutability/mutability_04.md%}) : références, emprunts et durées de vie
