---
# published: true
layout: default
lang: fr
title: "Multithreaded Mandelbrot Sets in Rust - 00"
description: "Un de mes tout premiers programmes Rust : l'ensemble de Mandelbrot, de la première image en noir et blanc jusqu'à la bonne palette de couleurs."
image: docs/06_programmation/rust/003_mandelbrot_multithread/assets/image_rgb_11.webp
parent: "Rust"
#math: mathjax
nav_order: 400
date               : 2025-04-21 12:00:00
last_modified_date : 2026-12-12 22:16:39
---

# Multithreaded Mandelbrot Sets in Rust
{: .no_toc }

## Épisode 00
{: .no_toc .fs-5 }

{: .note }
> Ce billet est une série en **3 épisodes**.
>
> * [Épisode 00]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread.md%}) **(tu es ici)** : premier programme, première image, couleurs et palette, le tout en single thread.
> * [Épisode 01]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread_01.md%}) : benchmark, première version multithread, image dans un tableau, détection du nombre de cores.
> * [Épisode 02]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread_02.md%}) : refactorisation du code, puis une mauvaise idée avec `Arc` et `Mutex`.


<div align="center">
<img src="./assets/image_rgb_11.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640"/>
</div>


## Introduction
En 2025 j'ai décidé d'apprendre Rust.

<div align="center">
<img src="./assets/img_00.webp" alt="Rust Logo" width="225" loading="lazy"/>
</div>

Tu trouveras ci-dessous les différentes étapes de l'un de mes tout premiers test. Je n'avais pas encore lu **THE** livre, je veux parler de [The Rust Programming Language](https://www.amazon.fr/dp/1718503105?ref=ppx_yo2ov_dt_b_fed_asin_title).

<div align="center">
<img src="./assets/TRPL.webp" alt="The Rust Programming Language" width="450" loading="lazy"/>
</div>

**TRPL** est [disponible en ligne](https://doc.rust-lang.org/book/title-page.html).

J'ai passé pas mal de temps sur YouTube et je suis tombé sur la vidéo ci-dessous dans laquelle le développeur montre comment il incorpore une lib PNG pour sauver l'image d'[un ensemble de Mandelbrot](https://fr.wikipedia.org/wiki/Ensemble_de_Mandelbrot) dans un fichier.

Je te propose de regarder l'extrait en question puis de revenir ici.

<!-- <div align="center">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/k7nAtrwPhR8?si=Q4C6-UgT5lTvJLwP&amp;start=3130" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
</div> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/k7nAtrwPhR8"
    title=""
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;"></figcaption>
</figure>

De mon point de vue, c'est une bonne idée de projet. En effet, ce n'est pas très compliqué mais surtout ça permet de "voir" un résultat. En tout cas c'est plus excitant que d'afficher du texte dans une console. Allez, c'est parti...


## Prérequis
Oui, oui c'est parti... Mais, bon, tout le monde le sait, avant de partir, il faudra bien se couvrir 🎼... Bref :

* Rust est installé
    * Quelque soit l'OS, la procédure est simple et [détaillée ici](https://doc.rust-lang.org/book/ch01-01-installation.html#installing-rustup-on-windows)
* En ce qui me concerne
    * je suis sous l'excellent WIN11
    * j'utilise VSCode
    * j'y ai installé l'extension ``rust-analyzer`` de rust-lang.org
    * ainsi que l'extension ``C/C++`` de Microsoft (elle permet de déboguer le code Rust)

## Remarques
* L'ensemble du projet est disponible sur [GitHub](https://github.com/40tude/rust_mandelbrot)
* Il y a 12 versions du code
* Dans le projet il faut renommer ``main.rs`` la version qu'on souhaite lancer
* Dans l'image ci-dessous (clique sur l'image pour l'agrandir si besoin), sur la gauche, on voit les différentes versions de ``main.rs`` (de ``main_00.rs`` à ``main_11.rs``)
* En haut du code source ouvert, on lit que le fichier "actif" `main.rs` s'appelle normalement `main_00.rs` Ça peut aider en cas de "poliotage" et oui, ça sent le vécu.

<div align="center">
<img src="./assets/vscode.webp" alt="VSCode sur le projet 99_mandelbrot : les versions main_01.rs à main_11.rs à gauche, main.rs ouvert sur la version initiale" width="900" loading="lazy"/>
</div>

* Dans chaque code source il y a, en haut, un récapitulatif des principales modifications
* Dans le code, d'une version à l'autre, j'ai pris soin de ne garder que les nouveaux commentaires. Ils sont en Anglais mais bon ça devrait bien se passer.
* Ne garder que les derniers commentaires permet de focaliser sur les changements
* Quand il y a des modifications dans le code :
    * je mets en commentaire le code de la version précédente
    * j'ajoute les nouvelles lignes de code
    * dans la version suivante je supprime les lignes en commentaire

Par exemple dans la version 00 on a, dans la [fonction]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) ``save_image()`` le code ci-dessous :

```rust
let mut encoder = png::Encoder::new(w, width, height);
    encoder
        .set(png::ColorType::Grayscale)
        .set(png::BitDepth::Eight);
```

Ensuite dans la version 01 on a :

```rust
let mut encoder = png::Encoder::new(w, width, height);
    // encoder
    //     .set(png::ColorType::Grayscale)
    //     .set(png::BitDepth::Eight);
    encoder.set_color(png::ColorType::Grayscale);
    encoder.set_depth(png::BitDepth::Eight);
```
Enfin dan la version 02 on a :

```rust
let mut encoder = png::Encoder::new(w, width, height);
    // encoder.set_color(png::ColorType::Grayscale);
    encoder.set_color(png::ColorType::Rgb); // RGB rather than Grayscale
    encoder.set_depth(png::BitDepth::Eight);
```

C'est un peu lourd à gérer au niveau de l'édition mais bon, je trouve que cela permet de suivre plus facilement l'évolution du code.



## Toute première fois. Toute, toute première fois (JM, 1985 🎹)

J'ouvre un terminal. Je fais ``cargo new mandel``. Je me retrouve avec un répertoire `mandel` que j'ouvre avec VSCode.

Dans un tout premier temps je souhaite faire fonctionner exactement le même code que celui de la vidéo. J'édite le fichier ``Cargo.toml`` pour y ajouter les bibliothèques ``num-complex`` et ``png`` dans les mêmes versions (c'est important) que celles utilisées dans la vidéo.

```toml
[package]
name = "mandel"
version = "0.1.0"
edition = "2024"

[dependencies]
num-complex = "0.2.1"
png = "0.14.1"
```

Quand c'est fait je copie le code que l'on peut voir dans la vidéo (je n'ai pas retrouvé le code sur GitHub ou autre)


```rust
// main_00
// Initial version
// sigle-threaded, image in black and white
// See https://youtu.be/k7nAtrwPhR8?si=OYMHU8Ba6Ti9DFua&t=3130
// See Cargo.toml. Make sure the two lines below are uncommented
//      num-complex = "0.2.1"
//      png = "0.14.1"

extern crate num_complex;
extern crate png;

use num_complex::Complex;
use png::HasParameters;
use std::fs::File;
use std::io::BufWriter;

// ----------------------------------------------------------------------------
fn main() {
    let from = Complex::new(-1.75, -1.0); // bottom left
    let to = Complex::new(0.75, 1.0); // upper right

    let (width, height) = (640, 480);
    let image = build_mandelbrot(&from, &to, width, height);
    save_image("./assets/image_00.png", &image, width as u32, height as u32)
        .expect("Failed to save image");
}

// ----------------------------------------------------------------------------
fn build_mandelbrot(from: &Complex<f64>, to: &Complex<f64>, width: i32, height: i32) -> Vec<u8> {
    let mut image = Vec::new();
    image.reserve(width as usize * height as usize);

    let size = to - from;

    for y in 0..height {
        for x in 0..width {
            let c = from
                + Complex::new(
                    x as f64 * size.re / width as f64,
                    y as f64 * size.im / height as f64,
                );
            let color = mandelbrot_color(&c);
            image.push(color);
        }
    }
    image
}

// ----------------------------------------------------------------------------
fn mandelbrot_color(c: &Complex<f64>) -> u8 {
    const ITERATIONS: i32 = 1_000;
    let mut z = Complex::new(0.0, 0.0);

    for _ in 0..ITERATIONS {
        z = z * z + c;
        if z.norm_sqr() > 4.0 {
            break;
        }
    }
    if z.norm_sqr() > 4.0 { 0xff } else { 0 }
}

// ----------------------------------------------------------------------------
fn save_image(
    filename: &str,
    data: &Vec<u8>,
    width: u32,
    height: u32,
) -> Result<(), png::EncodingError> {
    let file = File::create(filename).unwrap();
    let ref mut w = BufWriter::new(file);

    let mut encoder = png::Encoder::new(w, width, height);
    encoder
        .set(png::ColorType::Grayscale)
        .set(png::BitDepth::Eight);

    let mut writer = encoder.write_header().unwrap();
    writer.write_image_data(data.as_slice())
}


```

### Explications à propos du code
Dans la fonction ``main()``
* On définit les points en bas à gauche et en haut à droite qui déterminent, dans l'espace complexe, le rectangle à traiter
* On fixe les dimensions de l'image à 640 par 480 pixels
* On [invoque]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) la fonction ``build_mandelbrot()`` en lui passant les rectangles dans les espaces des complexes et des pixels
* On sauve l'image `image_00.png` dans le répertoire ``./assets``

Dans la fonction ``build_mandelbrot()``
* On parcourt l'ensemble des pixels de l'image.
* On fait correspondre à chaque pixel un point de l'espace complexe
* Une fois qu'on a le point complexe, on [appelle]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) ``mandelbrot_color()``
* On récupère une couleur qu'on sauve dans l'image (qui est un vecteur qui comprend ``width*height`` pixels)
* On retourne l'image

Dans la fonction ``mandelbrot_color()``
* On applique simplement la règle de détermination de la couleur
* Par contre, contrairement à ce qui est montré dans la vidéo, ce code génère une image en noir et blanc (voir la valeur retournée à la dernière ligne). On nous aurait menti?

Dans la fonction `save_image()`
* On ouvre un fichier, on crée un buffer en écriture ainsi qu'un encoder PNG dont on fixe le jeu de couleurs et la profondeur (8 bits)
* Finalement l'encodeur écrit l'en-tête du fichier PNG et les données de l'image

### Lancer le code
* Suffit d'ouvrir un terminal (CTRL + ù)
* ``cargo run``

Voilà ce que je vois :

<div align="center">
<img src="./assets/run_00.webp" alt="Terminal VSCode : cargo run compile les dépendances num-complex et png puis lance target/debug/mandel.exe" width="900" loading="lazy"/>
</div>

À la fin, dans le répertoire ``./assets`` je retrouve une image ``image_00.png`` bien moche, en noir et blanc.

<div align="center">
<img src="./assets/image_00.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>

### Debug

Je te propose de créer un répertoire ``.vscode`` et d'y déposer le fichier `launch.json` ci-dessous :

```json
{
    "configurations": [
        {
            "type": "cppvsdbg",
            "request": "launch",
            "name": "run mandel",
            "cwd": "${workspaceFolder}",
            "program": "${workspaceFolder}\\target\\debug\\mandel.exe",
            "environment": [
                {
                    "name": "RUST_BACKTRACE",
                    "value": "short"
                },
                {
                    "name": "RUSTC_TOOLCHAIN",
                    "value": "C:\\Users\\phili\\.rustup\\toolchains\\stable-x86_64-pc-windows-msvc"
                }
            ],
            "args": [],
            "sourceFileMap": {},
            "osx": {
                "MIMode": "lldb"
            }
        }
    ]
}

```

Ensuite tu poses un point d'arrêt sur une des lignes et enfin tu appuies sur F5. Ci-dessous on voit que j'ai posé un point d'arrêt sur la ligne 19 et que l'exécution s'y arrête. Je peux alors inspecter mes variables etc.

<div align="center">
<img src="./assets/debug_00.webp" alt="Débogueur VSCode arrêté ligne 19 de main.rs, sur la déclaration du coin inférieur gauche du plan complexe" width="900" loading="lazy"/>
</div>





### Remarques
* Il est important d'arriver aux résultats précédents (code qui tourne + debug) et de mon point de vue, ce n'est pas la peine d'aller plus loin sinon.
* En effet, quand ça, ça tourne, on est sûr que notre setup est en place et qu'on a une bonne base de départ.
* La suite du programme
    1. Utiliser les bibliothèques ``png`` et ``num-complex`` dans leur dernières versions respectives
    1. Générer des images en couleurs
    1. Générer des images en couleurs pas trop moches
    1. Mettre en place ce qu'il faut pour mesurer le temps
    1. Multithread




## Mise à jour des bibliothèques

Dans mon cas, l'étape précédente ne c'est pas bien passée. J'ai installé les versions de ``num-complex`` et de ``png`` dans leur version courante et là ça ne passait pas à la compilation. En fait les API avaient été modifiées. Du coup j'ai saisi en dur dans ``Cargo.toml`` les numéros de versions utilisés à l'époque et là c'est passé.

OK c'est bien beau mais autant modifier le code pour utiliser les versions courantes. Je te propose de :
1. Renommer le fichier ``main.rs`` en ``main_00.rs``
1. Renommer le fichier ``main_01.rs`` en ``main.rs``
1. D'utiliser cette nouvelle version du fichier ``Cargo.toml``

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
# crossbeam = "0.8.4"
```

Enfin tu peux relancer le code avec un `cargo run`. Voilà ce que je vois alors dans mon terminal sous VSCode.

<div align="center">
<img src="./assets/run_01.webp" alt="cargo run avec png 0.17.16 : les dbg! affichent image.len() 0 puis 307200 et une capacité de 307200" width="900" loading="lazy"/>
</div>

On voit bien que pour ce run, il est allé cherché les lib ``png`` et ``num-complex`` dans leurs dernières versions. J'ai laissé les affichages du run précédent pour pouvoir comparer.

Pour le reste, il a fallu modifier le code comme indiqué ci-dessous :

```rust
// main_01
// uses, in April 2025, current versions of num-complex & png
// see Cargo.toml. For main_01 and above, make sure the two lines below are uncommented
//      num-complex = "0.4.6"
//      png = "0.17.16"
// the impact is mostly impact the encoder in save_image()
// update how image is allocated in build_mandelbrot() + add debug info
// the image is still black and white

extern crate num_complex;
extern crate png;

use num_complex::Complex;
// use png::HasParameters;
use std::fs::File;
use std::io::BufWriter;

// ----------------------------------------------------------------------------
fn main() {
    let from = Complex::new(-1.75, -1.0);
    let to = Complex::new(0.75, 1.0);

    let (width, height) = (640, 480);
    let image = build_mandelbrot(&from, &to, width, height);
    save_image("./assets/image_01.png", &image, width, height).expect("Failed to save image");
}

// ----------------------------------------------------------------------------
fn build_mandelbrot(from: &Complex<f64>, to: &Complex<f64>, width: u32, height: u32) -> Vec<u8> {
    // let mut image = Vec::new();
    // image.reserve(width as usize * height as usize);
    let mut image: Vec<u8> = Vec::with_capacity((width * height) as usize);
    dbg!(image.len(), image.capacity());

    let size = to - from;

    for y in 0..height {
        for x in 0..width {
            let c = from
                + Complex::new(
                    x as f64 * size.re / width as f64,
                    y as f64 * size.im / height as f64,
                );
            let color = mandelbrot_color(&c);
            image.push(color);
        }
    }
    dbg!(image.len(), image.capacity());
    image
}

// ----------------------------------------------------------------------------
fn mandelbrot_color(c: &Complex<f64>) -> u8 {
    const ITERATIONS: i32 = 1_000;
    let mut z = Complex::new(0.0, 0.0);

    for _ in 0..ITERATIONS {
        z = z * z + c;
        if z.norm_sqr() > 4.0 {
            break;
        }
    }
    if z.norm_sqr() > 4.0 { 0xff } else { 0 }
}

// ----------------------------------------------------------------------------
fn save_image(
    filename: &str,
    data: &Vec<u8>,
    width: u32,
    height: u32,
) -> Result<(), png::EncodingError> {
    let file = File::create(filename).unwrap();
    let ref mut w = BufWriter::new(file);

    let mut encoder = png::Encoder::new(w, width, height);
    // encoder
    //     .set(png::ColorType::Grayscale)
    //     .set(png::BitDepth::Eight);
    encoder.set_color(png::ColorType::Grayscale);
    encoder.set_depth(png::BitDepth::Eight);

    let mut writer = encoder.write_header().unwrap();
    writer.write_image_data(data.as_slice())
}


```


### Explications à propos du code

Le `use png::HasParameters;` n'est plus nécessaire

Dans la fonction `main()`
* Je renomme l'image en ``image_01.png``

Dans la  fonction ``build_mandelbrot()``
* Je remplace 2 lignes de code par une ligne `Vec::with_capacity`
* J'ajoute des sorties `dbg!(image.len(), image.capacity());` pour vérifier comment cela se passe au niveau de l'utilisation de l'espace réservé

Dans la fonction `save_image()`
* j'utilise la nouvelle API pour paramétrer l'encodeur PNG


Voici la nouvelle image toujours aussi moche

<div align="center">
<img src="./assets/image_01.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>


















## Première image en couleur

On va maintenant modifier le code pour sauver l'image en couleur. T'excites pas trop ça va pas te plaire du tout. Voici le code modifié :

```rust
// main_02
// image weird but in color (./assets/image_rgb_02.png)
// RGB support impacts :
//      - the size of the image
//      - how colors are saved in the image build_mandelbrot()
//      - the signature of mandelbrot_color()

extern crate num_complex;
extern crate png;

use num_complex::Complex;
use std::fs::File;
use std::io::BufWriter;

// ----------------------------------------------------------------------------
fn main() {
    let from = Complex::new(-1.75, -1.0);
    let to = Complex::new(0.75, 1.0);

    let (width, height) = (640, 480);
    let image = build_mandelbrot(&from, &to, width, height);
    save_image("./assets/image_rgb_02.png", &image, width, height).expect("Failed to save image");
}

// ----------------------------------------------------------------------------
fn build_mandelbrot(from: &Complex<f64>, to: &Complex<f64>, width: u32, height: u32) -> Vec<u8> {
    // let mut image: Vec<u8> = Vec::with_capacity((width * height) as usize);
    let mut image: Vec<u8> = Vec::with_capacity((width * height * 3) as usize); // 3 bytes per pixel (RGB)
    dbg!(image.len(), image.capacity());

    let size = to - from;

    for y in 0..height {
        for x in 0..width {
            let c = from
                + Complex::new(
                    x as f64 * size.re / width as f64,
                    y as f64 * size.im / height as f64,
                );
            // let color = mandelbrot_color(&c);
            // image.push(color);
            let (r, g, b) = mandelbrot_color(&c);
            image.push(r);
            image.push(g);
            image.push(b);
        }
    }
    dbg!(image.len(), image.capacity());
    image
}

// ----------------------------------------------------------------------------
fn mandelbrot_color(c: &Complex<f64>) -> (u8, u8, u8) {
    const ITERATIONS: u32 = 1_000;
    let mut z = Complex::new(0.0, 0.0);
    let mut i = 0;

    for t in 0..ITERATIONS {
        z = z * z + c;
        if z.norm_sqr() > 4.0 {
            i = t;
            break;
        }
    }

    if z.norm_sqr() > 4.0 {
        // Convert iteration in color (shades of blue)
        let b = (255.0 * (i as f64 / ITERATIONS as f64)) as u8;
        (0, 0, b) // blue
    } else {
        (0, 0, 0) // black
    }
}

// ----------------------------------------------------------------------------
fn save_image(
    filename: &str,
    data: &Vec<u8>,
    width: u32,
    height: u32,
) -> Result<(), png::EncodingError> {
    let file = File::create(filename).unwrap();
    let ref mut w = BufWriter::new(file);

    let mut encoder = png::Encoder::new(w, width, height);
    // encoder.set_color(png::ColorType::Grayscale);
    encoder.set_color(png::ColorType::Rgb); // RGB rather than Grayscale
    encoder.set_depth(png::BitDepth::Eight);

    let mut writer = encoder.write_header().unwrap();
    writer.write_image_data(data.as_slice())
}
```
### Explications à propos du code

Dans ``build_mandelbrot()``
* il faut une image 3 fois plus grande car chaque pixel est dorénavant codé sur 3 octets (au lieu de 1 jusqu'à présent)
* au retour de la fonction ``mandelbrot_color()`` on a dorénavant 3 composantes ``r``, ``g`` et ``b`` et au lieu d'une unique couleur `color`
* bien sûr on passe de 1 push à 3 push

Dans ``mandelbrot_color()``
* comme j'ai pas d'idée et que je veux faire simple
* je ne joue que sur la composante bleue
* je fais une règle de 3 pour ramener l'indice ``i`` entre 0 et 255

Dans `save_image()`
* on indique juste à l'encoder qu'on travaille dorénavant en ``Rgb`` et plus en ``Grayscale``

Comment te dire... C'est très moche. La première image est en couleur, on voit quelques pixels en plus mais c'est franchement pas ouf. Si besoin, clique dessus et zoome. Dans la seconde, j'ai juste fais un zoom avec Paint.NET sur une partie de la première.

<div align="center">
<img src="./assets/image_rgb_02.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>

<div align="center">
<img src="./assets/image_rgb_zoom_02.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>












## La bonne palette de couleurs

Je te passe les détails. Note juste que dans le code ci-dessous la version passe de main_02 à main_05. Entre temps j'ai fait des tests pas trop concluant.

```rust
// main_05
// Success!
// I really like the Austin Powers pallette

extern crate num_complex;
extern crate png;

use num_complex::Complex;
use std::fs::File;
use std::io::BufWriter;

// ----------------------------------------------------------------------------
fn main() {
    let from = Complex::new(-1.75, -1.0);
    let to = Complex::new(0.75, 1.0);

    let (width, height) = (640, 480);
    let image = build_mandelbrot(&from, &to, width, height);
    save_image("./assets/image_rgb_05.png", &image, width, height).expect("Failed to save image");
}

// ----------------------------------------------------------------------------
fn build_mandelbrot(from: &Complex<f64>, to: &Complex<f64>, width: u32, height: u32) -> Vec<u8> {
    let mut image: Vec<u8> = Vec::with_capacity((width * height * 3) as usize);
    dbg!(image.len(), image.capacity());

    let size = to - from;

    for y in 0..height {
        for x in 0..width {
            let c = from
                + Complex::new(
                    x as f64 * size.re / width as f64,
                    y as f64 * size.im / height as f64,
                );
            let (r, g, b) = mandelbrot_color(&c);
            image.push(r);
            image.push(g);
            image.push(b);
        }
    }
    dbg!(image.len(), image.capacity());
    image
}

// ----------------------------------------------------------------------------
fn mandelbrot_color(c: &Complex<f64>) -> (u8, u8, u8) {
    const ITERATIONS: u32 = 1_000;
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
        return (0, 0, 0); // in the set
    }

    // Austin Powers is back in town
    // Soft log scale
    let zn = z.norm_sqr().sqrt().ln() / 2.0;
    let smooth_i = (i as f64) + 1.0 - zn.ln() / std::f64::consts::LN_2;

    // Modulate with HSV palette -> RGB simplified
    let hue = smooth_i * 0.1;
    let r = (0.5 + 0.5 * (6.2831 * (hue + 0.0)).cos()) * 255.0;
    let g = (0.5 + 0.5 * (6.2831 * (hue + 0.33)).cos()) * 255.0;
    let b = (0.5 + 0.5 * (6.2831 * (hue + 0.66)).cos()) * 255.0;

    (r as u8, g as u8, b as u8)
}

// ----------------------------------------------------------------------------
fn save_image(
    filename: &str,
    data: &Vec<u8>,
    width: u32,
    height: u32,
) -> Result<(), png::EncodingError> {
    let file = File::create(filename).unwrap();
    let ref mut w = BufWriter::new(file);

    let mut encoder = png::Encoder::new(w, width, height);
    encoder.set_color(png::ColorType::Rgb);
    encoder.set_depth(png::BitDepth::Eight);

    let mut writer = encoder.write_header().unwrap();
    writer.write_image_data(data.as_slice())
}


```

### Explications à propos du code
Dans la fonction ``mandelbrot_color()``
* Je joue juste sur la palette

Voici les différentes versions des images générées

**Version 03** : C'est l'inverse de la précédente. Pas top.

<div align="center">
<img src="./assets/image_rgb_03.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>

**Version 04** : Y a du mieux, il y a différentes couleurs mais bon c'est limité à la bordure.

<div align="center">
<img src="./assets/image_rgb_04.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>

**Version 05** : C'est la bonne. On la garde. Si t'es pas content, fais moi un procès...

<div align="center">
<img src="./assets/image_rgb_05.webp" alt="Multithreaded Mandelbrot Sets in Rust" width="640" loading="lazy"/>
</div>





## À suivre

On a maintenant une belle image en couleur, calculée par un seul [thread]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#threads). Dans l'[épisode 01]({%link docs/06_programmation/rust/003_mandelbrot_multithread/mandelbrot_multithread_01.md%}), on commence par mesurer le temps de calcul, puis on répartit le travail sur plusieurs threads pour voir ce qu'on y gagne.
