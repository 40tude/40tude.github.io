---
published: true
author: 40tude
lang: fr
layout: default
title: "Intérêts composés : montant, taux ou durée, quel levier ? - 02"
description: "Élasticités du gain : +1 % sur le montant, le rendement ou la durée donne combien de % de gain ? Rendement et durée font presque jeu égal."
image: docs/03_maths/022_interets_composes/assets/img09_5.webp
twitter:
  card: summary_large_image
parent: "Maths"
# nav_order: 36
math: mathjax
date:               2026-11-10 11:02:00
# last_modified_date is updated by .git/hooks/pre-commit
last_modified_date: 2026-12-13 18:02:33
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Épisode 02
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **5 épisodes**. Le lendemain de ses 18 ans, Marty passe la matinée chez Mamie avec son PC : intérêts composés, dérivées partielles, élasticités, frais, PEA Jeune et retraite, tout est vérifié en Python.
>
> * [Épisode 00]({%link docs/03_maths/022_interets_composes/interets_composes.md%}) : la formule du gain $$G = M [(1+r)^n - 1]$$, le PEA Jeune et les premiers tests en Python en doublant chaque paramètre.
> * [Épisode 01]({%link docs/03_maths/022_interets_composes/interets_composes_01.md%}) : les dérivées partielles du gain par rapport au montant, au rendement et à la durée, et ce que dit chaque tangente.
> * [Épisode 02]({%link docs/03_maths/022_interets_composes/interets_composes_02.md%}) **(vous êtes ici)** : les élasticités, pour comparer les trois leviers en relatif : rendement et durée font presque jeu égal.
> * [Épisode 03]({%link docs/03_maths/022_interets_composes/interets_composes_03.md%}) : les frais composés, le contrat de la mère de Jennifer, puis le PEA Jeune de Marty, les ETF et le CAGR.
> * [Épisode 04]({%link docs/03_maths/022_interets_composes/interets_composes_04.md%}) : l'inflation, les euros constants, un DCA de 1 % du salaire, les retraits à la retraite, puis la conclusion de la série.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Les dérivées partielles n'ont pas les mêmes unités. On compare plutôt les élasticités $$E_x = \frac{\partial G}{\partial x} \cdot \frac{x}{G}$$.
* L'élasticité du montant vaut 1. Avec 1 000 € à 5 % sur 35 ans, celles du rendement et de la durée valent environ 2.
* Leur rapport $$\frac{E_n}{E_r} \approx 1 + \frac{r}{2}$$ ne dépend que du rendement : en relatif, c'est match nul.
* Avant de négliger un terme, se demander "petit par rapport à quoi ?".
* La durée, on la choisit alors que le rendement, on le subit : il faut commencer tôt.



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img09_5.webp"
    alt="Élasticités du rendement et de la durée en fonction de la durée du placement, à 5%"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Rendement et durée font presque jeu égal, quelle que soit la durée</figcaption>
</figure>








<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}



Dans l'[épisode précédent]({%link docs/03_maths/022_interets_composes/interets_composes_01.md%}), Marty a calculé les dérivées partielles du gain par rapport au montant, au rendement et à la durée. Mamie a soulevé un problème : ces dérivées n'ont pas les mêmes unités, on ne compare donc pas des pommes avec des pommes. Il faut raisonner en relatif.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Effet relatif, élasticité

Ok Mamie, je vais le redire avec mes mots afin de m'assurer qu'on est bien synchros. Ce que tu dis, c'est que ces dérivées ont des unités différentes (€, %, années), donc on ne peut pas les comparer telles quelles (mon prof de Physique serait aux anges de t'entendre dire ça). Pour savoir quel levier est le plus puissant, il faut raisonner en effet relatif : "+1 % sur le paramètre donne combien de % de gain ?". Et ça, sauf erreur de ma part, ça s'appelle l'**élasticité** mais bon on s'en fout un peu.

Pour faire court, je cherche un truc qui répond à la question : si $$r$$ augmente de 1 % de sa valeur, de combien de % augmente $$G$$ ?

* La partie de la phrase "si $$r$$ augmente de 1 % de sa valeur" peut se traduire avec $$\frac{\Delta r}{r}$$.
* L'autre partie "de combien de % augmente $$G$$" peut se traduire avec $$\frac{\Delta G}{G}$$.

Du coup on peut s'amuser à faire le ratio des deux. Cela nous permettra de quantifier de combien varie $$G$$ quand $$r$$ varie de $$x\%$$ par exemple. Finalement, j'écris :


$$
\begin{align*}
E &= \frac{\text{Variation relative de } G \text{ en } \%}{\text{Variation relative de } r \text{ en } \%} \\
E &= \frac{\frac{\Delta G}{G}}{\frac{\Delta r}{r}} \\
E &= \frac{\Delta G}{G}\frac{r}{\Delta r} \\
E &= \frac{\Delta G}{\Delta r}\frac{r}{G} \\
\end{align*}
$$

Comme on va s’intéresser à de toutes petites variations, je préfère écrire

$$
E_r = \frac{\partial G}{\partial r} \cdot \frac{r}{G}
$$

Comme on va s'intéresser à chacun des paramètres et pas uniquement au taux, j'écris

$$
E_x = \frac{\partial G}{\partial x} \cdot \frac{x}{G}
$$


<!-- ###################################################################### -->
### Élasticité du montant
{: .no_toc }

On avait

$$ G = M \left[ (1+r)^n - 1 \right]$$

$$\frac{\partial G}{\partial M} = (1+r)^n - 1$$


Du coup, on va écrire

$$
\begin{align*}
E_M &= \frac{\partial G}{\partial M} \cdot \frac{M}{G} \\
E_M &= \left[(1+r)^n - 1\right] \cdot \frac{M}{M \left[ (1+r)^n - 1 \right]} \\
E_M &=  \frac{M \left[ (1+r)^n - 1 \right]}{M \left[ (1+r)^n - 1 \right]} \\
E_M &= 1
\end{align*}
$$



Ça, ça veut dire que le gain varie dans les mêmes proportions que le montant initial. On retrouve ce que l'on avait testé : quand je double le montant initial, le gain final est doublé.

C'est utile à savoir mais c'est pas très excitant, allez, on passe au suivant.


<!-- ###################################################################### -->
### Élasticité du taux
{: .no_toc }

On avait

$$ G = M \left[ (1+r)^n - 1 \right]$$

$$ \frac{\partial G}{\partial r} = M \, n \, (1+r)^{n-1}$$

Du coup, on va écrire

$$
\begin{align*}
E_r &= \frac{\partial G}{\partial r} \cdot \frac{r}{G} \\
E_r & = M \, n \, (1+r)^{n-1} \cdot \frac{r}{G} \\
E_r & = M \, n \, (1+r)^{n-1} \cdot \frac{r}{M \left[ (1+r)^n - 1 \right]} \\
E_r & = \frac{M \,n \, r \, (1+r)^{n-1}}{M \left[ (1+r)^n - 1 \right]} \\
E_r & = \frac{n \, r \, (1+r)^{n-1}}{(1+r)^n - 1 } \\
\end{align*}
$$




**Application numérique**

On se place en $$M = 1\,000\ \text{€}$$, $$r = 5\%$$ et $$n = 35$$ ans

$$
\begin{align*}
E_r & = \frac{n \, r \, (1+r)^{n-1}}{(1+r)^n - 1 } \\
E_r & = \frac{35 \cdot 0.05 \cdot 1.05^{34}}{1.05^{35} - 1 } \\
E_r & \approx \frac{9.1933}{4.5160} \\
E_r & \approx 2.0357 \\
\end{align*}
$$

On peut aussi faire une vérification "à la main" et augmenter le rendement de $$5\%$$ à $$5.05\%$$. En utilisant notre super formule du départ :

$$
G = M [(1 + r)^n - 1]
$$

Je trouve $$G_{05} = 1000 (1.05^{35} - 1) = 4516$$ et $$G_{0505} = 1000 (1.0505^{35} - 1) = 4608$$ ce qui veut dire que le gain a augmenté de $$2.05\%$$.


<!-- ###################################################################### -->
### Élasticité de la durée
{: .no_toc }

On avait

$$ G = M \left[ (1+r)^n - 1 \right]$$

$$\frac{\partial G}{\partial n} = M \, (1+r)^n \ln(1+r)$$


Du coup, on va écrire

$$
\begin{align*}
E_n &= \frac{\partial G}{\partial n} \cdot \frac{n}{G} \\
E_n &= M \, (1+r)^n \ln(1+r) \cdot \frac{n}{G} \\
E_n &= M \, (1+r)^n \ln(1+r) \cdot \frac{n}{M \left[ (1+r)^n - 1 \right]} \\
E_n &=  \frac{M \, (1+r)^n \ln(1+r) \cdot n}{M \left[ (1+r)^n - 1 \right]} \\
E_n &= \frac{n \, (1+r)^n \ln(1+r)}{(1+r)^n - 1}
\end{align*}
$$



**Application numérique**

On se place en $$M = 1\,000\ \text{€}$$, $$r = 5\%$$ et $$n = 35$$ ans


$$
\begin{align*}
E_n &= \frac{n \, (1+r)^n \ln(1+r)}{(1+r)^n - 1}\\
E_n &= \frac{35 \cdot (1.05)^{35} \ln(1.05)}{(1.05)^{35} - 1}\\
E_n & \approx \frac{9.4194}{4.5160}\\
E_n & \approx 2.0857 \\
\end{align*}
$$

Ici aussi, je peux faire une vérification "à la mano". Je fais passer la durée de 35 à 35.35 ans ($$+1\%$$) dans notre formule du départ :

$$
G = M [(1 + r)^n - 1]
$$

Je trouve $$G_{35} = 1000 (1.05^{35} - 1) = 4516$$ et $$G_{3535} = 1000 (1.05^{35.35} - 1) = 4611$$ ce qui veut dire que dans ce cas-là, le gain a augmenté de $$2.10\%$$.



Ok Marty, tes vérifications "à la mano" tiennent la route. Mais tout ça, c'est pour 35 ans. Qu'est-ce qui se passe si je place mes sous 10 ans ? Ou 50 ans ?

Là pour le coup, plutôt que de refaire les calculs pour chaque durée, je retourne dans mon notebook. Dans une section "Effet relatif, élasticité" j'écris un script qui calcule $$E_r$$ et $$E_n$$ pour des durées allant de 0 à 50 ans et qui trace les deux courbes. Pour l'instant je garde $$r = 5\%$$.

J'arrive à ça :

```python
import math
import matplotlib.pyplot as plt

r = 0.05   # rendement annuel
N = 50     # durée max (années)
n0 = 35    # durée de référence

def E_r(n):
    return n * r * (1 + r) ** (n - 1) / ((1 + r) ** n - 1)

def E_n(n):
    return n * (1 + r) ** n * math.log(1 + r) / ((1 + r) ** n - 1)

print(f"{'n':>4} | {'E_r':>6} | {'E_n':>6} | {'E_n / E_r':>9}")
print("-" * 35)
for n in [1] + list(range(5, N + 1, 5)):
    print(f"{n:>4} | {E_r(n):>6.3f} | {E_n(n):>6.3f} | {E_n(n) / E_r(n):>9.4f}")

ns = [i / 10 for i in range(1, 10 * N + 1)]  # 0.1 à 50 ans (n = 0 interdit : division par 0)
er = [E_r(n) for n in ns]
en = [E_n(n) for n in ns]

fig, ax = plt.subplots(figsize=(9, 5))
ax.plot(ns, er, label="Élasticité du rendement $E_r$")
ax.plot(ns, en, linestyle="--", label="Élasticité de la durée $E_n$")
ax.axhline(1, color="gray", linestyle=":", label="Élasticité du montant $E_M = 1$")

# Point de référence : 35 ans
ax.plot([n0, n0], [E_r(n0), E_n(n0)], marker="o", linestyle="none", color="black")
ax.annotate(f"À {n0} ans : $E_r$ = {E_r(n0):.2f}, $E_n$ = {E_n(n0):.2f}\n"
            f"+1 % sur r ou sur n donne environ +{E_r(n0):.0f} % de gain",
            (n0, E_r(n0)), xytext=(n0 - 12, 0.35),
            arrowprops=dict(arrowstyle="->"))

ax.set_xlim(0, N)
ax.set_ylim(0, None)
ax.set_xlabel("Durée du placement n (années)")
ax.set_ylabel("Élasticité (% de gain pour +1 %)")
ax.set_title(f"Élasticités du gain selon la durée (rendement {r:.0%})")
ax.grid(True, alpha=0.3)
ax.legend(loc="upper left")
fig.tight_layout()
plt.show()
```

Les fonctions `E_r()` et `E_n()` sont juste les deux formules qu'on vient d'établir. Le seul piège c'est $$n = 0$$ : le dénominateur $$(1+r)^n - 1$$ vaut 0, donc je démarre à 0.1 an. À l'exécution, je vois :

```text
   n |    E_r |    E_n | E_n / E_r
-----------------------------------
   1 |  1.000 |  1.025 |    1.0246
   5 |  1.100 |  1.127 |    1.0246
  10 |  1.233 |  1.264 |    1.0246
  15 |  1.376 |  1.410 |    1.0246
  20 |  1.528 |  1.566 |    1.0246
  25 |  1.689 |  1.731 |    1.0246
  30 |  1.859 |  1.904 |    1.0246
  35 |  2.036 |  2.086 |    1.0246
  40 |  2.220 |  2.275 |    1.0246
  45 |  2.411 |  2.471 |    1.0246
  50 |  2.608 |  2.673 |    1.0246
```

Et le graphe ressemble à ça :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img09_5.webp"
    alt="Élasticités du rendement et de la durée en fonction de la durée du placement, à 5%"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Rendement et durée font presque jeu égal, quelle que soit la durée</figcaption>
</figure>

Ok Marty, et tu commentes ça comment ?

Je remarque que :
1. Les deux courbes sont quasiment l'une sur l'autre, et ce, quelle que soit la durée. Le faible écart qu'on a trouvé à 35 ans n'était donc pas particulier.
1. Dans le tableau, la dernière colonne affiche toujours 1.0246. On dirait que le rapport $$\frac{E_n}{E_r}$$ ne dépend pas de la durée. Bizarre… Je garde ça dans un coin de la tête.
1. Les deux élasticités augmentent avec la durée, presque en ligne droite. Elles valent à peu près 1 au début, 2 à 35 ans et plus de 2.6 à 50 ans. Autrement dit, plus le placement est long, plus le gain devient sensible au rendement et à la durée. Et passé la première année, elles sont toutes les deux au-dessus de l'élasticité du montant, qui reste bloquée à 1.




Donc selon tes calculs, Marty, faire varier la durée de placement ou la valeur du rendement ça revient quasiment au même. Tu peux me le prouver ou au moins me l'expliquer ?

<!-- ******************************************* -->
<!-- ******************************************* -->
<!-- ******************************************* -->
<!-- ******************************************* -->
<!-- ******************************************* -->
<!-- ******************************************* -->
<!-- ******************************************* -->


Là, je sais pas trop quoi te dire Mamie. C'est vrai qu'avec nos valeurs, on a trouvé $$E_r=2.04$$ et $$E_n=2.09$$ mais bon… Les comparer… Ah si je me rappelle ce que nous a dit notre prof de Physique l'autre jour. Il nous a parlé de la [loi de Weber-Fechner](https://fr.wikipedia.org/wiki/Loi_de_Weber-Fechner){:target="_blank"} et du fait qu'on est plus sensible aux rapports qu'aux différences. Par exemple entre 1 et 2 on voit la différence alors qu'entre 20 et 21 on ne la voit plus.

Bref, pour comparer des valeurs on fait leur rapport. Bon, hé ben évaluons le rapport $$\frac{E_n}{E_r}$$.

Je commence en collant les expressions qu'on a précédemment déterminées :

$$
\begin{align*}
\frac{E_n}{E_r} &= \frac{\frac{n \, (1+r)^n \ln(1+r)}{(1+r)^n - 1}}{\frac{n \, r \, (1+r)^{n-1}}{(1+r)^n - 1 }}\\
\frac{E_n}{E_r} &= \frac{n \, (1+r)^n \ln(1+r)}{n \, r \, (1+r)^{n-1}}\\
\frac{E_n}{E_r} &= \frac{(1+r) \ln(1+r)}{r}\\
\frac{E_n}{E_r} &= \frac{(1+r)}{r} \cdot \ln(1+r)\\
\end{align*}
$$

Si je me place à $$r=5\%$$ et que je fais le calcul, je trouve $$\frac{E_n}{E_r} \approx 1.0246$$ alors qu'en prenant les valeurs respectives précédentes, je trouve $$\frac{2.0857}{2.0357} \approx 1.0246$$. Au moins c'est cohérent.

Mais bon, faut pas se voiler la face, là, le rapport il vend pas du rêve. Le truc à remarquer quand même c'est qu'il ne dépend que du rendement $$r$$, pas du montant $$M$$ ni de la durée $$n$$. Voilà pourquoi la dernière colonne de mon tableau était constante !

Sinon, cette année on utilise pas mal les développements limités et je sais que pour $$x$$ petit on peut écrire $$\ln(1+x) = x - \frac{x^2}{2} + \frac{x^3}{3} - \dots$$.

Du coup, en première approximation, quand je garde que le terme de degré 1 dans le développement limité car $$\frac{x^2}{2}$$ c'est tout petit ($$=0.00125$$), on peut dire que :

$$
\begin{align*}
\frac{E_n}{E_r} &= \frac{(1+r)}{r} \cdot r \\
\frac{E_n}{E_r} &= 1+r \\
\end{align*}
$$

Là, pour le coup, c'est assez violent, mais bon, "de tête", je peux évaluer $$\frac{E_n}{E_r} \approx 1.05$$. Oui, on est "loin" des $$1.025$$ mais bon, là aussi c'est homogène et en tout cas cela explique que les élasticités du rendement $$r$$ et de la durée $$n$$ sont du même ordre de grandeur.

"Loin"… Mon petit Marty, tu as jeté le terme en $$\frac{x^2}{2}$$ à la poubelle un peu vite. Tu as dit toi-même qu'il était tout petit. Mais tout petit par rapport à quoi ? Ramasse-le et refais le calcul pour voir.

Ok, ok… Je garde les deux premiers termes du développement limité : $$\ln(1+r) \approx r - \frac{r^2}{2}$$. Du coup :

$$
\begin{align*}
\frac{E_n}{E_r} &\approx \frac{(1+r)}{r} \cdot \left(r - \frac{r^2}{2}\right) \\
\frac{E_n}{E_r} &\approx (1+r)\left(1 - \frac{r}{2}\right) \\
\frac{E_n}{E_r} &\approx 1 + r - \frac{r}{2} - \frac{r^2}{2} \\
\frac{E_n}{E_r} &\approx 1 + \frac{r}{2} \\
\end{align*}
$$

J'ai encore jeté le $$\frac{r^2}{2}$$ de l'avant-dernière ligne mais bon, maintenant, je sais ce que je fais. Avec $$r = 5\%$$ je trouve $$1 + 0.025 = 1.025$$. Pile-poil ! En fait, le terme "tout petit" n'était pas petit par rapport à l'écart que je cherchais à expliquer. Il **était** l'écart.

Voilà. Retiens ça : avant de négliger un terme, demande-toi toujours "petit par rapport à quoi ?".

Jouer sur le taux $$r$$ est donc aussi efficace que de jouer sur la durée $$n$$.

Très bonne analyse Marty. Moi, de mon côté je note qu'en relatif, c'est match nul. Mais **le temps, tu peux le choisir alors que le rendement tu le subis**. IOW (c'est une expression de jeunes ça, non ?) il faut commencer à épargner tôt, très tôt.

Enfin… Le rendement tu le subis, c'est pas tout à fait vrai. Tu en subis une partie seulement. Il y a un morceau du rendement sur lequel tu as la main et on va en parler tout de suite.

Heu… Mamie, je vois l'heure qui tourne et j'ai toujours rien compris à ton histoire d'actions et de PEA…

J'y viens, j'y viens mon lapin. Mais avant ça j'ai besoin que tu écrives un petit script Python dans lequel je veux pouvoir simuler des frais **annuels** (attention, le mot est important) qui viendraient en soustraction du rendement. Idéalement, mais ça je sais que tu sais faire, je voudrais que tu affiches la courbe de gain sans frais et la courbe de gain avec frais. Fais simple, prends 0.5 % de frais par an par exemple.


<!-- ###################################################################### -->
### Ce qu'il faut retenir
{: .no_toc }

1. Les dérivées partielles ont des unités différentes. Les comparer c'est comparer des $$kg$$ avec des $$ms^{-1}$$. On compare leurs élasticités $$E_x = \frac{\partial G}{\partial x} \cdot \frac{x}{G}$$ qui répondent à la question : si $$x$$ augmente de 1 %, de combien de % augmente le gain ?

1. L'élasticité du montant vaut 1 : +1 % de mise donne +1 % de gain. Avec 1 000 € placés à 5 % sur 35 ans, les élasticités du rendement et de la durée valent environ 2 ($$E_r \approx 2.04$$ et $$E_n \approx 2.09$$) : +1 % sur l'un ou l'autre donne environ +2 % de gain.

1. Le rapport $$\frac{E_n}{E_r} = \frac{(1+r)\ln(1+r)}{r} \approx 1 + \frac{r}{2}$$ ne dépend que du rendement. En relatif, rendement et durée font match nul. Mais la durée on la choisit alors que le rendement, on le subit : il faut commencer à épargner tôt, très tôt.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

Les 0.5 % de frais demandés par Mamie ont l'air de rien. L'[épisode 03]({%link docs/03_maths/022_interets_composes/interets_composes_03.md%}) montre ce qu'ils coûtent vraiment sur 35 et 50 ans, avant de passer enfin au PEA Jeune, aux ETF et au CAGR.




----

| Épisode précédent | Épisode suivant |
|:---|---:|
| [← Épisode 01 : Les dérivées partielles]({%link docs/03_maths/022_interets_composes/interets_composes_01.md%}) | [Épisode 03 : Frais composés et PEA →]({%link docs/03_maths/022_interets_composes/interets_composes_03.md%}) |
