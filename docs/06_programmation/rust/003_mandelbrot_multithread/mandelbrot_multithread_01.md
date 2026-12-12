---
# published: true
layout: default
lang: fr
title: "Multithreaded Mandelbrot Sets in Rust - 01"
description: "Mandelbrot en Rust, épisode 01 : mise en place d'un benchmark, première version multithread, image dans un tableau et détection du nombre de cores."
image: docs/06_programmation/rust/003_mandelbrot_multithread/assets/image_rgb_11.webp
parent: "Rust"
#math: mathjax
nav_order: 401
date               : 2025-04-21 12:00:00
last_modified_date : 2026-12-12 22:16:39
---

# Multithreaded Mandelbrot Sets in Rust
{: .no_toc }

## Épisode 01
{: .no_toc .fs-5 }

{: .note }
> Ce billet est une série en **3 épisodes**.
>
> * [Épisode 00]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread.md%}) : premier programme, première image, couleurs et palette, le tout en single thread.
> * [Épisode 01]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread_01.md%}) **(tu es ici)** : benchmark, première version multithread, image dans un tableau, détection du nombre de cores.
> * [Épisode 02]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread_02.md%}) : refactorisation du code, puis une mauvaise idée avec `Arc` et `Mutex`.


<div align="center">
<img src="./assets/image_rgb_11.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640"/>
</div>


## Introduction

Dans l'[épisode 00]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread.md%}), on est parti de zéro pour arriver à une image de l'ensemble de Mandelbrot en couleur, avec une palette qui tient la route. Tout tournait sur un seul [thread]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#threads).

Dans cet épisode, on mesure d'abord le temps de calcul. Ensuite on découpe l'image en bandes, on confie chaque bande à un thread et on compare les timings. Le code de départ est celui de la fin de l'épisode 00.





## Mise en place d'un benchmarking

Avec tout ça on a toujours pas commencé à parler de multithreading mais bon on y arrive... Et afin de pouvoir comparer les gains de performances, on va mettre en place une mesure du temps que prend la [fonction]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) ``build_mandelbrot()``. La fonction ``main()`` est la seule impactée. Ci-dessous je ne montre que son code.

```rust

// main_06
// set the Mandelbrot set at the right place with the right scale
// add benchmarking (937, 113) ms respectively in debug and release mode
// we're ready for the multithreaded version

// TODO : issues with scaling
// TODO : add a zoom and be able to move the centre of the view_rectangle in complex space

extern crate num_complex;
extern crate png;

use num_complex::Complex;
use std::fs::File;
use std::io::BufWriter;
use std::time::Instant;

// ----------------------------------------------------------------------------
fn main() {
    // Initially the area goes from -2.5 to 1.0 on the x-axis and from -1.0 to 1.0 on the y-axis
    // The image is 640x480 => the ratio is 4/3 (1.33).
    // So if x is 3.5 wide, y must be 3.5/1.33 = 2.63 wide (=> [-1.315, -1.315])
    let (width, height) = (640, 480);
    let from = Complex::new(-2.5, -1.315);
    let to = Complex::new(1.0, 1.315);

    let start = Instant::now();
    let image = build_mandelbrot(&from, &to, width, height);
    let duration = start.elapsed(); // Time measurement
    println!("Single-threaded : {} ms.", duration.as_millis());

    save_image("./assets/image_rgb_06.png", &image, width, height).expect("Failed to save image");
}

```

### Explications à propos du code

Dans la fonction ``main()``
* J'encadre l'[appel]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) à la fonction ``build_mandelbrot()`` avec 2 mesures du temps avant d'en afficher la différence en millisecondes.
* À ce stade, en mode Debug (``cargo run``) on est à 937 ms et en mode Release (``cargo run --release``) on est à 113 ms. Pas mal, pas mal.
* Sinon, j'en profite aussi pour régler un détail de correspondance de ratio entre les espaces des complexes et des pixels
* En gros, au tout début de la fonction ``main()`` j'explique que j'ajuste les coordonnées des points ``from`` et ``to`` pour que le rectangle dans l'espace complexe ait, lui aussi, un ratio de 1.33 comme dans l'image 640x480.

Ci-dessous l'image obtenue. On remarque que l'ensemble de Mandelbrot a "reculé" un peu.

<div align="center">
<img src="./assets/image_rgb_06.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>

Surtout, dorénavant, au niveau de la console, on affiche combien de temps il faut pour calculer l'image. Ci-dessous on est en mode Debug.

<div align="center">
<img src="./assets/console_06.webp" alt="cargo run en mode Debug : image.len() passe de 0 à 921600, calcul monothread en 899 ms" width="900" loading="lazy"/>
</div>














## Première version multithreaded

Les fonctions ``save_image()``, ``mandelbrot_color()`` et ``build_mandelbrot()`` ne changent pas. Je ne les fait apparaître dans le code source ci-dessous.

```rust
// main_07
// compare single-threaded and multithreaded code
// add mt_build_mandelbrot() function
// build_mandelbrot(), save_image() and mandelbrot_color() remains the same
// ./assets/image_rgb_07.png and ./assets/image_rgb_mt_07.png are generated

// TODO : issues with scaling
// TODO : add a zoom and be able to move the centre of the view_rectangle in complex space

extern crate num_complex;
extern crate png;

use num_complex::Complex;
use std::fs::File;
use std::io::BufWriter;
use std::thread;
use std::time::Instant;

// ----------------------------------------------------------------------------
fn main() {
    let (width, height) = (640, 480);
    let from = Complex::new(-2.5, -1.315);
    let to = Complex::new(1.0, 1.315);

    let start = Instant::now();
    let image = build_mandelbrot(&from, &to, width, height);
    let duration = start.elapsed();
    println!("Single-threaded : {} ms.", duration.as_millis());
    save_image("./assets/image_rgb_07.png", &image, width, height).expect("Failed to save image");

    let start = Instant::now();
    let image = mt_build_mandelbrot(&from, &to, width, height);
    let duration = start.elapsed();
    println!("Multithreaded   : {} ms.", duration.as_millis());
    save_image("./assets/image_rgb_mt_07.png", &image, width, height)
        .expect("Failed to save image");
}

// ----------------------------------------------------------------------------
// At this stage, the number of threads is arbitrarily fixed (nthreads)
// The image is partitioned in nthreads horizontal stripes
// Each thread manages one stripe
// When all stripes are processed, they are joined in one image
// The main advantage is that there is no concurrent access to the image
// The drawback is that the stripes need to be collected and joined to build the image
fn mt_build_mandelbrot(from: &Complex<f64>, to: &Complex<f64>, width: u32, height: u32) -> Vec<u8> {
    let nthreads = 4;
    println!("# of threads    : {nthreads}");

    let stripe_height = height / nthreads;
    let stripe_width = width;

    let size = to - from;
    let delta_y = (to.im - from.im) / nthreads as f64; // in complex space

    let mut handles = vec![];
    for i in 0..nthreads {
        let stripe_from = from + Complex::new(0.0, i as f64 * delta_y); // lower left point of the stripe
        let stripe_to = stripe_from + Complex::new(size.re, delta_y); // upper right point of the stripe
        let handle = thread::spawn(move || {
            // ! There is no ";" at the end of the line => the thread return a stripe
            render_stripe(&stripe_from, &stripe_to, stripe_width, stripe_height)
        });
        handles.push(handle);
    }

    // Join the threads and get the stripes
    let mut stripes = vec![];
    for handle in handles {
        let stripe = handle.join().unwrap();
        stripes.push(stripe);
    }

    // Join the nthreads stripes in one image and return it
    let mut final_img = vec![0u8; (width * height * 3) as usize];

    for (i, stripe) in stripes.into_iter().enumerate() {
        let start = i * stripe_height as usize * width as usize * 3;
        final_img[start..start + stripe.len()].copy_from_slice(&stripe);
    }

    final_img
}

// ----------------------------------------------------------------------------
// 'from' and 'to' are the lower left and upper right coordinates of the stripe in the complex space
// 'width' and 'height' define describe the stripe in the pixels space
// Each thread
//      - works on a stripe whose height is ∆y/nthreads
//      - receives start y and end y
//      - the start and end x (these are the same for all threads)
//      - allocates on the heap the memory for the stripe
//      - returns the processed stripe
fn render_stripe(from: &Complex<f64>, to: &Complex<f64>, width: u32, height: u32) -> Vec<u8> {
    let mut image = vec![0u8; (width * height * 3) as usize]; // RGB

    let size = to - from;

    for y in 0..height {
        for x in 0..width {
            let c = from
                + Complex::new(
                    x as f64 * size.re / width as f64,
                    y as f64 * size.im / height as f64,
                );
            let (r, g, b) = mandelbrot_color(&c);

            let idx = (y * width + x) as usize * 3;
            image[idx] = r;
            image[idx + 1] = g;
            image[idx + 2] = b;
        }
    }
    image
}

```

### Explications à propos du code

Il y a du lourd en termes de changements et on va, enfin, rentrer dans le vif du sujet....

Dans la fonction ``main()``
* Je fais un copier-coller des lignes autour de ``build_mandelbrot()`` (version single-threaded) mais j'appelle ``mt_build_mandelbrot()`` (version multithreaded)
* Je sauve 2 versions de l'image et j'affiche les temps de calcul respectifs

Dans la fonction `mt_build_mandelbrot()`
* C'est la version multithreaded de `build_mandelbrot()`
* L'idée, c'est de diviser l'espace des complexes à traiter en 4 bandes horizontales (stripes) puis une fois qu'elles ont été traitées, de les joindre en une seule image et de retourner cette dernière
* En faisant ainsi :
    * on se simplifie la vie car il n'y a pas d'accès [concurrent]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#concurrency) à une ressource partagée (chaque thread vie sa vie, construit sa bande de pixels dans son coin)
    * L'inconvénient c'est qu'à la fin il va falloir collecter les bandes et les joindre pour construire l'image finale
* Au début de la fonction, je fixe arbitrairement le nombre de threads à 4 (on verra plus tard si on peut faire mieux)
* Je détermine donc la hauteur de chaque bande (480/4 par exemple) et la largeur (la même que celle de l'image finale, 640)
* On va créer 4 threads qui vont chacun s’occuper, en parallèle, d'une bande particulière
    * Chaque thread est repéré par un N° (un handle) qu'on va stocker dans un vecteur ``handles``
    * On rentre ensuite dans une boucle ``for`` dans laquelle à chaque tour :
        * on calcule les coordonnées des points complexes en bas à gauche et en haut à droite qui déterminent la bande
        * on lance un thread (spawn) dans lequel on va executer la fonction ``render_stripe()``
        * **BIEN VOIR** qu'il n'y a pas de `;` à la fin de la ligne ``render_stripe()``. Cela veut dire que ce qui est retourné par le thread c'est le résultat de la fonction ``render_stripe()``. Autrement dit une stripe.
        * on met de côté l'identifiant du thread.
        * **BIEN VOIR** que les handles des threads sont rangés dans un certain ordre dans le vecteur `handles`. Le premier s'occupe de la bande du bas, les autres des bandes au dessus. Cela va avoir son importance au moment de la récupération des différentes bandes de pixels.
* Après la boucle, on prépare un vecteur dans lequel on va mettre les bandes de pixels qui auront été colorisées par les threads
* Via une nouvelle boucle ``for``
    * on attend que chaque thread se termine (join)
    * **BIEN VOIR** que la boucle ``for`` parcourt le vecteur `handles` dans l'ordre
    * on récupère et on stocke dans le vecteur ``stripes`` les bandes, dans l'ordre. De la plus basse à la plus haute.
* Quand on a récupéré les bandes, il ne reste plus qu'à les "coudre" pour former une seule image
    * On commence par réserver de la place pour l'image finale (``final_img``)
    * Ensuite avec une boucle ``for`` on itère le vecteur ``stripes`` et on récupère un indice et une bande
    * Là, on fait un petit calcul pour convertir, en fonction de l'indice de la bande (0..3) l'indice à partir duquel, dans l'image finale, il va falloir copier les composantes RGB dans la bande.
* À la fin, on retourne l'image reconstituée. On a le droit de le faire car un vecteur est alloué sur le heap (et pas sur la stack)

Dans la fonction ``render_stripe()``
* À ce stade, c'est en fait une copie de la fonction ``build_mandelbrot()``
* Heu... C'est peut être un détail pour vous, mais pour moi ça veut dire beaucoup...(FG, 1980). Dans la fonction ``render_stripe()`` il y a un appel à la fonction ``mandelbrot_color()`` et on peut se demander si on ne va pas avoir de problème si plusieurs threads, appellent en même temps la même fonction. En fait ``mandelbrot_color()`` est une fonction pure (ou sans état. En tout cas, comme elle est pure, c'est pas une Sang-de-bourbe). Elle ne conserve aucun état interne, ne modifie aucune variable globale et n'a aucun effet secondaire. Elle ne lit ni n'écrit dans aucun fichier. Elle n'effectue pas non plus d'entrées-sorties...Il n'y a donc aucun problème si plusieurs threads l'appellent en même temps. En effet, chaque thread fournit ses propres paramètres, dispose de son propre contexte d'exécution et de sa propre pile (c'est le point clé ici).


Voilà les images que j'obtiens avec en premier la version single-threaded et ensuite la version multithreaded. C'est rassurant, elles semblent identiques...

<div align="center">
<img src="./assets/image_rgb_07.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>

<div align="center">
<img src="./assets/image_rgb_mt_07.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>

Au niveau des performances, voilà ce que j'observe

<div align="center">
<img src="./assets/run_07.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>

* Debug : 491 et 244 ms
* Release : 62 et 30 ms





















## Utilisation d'un tableau pour stocker l'image

Dans cette version je ne modifie que la fonction `render_stripe()`. De mon point de vue, une bande (stripe) c'est pas un vecteur susceptible de voir sa taille changer mais bien un tableau de taille fixe. En plus, je voulais voir comment allouer un tableau sur le tas (heap) alors que par défaut ils sont sur la pile (stack).

Si tu as du mal avec ces histoires de heap et de stack, investi du temps dans la vidéo ci-dessous :

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/7_o-YRxf_cc?si=ilL3NkYoo1dURpO_" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/7_o-YRxf_cc"
    title=""
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;"></figcaption>
</figure>

Ci-dessous je ne montre que le code de `render_stripe()`.

```rust
// main_08
// The image has invariant dimensions
// render_stripe() allocates a fixed size region on the heap

// TODO : issues with scaling
// TODO : add a zoom and be able to move the centre of the view_rectangle in complex space


// ----------------------------------------------------------------------------
// render_stripe() now returns an array of u8 (see -> Box<[u8]>)
// fixed size area (array) are allocated on the stack (not applicable here)
// Here a Vec<u8> is first created then converted into Box<[u8]>
// capacity and len are lost, only the ptr of the data is kept
// Box <[u8]> helps to express the fact that the allocated memory is invariant
fn render_stripe(from: &Complex<f64>, to: &Complex<f64>, width: u32, height: u32) -> Box<[u8]> {
    // let mut image = vec![0u8; (width * height * 3) as usize];
    let mut image = vec![0u8; (width * height * 3) as usize].into_boxed_slice();

    let size = to - from;

    for y in 0..height {
        for x in 0..width {
            let c = from
                + Complex::new(
                    x as f64 * size.re / width as f64,
                    y as f64 * size.im / height as f64,
                );
            let (r, g, b) = mandelbrot_color(&c);

            let idx = (y * width + x) as usize * 3;
            image[idx] = r;
            image[idx + 1] = g;
            image[idx + 2] = b;
        }
    }
    image
}

```

### Explications à propos du code
Dans la fonction ``render_stripe()``
* Sa signature a changé. Elle retourne dorénavant pointeur sur une zone d'octets (voir le `-> Box<[u8]>`)
* Sinon la seule modification concerne l'allocation de la zone mémoire pour ``image``. En gros, on commence par allouer un vecteur puis on demande un pointeur sur la partie data du vecteur en question (on perd donc au passage les informations de capacité et d'occupation qui sont spécifiques aux vecteurs)

Il n'y a aucun changement que ce soit au niveau visuel ou du timing

<div align="center">
<img src="./assets/image_rgb_08.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>

<div align="center">
<img src="./assets/image_rgb_mt_08.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>











## Détection du nombre de Cores disponibles

Dans cette nouvelle version, je cherche à adapter le nombre de threads au nombre de cores disponibles sur la machine et `mt_build_mandelbrot()` est la seule fonction impactée.

```rust
// main_09
// mt_build_mandelbrot() detects the number of cores available

// TODO : issues with scaling
// TODO : add a zoom and be able to move the centre of the view_rectangle in complex space


// ----------------------------------------------------------------------------
fn mt_build_mandelbrot(from: &Complex<f64>, to: &Complex<f64>, width: u32, height: u32) -> Vec<u8> {
    // let nthreads = 4;
    let nthreads = std::thread::available_parallelism()
        .map(|n| n.get())
        .unwrap_or(1) as u32; // fallback to 1 if info unavailable
    println!("# of threads    : {nthreads}");

    let mut handles = vec![];

    let stripe_width = width;
    // what if nthreads does not divide height evenly ?
    let stripe_height = height / nthreads;

    let size = to - from;
    // let delta_y = (to.im - from.im) / nthreads as f64;
    let delta_y = size.im / nthreads as f64;

    for i in 0..nthreads {
        let stripe_from = from + Complex::new(0.0, i as f64 * delta_y);
        let stripe_to = stripe_from + Complex::new(size.re, delta_y);

        let handle = thread::spawn(move || {
            // ! no ";" at EOL => the thread return a stripe
            render_stripe(&stripe_from, &stripe_to, stripe_width, stripe_height)
        });
        handles.push(handle);
    }

    let mut stripes = vec![];
    for handle in handles {
        let stripe = handle.join().unwrap();
        stripes.push(stripe);
    }

    let mut final_img = vec![0u8; (width * height * 3) as usize];

    for (i, stripe) in stripes.into_iter().enumerate() {
        let start = i * stripe_height as usize * width as usize * 3;
        final_img[start..start + stripe.len()].copy_from_slice(&stripe);
    }

    final_img
}

```
### Explications à propos du code
Dans la fonction ``mt_build_mandelbrot()``
* j'utilise `std::thread::available_parallelism()` pour ajuster la valeur de ``nthreads``
* Histoire de me rassurer j'affiche le nombre de coeurs trouvés.


On voit que le code détecte dorénavant les 20 coeurs de ma machine. Pour le reste on a de nouveaux timings en mode Debug et Release.

<div align="center">
<img src="./assets/run_09.webp" alt="Timings avec 20 threads : Debug 496 ms en monothread contre 119 ms, Release 64 ms contre 15 ms" width="900" loading="lazy"/>
</div>

Les images elles, restent identiques

<div align="center">
<img src="./assets/image_rgb_09.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>

<div align="center">
<img src="./assets/image_rgb_mt_09.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>





## À suivre

Avec 20 threads, on divise déjà le temps de calcul par 4 environ en mode Release. Cela dit, le code contient deux fonctions quasi identiques et on recoud encore les bandes à la fin. Dans l'[épisode 02]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread_02.md%}), on refactorise tout ça, puis je te raconte une mauvaise idée.
