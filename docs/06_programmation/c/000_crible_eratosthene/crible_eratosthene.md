---
published: true
author: 40tude
lang: fr
layout: default
title: "Crible d’Ératosthène - 00"
description: "Le crible d'Ératosthène en C pour apprendre à optimiser : mesurer le temps avec précision, sauter les nombres pairs, s'arrêter à la racine de N."
image: docs/06_programmation/c/000_crible_eratosthene/assets/img00_00.webp
twitter:
  card: summary_large_image
parent: "ANSI C"
math: mathjax
date: 2012-05-18 02:43:01
last_modified_date: 2026-12-13 23:37:13
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Épisode 00
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **2 épisodes**. Sous prétexte de compter le plus vite possible les nombres premiers inférieurs à 5 000 000 avec le crible d'Ératosthène, on optimise pas à pas un code C sous Windows.
>
> * [Épisode 00]({%link docs/06_programmation/c/000_crible_eratosthene/crible_eratosthene.md%}) **(vous êtes ici)** : le code initial, la mesure précise du temps, puis moins de traitements : on saute les nombres pairs et on s'arrête à la racine de MAXN.
> * [Épisode 01]({%link docs/06_programmation/c/000_crible_eratosthene/crible_eratosthene_01.md%}) : l'organisation des données, le tableau de bits, les macros à la place des fonctions, les bonnes boucles et la dernière version du code.


<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Objectif : compter le plus vite possible les nombres premiers inférieurs à 5 000 000 avec le crible d'Ératosthène, en C sous Windows.
* On chronomètre avec QueryPerformanceCounter et on ne mesure que le calcul, pas les affichages à l'écran.
* La somme et le nombre de nombres premiers (838 596 693 108 et 348 513) valident chaque version. La somme ne tient pas dans un entier 32 bits : il faut un `unsigned long long`.
* Sauter les nombres pairs, partir de `i*i` et s'arrêter à $$\sqrt{MAXN}$$ : en mode debug, on passe de 7.57 sec à 1.95 sec.


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img00_00.webp"
    alt="Deux étudiants des années 80, hilares devant un PC IBM ; l'une tient un chronomètre, l'écran affiche QueryPerformanceCounter et 1.95 sec"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Épisode 00 : chronomètre en main, on mesure avant d'optimiser.</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Introduction

Dans cet article, sous prétexte de m'intéresser au crible d’Ératosthène, je vais prendre un peu de temps pour expliquer deux ou trois techniques d'amélioration et d'optimisation de code. On aura l'occasion de faire des mesures précises de temps, de revoir des trucs à base de manipulation de bits etc...

Quoi qu'il en soit, pour illustrer tout cela, je vais m'appuyer sur un exemple hyper classique : le Crible d’Ératosthène avec lequel on tentera de sortir le nombre d'entiers premiers inférieurs à 5 000 000 le plus rapidement possible.

Je ne reviens pas sur le principe de cet [algorithme]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) qui permet de retrouver des nombres premiers puisque ce dernier est décrit avec force détails sur [Wikipedia](https://fr.wikipedia.org/wiki/Crible_d%27%C3%89ratosth%C3%A8ne "Wikipedia"){:target="_blank"}. Cela dit, il faut quand même comprendre qu'afin de trouver les nombres premiers inférieurs à une certaine limite N, dans un tableau qui comprend des nombres de 0 à N-1, à partir de l'indice deux, on garde le 2 mais on supprime tous les multiples de 2. On passe à 3 (qui n'a pas été éliminé car ce n'est pas un multiple de 2) et on supprime tous ses multiples. Y a plus de 4 (car c'est un multiple de 2), on passe à 5 et on supprime ses multiples. Y a plus de 6 (multiple de 2). On traite 7, on saute, 8, 9, 10 et on traite 11 etc. À la fin, dans le tableau il ne reste plus que les nombres premiers inférieurs à la limite supérieure.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Code initial

Le code ci-dessous est l'implémentation directe de ce qui vient d'être dit. Faites un copier-coller dans CVI par exemple, **SHIFT + F5**, sauvez sur disque ce qui doit l'être, et roule ça doit fonctionner.

```c
#include <stdio.h>
#include <stdlib.h>

#define MAXN 100

//-----------------------------------------------------------------------------
int main (int argc, char *argv[]) {

  unsigned int        i,j;
  static unsigned int Primes[MAXN];

  for (i=0; i<MAXN; i++)
    Primes[i]=i;

  for (i=2; i<MAXN; i++) {

    for(j=i+i; j<MAXN; j+=i) {
      Primes[j] = 0;
    }
  }

  // Display
  for (i=2; i<MAXN; i++) {
    if(Primes[i])
      printf("%d ", i);
  }
  printf("\n");

  getchar();
  return 0;
}
```

Voilà ce que j'obtiens à l'écran :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img1.webp"
    alt="Console crible affichant les nombres premiers inférieurs à 100, de 2 à 97"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Sortie du code initial avec MAXN = 100 : les 25 nombres premiers inférieurs à 100.</figcaption>
</figure>


<!-- ###################################################################### -->
### Expliquons le code initial
{: .no_toc }

MAXN c'est la limite maximum. On fixe la limite en dur dans le code. Ce n'est pas ce qu'il y a de plus flexible mais bon, ça ira pour ce que l'on veut faire ici.

i et j sont deux indices classiques. J'attire votre attention sur le fait que ce sont des entiers non signés. Le truc c'est que parfois c'est plus facile pour le compilateur de traiter des entiers de ce type plutôt que des entiers signés. De plus, du point de vue [sémantique]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#semantic) c'est vraiment ce que l'on veut. En effet, ce sont des indices de tableau qui ne vont pas prendre de valeurs négatives.

Primes c'est le tableau qui contiendra les nombres premiers inférieurs à N. Notez bien que c'est un tableau d'entiers non signés car les nombres premiers sont bien des entiers positifs. De plus, notez que le tableau est de type static. Pour rappel, cela signifie, entre autres, que le tableau n'est pas alloué sur la pile mais dans la zone des données statiques (le segment BSS) et que toutes ses valeurs sont initialisées à zéro.

Avec la boucle à la ligne 12, on remplit le tableau Primes avec des nombres croissants de 0 à N-1.

Le cœur de l'algorithme se trouve aux lignes 15-21. En gros, on y dit que pour tous les entiers de 2 à N-1 faire quoi ? Faire ce qu'il y a dans la boucle imbriquée. Cette dernière dit que pour tous les nombres allant de i*2 à N-1 il faut mettre à 0 le contenu de la cellule en question puis augmenter j de la valeur i. On parcourt ainsi les valeurs 2i, 3i, 4i... Bref, on met tous les multiples de i à 0. Et hop, c'est tout.

En effet, le reste (ligne 24) ne concerne que l'affichage du résultat. Notez cependant que dans la boucle, on parcourt tout le tableau mais qu'on affiche une cellule si et seulement si cette dernière est non nulle.

L'[invocation]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) de la [fonction]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) getchar() de la ligne 30 permet simplement que la console reste à l'écran. Pour que l'application se termine il suffit de cliquer sur la touche ENTER par exemple.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Mesure précise du temps

Heu... C'est bien gentil tout ça. On sent qu'on est des purs, des durs et que notre algo est très certainement super rapide mais bon, comment on mesure tout ça ?

Si on a un compilateur qui respecte le standard C++ 11 (et au-delà) la bonne nouvelle c'est que la STL contient dorénavant la lib chrono. Cela dit, je vais supposer ici que l'on est sous Windows et avec un compilateur ANSI C classique (LabWindows/CVI par exemple). Dans ce cas on va utiliser 2 fonctions du SDK Windows.

Voilà le code modifié qui comprend une mesure du temps précise.

```c
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>

#define MAXN 100

//-----------------------------------------------------------------------------
int main (int argc, char *argv[]) {

  unsigned int        i,j;
  static unsigned int Primes[MAXN];
  LARGE_INTEGER       start, stop, frequency;
  double              delay;

  QueryPerformanceCounter(&start);

  for (i=0; i<MAXN; i++)
    Primes[i]=i;

  for (i=2; i<MAXN; i++) {
    for(j=i+i; j<MAXN; j+=i) {
      Primes[j] = 0;
    }
  }

  for (i=2; i<MAXN; i++) {
    if(Primes[i])
      printf("%d ", i);
  }
  printf("\n");

  QueryPerformanceCounter(&stop);
  QueryPerformanceFrequency(&frequency);
  delay = (double)(stop.QuadPart - start.QuadPart)/(double)frequency.QuadPart;
  printf("Benchmark : %f (sec)\n", delay);

  getchar();
  return 0;
}
```


<!-- ###################################################################### -->
### Explications
{: .no_toc }

À la ligne 1 on prend en compte les déclarations du fichier windows.h. Aux lignes 12 et 13 on déclare 4 variables. Le type LARGE_INTEGER est défini dans WinNT.h. En gros, c'est une union qui comporte, entre autres, un champ QuadPart qui est un __int64.

À la ligne 15 on invoque QueryPerformanceCounter avec comme paramètre la variable start. Ensuite à la ligne 32 on fait de même mais avec le paramètre stop. Enfin, yaka faukon, aux lignes 32-35 on récupère la fréquence du processeur, on calcule le temps qu'a pris le code pour s'exécuter (delay) et on affiche le résultat. Notez à la ligne 34 le cast en double sur le diviseur et le numérateur de la division.

Si je lance sous CVI en mode debug le programme avec MAXN=100 j'obtiens un delay de 0.005 sec. Si je relance le programme avec MAXN=10000 alors le delay passe à 0.05 sec.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Mesurer ce qui doit être mesuré

Avec le code tel qu'il est, il y a un léger problème. En effet, avec MAXN=10 000 on affiche tous les entiers premiers inférieurs à 10 000. On imagine assez aisément que l'application passe finalement plus de temps à afficher qu'à calculer. Il est donc urgent de commenter les lignes 26-30.

Dans ce cas, en mode debug, sous CVI j'obtiens un delay de 0.008 s.

En mode release, toujours avec le compilateur standard de CVI, j'obtiens un temps de 0.0003 sec. Lorsque j'utilise le compilateur clang (qui vient en standard avec CVI) pour générer l'exécutable en mode release j'obtiens, toujours pour MAXN=10 000, un temps de l'ordre de 0.000045 sec. Bizarrement, si j'utilise MSVC 2010 Express pour compiler le code en mode release, alors le temps d'exécution passe à 0.000080 sec. C'est deux fois plus lent qu'avec clang ce qui m'étonne beaucoup.

Quoi qu'il en soit, on peut alors essayer de pousser MAXN un peu plus loin. Avec MAXN=100 000 alors, tant avec clang qu'avec 2010 Express on a un temps de 0.045 sec. Ouais mais... qu'est ce qui prouve qu'on trouve bien tous les bons nombres premiers ?

Je vous propose de modifier le code comme suit afin d'afficher le nombre de nombres premiers ainsi que leur somme. Ces tâches se font bien évidemment après la fin du benchmark. L'idée étant qu'il existe de très nombreux sites sur lesquels on trouve des listes de premiers avec lesquelles on pourra valider nos résultats futurs. Le code devient donc :

```c
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>

#define MAXN 1000000

//-----------------------------------------------------------------------------
int main (int argc, char *argv[]) {

  unsigned int        i,j, count=0, sum=0;
  static unsigned int Primes[MAXN];
  LARGE_INTEGER       start, stop, frequency;
  double              delay;

  QueryPerformanceCounter(&start);

  for (i=0; i<MAXN; i++)
    Primes[i]=i;

  for (i=2; i<MAXN; i++) {
    for(j=i+i; j<MAXN; j+=i) {
      Primes[j] = 0;
    }
  }

  QueryPerformanceCounter(&stop);
  QueryPerformanceFrequency(&frequency);
  delay = (double)(stop.QuadPart - start.QuadPart)/(double)frequency.QuadPart;
  printf("Benchmark : %f (sec)\n", delay);

  for (i=2; i<MAXN; i++) {
    if(Primes[i]){
      sum += Primes[i];
      count++;
    }
  }
  printf("Sum : %d\n", sum);
  printf("Count : %d\n", count);

  getchar();
  return 0;
}
```

Notez la déclaration et l'[initialisation]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#assignment-vs-initialization) des variables count et sum à la ligne 10. Enfin la partie qui calcule le nombre et la somme des nombres premiers se fait dans les lignes 31-38 et n'appelle pas de commentaires particuliers.

Avec MAXN=100 000, en mode debug, voilà l'affichage obtenu :

```text
Benchmark : 0.115852 (sec)
Sum : 454396537
Count : 9592
```

Allons un peu plus loin et essayons MAXN=1 000 000. Là on obtient :

```text
Benchmark : 1.290822 (sec)
Sum : -1104303641
Count : 78498
```

Oups ! En fait on a un problème relativement simple à résoudre. La somme est si importante qu'elle ne tient même plus dans un entier non signé (32 bits, de 0 à $$2^{32}-1$$). Il faut donc modifier le code comme suit :

```c
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>

#define MAXN 1000000

//-----------------------------------------------------------------------------
int main (int argc, char *argv[]) {

  unsigned int        i,j, count=0;
  unsigned long long  sum=0;
  static unsigned int Primes[MAXN];
  LARGE_INTEGER       start, stop, frequency;
  double              delay;

  QueryPerformanceCounter(&start);

  for (i=0; i<MAXN; i++)
    Primes[i]=i;

  for (i=2; i<MAXN; i++) {
    for(j=i+i; j<MAXN; j+=i) {
      Primes[j] = 0;
    }
  }

  QueryPerformanceCounter(&stop);
  QueryPerformanceFrequency(&frequency);
  delay = (double)(stop.QuadPart - start.QuadPart)/(double)frequency.QuadPart;
  printf("Benchmark : %f (sec)\n", delay);

  for (i=2; i<MAXN; i++) {
    if(Primes[i]){
      sum += Primes[i];
      count++;
    }
  }
  printf("Sum : %llu\n", sum);
  printf("Count : %d\n", count);

  getchar();
  return 0;
}
```

Dans le code source, il faut juste remarquer le type de la variable sum à la ligne 11 (unsigned long long) ainsi que le format utilisé lors du printf de la ligne 39 (%llu).

Finalement voilà ce que l'on obtient à l'affichage :

```text
Benchmark : 1.303847 (sec)
Sum : 37550402023
Count : 78498
```

Si on prend comme objectif de retrouver le plus rapidement les nombres premiers inférieurs à 5 000 000, en mode debug on obtient :

```text
Benchmark : 7.569897 (sec)
Sum : 838596693108
Count : 348513
```

En mode release (MSVC 2010) on obtient :

```text
Benchmark : 0.496898 (sec)
Sum : 838596693108
Count : 348513
```




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Point rapide à ce stade

1. On a un "challenge" : retrouver le plus rapidement possible les entiers premiers inférieurs à 5 000 000.
2. On a un premier algorithme de base qui est fonctionnel et juste.
3. On a les moyens de vérifier nos résultats (la somme et le nombre de nombres premiers).
4. On sait chronométrer correctement notre code et on évite de mesurer ce qui ne doit pas l'être (les sorties écran).
5. Cerise sur le gâteau, tout en restant dans l'environnement CVI on sait faire des tests avec 3 compilateurs différents (CVI, clang et MSVC Express 2010) en mode release.

Bref, on a un cadre de développement et ce n'est déjà pas si mal. Y a plus qu'à se concentrer sur l'optimisation du code à proprement parler et là, on va procéder étape par étape.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Optimiser l'algorithme en limitant le nombre de traitements 1/3

Quand on regarde le résultat pour 5 000 000 on voit qu'il n'y a que 348 513 premiers. Ce qui serait vraiment cool, ce serait de ne jouer qu'avec ces nombres. Par exemple, si au lieu de parcourir les 5 000 000 de cellules du tableau, on pouvait n'en parcourir que 350 000 on irait 14 (5000/350) fois plus vite instantanément. Malheureusement ce n'est pas possible dans ce type de problème. Ici on est vraiment obligé de parcourir les cellules, de faire un test et de déterminer si le nombre est premier ou non. En revanche, dans d'autres problèmes d'optimisation, essayer de ne travailler que sur les éléments attendus en sortie est souvent une bonne réflexion à avoir car on peut être facilement bien récompensé.

OK... Si on est obligé de parcourir les cellules, on peut peut-être limiter la quantité de calculs à effectuer. Ici, il y a deux réflexions à faire. La première c'est que tous les nombres pairs (à l'exception de 2) ne sont pas premiers. Comme sur les 5 000 000 ils représentent la moitié des nombres à inspecter, essayer de modifier notre programme afin de ne plus perdre de temps sur les nombres pairs est sans doute une très très bonne idée.

Voilà donc le code que je vous propose :

```c
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>

#define MAXN 5000000

//-----------------------------------------------------------------------------
int main (int argc, char *argv[]) {

  unsigned int        count=0;
  unsigned long long  i, j,sum=0;
  static unsigned int Primes[MAXN];
  LARGE_INTEGER       start, stop, frequency;
  double              delay;

  QueryPerformanceCounter(&start);

  for (i=0; i<MAXN; i++)
    Primes[i]=i;

  for (i=3; i<MAXN; i+=2) {
    for(j=i+i; j<MAXN; j+=i) {
      Primes[j] = 0;
    }
  }

  QueryPerformanceCounter(&stop);
  QueryPerformanceFrequency(&frequency);
  delay = (double)(stop.QuadPart - start.QuadPart)/(double)frequency.QuadPart;
  printf("Benchmark : %f (sec)\n", delay);

  sum=2;
  count=1;
  for (i=3; i<MAXN; i+=2) {
    if(Primes[i]){
      sum += Primes[i];
      count++;
    }
  }
  printf("Sum : %llu\n", sum);
  printf("Count : %d\n", count);

  getchar();
  return 0;
}
```

À la ligne 21, notez que la boucle for commence dorénavant à 3 et que l'incrémentation se fait par pas de 2 (i+=2). Cette boucle "évite" donc tous les nombres pairs.

Pour le reste, à la ligne 32, avant de commencer à faire la somme des entiers premiers, on met la somme à 2 (sum=2) et on indique qu'on a déjà compté un nombre premier (ligne 33, count=1). Pour le reste, dans la boucle qui fait la somme et le compte des nombres premiers, là aussi on commence à 3 et on incrémente par 2 afin d'éviter tous les multiples de 2.

Finalement dans CVI en mode debug voilà ce que l'on obtient :

```text
Benchmark : 3.977920 (sec)
Sum : 838596693108
Count : 348513
```

Cette valeur est à comparer avec la valeur précédente : 7.56 sec. Pas mal pour une ou deux modifications.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Optimiser l'algorithme en limitant le nombre de traitements 2/3

Il existe une seconde possibilité pour diminuer le nombre d'opérations. En effet, il est possible d'arrêter les tests lorsque le carré de l'entier étudié est supérieur à MAXN. On peut facilement prendre en compte cette remarque avec le code suivant :

```c
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>

#define MAXN 5000000

//-----------------------------------------------------------------------------
int main (int argc, char *argv[]) {

  unsigned int        count=0;
  unsigned long long  i, j,sum=0;
  static unsigned int Primes[MAXN];
  LARGE_INTEGER       start, stop, frequency;
  double              delay;

  QueryPerformanceCounter(&start);

  for (i=0; i<MAXN; i++)
    Primes[i]=i;

  for (i=3; i<MAXN; i+=2) {
    for(j=i*i; j<MAXN; j+=i) {
      Primes[j] = 0;
    }
  }

  QueryPerformanceCounter(&stop);
  QueryPerformanceFrequency(&frequency);
  delay = (double)(stop.QuadPart - start.QuadPart)/(double)frequency.QuadPart;
  printf("Benchmark : %f (sec)\n", delay);

  sum=2;
  count=1;
  for (i=3; i<MAXN; i+=2) {
    if(Primes[i]){
      sum += Primes[i];
      count++;
    }
  }
  printf("Sum : %llu\n", sum);
  printf("Count : %d\n", count);

  getchar();
  return 0;
}
```

Du point de vue des explications il suffit de remarquer qu'à la ligne 22, on teste dorénavant j=i*i par rapport à MAXN. Avec cette simple modification, sous CVI en mode debug voilà ce que l'on obtient :

```text
Benchmark : 2.128411 (sec)
Sum : 838596693108
Count : 348513
```

On peut sans doute aller un peu plus loin. En effet, si on teste i*i par rapport à MAXN, il est idiot dans la boucle du dessus de laisser aller i de 3 à MAXN. Il est peut-être malin de le limiter à $$\sqrt{MAXN}$$.


<!-- ###################################################################### -->
### Pourquoi on peut se limiter à $$\sqrt{MAXN}$$ ?
{: .no_toc }


Le **théorème fondamental de l'arithmétique** indique que tout nombre entier naturel $$ n > 1 $$ peut s'écrire de manière unique comme le produit de nombres premiers :


$$
n = p_1^{a_1} \times p_2^{a_2} \times p_3^{a_3} \times \dots \times p_r^{a_r}
$$

où les $$ p_i $$ sont des nombres premiers distincts élevés aux puissances $$ a_i $$.

Supposons que $$ n $$ soit composé (en français dans le texte, cela veut dire qu'il est le produit de...) et que tous les nombres premiers $$ p_i $$ qui le divisent satisfont à la condition :

$$
(C_1) \quad \sqrt{n} < p_i \leq n
$$

Tu notes au passage que cette condition est un peu "bizarre". On veut confirmer qu'on ne va pas chercher des nombres premiers au-delà de $$\sqrt{n}$$ mais on fait l'hypothèse que les nombres premiers qui composent $$n$$ sont plus grands que $$\sqrt{n}$$.

T’inquiète paupiette. En fait c'est une ruse. On va justement montrer que l'hypothèse précédente est fausse et donc que sa contraposée est vraie.

Du coup, imagine qu'on a un nombre premier $$ p $$ qui divise $$ n $$ et qui satisfait à la condition $$ C_1 $$ précédente. Alors on peut écrire :

$$
n = p \times b
$$

Avec un certain entier $$ b > 1 $$. Mais alors, $$ b $$ divise aussi $$ n $$ et on a :

$$
b = \frac{n}{p}
$$

Comme $$p$$ respecte $$ C_1 $$, on a $$\sqrt{n} < p \leq n$$

$$
b = \frac{n}{p} < \frac{n}{\sqrt{n}}
$$

Au final :

$$
b < \sqrt{n} = \frac{n}{\sqrt{n}}
$$

Dans ces conditions, cela veut dire que $$ n $$ (qui est composé) possède un diviseur $$b > 1$$ inférieur à $$ \sqrt{n} $$, donc au moins un facteur premier inférieur à $$ \sqrt{n} $$, ce qui est une contradiction avec l'hypothèse de départ $$ C_1 $$.

Donc, un nombre naturel $$ n $$ qui n'est divisible par aucun nombre premier $$ p \leq \sqrt{n} $$ est automatiquement lui-même premier.

Du coup, dans le crible d'Ératosthène, aussitôt que l'on arrive à l'étape où le plus petit nombre qui n'a pas été rayé est supérieur à $$ \sqrt{n} $$, on peut s'arrêter et on est assuré que tous les nombres non encore rayés sont des nombres premiers.



Allez, on essaie avec le code suivant :

```c
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>

#define MAXN      5000000
#define SQRT_MAXN 2236

//-----------------------------------------------------------------------------
int main (int argc, char *argv[]) {

  unsigned int        count=0;
  unsigned long long  i, j,sum=0;
  static unsigned int Primes[MAXN];
  LARGE_INTEGER       start, stop, frequency;
  double              delay;

  QueryPerformanceCounter(&start);

  for (i=0; i<MAXN; i++)
    Primes[i]=i;

  for (i=3; i<SQRT_MAXN; i+=2) {
    for(j=i*i; j<MAXN; j+=i) {
      Primes[j] = 0;
    }
  }

  QueryPerformanceCounter(&stop);
  QueryPerformanceFrequency(&frequency);
  delay = (double)(stop.QuadPart - start.QuadPart)/(double)frequency.QuadPart;
  printf("Benchmark : %f (sec)\n", delay);

  sum=2;
  count=1;
  for (i=3; i<MAXN; i+=2) {
    if(Primes[i]){
      sum += Primes[i];
      count++;
    }
  }
  printf("Sum : %llu\n", sum);
  printf("Count : %d\n", count);

  getchar();
  return 0;
}
```

On remarque qu'à la ligne 6 on définit la valeur de SQRT_MAXN et que ceci fait, on a juste modifié la ligne 22 dans laquelle i varie de 3 à SQRT_MAXN. Avec cette modification voilà les résultats du bench sous CVI en mode debug :

```text
Benchmark : 1.951486 (sec)
Sum : 838596693108
Count : 348513
```



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img00_01.webp"
    alt="Trois étudiants des années 80 se tapent dans la main devant un tableau noir où l'on lit « Sauter les pairs ! » et « Racine de N ! »"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Sauter les nombres pairs et s'arrêter à la racine de MAXN : de 7.57 sec à 1.95 sec en mode debug.</figcaption>
</figure>

<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

On a divisé le temps par presque 4 sans toucher à la façon dont les données sont rangées en mémoire. Dans l'[épisode 01]({%link docs/06_programmation/c/000_crible_eratosthene/crible_eratosthene_01.md%}), on s'y attaque : un tableau de bits au lieu d'entiers 32 bits, des macros à la place des fonctions, une boucle while décroissante, et on finit sous les 10 ms en mode release.




----

| Épisode précédent | Épisode suivant |
|:---|---:|
|  | [Épisode 01 : Bits, macros et boucles →]({%link docs/06_programmation/c/000_crible_eratosthene/crible_eratosthene_01.md%}) |
