---
published: true
lang: fr
layout: default
title: "Bindings en Rust : Bien Plus Que de Simples Variables - 02"
description: "Rust, épisode 2 : passage de paramètres, stack et heap, pourquoi un vecteur est en 2 morceaux et pourquoi un binding lie un nom à un état."
image: docs/06_programmation/rust/004_mutability/assets/virtual_memory_space.webp
parent: "Rust"
#math: mathjax
nav_order: 105
date               : 2025-04-25 11:00:00
last_modified_date : 2026-12-12 22:16:39
---

# Bindings en Rust : Bien Plus Que de Simples Variables
{: .no_toc }

Passage de paramètres, stack, heap et état d'une instance
{: .lead }

The English version of this page is available [here]({%link docs/06_programmation/rust/004_mutability/mutability_02_us.md%})

Cet article est le deuxième épisode d'une série de 4. Si besoin, commence par l'[épisode 1]({%link docs/06_programmation/rust/004_mutability/mutability.md%}). La liste des épisodes est à la [fin de la page](#les-episodes).

## TL;DR
{: .no_toc }
* Le passage de [paramètres]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) se fait via la stack. On n'y dépose que des données dont la taille est connue à la compilation.
* C'est pour ça qu'un ``Vec<T>`` est en 2 morceaux : une structure de contrôle de taille fixe (PLC) sur la stack et les données sur le heap.
* Physiquement, la stack et le heap sont mutables. C'est l'analyse statique faite par le compilateur qui fait respecter les propriétés des bindings, et elle ne coûte rien à l'exécution.
* La mutabilité est donc une propriété du binding, pas des données.
* Un binding lie un nom à l'**état** d'une instance concrète (pense au hash code), pas simplement à une "valeur".

## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}

## Où en est-on ?

Dans l'[épisode 1]({%link docs/06_programmation/rust/004_mutability/mutability.md%}) on est parti de l'exercice ``move_semantics3.rs`` de Rustlings et on s'est arrêté sur sa première ligne de code :

```rust
let vec0 = vec![22, 44, 66];
```

On a vu que ``vec0`` est un binding immutable et que la mutabilité est une propriété du binding, pas des données. Ensuite on a commencé un premier détour pour comprendre ce qui se passe en mémoire. On en était resté là : un ``Vec<T>`` est constitué d'une structure de contrôle (PLC pour pointeur, longueur, capacité) qui est sur la stack et d'un jeu de données qui est sur le heap.

<div align="center">
<img src="./assets/stack_heap.webp" alt="Rust stack heap" width="900" loading="lazy"/>
</div>

Deux questions restaient en suspens : pourquoi découper un vecteur en 2 morceaux ? Et si la mutabilité est une propriété du binding, les données, elles, sont-elles modifiables ?



## Un second détour pour comprendre le passage de paramètres, le heap et la stack

***Mais pourquoi c'est si compliqué?*** Désolé mais il va falloir faire un détour supplémentaire afin de comprendre pourquoi un vecteur est séparé en 2 parties. En effet, il faut qu'on comprenne le principe de base du passage de paramètres d'une [fonction]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) à une autre puis qu'on introduise les 2 zones mémoire heap et stack. Quand se sera fait on pourra vraiment comprendre pourquoi la mutabilité c'est la mutabilité du binding et pas des données.

Allez, c'est reparti. Imagine... Imagine qu'on se trouve dans une fonction ``main()``. On souhaite [appeler]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) une autre fonction et lui passer un paramètre. Faisons simple pour démarrer. Imaginons qu'on veut passer une valeur entière[^1]. Afin de bien décomposer les évènements on va utiliser le PC qu'on a vu dans [Le problème à 3 corps](https://www.youtube.com/watch?v=yEnW_1YdoS4).

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/yEnW_1YdoS4?start=0"
    title="L&#x27;ordinateur humain ALU"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    L'ordinateur humain ALU
</figcaption>
</figure>


<div align="center">
<img src="./assets/alu_3_bodies.webp" alt="ALU 3 bodies problem" width="900" loading="lazy"/>
</div>

Alors? Comment on fait? Je te propose de mettre la valeur dans un classeur, de donner ce classeur à un cavalier et d'envoyer le cavalier à l'autre bout de la plaine. Là, on ouvre le classeur, on récupère la valeur et on exécute le code de la fonction en tenant compte de la valeur reçue. Quand c'est terminé le cavalier revient. Le classeur est vide car la fonction n'a rien renvoyé. On reprend alors l'exécution de la fonction ``main()``.

***Cool, ça marche.*** Maintenant si on veut passer 2 entiers. Même principe. Par contre attention à l'ordre. Faut que je me mette d'accord avec la fonction pour dire que la premiere feuille du classeur correspond au premier paramètre et la seconde au second paramètre. Par exemple, dans les spécifications C++ rien n'oblige le compilateur à respecter un ordre particulier (MSVC passe de droite à gauche, clang de gauche à droite), en Forth et en assembleur les paramètres sont passés de droite à gauche...

***Cool, ça marche encore.*** Et si maintenant je veux passer un nombre réel (3.14159) et un entier (42). Pareil, je fais attention à l'ordre et j'écris 3.14159 sur une page et 42 sur l'autre.

***Cool, ça marche toujours.*** Imaginons maintenant que je veux passer un tableau de pixels (une image) dont la taille est connue à la compilation (640x480 pixels tous codés sur un octet chacun). Là, c'est plus long mais je vais utiliser 640x480 pages et mettre sur chacune une valeur entre 0 et 255. À l'arrivée la fonction va lire toutes les pages du classeur et être capable de reconstituer l'image localement.

***Bon ben voilà on a terminé!*** Mouai... Presque... Qu'est ce qui se passe maintenant si je veux passer un tableau de nombres dont je ne connais pas, au moment de la compilation, la longueur. Pense aussi aux cas où je souhaite passer un tableau dont la longueur est susceptible de varier pendant l'exécution du programme. C'est que l'on appelle un vecteur.

<div align="center">
<img src="./assets/vector.webp" alt="vecteur" width="900" loading="lazy"/>
</div>

***On est mort... C'est pas pôssible...*** En effet, tu as raison, à l'arrivée du cavalier, la fonction ne va pas savoir combien de pages elle doit dépiler (lire) du classeur. Cela dit, on peut s'en sortir si on applique [le principe d'indirection]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#indirection) de David Wheeler.



J'ai vu bob et les martiens


En gros, au lieu de passer le vecteur lui même on va passer la description de ce dernier. Elle, elle a une taille fixe. Par exemple on peut décider de décrire un vecteur avec 2 pages dans le classeur. Une page contient un entier qui indique le nombre de valeurs dans le vecteur et une autre page indique avec un autre entier, l'endroit où dans le champs, aller chercher les valeurs quand on en a besoin. Tout se passe comme si on passait à la fonction un vecteur de taille variable mais cela se fait au prix d'une mise à disposition plus lente. En effet, au lieu de lire les valeurs du vecteur directement dans les pages du classeur, il va falloir faire faire à un cavalier des aller-retours à l'autre bout du champs pour rapatrier les valeurs dont on aura besoin.

On peut retenir que :
1. la stack
    * permet de stocker des variables locales
    * quand une fonction appelle une autre fonction en lui passant des paramètres
        * elle dépose ses derniers sur la stack (push)
        * la fonction les récupère dans le bon ordre (pop)
    * on ne met dans la stack que des paramètres dont la taille est connue et des types simples (trivially copyable) : int, bool, float, tableau fixe, tuple & struct avec des types simples, des adresses mémoire
1. le heap, c'est une zone libre du champs où on peut déposer des trucs
    * ces trucs (structures de données) peuvent avoir des tailles dynamiques
    * tous ceux (toutes les fonctions) qui savent où se trouve le truc (qui ont son adresse) peuvent y accéder en lecture ou en écriture

Du coup on comprend pourquoi le vecteur est composé en 2 morceaux :

**La structure de contrôle :** elle a une taille fixe, connue au moment de la compilation. On peut la faire passer sur la stack pour "passer" le vecteur à une fonction.
* Si le vecteur `vec0` est mutable, le paramètre ``len`` va peut être passer de 3 à 18 mais cette valeur sera toujours codée par un ``usize`` (pense à un entier 64 bits).
* De même, si pour une raison ou pour une autre on doit déplacer la zone qui contient les données (on passe de 3 à 300 données par exemple et on manque de place), l’adresse (la valeur du pointeur dont je parlais précédemment) va changer mais ce sera toujours une address sur 64 bits.
* Donc, même si les valeurs des champs de la structure de contrôle changent, sa taille, le nombre d'octets occupés par cette dernière, sera toujours la même.
* C'est cette structure de taille fixe qu'on va faire passer, d'une fonction à une autre, via la stack.

**Le jeu de données :**
* Il est susceptible de voir sa taille évoluer.
* On le stocke donc sur le heap.


***Ok, ok... Je comprends pourquoi un type de données dynamique comme un vecteur est découpé en 2 parties (descriptif sur la stack et données sur le heap) mais y sont où la stack et le heap?***

Dans le cadre d'un process (un exécutable) qui tourne sous Windows voilà (à peu près) à quoi ressemble le plan mémoire (c'est similaire sous Linux. Sous Mac, je sais pas).

```
+-------------------------+  ← Adresses hautes (ex: 0xFFFFFFFFFFFFFFFF)
|      Kernel Space       |  ← Réservé au système (non accessible)
+-------------------------+
|     Stack (croît ↓)     |  ← Variables locales, retour de fonctions
|                         |     Allouée dynamiquement à l'exécution
+-------------------------+
|   Guard page / padding  |  ← Protection contre débordement de pile
+-------------------------+
|        Heap             |  ← new / malloc : allouée dynamiquement
|  (croît vers le haut ↑) |
+-------------------------+
|   BSS Segment (.bss)    |  ← Variables globales NON initialisées
+-------------------------+
|   Data Segment (.data)  |  ← Variables globales initialisées
+-------------------------+
|   Code Segment (.text)  |  ← Code exécutable, fonctions
+-------------------------+
|     PE Headers (.exe)   |  ← Headers du fichier PE (Portable Executable)
+-------------------------+
|     NULL Page (invalide)|  ← Provoque un segfault en cas de déréférencement
+-------------------------+  ← Adresse 0x0000000000000000

```
Et si je simplifie encore, voilà ce qu'il faut retenir :

<div align="center">
<img src="./assets/virtual_memory_space.webp" alt="Rust stack heap" width="900" loading="lazy"/>
</div>

* le programme exécutable (le process) croît qu'il est "Seul au monde" (dis bonjour à Wilson 🏐)
* ce benêt pense qu'il a accès à un espace mémoire de 64 bits dont les adresses vont de 0x00.. à 0xFF.. En fait c'est l'OS qui lui fait croire ça, mais non, bien sûr, il est dans un espace mémoire virtualisé.
* le code qui est exécuté se trouve dans la partie "Code Segment".
* il y a ensuite 2 zones qui contiennent respectivement les variables globales initialisées et non initialisées.
* la taille du bloc mémoire ``[.text + .data + .bss]`` est fixe et connue à la fin de la compilation et de l'édition de liens. Donc ça c'est bon, ça bouge pas.

Quand le programme démarre, le processeur exécute les instructions qui sont dans le segment ``.text``. Si il a besoin de la valeur de telle ou telle variable globale il va la chercher dans la zone ``.data``.

Ensuite, si le programme a besoin de créer une variable locale il ira le faire dans la stack (la pile) et si il a besoin d'allouer une zone mémoire il le fera dans le heap (le tas).

Pour fixer les idées, sous Windows, la taille de la stack du process principal c'est 1MB (4KB sont pre-alloués pour gagner du temps). C'est configurable si besoin. Ensuite chaque [thread]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#threads) créé dispose de sa propre stack dont la taille par défaut est de 2MB (c'est configurable aussi).

Concernant le heap on va dire qu'au départ sa taille est de 0.

***Et qu'est ce qui se passe si la Stack qui croît vers le bas rencontre le heap qui croît vers le haut?*** C'est un croisement d'effluves et tout le monde sait qu'il ne faut jamais croiser les effluves. Ce serait mal.

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/TAQnOzY7QXE?si=JlvEEWL3BTvWJvbz" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/TAQnOzY7QXE"
    title=""
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;"></figcaption>
</figure>


**Ce qu'il faut retenir à la fin de ce second détour :**
* Le passage de paramètres se fait via la stack
* On y dépose des données dont la taille est fixe et connue à la fin de la compilation
* Le heap et la stack sont 2 zones mémoire semblables
* Elles sont toutes les 2 read-write et croissent l'une vers l'autre
* Comme ``Vec<T>`` est de longueur variable, il ne peut pas passer par la stack
* On décide donc de le décomposer en 2 parties
    * Une structure PLC, de taille fixe et qu'on peut faire passer par la stack
    * les valeurs qui sont sur le heap

Et voilà. Tu comprends pourquoi ``Vec<T>`` est si "compliqué". C'est juste parce qu'on voulait pouvoir le passer comme un [argument]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#arguments-and-parameters) à une fonction.



















## Fin du second détour. Retour à la question concernant la mutabilité des données en mémoire

On l'a vu le heap et la stack sont dans l'espace mémoire virtuel que perçoit le programme. "Physiquement" ces 2 zones sont mutables. Par exemple, on a pas les moyens de déposer les données déclarées immutables dans une mémoire read-only.

Donc pour répondre à la question : oui, potentiellement les données (quelles soient sur le heap ou dans la stack) sont toutes mutables.

Ce qui garanti que les bonnes opérations de lecture et d'écriture sont effectuées sur les données (quelles soient dans la stack où le heap) au moment du runtime c'est l'analyse statique du code qui est faite lors de la compilation. Le compilateur ne traite pas différemment tel ou tel emplacement mémoire (stack ou heap). Il surveille les bindings et leurs propriétés. De son point de vue, il n'y a pas de différence de traitement entre la stack et le heap. Ce qui compte, c'est que les propriétés des bindings soient respectées.

C'est comme en C++. Si je déclare une variable ``const``, qu'elle soit sur le heap ou dans la stack, si je la modifie je prends un coup de règle sur les doigts (et la règle est en métal, pas en plastique tout pourri)

À notre niveau, on peut imaginer que lors de la compilation, il y a une table qui fait l'inventaire de tous les bindings, de toutes les zones mémoire et que si à un moment, un bout de code tente de modifier un binding immutable, le compilateur pousse un cri.

Le truc, c'est que cette analyse, lourde, longue et fastidieuse n'a lieu que pendant la compilation. Le but du jeu c'est qu'à la fin de cette dernière, on a la certitude qu'au moment de l'exécution tout va bien se passer et qu'on va pas tenter de modifier un binding immutable par exemple.

Finalement, quand tout est prouvé, que le code est compilé, on fonce. À l'exécution il n'y a plus de table ou autre. Tout se passe comme si la veille des essais du moto GP tu prends ton vélo et tu vas faire un tour de piste. Tu vas doucement, tu notes tout. La petite bosse ici, le creux, là pil poil au point de corde, le poteau à utiliser comme point de freinage... Tu vas doucement et si besoin tu reviens sur tes pas. Quand c'est clair, que tout est vérifié, le lendemain tu te poses plus de question... Gaaaaz!

<div align="center">
<img src="./assets/moto_gp.webp" alt="moto gp" width="225" loading="lazy"/>
</div>



Une dernière remarque avant de passer à la suite. Pour l'instant nous n'avons vu que la propriété "mutability" du binding mais rien n'empêche d'en ajouter d'autres. Par exemple des propriétés de durée de vie. On en reparle dans l'épisode 4. Et ça, sauf erreur de ma part, c'est n'est pas tracé par un compilateur C++.

<!-- **La structure de contrôle :**
* Elle est sur la stack
* Si on a un binding immutable, le compilateur refuse toute tentative de mutation du binding ou de mutation via ce dernier.

**Le jeu de données :**
* Il est sur le heap -->












**Ce qu'il faut retenir à la fin du premier détour :**
* Du point de vue du compilateur la stack et le heap sont des zones mémoire où on peut lire ou écrire
* Les données y sont donc potentiellement toujours modifiables











## Fin du premier détour. Retour à la question concernant la mutabilité du binding

***Ok... Et à propos de la mutabilité du binding. Tu serais pas en train de me la faire à l'envers? T'as toujours pas répondu.***

En fait, compte tenu du test de code que l'on a fait et des 2 (longs) détours par lesquels on est passé il est clair que :
* les données, qu'elles soient sur le heap ou dans la stack, peu importe, sont toujours modifiables.
* Le compilateur connaît les propriétés de mutabilité des différents bindings
* Lors de l'analyse statique le compilateur détecte si le code tente de faire quelque chose d'interdit (modifier un binding immutable par exemple)
* Ce qui est autorisé ou interdit c'est ce qui est inscrit sous forme de propriété dans le binding

Donc oui, je confirme la mutabilité est une propriété du binding







## Fin de l'analyse de la 1ere ligne de code
On est toujours sur la 1ere ligne de code (à ce rythme on est pas sorti de l'auberge...)

```rust
let vec0 = vec![22, 44, 66];
```
Par contre, gros progrès... Dorénavant on comprend la phrase : `vec0` est un binding immutable qui lie le nom ``vec0`` à l'état complet d'une instance concrète de ``Vec<i32>``.


***Heu... Désolé... Je comprends 80% de la phrase mais je comprends pas pourquoi tu parles de "l'état complet d'une instance concrète".*** En fait il m'a fallu beaucoup de temps pour arriver à cette phrase. Je t'explique et pour cela on repart de la ligne de code :

```rust
let vec0 = vec![22, 44, 66];
```
Ce que tu vas lire à droite ou à gauche c'est généralement des trucs du style "un binding relie un nom à une valeur".

Dans le cas précis de la ligne de code tu vas lire peut être des trucs du style : "``vec0`` est un binding immutable qui lie le nom ``vec0`` à la valeur ``Vec<i32>``"

OK... Super mais là, la valeur c'est quoi? La partie PLC du vecteur? Les valeurs dans le tableau? En fait c'est tout ça à la fois. Comme j'avais beaucoup de mal avec le mot "valeur" dans le cas d'un vecteur ma première idée a été de me dire que la "valeur" d'un vecteur (ou de toute autre structure de données non triviale) c'est le hash code de l'instance.

Typiquement je peux construire et afficher le hash code de l'instance d'un ``Vec<T>`` avec le code ci-dessous :

```rust
use std::collections::hash_map::DefaultHasher;
use std::hash::{Hash, Hasher};

fn main() {
    let vec0 = vec![22, 44, 66];

    // Create a new hasher
    let mut hasher = DefaultHasher::new();

    // Feed the vector into the hasher
    vec0.hash(&mut hasher);

    // Finalize the hash and get the result as a u64
    let hash_code = hasher.finish();

    // Print the hash code
    println!("{}", hash_code); //2786706741450235691
}

```

Cela devenait plus clair pour moi et intérieurement je pouvais me dire : `vec0` est un binding immutable qui lie le nom ``vec0`` au hash code de l'instance du vecteur. Et là "[Bingo, voilà ADN dyno...](https://www.youtube.com/watch?v=uGKRYYgCPjY)". Non, pas tout à fait mais "Bingo, maintenant je comprends que si je modifie une des valeurs du PLC ou une des valeurs du tableau je vais en prendre une car cela modifierai la valeur hash code."

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe
    loading="lazy"
    src="https://www.youtube.com/embed/uGKRYYgCPjY?start=0"
    title="Jurassic Park | Extrait : Monsieur ADN | (VF)"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Jurassic Park | Extrait : Monsieur ADN | (VF)
</figcaption>
</figure>


Mais si on réfléchit. Le hash code capture, synthétise, dans une unique valeur, l'état à un instant ``t`` de l'instance que j'ai dans les mains. Autrement dit, si dorénavant je parle d'**état** plutôt que de hash code, ça revient au même.

La description de la 1ere ligne de code évolue et devient :

1. `vec0` est un binding immutable qui lie le nom ``vec0`` à l'état d'un  ``Vec<i32>``.
1. `vec0` est un binding immutable qui lie le nom ``vec0`` à l'état complet d'un ``Vec<i32>``. C'est pour dire que dans un vecteur ça concerne les données et la structure de contrôle.
1. `vec0` est un binding immutable qui lie le nom ``vec0`` à l'état complet d'une instance de ``Vec<i32>``. Oui car dans le code je manipule des instances plutôt que des types.
1. `vec0` est un binding immutable qui lie le nom ``vec0`` à l'état complet d'une instance concrète d'un type ``Vec<i32>``. Sans doute en trop. C'est juste pour insister sur le fait que l'instance concernée est un truc du style Vec ou String et pas vraiment un type abstrait (Trait).

Finalement, ce que je garde en tête c'est : ``blablabla`` est un **binding** (im)mutable qui lie le nom ``blablabla`` à l'**état** d'une instance concrète d'un type `<T>`.

Ceci étant expliqué, on y retourne et à propos de la première ligne de code

```rust
let vec0 = vec![22, 44, 66];
```

On peut dire que `vec0` est un binding immutable qui lie le nom ``vec0`` à l'état complet d'une instance concrète d'un type ``Vec<i32>``.

* ``vec0`` c'est le nom du binding (introduit par `let`)
* Le vecteur est constitué d'une structure PLC qui est sur la stack
* Son pointeur (P) pointe sur les données `[22, 44, 66]` qui sont sur le heap
* Le binding ``vec0`` n'est pas mutable.
* Si je touche à quoi que ce soit qui modifie l'état (pense au hash code si besoin) du vecteur (PLC ou valeurs) j'en prends une.


{: .important-title }
> À cet instant, concernant le binding il faut garder en tête
> 1. Il associe un nom à l'état d'une instance d'un type ``<T>``
> 2. Il ajoute des propriétés
> * de mutabilité
> * ...
> 3. L'analyse statique du code s’assure que les propriétés des bindings sont respectées.

<!-- {: .important }
**À cet instant, concernant le binding il faut garder en tête :**
1. Il associe un nom à l'état d'une instance d'un type ``<T>``
1. Il ajoute des propriétés
    * de mutability
    * ...
1. Lors de la compilation, via une analyse statique du code, le compilateur s'assure que les propriétés des bindings sont respectées. -->

Dans l'[épisode 3]({%link docs/06_programmation/rust/004_mutability/mutability_03.md%}) on passe enfin à la seconde ligne de code et on y parle de ownership et de move.





<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Les épisodes de la série
{: .no_toc #les-episodes}
* [Épisode 1]({%link docs/06_programmation/rust/004_mutability/mutability.md%}) : binding plutôt que variable, mutabilité du binding
* [Épisode 2]({%link docs/06_programmation/rust/004_mutability/mutability_02.md%}) : passage de paramètres, stack, heap et état d'une instance
* [Épisode 3]({%link docs/06_programmation/rust/004_mutability/mutability_03.md%}) : ownership, move et copie
* [Épisode 4]({%link docs/06_programmation/rust/004_mutability/mutability_04.md%}) : références, emprunts et durées de vie



----

[^1]: Je sais les entiers ne passent pas généralement par la stack mais c'est pour l'exemple
