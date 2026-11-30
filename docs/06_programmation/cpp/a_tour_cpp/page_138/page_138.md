---
layout: default
title: "A tour of C++ – Exemple page 138"
description: "A Tour of C++ de Stroustrup, exemple de la page 138 : un code complet et autonome qui compile en un seul fichier, avec des sorties écran."
image: docs/06_programmation/cpp/a_tour_cpp/page_138/assets/img00.webp
parent: "A tour of C++"
nav_order: 138
#math: mathjax
date: 2015-08-04 15:47:24
last_modified_date: 2020-05-02 23:07:50
---

# A Tour of C++ – Exemple page 138

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img
    src="./assets/img00.webp"
    alt="Couverture du livre A Tour of C++ de Bjarne Stroustrup"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>A Tour of C++, Bjarne Stroustrup</figcaption>
</figure>

## Introduction
Il s'agit d'un des codes d'exemple du livre **A Tour of C++** écrit par Bjarne Stroustrup et qui est disponible [ici](http://www.amazon.fr/Tour-C-Bjarne-Stroustrup/dp/0321958314/ref%3Dsr_1_1?ie=UTF8&qid=1416699327&sr=8-1&keywords=a+tour+of+c%2B%2B). 

Le contenu de ce livre correspond au début du livre **The C++ Programming Language** qu'on trouve [ici](http://www.amazon.fr/The-Programming-Language-Bjarne-Stroustrup/dp/0321563840/ref%3Dpd_sim_eb_3?ie=UTF8&refRID=0CR047TTJV1HA6CVA9XA).

Pour chaque exemple, j'ai essayé de faire en sorte que le code se compile, soit complètement autonome et tienne dans un seul source.

J'ai aussi tenté d'avoir des sorties à l'écran afin qu'on se rende compte un peu mieux de se qui se passe vraiment.

Oui, oui bien sûr, y a des cas où il faut aller vérifier avec un débogueur.
En tout cas l'objectif est de pouvoir avoir un code fonctionnel qu'on puisse compiler et dans lequel on puisse naviguer.

J'ai tenté de coller au maximum à l'exemple du bouquin. À part peut être un ou deux cas, j'ai dû renommer certains variables.

J'ai surtout travaillé avec [Visual Studio Community 2013](http://www.visualstudio.com/products/visual-studio-community-vs).

Ceci dit les exemples tournent dans [Ideone.com](http://ideone.com/) mais faut pas hésiter à les tester avec d'autres compilateurs en ligne. [Compiler Explorer](https://godbolt.org/) est un très bon exemple.

* Dans certains, j'ai été amené à aller y faire des tests.  
* Dans certains cas j'ai aussi fait aussi des tests avec le compilateur clang de mon Mac.  
* Pour utiliser le code, il suffit de faire un copier coller et normalement, zou c'est parti.  
* Pour les explications, bien sûr il vaut mieux se référer aux livres de l'auteur.  


## Notes spécifiques à cet exemple


Rien de bien particulier. Faut peut être faire l'effort de garder en tête le type `<valarray>` qui n'est pas trop mis à l'honneur en général dans d'autres articles, bouquin etc.


## Le code source

```cpp
#ifdef _MSC_VER
#define _CRTDBG_MAP_ALLOC
#include <crtdbg.h>
#endif // _MSC_VER
#include <iostream>
#include <valarray>
using namespace std;
// ----------------------------------------------------------------------------
void f(valarray<double>& a1, valarray<double>& a2){
  valarray<double> a = a1*3.14 + a2 / a1;                                       // numeric array operators *, +, /, and =
  for (auto d : a) cout << d << endl;
  cout << endl;
  a2 += -a1*3.14;
  a = abs(a2);
  for (auto d : a) cout << d << endl;
  cout << endl;
  double d = a2[7];                                                             // Z! no check out of bounds here. See p99
  // ...
}
// ----------------------------------------------------------------------------
void Test(void) {
  valarray<double> v1{ 1, 2, 3};
  valarray<double> v2{ 1, 2, 3};
  f(v1, v2);
}
// ----------------------------------------------------------------------------
int main() {
  try{
#ifdef _MSC_VER
    _CrtSetDbgFlag(_CRTDBG_ALLOC_MEM_DF | _CRTDBG_LEAK_CHECK_DF);
#endif // _MSC_VER
    Test();
#ifdef _MSC_VER
    //_CrtMemDumpAllObjectsSince(NULL);                                         // Begins the dump since the start of program execution
    _CrtDumpMemoryLeaks();
#endif // _MSC_VER
    cout << "Press ENTER to quit : ";
    cin.ignore((numeric_limits<streamsize>::max)(), '\n');
  }
  catch (...) {
    cout << "Unknowns Exception Thrown" << endl;
  }
}
```

