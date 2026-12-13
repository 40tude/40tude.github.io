---
published: true
author: 40tude
lang: fr
layout: default
title: "Intérêts composés : montant, taux ou durée, quel levier ? - 01"
description: "Dérivées partielles du gain par rapport au montant, au rendement et à la durée : ce que dit chaque pente, tableaux et graphes Python à l'appui."
image: docs/03_maths/022_interets_composes/assets/img08.webp
twitter:
  card: summary_large_image
parent: "Maths"
# nav_order: 36
math: mathjax
date:               2026-11-10 11:01:00
# last_modified_date is updated by .git/hooks/pre-commit
last_modified_date: 2026-12-13 18:02:33
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Épisode 01
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **5 épisodes**. Le lendemain de ses 18 ans, Marty passe la matinée chez Mamie avec son PC : intérêts composés, dérivées partielles, élasticités, frais, PEA Jeune et retraite, tout est vérifié en Python.
>
> * [Épisode 00]({%link docs/03_maths/022_interets_composes/interets_composes.md%}) : la formule du gain $$G = M [(1+r)^n - 1]$$, le PEA Jeune et les premiers tests en Python en doublant chaque paramètre.
> * [Épisode 01]({%link docs/03_maths/022_interets_composes/interets_composes_01.md%}) **(vous êtes ici)** : les dérivées partielles du gain par rapport au montant, au rendement et à la durée, et ce que dit chaque tangente.
> * [Épisode 02]({%link docs/03_maths/022_interets_composes/interets_composes_02.md%}) : les élasticités, pour comparer les trois leviers en relatif : rendement et durée font presque jeu égal.
> * [Épisode 03]({%link docs/03_maths/022_interets_composes/interets_composes_03.md%}) : les frais composés, le contrat de la mère de Jennifer, puis le PEA Jeune de Marty, les ETF et le CAGR.
> * [Épisode 04]({%link docs/03_maths/022_interets_composes/interets_composes_04.md%}) : l'inflation, les euros constants, un DCA de 1 % du salaire, les retraits à la retraite, puis la conclusion de la série.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Une dérivée partielle, c'est la pente quand on bloque tous les paramètres sauf un (le snowboard sur la colline).
* Par rapport au montant, la pente est constante : $$\frac{\partial G}{\partial M} = (1+r)^n - 1$$. Le gain est linéaire.
* Par rapport au rendement, $$\frac{\partial G}{\partial r} = M \, n \, (1+r)^{n-1}$$ : un point de rendement vaut 491 € à 1 % et 8 942 € à 10 %.
* Par rapport à la durée, $$\frac{\partial G}{\partial n} = (M + G) \ln(1+r)$$ : une année de plus rapporte environ $$r$$ % de ce qui est déjà accumulé.
* La dérivée est un outil local : elle sous-estime une courbe qui accélère et se trompe pour les grands écarts.



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img08.webp"
    alt="Gain de 1 000 € placés sur 35 ans selon le rendement, avec la tangente en r = 5%"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Près de 5 % la tangente colle à la courbe, plus loin elle la sous-estime</figcaption>
</figure>








<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}



Dans l'[épisode précédent]({%link docs/03_maths/022_interets_composes/interets_composes.md%}), Marty a retrouvé la formule du gain $$G = M [(1+r)^n - 1]$$ et l'a testée en Python. En doublant chaque paramètre, il a vu que le montant agit de façon linéaire alors que le rendement et la durée font exploser le gain. Reste à le quantifier : place aux dérivées partielles.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Dérivation partielle

Je reprends la formule de départ.

$$
G = M \left[ (1+r)^n - 1 \right]
$$


<!-- ###################################################################### -->
### Qu'est-ce qui se passe si le montant varie ?
{: .no_toc }

Je réécris l'équation sous la forme

$$
y = x \left[ (1+r)^n - 1 \right]
$$

Il faut bien voir que $$x$$ est la variable indépendante et que $$r$$ et $$n$$ doivent être considérés comme des constantes. À l’extrême, on pourrait écrire l'équation précédente sous la forme :

$$
\begin{align*}
y &= x \left[ (1+r)^n - 1 \right] \\
y &= x K \\
y &= K x
\end{align*}
$$

Si je dérive, j'obtiens

$$
\begin{align*}
y^\prime &= K \\
y^\prime &= \left[ (1+r)^n - 1 \right] \\
y^\prime &= (1+r)^n - 1 \\
G^\prime &= (1+r)^n - 1
\end{align*}
$$


Mais comme on veut se rappeler que ce qu'on a sous les yeux, c'est la variation du gain $$G$$ quand le montant $$M$$ varie, on n'écrit pas $$G^\prime$$ mais plutôt $$\frac{\partial G}{\partial M}$$. Un, c'est trop la classe et deux, ça veut juste dire, dérivée partielle de $$G$$ par rapport à $$M$$. Du coup, j'écris :


$$
\frac{\partial G}{\partial M} = (1+r)^n - 1
$$

Et tu comprends ça comment mon petit Marty ?

Ben… Je me dis que si $$r$$ et $$n$$ sont des constantes, 5 % et 35 ans par exemple, alors le membre de droite de l'égalité est constant lui aussi. Ici, avec les valeurs précédentes il vaut 4.5160. Y a pas de surprise. On avait $$ y = K x$$. La pente c'est $$K$$ (4.5160). Le gain varie linéairement avec le montant. Si on injecte 1000 € au début, on va gagner 4 516 € à la fin. Plus important, cela explique pourquoi quand on double le montant au départ (2000 € vs 1000 € par exemple) à la fin, on a "juste" doublé le gain.


<!-- ###################################################################### -->
### Qu'est-ce qui se passe si le rendement varie ?
{: .no_toc }

Je pars de l'équation

$$
G = M \left[ (1+r)^n - 1 \right]
$$

Je la réécris sous la forme

$$
y = M \left[ (1+x)^n - 1 \right]
$$

Ça ressemble à $$y = M [f(x) - 1]$$ dont la dérivée est de la forme $$y^\prime = M f^\prime(x)$$.

Ensuite la dérivée de $$(1+x)^n$$ c'est la dérivée de $$u^n$$ soit $$nu^{n-1}u^\prime$$ soit ici $$n (1+x)^{n-1} \, 1$$ car la dérivée de $$x$$ c'est $$1$$.

Du coup, j'écris

$$
\frac{\partial y}{\partial x} = M \, n \, (1+x)^{n-1}
$$

Soit avec les noms des variables du début

$$
\frac{\partial G}{\partial r} = M \, n \, (1+r)^{n-1}
$$

Et qu'est-ce que ça veut dire en français dans le texte ?

La dérivée partielle du gain par rapport au rendement est une fonction qui ressemble bigrement à $$y^\prime=K \,X^N$$. J'ai remplacé $$1+r$$ par $$X$$ et $$n-1$$ par $$N$$ pour bien faire ressortir le fait qu'on a une "simple" fonction puissance de $$X$$, qui grimpe vite, très vite.







Mouai… C'est bien joli tout ça mon petit Marty, mais tes $$X^N$$, ils me disent pas combien je gagne, moi. Tu peux me faire une application numérique ? Tu gardes les 1 000 € et les 35 ans, et tu fais varier le rendement de 1 % à 10 % par exemple.

Pas de souci Mamie. Je retourne dans mon notebook, je crée une section "Qu'est-ce qui se passe si le rendement varie ?" et après quelques tâtonnements, j'obtiens ce code :

```python
M = 1_000  # mise initiale (€)
n = 35     # nombre d'années

def gain(r):
    return M * ((1 + r) ** n - 1)

def derivee(r):
    return M * n * (1 + r) ** (n - 1)

def fmt(x):
    return f"{x:,.0f} €".replace(",", " ")

print(f"{'r':>5} | {'Gain G':>10} | {'dG/dr':>12} | {'Pente / point':>13} | {'G(r+1%) - G(r)':>14}")
print("-" * 68)
for pct in range(1, 11):
    r = pct / 100
    print(f"{r:>5.0%} | {fmt(gain(r)):>10} | {fmt(derivee(r)):>12} | "
          f"{fmt(derivee(r) / 100):>13} | {fmt(gain(r + 0.01) - gain(r)):>14}")
```

La fonction `gain()` c'est la formule du début et la fonction `derivee()` c'est la dérivée partielle qu'on vient de calculer. Ensuite, pour chaque rendement de 1 % à 10 %, j'affiche une ligne du tableau. À l'exécution, je vois :

```text
    r |     Gain G |        dG/dr | Pente / point | G(r+1%) - G(r)
--------------------------------------------------------------------
   1% |      417 € |     49 090 € |         491 € |          583 €
   2% |    1 000 € |     68 624 € |         686 € |          814 €
   3% |    1 814 € |     95 617 € |         956 € |        1 132 €
   4% |    2 946 € |    132 801 € |       1 328 € |        1 570 €
   5% |    4 516 € |    183 867 € |       1 839 € |        2 170 €
   6% |    6 686 € |    253 786 € |       2 538 € |        2 990 €
   7% |    9 677 € |    349 234 € |       3 492 € |        4 109 €
   8% |   13 785 € |    479 155 € |       4 792 € |        5 629 €
   9% |   19 414 € |    655 494 € |       6 555 € |        7 688 €
  10% |   27 102 € |    894 168 € |       8 942 € |       10 472 €
```

Attends, attends… Doit y avoir une erreur dans le code ? Ligne 5 %, ta dérivée, elle vaut 183 867 €. Avec 1 000 € de mise ? Tu vas me faire croire que je vais gagner 183 k€ ?

Non, non Mamie… Regarde l'en-tête de la colonne. C'est pas un montant c'est une dérivée, un taux d'accroissement. Elle dit de combien bouge $$G$$ quand $$r$$ bouge de 1. Sauf que $$r = 1$$ ça veut dire 100 %. Autrement dit 183 867 €, c'est ce qu'on gagnerait en plus si le rendement passait de 5 % à 105 %, et encore, seulement si la pente restait la même tout du long. Personne ne fait ça. Nous, ce qui nous intéresse, c'est de passer de 5 % à 6 %, donc un point de rendement, donc $$\Delta r = 0.01$$. Il faut diviser par 100 :

$$
\Delta G \approx \frac{\partial G}{\partial r} \times \Delta r = 183\,867 \times 0.01 \approx 1\,839 \text{ €}
$$

C'est comme le compteur de la voiture. Si tu roules à 90 km/h pendant une minute, tu ne fais pas 90 km. Tu fais $$90/60 = 1.5$$ km. Le compteur donne une vitesse "par heure", la dérivée donne une pente "par 100 % de rendement". Dans les deux cas, il faut ramener ça à la durée, ou à la variation, qui nous intéresse. C'est ce que montre la colonne "Pente / point" : à 5 %, un point de rendement en plus rapporte environ 1 839 € de plus au bout de 35 ans.

<!-- ---------------------------------------------------------------------  -->


<!-- ---------------------------------------------------------------------- -->
#### Note
{: .no_toc }

Je le redis pour ceux qui dorment au fond de la classe. Si c'est un peu la panique à propos des dérivées, différentielles et autres tangentes à la courbe, vous pouvez lire cette [page]({%link docs/03_maths/005_derivee_differentielle/005_derivee_differentielle.md%}){:target="_blank"}.

Mouai. Et comment je sais que ton truc est juste ?

Facile, c'est la dernière colonne. Là, je ne fais aucune dérivée, je calcule bêtement le gain à 6 % puis le gain à 5 % et je fais la différence : $$6\,686 - 4\,516 = 2\,170$$ €. On est dans les mêmes eaux que les 1 839 € mais la dérivée sous-estime un peu. Et c'est normal. La dérivée c'est la pente **au point** 5 %. Or entre 5 % et 6 % la pente ne reste pas constante, elle continue de grimper (à 6 %, elle vaut déjà 2 538 € par point). Si on utilise la pente du départ (à 5 %) pour tout le trajet qui va de 5 % à 6 %, on "oublie" l'accélération. C'est comme une voiture qui accélère : si tu estimes la distance de la prochaine minute avec ta vitesse actuelle, tu te trompes forcément par défaut. D'ailleurs, regarde, la vraie valeur (2 170 €) est bien coincée entre la pente à 5 % (1 839 €) et la pente à 6 % (2 538 €).


Tiens, pour bien visualiser ces histoires d'erreur, dans le notebook, je crée une section "La tangente sous-estime une courbe qui accélère" dans laquelle je te propose le code et l'illustration suivante avec la fonction $$x^2$$. Le code est "compliqué" car il y a beaucoup de choses à faire pour avoir un graphe "sympa". Sinon, on trace juste la fonction $$y=x^2$$, la tangente à la courbe en $$x=2$$ et on calcule, en $$x=3$$, la différence entre la valeur de la fonction et la hauteur à laquelle se trouve la dérivée.

```python
import matplotlib.pyplot as plt

x0 = 2   # point où l'on trace la tangente
x1 = 3   # point où l'on utilise la tangente pour estimer f

def f(x):
    return x ** 2

pente = 2 * x0  # f'(x) = 2x

xs = [i / 100 for i in range(0, 351)]  # 0 à 3.5
courbe = [f(x) for x in xs]
tangente = [f(x0) + pente * (x - x0) for x in xs]

vrai = f(x1)                               # vraie valeur
estim = f(x0) + pente * (x1 - x0)          # estimation par la tangente
erreur = vrai - estim

fig, ax = plt.subplots(figsize=(9, 5))
ax.plot(xs, courbe, label="y = x²")
ax.plot(xs, tangente, linestyle="--", label=f"Tangente en x = {x0} (pente {pente})")
ax.plot([x0], [f(x0)], marker="o", color="black")
ax.plot([x1], [vrai], marker="o", color="tab:blue")
ax.plot([x1], [estim], marker="o", color="tab:orange")

# Erreur : écart vertical entre la courbe et la tangente en x1
ax.vlines(x1, estim, vrai, color="red", linewidth=3, label=f"Erreur = {erreur:g}")
ax.annotate(f"vraie valeur : {x1}² = {vrai:g}", (x1, vrai), xytext=(-150, 10), textcoords="offset points")
ax.annotate(f"tangente : {f(x0):g} + {pente} × {x1 - x0} = {estim:g}", (x1, estim),
            xytext=(-190, -15), textcoords="offset points")

ax.set_xlabel("x")
ax.set_ylabel("y")
ax.set_title("La tangente sous-estime une courbe qui accélère")
ax.grid(True, alpha=0.3)
ax.legend(loc="upper left")
fig.tight_layout()
plt.show()

print(f"f({x1}) = {vrai:g}, tangente en x = {x1} : {estim:g}, erreur = {erreur:g}")

```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img07_5.webp"
    alt="La parabole y = x², sa tangente en x = 2 et, en x = 3, l'écart vertical en rouge entre la courbe et la tangente"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Sur une courbe qui accélère, la tangente reste en dessous : la dérivée sous-estime</figcaption>
</figure>




Ok c'est clair maintenant. Et sinon, si tu lis le tableau de haut en bas, tu vois quoi ?

Déjà, revoilà le tableau

```text
    r |     Gain G |        dG/dr | Pente / point | G(r+1%) - G(r)
--------------------------------------------------------------------
   1% |      417 € |     49 090 € |         491 € |          583 €
   2% |    1 000 € |     68 624 € |         686 € |          814 €
   3% |    1 814 € |     95 617 € |         956 € |        1 132 €
   4% |    2 946 € |    132 801 € |       1 328 € |        1 570 €
   5% |    4 516 € |    183 867 € |       1 839 € |        2 170 €
   6% |    6 686 € |    253 786 € |       2 538 € |        2 990 €
   7% |    9 677 € |    349 234 € |       3 492 € |        4 109 €
   8% |   13 785 € |    479 155 € |       4 792 € |        5 629 €
   9% |   19 414 € |    655 494 € |       6 555 € |        7 688 €
  10% |   27 102 € |    894 168 € |       8 942 € |       10 472 €
```


Je vois que la colonne "Pente / point" s'envole. Un point de rendement en plus, ça vaut 491 € quand on est à 1 % et presque 9 000 € quand on est à 10 %. C'est 18 fois plus pour le même point de pourcentage ! C'est ça la "fonction puissance qui grimpe vite" de tout à l'heure. Et c'est très différent du cas de la dérivée partielle par rapport au montant qui était constante : chaque millier d'euros en plus au départ rapportait 4 516 € de plus, que l'on parte de 1 000 € ou de 10 000 €.

Parfait. Peux-tu illustrer tout ça avec un graphe ?

Dans le notebook, je crée une section que je nomme "Illustration du tableau précédent", je me gratte un peu la tête et finalement, j'obtiens le code ci-dessous et le graphe :

```python
import matplotlib.pyplot as plt

M = 1_000  # mise initiale (€)
n = 35     # nombre d'années
r0 = 0.05  # point où l'on trace la tangente

rs = [i / 1000 for i in range(0, 101)]  # 0 % à 10 %
gains = [M * ((1 + r) ** n - 1) for r in rs]

G0 = M * ((1 + r0) ** n - 1)
pente = M * n * (1 + r0) ** (n - 1)
tangente = [G0 + pente * (r - r0) for r in rs]

fig, ax = plt.subplots(figsize=(9, 5))
ax.plot([r * 100 for r in rs], gains, label="Gain G(r)")
ax.plot([r * 100 for r in rs], tangente, linestyle="--",
        label=f"Tangente en r = {r0:.0%} (pente : {pente / 100:,.0f} € par point)".replace(",", " "))
ax.plot([r0 * 100], [G0], marker="o", color="black")
ax.set_xlabel("Rendement annuel r (%)")
ax.set_ylabel("Gain (€)")
ax.set_title(f"Gain de {M:,.0f} € placés sur {n} ans selon le rendement".replace(",", " "))
ax.yaxis.set_major_formatter(lambda y, _: f"{y:,.0f}".replace(",", " "))
ax.grid(True, alpha=0.3)
ax.legend()
fig.tight_layout()
plt.show()
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img08.webp"
    alt="Gain de 1 000 € placés sur 35 ans selon le rendement, avec la tangente en r = 5%"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Près de 5 % la tangente colle à la courbe, plus loin elle la sous-estime</figcaption>
</figure>

C'est graphique mais bon Marty, comment on lit ça ?

Cette fois-ci, en abscisse on n'a plus les années mais le rendement, de 0 % à 10 %. La durée est bloquée à 35 ans et la mise à 1 000 €. C'est exactement l'idée de la dérivée partielle : on bloque tout sauf le paramètre qui nous intéresse (ici le rendement $$r$$).

1. **La courbe pleine** c'est le gain $$G(r)$$, la colonne "Gain G" du tableau mais avec beaucoup plus de points. Elle est presque à l'horizontale à gauche et elle se redresse de plus en plus vers la droite. Plus on avance, plus elle est raide. Ça, c'est la colonne "Pente / point" qui s'envole.
1. **Le point noir** c'est notre cas de référence : 5 %, 4 516 €.
1. **Les pointillés** c'est la tangente à la courbe en ce point. C'est la droite qui "frôle" la courbe en $$r=5\%$$ et qui a précisément la même pente qu'elle a à cet endroit. Tu te rappelles l'équation de la tangente que tu m'avais fait réviser en long et en large quand j'étais en Première ? $$y = f(a) + f^\prime(a)(x - a)$$. Ben, c'est exactement la ligne `tangente = [G0 + pente * (r - r0) for r in rs]` du code, avec $$a = 5\%$$ et $$f^\prime(a) = 183\,867$$.







<!-- ---------------------------------------------------------------------  -->


<!-- ---------------------------------------------------------------------- -->
#### Note
{: .no_toc }

Si c'est la panique à propos de l'équation de la droite qui porte la dérivée, tu peux lire cet excellent [article]({%link docs/03_maths/005_derivee_differentielle/005_derivee_differentielle.md%}){:target="_blank"}.





Et maintenant Mamie, le plus intéressant. Pose ton doigt sur $$r=6\%$$ en abscisse. La tangente donne $$4\,516 + 1\,839 = 6\,355$$ €. La courbe, elle, donne 6 686 €. L'écart entre les deux (331 €), c'est l'écart entre les colonnes "Pente / point" et "G(r+1 %) - G(r)" du tableau ($$2\,170 - 1\,839$$). Le tableau et le dessin racontent la même histoire.

On voit aussi que la tangente reste partout **sous** la courbe (la courbe est convexe). C'est pour ça que l'approximation par la dérivée est toujours un peu trop pessimiste ici. Enfin, si on s'éloigne trop de 5 %, la tangente raconte n'importe quoi. Vers la gauche elle finit même par passer sous zéro, ce qui n'a aucun sens pour un gain. La dérivée c'est un outil local, un zoom autour d'un point. Pour des petites variations elle est top, pour des grandes variations il vaut mieux refaire le calcul complet.


<!-- ###################################################################### -->
### Qu'est-ce qui se passe si la durée varie ?
{: .no_toc }

Je pars de l'équation

$$
G = M \left[ (1+r)^n - 1 \right]
$$

Je la réécris sous la forme

$$
y = M \left[ (1+r)^x - 1 \right]
$$

$$
y = M \,(1+r)^x - M
$$

Du coup la dérivée de $$y$$ c'est la dérivée de $$M \,(1+r)^x$$ car la dérivée de $$M$$ par rapport à $$x$$ c'est 0. Mais bon, je suis coincé car je cherche la dérivée par rapport à $$x$$ d'un truc de la forme $$K^x$$ et ça, je sais pas faire. Mamie ? Une idée ?

Non, débrouille-toi tout seul t'es un grand garçon. Je veux bien admettre que vous êtes de plus en plus nuls au point d'être quasiment derniers au classement [PISA](https://www.planetegrandesecoles.com/classement-pisa-france-resultats){:target="_blank"} mais bon, faut pas pousser.

OK, ok, ok… Te fâche pas. Le truc dont je me souviens c'est que s'il y a une puissance, faut utiliser les logs. Oui mais moi, j'ai $$K^x$$. Le log de ce truc-là ne m'arrange pas, je vais me retrouver avec $$\ln(K^x)$$… Moi ce que je veux c'est avoir un truc qui vaut $$K^x$$.

Marty, si je te donne $$\ln(5)$$, comment tu retrouves $$5$$ ?

Ben c'est évident, je prends l'exponentielle… Ayé, j'ai compris ! J'ai $$K^x$$, pour jouer avec les puissances je veux utiliser $$\ln(K^x)$$ du coup, j'écris $$e^{\ln(K^x)}$$.

À partir de là, la vie est belle car dériver $$K^x$$ ça revient à dériver $$e^{\ln(K^x)}$$ ce qui revient à dériver $$e^X$$ et ça c'est facile c'est de la forme $$e^X \, X^\prime$$. Du coup, je peux écrire :

$$
\begin{align*}
\frac{\partial y}{\partial x} &= \frac{\partial (M \,(1+r)^x)}{\partial x} \\
\frac{\partial y}{\partial x} &= M \, \frac{\partial ((1+r)^x)}{\partial x} \\
\frac{\partial y}{\partial x} &= M \, \frac{\partial (e^{\ln(1+r)^x})}{\partial x} \\
\frac{\partial y}{\partial x} &= M \, \frac{\partial (e^{x\ln(1+r)})}{\partial x} \\
\frac{\partial y}{\partial x} &= M \, e^{x\ln(1+r)} \, \frac{\partial (x\ln(1+r))}{\partial x} \\
\frac{\partial y}{\partial x} &= M \, e^{\ln(1+r)^x} \, \frac{\partial (x\ln(1+r))}{\partial x} \\
\frac{\partial y}{\partial x} &= M \, (1+r)^x \, \frac{\partial (x\ln(1+r))}{\partial x} \\
\frac{\partial y}{\partial x} &= M \, (1+r)^x \, \ln(1+r) \\
\end{align*}
$$


Enfin, si je reprends les notations de la formule de départ, j'arrive à :


$$
\frac{\partial G}{\partial n} = M \, (1+r)^n \ln(1+r)
$$

Et voilà Mamie, c'est plié !

Pas si vite jeune homme. Une formule c'est bien joli mais tu sais ce que je pense des formules qu'on ne sait pas lire. Qu'est-ce qu'elle raconte la tienne ?

Alors… Déjà, si je regarde bien, $$M \,(1+r)^n$$ c'est le montant total sur le compte au bout de $$n$$ années. La mise plus le gain, $$M + G$$ quoi. Je peux donc écrire :

$$
\frac{\partial G}{\partial n} = (M + G) \ln(1+r)
$$

Ensuite, avec $$r=5\%$$, $$\ln(1.05) \approx 0.0488$$. C'est presque 5 %. Autrement dit, une année de plus rapporte à peu près 5 % de ce qu'il y a déjà sur le compte. Dit comme ça, ça paraît bête, c'est la définition même des intérêts… Mais la conséquence est énorme : **la vitesse à laquelle le gain grossit est proportionnelle à ce qu'on a déjà accumulé**. Plus la boule de neige qui descend de la montagne est grosse, plus elle ramasse de neige à chaque tour. C'est la signature d'une exponentielle. Pour le rendement, $$r$$ était "en bas", dans une fonction puissance. Ici, $$n$$ est "en haut", dans l'exposant.

Bien, moi, je suis une vieille dame, faut que je voie pour croire. Tu me fais la même chose que pour le rendement ? Un tableau puis un graphe. Tu gardes les 1 000 € et les 5 % et cette fois, tu fais varier la durée de 0 à 70 ans.

Pas de souci. Dans le notebook, dans la section "Qu'est-ce qui se passe si la durée varie ?", je recopie presque le code du rendement. Seule la fonction `derivee()` change (il faut un `import math` pour avoir le logarithme `math.log()`) et la boucle porte maintenant sur les années, de 5 en 5 :

```python
import math

M = 1_000  # mise initiale (€)
r = 0.05   # rendement annuel

def gain(n):
    return M * ((1 + r) ** n - 1)

def derivee(n):
    return M * (1 + r) ** n * math.log(1 + r)

def fmt(x):
    return f"{x:,.0f} €".replace(",", " ")

print(f"{'n':>4} | {'Gain G':>10} | {'dG/dn':>10} | {'G(n+1) - G(n)':>13}")
print("-" * 47)
for n in range(0, 71, 5):
    print(f"{n:>4} | {fmt(gain(n)):>10} | {fmt(derivee(n)):>10} | {fmt(gain(n + 1) - gain(n)):>13}")
```

À l'exécution, je vois :

```text
   n |     Gain G |      dG/dn | G(n+1) - G(n)
-----------------------------------------------
   0 |        0 € |       49 € |          50 €
   5 |      276 € |       62 € |          64 €
  10 |      629 € |       79 € |          81 €
  15 |    1 079 € |      101 € |         104 €
  20 |    1 653 € |      129 € |         133 €
  25 |    2 386 € |      165 € |         169 €
  30 |    3 322 € |      211 € |         216 €
  35 |    4 516 € |      269 € |         276 €
  40 |    6 040 € |      343 € |         352 €
  45 |    7 985 € |      438 € |         449 €
  50 |   10 467 € |      559 € |         573 €
  55 |   13 636 € |      714 € |         732 €
  60 |   17 679 € |      911 € |         934 €
  65 |   22 840 € |    1 163 € |       1 192 €
  70 |   29 426 € |    1 485 € |       1 521 €
```

Attends, attends… Cette fois, tu n'as pas divisé par 100 ? Elle est où ta colonne "Pente / point" ?

Bien vu Mamie, mais non, pas besoin. Pour le rendement, la dérivée était exprimée "par 100 % de rendement" et il fallait la ramener à un point. Ici $$n$$ se compte en années, donc la dérivée est directement en "euros par an". Une année de plus c'est $$\Delta n = 1$$ et on lit la colonne telle quelle. À 35 ans, une année de plus rapporte environ 269 € selon la dérivée et 276 € en vrai (dernière colonne).

Et là encore la dérivée sous-estime ?

Oui, pour la même raison que tout à l'heure : la courbe accélère et la tangente reste en dessous. Mais regarde, l'écart est minuscule et surtout, il est toujours le même en proportion : 49 contre 50, 269 contre 276, 1 485 contre 1 521… La valeur exacte est toujours environ 2.5 % au-dessus. C'est logique. Sur une année, l'augmentation c'est $$G(n+1) - G(n) = M(1+r)^n \times r$$, soit 5 % du montant. La dérivée c'est $$M(1+r)^n \times \ln(1+r)$$, soit 4.88 % du montant. Le rapport des deux vaut $$0.05 / 0.0488 \approx 1.025$$ et ce, quel que soit $$n$$.

OK. Et si tu lis le tableau de haut en bas ?

La colonne "dG/dn" double à peu près tous les 14 ou 15 ans : 49 € au départ, 101 € à 15 ans, 211 € à 30 ans, 438 € à 45 ans, 911 € à 60 ans. Et je peux même le calculer. Doubler $$(1+r)^n$$ revient à avoir $$n \ln(1+r) = \ln 2$$ soit $$n = \ln 2 / \ln(1.05) \approx 14.2$$ ans.

Ah ! Ça, de mon temps, on appelait ça [la règle du 70]({%link docs/03_maths/002_pourcentages/pourcentages.md%}#la-r%C3%A8gle-du-70){:target="_blank"}. Rappelle-toi Barbara, on en a parlé à ton [anniversaire]({%link docs/03_maths/002_pourcentages/pourcentages.md%}){:target="_blank"}. Tu divises 70 par le rendement en pourcent et tu as le temps de doublement : $$70/5 = 14$$ ans. Pas besoin de logarithme, juste un crayon et le dos d'une enveloppe.

Trop fort… Du coup ça veut dire que la première année m'a rapporté 50 € alors que la 70ᵉ m'en rapportera plus de 1 500. Les 35 premières années rapportent 4 516 € et les 35 suivantes $$29\,426 - 4\,516 = 24\,910$$ €. Cinq fois plus pour la même durée !

Voilà pourquoi je voulais que ton père t'ouvre ce PEA maintenant et pas quand tu auras 40 ans. **Le temps, c'est le seul ingrédient que tu ne pourras jamais racheter**. Bon, et ce graphe ?

Dans le notebook, je crée une section "Le gain en fonction de la durée" et je reprends le code du graphe du rendement. Sauf qu'en abscisse, on a maintenant la durée :

```python
import math
import matplotlib.pyplot as plt

M = 1_000  # mise initiale (€)
r = 0.05   # rendement annuel
N = 70     # durée max (années)
n0 = 35    # point où l'on trace la tangente

ns = [i / 10 for i in range(0, 10 * N + 1)]  # 0 à 70 ans
gains = [M * ((1 + r) ** n - 1) for n in ns]

G0 = M * ((1 + r) ** n0 - 1)
pente = M * (1 + r) ** n0 * math.log(1 + r)
tangente = [G0 + pente * (n - n0) for n in ns]

fig, ax = plt.subplots(figsize=(9, 5))
ax.plot(ns, gains, label="Gain G(n)")
ax.plot(ns, tangente, linestyle="--",
        label=f"Tangente en n = {n0} ans (pente : {pente:,.0f} € par an)".replace(",", " "))
ax.plot([n0], [G0], marker="o", color="black")
ax.set_xlabel("Durée n (années)")
ax.set_ylabel("Gain (€)")
ax.set_title(f"Gain de {M:,.0f} € placés à {r:.0%} selon la durée".replace(",", " "))
ax.yaxis.set_major_formatter(lambda y, _: f"{y:,.0f}".replace(",", " "))
ax.grid(True, alpha=0.3)
ax.legend()
fig.tight_layout()
plt.show()
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img09.webp"
    alt="Gain de 1 000 € placés à 5% selon la durée, avec la tangente en n = 35 ans"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Pour une année de plus la tangente suffit, pour 35 années de plus elle se trompe de moitié</figcaption>
</figure>

C'est le même principe que pour le rendement. On bloque la mise (1 000 €) et le rendement (5 %) et on ne laisse bouger que la durée $$n$$.

1. **La courbe pleine** c'est le gain $$G(n)$$. D'ailleurs, c'est la même courbe que celle du tout début quand on avait doublé la durée à 70 ans. Elle est presque plate pendant une vingtaine d'années puis elle décolle. C'est la colonne "dG/dn" qui double tous les 14 ans.
1. **Le point noir** c'est encore notre cas de référence : 35 ans, 4 516 €.
1. **Les pointillés** c'est la tangente en $$n = 35$$ ans, de pente 269 € par an. Toujours la même formule $$y = f(a) + f^\prime(a)(x - a)$$, avec cette fois $$a = 35$$.

Tiens Mamie, pose ton doigt sur $$n = 36$$ ans. La tangente donne $$4\,516 + 269 = 4\,785$$ € et la courbe 4 792 €. À l'œil, on ne voit même pas la différence. Maintenant, pose ton doigt sur 70 ans. La tangente annonce environ 13 900 € alors que la courbe est à 29 426 €. La dérivée se trompe de plus de moitié ! Un an, c'est un petit pas pour l'homme et la tangente s'en sort très bien. 35 ans, c'est un pas de géant pour l'humanité et l'outil local qu'est la dérivée ne suffit plus. Et comme pour le rendement, si on part trop vers la gauche, la tangente passe sous zéro (vers 18 ans) ce qui n'a aucun sens pour un gain.




Pas mal, pas mal Marty. Du coup dans la formule

$$
G = M \left[ (1+r)^n - 1 \right]
$$

On a 3 paramètres ($$M$$, $$r$$ et $$n$$). On a fait un premier test en les doublant pour voir ce qui se passait dans les chiffres. Ensuite, tu as utilisé les dérivées partielles pour examiner l'impact de chacun d'entre eux. Ceci dit y a un truc qui me chagrine…

Ça m'aurait étonné…

Sérieux, Marty, tes formules, tes graphes tout ça c'est super et je suis vraiment très fière de toi. Le truc, et tu aurais dû soulever le problème tout seul, c'est qu'on ne compare pas des pommes avec des pommes. En fait, on a doublé le nombre d'années puis doublé le rendement pour finalement comparer l'impact sur le gain. Je pense qu'il serait plus "honnête" de faire varier chacun des paramètres ($$M$$, $$r$$ et $$n$$) de 1 % puis de constater lequel de ces leviers a le plus d'impact sur le gain. Comprends-tu mon problème ?


<!-- ###################################################################### -->
### Ce qu'il faut retenir
{: .no_toc }

1. La dérivée partielle du gain par rapport au montant initial est une constante et donc le gain varie linéairement avec ce dernier.

1. La dérivée partielle du gain par rapport au rendement n'est pas constante. Elle augmente très vite avec $$r$$. Un point de rendement en plus vaut d'autant plus que le rendement est déjà élevé (491 € à 1 %, 8 942 € à 10 %, avec 1 000 € sur 35 ans).

1. La dérivée partielle du gain par rapport à la durée est proportionnelle à ce qu'il y a déjà sur le compte. Une année de plus rapporte environ $$r$$ % du montant accumulé. Elle croît de façon exponentielle et double à peu près tous les $$70/r$$ ans (14 ans à 5 %). Ce sont donc les dernières années qui rapportent le plus : il faut commencer tôt et ne pas toucher au placement.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

Mamie a raison : on ne compare pas des euros avec des années. L'[épisode 02]({%link docs/03_maths/022_interets_composes/interets_composes_02.md%}) introduit les élasticités et révèle un match nul inattendu entre le rendement et la durée.




----

| Épisode précédent | Épisode suivant |
|:---|---:|
| [← Épisode 00 : La formule du gain]({%link docs/03_maths/022_interets_composes/interets_composes.md%}) | [Épisode 02 : Les élasticités →]({%link docs/03_maths/022_interets_composes/interets_composes_02.md%}) |
