---
# published: true
layout: default
lang: fr
title: "Multithreaded Mandelbrot Sets in Rust - 02"
description: "Mandelbrot en Rust, épisode 02 : refactorisation du code multithread avec une image allouée une seule fois, puis une mauvaise idée et ses timings."
image: docs/06_programmation/rust/003_mandelbrot_multithread/assets/image_rgb_11.webp
parent: "Rust"
#math: mathjax
nav_order: 402
date               : 2025-04-21 12:00:00
last_modified_date : 2026-12-12 22:16:39
---

# Multithreaded Mandelbrot Sets in Rust
{: .no_toc }

## Épisode 02
{: .no_toc .fs-5 }

{: .note }
> Ce billet est une série en **3 épisodes**.
>
> * [Épisode 00]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread.md%}) : premier programme, première image, couleurs et palette, le tout en single thread.
> * [Épisode 01]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread_01.md%}) : benchmark, première version multithread, image dans un tableau, détection du nombre de cores.
> * [Épisode 02]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread_02.md%}) **(tu es ici)** : refactorisation du code, puis une mauvaise idée avec `Arc` et `Mutex`.


<div align="center">
<img src="./assets/image_rgb_11.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640"/>
</div>


## Introduction

Dans l'[épisode 01]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread_01.md%}), on a mesuré les temps de calcul et réparti le travail sur plusieurs [threads]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#threads), chacun produisant une bande de l'image.

Dans ce dernier épisode, on refactorise le code pour que tous les threads écrivent directement dans une seule image, puis je te montre une fausse bonne idée et ce qu'elle coûte.





## Refactorisation du code

Je l'ai dit dans l'[épisode 01]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread_01.md%}), le code des [fonctions]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) ``build_mandelbrot()`` (version single-threaded) et `render_stripe()` sont identiques donc, autant les factoriser. En fait, l'une comme l'autre ne font que traiter une zone de l'espace complexe pour y appliquer exactement le même traitement. Dans un cas on traite la surface correspondant à toute l'image, alors que dans l'autre on traite une bande plus ou moins haute (en fonction du nombre de threads).

De plus, jusqu'à présent, chaque thread créait une bande de pixels qu'il fallait joindre aux autres pour reconstituer l'image finale. Ici on va supprimer la séance de couture en allouant une image dès le départ et en indiquant à chaque thread la zone de l'image qu'il doit traiter. Il n'y a pas de problème de recouvrement. Chaque thread va travailler sur une partie spécifique de l'image. Typiquement, on est dans le potager, je bêche le fond alors que tu retournes le début du terrain.

Finalement, il y a pas mal de changements dans le code. Histoire qu'on soit bien synchros, je te redonne l'ensemble du code.

### Modifications de Cargo.toml
Je vais expliquer pourquoi un peu plus loin mais dans le fichier ``Cargo.toml``, il faut enlever la ligne de commentaire sur la ligne `crossbeam = "0.8.4"`. Le fichier ``Cargo.toml`` doit donc ressembler à ça :

```
[package]
name = "mandel"
version = "0.1.0"
edition = "2024"

[dependencies]
# Only for main_00.rs
# num-complex = "0.2.1"
# png = "0.14.1"

# main_01.rs and above
num-complex = "0.4.6"
png = "0.17.16"
crossbeam = "0.8.4"

```



Sinon voici la version 10 du code.

```rust
// main_10
// the code has been refactored
// the processing is done by one function render_zone() (code factorization)
// render_zone() is called in both single-threaded and multithreaded portion of the code
// the image is pre-allocated and the processing is done in place
// no need to join the stripes at the end of the multitrheaded version
// this require to use scope. I don't "use crossbeam::thread;" but call "crossbeam::thread::scope" instead

// TODO : issues with scaling
// TODO : add a zoom and be able to move the centre of the view_rectangle in complex space

extern crate num_complex;
extern crate png;

use num_complex::Complex;
use std::fs::File;
use std::io::BufWriter;
use std::time::Instant;

// std::thread is replaced by crossbeam::thread BUT I want to make sure where crossbeam::thread is used in the code
// use std::thread;
// use crossbeam::thread; // => uncomment crossbeam = "0.8.4" in cargo.toml

// ----------------------------------------------------------------------------
// image is Box<[u8]> and not Vec<u8> because the image size is invariant
fn main() {
    let (width, height) = (640, 480);

    let from = Complex::new(-2.5, -1.315);
    let to = Complex::new(1.0, 1.315);

    let mut image = vec![0u8; (width * height * 3) as usize].into_boxed_slice();

    let start = Instant::now();
    render_zone(&from, &to, width, height, &mut image);
    let duration = start.elapsed();
    println!("Single-threaded : {} ms.", duration.as_millis());
    save_image("./assets/image_rgb_10.png", &image, width, height).expect("Failed to save image");

    let start = Instant::now();
    mt_build_mandelbrot(&from, &to, width, height, &mut image);
    let duration = start.elapsed();
    println!("Multithreaded   : {} ms.", duration.as_millis());
    save_image("./assets/image_rgb_mt_10.png", &image, width, height)
        .expect("Failed to save image");
}

// ----------------------------------------------------------------------------
// does not return an image
// no longer joins the stripes to rebuild the image
// try to be smarter if the number of cores does not divide the height of the image evenly
// .split_at_mut() is used to help the compiler "understand" (trust in me, just in me...) that each thread work on non-overlapping parts of the image
fn mt_build_mandelbrot(
    from: &Complex<f64>,
    to: &Complex<f64>,
    width: u32,
    height: u32,
    image: &mut [u8],
) {
    let nthreads = std::thread::available_parallelism()
        .map(|n| n.get())
        .unwrap_or(1);
    println!("# of threads    : {nthreads}");

    let stripe_width = width;
    // let stripe_height = height / nthreads;
    // the value height / nthreads, nthreads times
    let mut stripe_heights = vec![height / nthreads as u32; nthreads];
    // handles cases where height is not divisible by nthreads (480 and 7 for example)
    // 480 % 7 = 4 - the first 4 stripes receive 1 additional line each
    for i in 0..(height % nthreads as u32) {
        stripe_heights[i as usize] += 1;
    }

    let size = to - from;
    let delta_y = size.im / height as f64;

    let mut y_start = 0;
    // the scope guarantees that all threads are joined before the end of the block.
    // so the compiler "knows" that threads won't escape and that local references will live long enough.
    crossbeam::thread::scope(|my_scope| {
        let mut remaining = image;

        for stripe_height in stripe_heights {
            let stripe_byte_count = (stripe_height * stripe_width * 3) as usize;

            // .split_at_mut() returns 2 disjoint mutables slices
            let (stripe, rest) = remaining.split_at_mut(stripe_byte_count);
            remaining = rest;

            let y_end = y_start + stripe_height;
            let stripe_from = from + Complex::new(0.0, y_start as f64 * delta_y);
            let stripe_to = from + Complex::new(size.re, y_end as f64 * delta_y);

            my_scope.spawn(move |_| {
                render_zone(
                    &stripe_from,
                    &stripe_to,
                    stripe_width,
                    stripe_height as u32,
                    stripe,
                );
            });

            y_start = y_end;
        }
    })
    .unwrap(); // .expect("A thread panicked during Mandelbrot computation");
}

// ----------------------------------------------------------------------------
// does not return an image
// image is pre-allocated and the processing is done in place
// fn render_stripe(from: &Complex<f64>, to: &Complex<f64>, width: u32, height: u32) -> Box<[u8]>
fn render_zone(from: &Complex<f64>, to: &Complex<f64>, width: u32, height: u32, image: &mut [u8]) {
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
            image[idx + 0] = r;
            image[idx + 1] = g;
            image[idx + 2] = b;
        }
    }
}

// ----------------------------------------------------------------------------
fn mandelbrot_color(c: &Complex<f64>) -> (u8, u8, u8) {
    const ITERATIONS: u32 = 250; //1_000;
    let mut z = Complex::new(0.0, 0.0);
    let mut i = 0;

    for t in 0..ITERATIONS {
        z = z * z + c;
        if z.norm_sqr() > 4.0 {
            i = t;
            break;
        }
    }

    if i == 0 {
        return (0, 0, 0);
    }

    let zn = z.norm_sqr().sqrt().ln() / 2.0;
    let smooth_i = (i as f64) + 1.0 - zn.ln() / std::f64::consts::LN_2;
    let hue = smooth_i * 0.1;
    let r = (0.5 + 0.5 * (6.2831 * (hue + 0.0)).cos()) * 255.0;
    let g = (0.5 + 0.5 * (6.2831 * (hue + 0.33)).cos()) * 255.0;
    let b = (0.5 + 0.5 * (6.2831 * (hue + 0.66)).cos()) * 255.0;

    (r as u8, g as u8, b as u8)
}

// ----------------------------------------------------------------------------
// data is now &[u8] (so far it used to be &Vec<u8>)
fn save_image(
    filename: &str,
    data: &[u8],
    width: u32,
    height: u32,
) -> Result<(), png::EncodingError> {
    let file = File::create(filename).unwrap();
    let ref mut w = BufWriter::new(file);

    let mut encoder = png::Encoder::new(w, width, height);
    encoder.set_color(png::ColorType::Rgb);
    encoder.set_depth(png::BitDepth::Eight);

    let mut writer = encoder.write_header().unwrap();
    writer.write_image_data(data)
}


```


### Explications à propos du code
Dans la fonction ``main()``
* J'utilise ce que j'avais appris précédement pour allouer, sur le heap, un tableau d'octets qui va contenir l'image traitée.
* Encore une fois, je trouve qu'un tableau fixe exprime mieux qu'un vecteur dynamique ce que représente une image

Dans la fonction `mt_build_mandelbrot()`
* La signature change. En effet la fonction ne construit plus l'image finale, elle rempli une zone pré-allouée.
* Comme précédement je détermine le nombre de cores disponibles sur la machine
* Ensuite j'essaie d'être un peu malin et j'ajuste la hauteur des bandes pour tenir compte du fait qu'on pourrait avoir une hauteur d'image qui ne soit pas divisible par le nombre de cores. Dans les commentaires j'illustre ce qui se passe si on a H=480 et 7 cores. Pour le coup toutes les bandes (stripes) ont la même hauteur sauf les 4 premières qui ont une ligne de pixel en plus.
* La modification la plus importante a lieu ensuite. En effet, nous, nous savons qu'il n'y a pas de recouvrement entre les stripes traités par les threads. Autrement dit, même si nous, nous savons qu'il n'y a pas de risque que 2 threads tentent d'accèder en même temps au même pixel... Le compilateur, lui, ne le sait pas et comme il est très prudent, il rejette notre code. Conclusion : on ne peut plus utiliser une boucle ``for`` dans laquelle on initie des threads.
* Nous devons utiliser un objet ``scope`` (qu'on va chercher dans ``crossbeam``, d'où l'obligation de modifier ``Cargo.toml``). De ce que j'ai compris, un scope permet d'aider le compilateur à comprendre notre intention. Typiquement un scope garanti, la main sur le coeur, qu'à la fin du scope tous les threads auront été "joined" et que toutes les variables locales du scope seront bien tout le temps accessibles.
* Du coup, au lieu de faire une boucle ``for`` dans laquelle on spawn des threads
* Je créé un scope nommé ``my_scope`` (voir `crossbeam::thread::scope`) dans lequel j'ai une boucle ``for`` dans laquelle j'utilise `my_scope` pour y lancer un thread qui va éxécuter la fonction `render_zone()`.
* Comme j'étais pas sûr de mon coup, en haut du code source, j'ai bien sûr commenté la ligne `use std::thread;` car je ne l'utilise plus ici. Cela fait, j'ai pas écris `use crossbeam::thread;`. De cette façon, dans le code cela m'oblige à utiliser le nom complet `crossbeam::thread::scope` et c'est ce que je voulais.
* Sinon, je suis pas trop fan des fonctions qu'on étale sur 250 lignes mais bon ici il faut bien voir le `.unwrap();` qui traine tout seul comme une âme en peine. Ça, en français, ça veut dire "Panic on Error" et donc si `crossbeam::thread::scope()` part en vrille, tout le programme va s'arrêter. C'est violent mais suffisant ici. Le truc que je veux surtout faire remarquer c'est que la ligne de code doit se lire `crossbeam::thread::scope(blah_blah_blah).unwrap();`

Dans la fonction `render_zone()`
* Cette fonction remplace l'ancienne `build_mandelbrot` et l'ancienne ``render_stripe()``
* La signature a changé car ici aussi la fonction ne retourne plus d'image ou de bande. Elle rempli la zone qu'on lui passe en dernier paramètre
* Le reste du code ne change pas

Dans la fonction `mandelbrot_color()`
* Aucun changement

Dans la fonction ``save_image()``
* La signature évolue car au lieu de recevoir un vecteur d'octets, elle reçoit un tableau d'octets
* L'impact est sur la toute dernière ligne



Voilà le résultat des courses graphique : aucun changement

<div align="center">
<img src="./assets/image_rgb_10.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>

<div align="center">
<img src="./assets/image_rgb_mt_10.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>

Du point de vue de la console voilà ce que j'observe :

<div align="center">
<img src="./assets/run_10.webp" alt="Nouveaux timings avec 20 threads : Debug 423 ms contre 81 ms, Release 55 ms contre 11 ms" width="900" loading="lazy"/>
</div>


























## Une mauvaise idée

Bon, voilà, notre petite histoire avance plutôt bien… Cela dit, pour être honnête, **avant la version précédente** et l’introduction d’un `scope`, je pensais naïvement que les threads pouvaient modifier directement la zone mémoire de l’image. Bien sûr, j’étais certain qu’il n’y aurait aucun problème puisque chaque thread travaille sur des pixels différents — aucun risque de croiser les effluves...

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/TAQnOzY7QXE?si=w3FyGMM7o5qacGS7" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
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

Bref, de fil en aiguille (certains appellent ça du compiler-driven development : tu compiles, ça plante, tu lis attentivement les messages d’erreur et tu essaies de contenter la bête), j’en suis venu à protéger l’accès à l’image avec un Arc et un Mutex. Mauvaise idée. Certes, c’est très sécurisé, mais ça force un accès exclusif : un seul thread peut manipuler l’image à la fois. Imagine 20 personnes de bonne volonté prêtes à faire la vaisselle… mais avec un seul évier ! Résultat : c’est contre-productif et, au final, plus lent qu’en single-thread.

<div align="center">
<img src="./assets/vaisselle.webp" alt="Dessin d'une femme qui fait la vaisselle seule pendant que trois personnes attendent derrière elle, bras croisés" width="450" loading="lazy"/>
</div>


`save_image()`, `mandelbrot_color()` et ``render_zone()`` sont identiques. Dans le code ci-dessous je ne montre que ``main()`` et ``mt_build_mandelbrot()``

```rust
// main_11
// Not a good idea...
// Use an Arc and a mutex to globally protect the access to the image
// Performances are worst than in single-threaded
// Not a surprise. 20 people : There are 20 people around the sink washing dishes, but only one has access to the sponge at a time.

// TODO : issues with scaling
// TODO : add a zoom and be able to move the centre of the view_rectangle in complex space

extern crate num_complex;
extern crate png;

use num_complex::Complex;
use std::fs::File;
use std::io::BufWriter;
use std::sync::{Arc, Mutex};
use std::thread;
use std::time::Instant;

// ----------------------------------------------------------------------------
fn main() {
    let (width, height) = (640, 480);
    let from = Complex::new(-2.5, -1.315);
    let to = Complex::new(1.0, 1.315);

    let mut image = vec![0u8; (width * height * 3) as usize].into_boxed_slice();
    let start = Instant::now();
    render_zone(&from, &to, width, height, &mut image);
    let duration = start.elapsed();
    println!("Single-threaded : {} ms.", duration.as_millis());
    save_image("./assets/image_rgb_11.png", &image, width, height).expect("Failed to save image");

    let image_mt = vec![0u8; (width * height * 3) as usize].into_boxed_slice();
    let start = Instant::now();
    let image_mt = mt_build_mandelbrot(&from, &to, width, height, image_mt);
    let duration = start.elapsed();
    println!("Multithreaded   : {} ms.", duration.as_millis());
    save_image("./assets/image_rgb_mt_11.png", &image_mt, width, height)
        .expect("Failed to save image");
}


// ----------------------------------------------------------------------------
// Arc lets us share immutable data between threads, but for mutable data (such as the image to be modified), we need to associate it with a Mutex or RwLock.
// We use Arc<Mutex<&mut [u8]>> to share the buffer between threads.
// Each thread will work on a stripe of the image.
// It's not ultra-performant, as the Mutex is global, but it's a good pedagogical test.
// The buffer is locked for the duration of the stripes processed in each thread.
// TO KEEP IN MIND : Arc is cloned, but not the entire buffer. The buffer is shared in memory, not duplicated.
fn mt_build_mandelbrot(
    from: &Complex<f64>,
    to: &Complex<f64>,
    width: u32,
    height: u32,
    image: Box<[u8]>,
) -> Box<[u8]> {
    let nthreads = std::thread::available_parallelism()
        .map(|n| n.get())
        .unwrap_or(1) as u32;
    println!("# of threads    : {nthreads}");

    let rows_per_thread = height / nthreads;
    let buffer = Arc::new(Mutex::new(image));

    let mut handles = vec![];

    for i in 0..nthreads {
        let y_start = i * rows_per_thread;
        let y_end = if i == nthreads - 1 {
            height
        } else {
            (i + 1) * rows_per_thread
        };

        let buffer_clone = Arc::clone(&buffer);
        let from = *from;
        let to = *to;

        let handle = thread::spawn(move || {
            let mut guard = buffer_clone.lock().unwrap();
            let slice = &mut guard[..];
            let size = to - from;

            for y in y_start..y_end {
                for x in 0..width {
                    let c = from
                        + Complex::new(
                            x as f64 * size.re / width as f64,
                            y as f64 * size.im / height as f64,
                        );
                    let (r, g, b) = mandelbrot_color(&c);
                    let idx = (y * width + x) as usize * 3;
                    slice[idx] = r;
                    slice[idx + 1] = g;
                    slice[idx + 2] = b;
                }
            }
        });

        handles.push(handle);
    }

    for h in handles {
        h.join().unwrap();
    }

    // Return the content of Arc<Mutex<Box<[u8]>>>
    Arc::try_unwrap(buffer)
        .expect("Multiple references exist, cannot unwrap Arc")
        .into_inner()
        .expect("Mutex poisoned")
}
```

### Explications à propos du code

Au tout début du code il faut remarquer qu'il n'y a pas de ``use crossbeam::thread;``. En effet, je n'utilise pas de `scope`, je veux juste utiliser des threads "normaux" pour aller modifier une zone mémoire.

Dans la fonction ``main()``
* On voit que je me cherche encore un peu. En effet, je créé une ``image`` en mémoire puis j'[appelle]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) `render_zone(..., &mut image);`
* Ensuite, je crée `image_mt` mais j'ai une ligne du style `let image_mt = mt_build_mandelbrot(..., image_mt);`
* C'est pas très homogène tout ça... Allez, on passe à la suite, je fixerai ça plus tard.

Dans la fonction ``mt_build_mandelbrot()``
* Je détermine le nombre de threads et je ne cherche pas à gérer les cas où le nombre de lignes n'est pas divisible par le nombre de cores
* Je protège l'accès à l'image avec un mutex. C'est bien mais ce n'est pas suffisant.
* En effet, on ne pas utiliser directement un mutex depuis un thread (en fait on peut pas le passer). C'est pour cela que j'utilise une Arc (atomic reference counted).
* Et c'est cette dernière qu'on va pouvoir utiliser pour accèder, depuis les threads, au mutex puis à la zone mémoire
    * **IMPORTANT** : le mutex c'est le garant de l'accès exclusif à la ressource, l'Arc<Mutex<T>> partage la propriété du mutex entre les threads
* On prépare un vecteur `handles` pour stocker les identifiants des threads qu'on va lancer
* Ensuite on a une boucle ``for`` dans laquelle :
    * En fonction de l'indice on détermine les ``y_start`` et ``y_end``
    * On clone le pointeur Arc ``&buffer``
    * Enfin on spawn le thread
        * Il faut bien voir que dans ce dernier on peut alors utiliser `buffer_clone` pour accéder à la ressource
    * Ensuite, c'est pas une bonne idée mais je fais l'équivalent de ``render_zone()``.
* On stocke le handle du thread dans le vecteur ``handles``

Ça pourrait être simplifié mais, aux vues des performances, j'ai pas continué dans cette voie et j'ai utilisé les scopes qu'on a vu dans le version 10 du code.



Les images générées :

<div align="center">
<img src="./assets/image_rgb_11.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>

<div align="center">
<img src="./assets/image_rgb_mt_11.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>


Du point de vue de la console voilà ce que j'observe :

<div align="center">
<img src="./assets/run_11.webp" alt="Timings de cette version : Debug 428 ms contre 421 ms, Release 56 ms contre 58 ms, le multithread ne gagne plus rien" width="900" loading="lazy"/>
</div>





## Conclusion

Voilà, c'est la fin de ce petit voyage au pays de Mandelbrot. En partant d'un programme récupéré sur YouTube, on est arrivé à une version multithread qui, en mode Release, passe d'environ 55 ms à 11 ms avec 20 threads.

Ce que je retiens :
* Toujours mesurer, et toujours en mode Release. En Debug, les chiffres ne veulent pas dire grand-chose.
* Découper l'image en zones indépendantes, une par thread, c'est simple et ça marche bien. Avec un `scope`, les threads peuvent travailler directement sur leur morceau d'image, sans copie et sans couture à la fin.
* Le compilateur ne nous laisse pas partager une zone mémoire modifiable entre threads n'importe comment. C'est frustrant au début, mais c'est lui qui a raison.
* Un `Mutex` global, ça compile, mais les threads passent leur temps à attendre leur tour. Au final, on n'est pas plus rapide qu'en single thread.
