---
published: true
author: 40tude
lang: fr
layout: default
title: "Intérêts composés : montant, taux ou durée, quel levier ? - 03"
description: "Frais composés : 2 % de frais annuels peuvent manger 63 % du gain. Puis le PEA Jeune de Marty, les ETF capitalisants et le CAGR."
image: docs/03_maths/022_interets_composes/assets/img18.webp
twitter:
  card: summary_large_image
parent: "Maths"
# nav_order: 36
math: mathjax
date:               2026-11-10 11:03:00
# last_modified_date is updated by .git/hooks/pre-commit
last_modified_date: 2026-12-13 18:02:33
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Épisode 03
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **5 épisodes**. Le lendemain de ses 18 ans, Marty passe la matinée chez Mamie avec son PC : intérêts composés, dérivées partielles, élasticités, frais, PEA Jeune et retraite, tout est vérifié en Python.
>
> * [Épisode 00]({%link docs/03_maths/022_interets_composes/interets_composes.md%}) : la formule du gain $$G = M [(1+r)^n - 1]$$, le PEA Jeune et les premiers tests en Python en doublant chaque paramètre.
> * [Épisode 01]({%link docs/03_maths/022_interets_composes/interets_composes_01.md%}) : les dérivées partielles du gain par rapport au montant, au rendement et à la durée, et ce que dit chaque tangente.
> * [Épisode 02]({%link docs/03_maths/022_interets_composes/interets_composes_02.md%}) : les élasticités, pour comparer les trois leviers en relatif : rendement et durée font presque jeu égal.
> * [Épisode 03]({%link docs/03_maths/022_interets_composes/interets_composes_03.md%}) **(vous êtes ici)** : les frais composés, le contrat de la mère de Jennifer, puis le PEA Jeune de Marty, les ETF et le CAGR.
> * [Épisode 04]({%link docs/03_maths/022_interets_composes/interets_composes_04.md%}) : l'inflation, les euros constants, un DCA de 1 % du salaire, les retraits à la retraite, puis la conclusion de la série.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Les frais sont des intérêts composés à l'envers. Chez Bogle, 2 % de frais annuels sur 50 ans mangent 63 % du gain.
* Le rendement brut, on le subit, le rendement net on le pilote en partie : banque en ligne, ETF capitalisants à frais réduits, PEA.
* Le CAGR est le rendement composé équivalent. Il dépend énormément des dates de départ et d'arrivée.
* Une moyenne de 10 % par an cache des krachs : les intérêts composés ne marchent que si l'on ne vend pas en pleine panique.



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img18.webp"
    alt="Gain de 5 500 € placés à 10% sur 52 ans, avec et sans 0.2% de frais annuels"
    style="max-width: 100%; height: auto;"
/>
<figcaption>5 500 € pendant 52 ans à 10 % : environ 700 k€ de gain, frais déduits</figcaption>
</figure>








<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}



Dans l'[épisode précédent]({%link docs/03_maths/022_interets_composes/interets_composes_02.md%}), les élasticités ont montré qu'en relatif, rendement et durée font presque jeu égal. La durée, on la choisit. Le rendement, on n'en subit qu'une partie : Mamie a demandé à Marty de simuler des frais annuels de 0.5 %.



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Les frais composés

En fait Mamie, il n'y a rien de bien compliqué. Au lieu d'avoir 5 % par an on aura 4.5 % par an. Le plus "touchy" dans l'histoire c'est de faire en sorte que le graphe soit facile à comprendre.

Après pas mal de *ratatouillages*, j'arrive à ce script :

```python
import matplotlib.pyplot as plt

M = 1_000      # mise initiale (€)
r = 0.05       # rendement annuel brut
frais = 0.005  # frais annuels (0.5 %)
N = 35         # durée (années)

def gain(taux, n):
    return M * ((1 + taux) ** n - 1)

def fmt(x):
    return f"{x:,.0f} €".replace(",", " ")

annees = list(range(N + 1))
sans_frais = [gain(r, n) for n in annees]
avec_frais = [gain(r - frais, n) for n in annees]  # les frais se soustraient au rendement

G_sans = sans_frais[-1]
G_avec = avec_frais[-1]
perte = G_sans - G_avec

print(f"Gain sans frais ({r:.1%})          : {fmt(G_sans)}")
print(f"Gain avec frais ({r - frais:.1%} net)      : {fmt(G_avec)}")
print(f"Coût des frais au bout de {N} ans : {fmt(perte)} ({perte / G_sans:.0%} du gain)")

fig, ax = plt.subplots(figsize=(9, 5))
ax.plot(annees, sans_frais, marker="o", markersize=3, label=f"Sans frais (rendement {r:.1%})")
ax.plot(annees, avec_frais, marker="o", markersize=3, label=f"Avec {frais:.1%} de frais (rendement net {r - frais:.1%})")
ax.fill_between(annees, avec_frais, sans_frais, color="red", alpha=0.15, label="Ce que coûtent les frais")
ax.annotate(f"Frais : - {fmt(perte)}", (N, (G_sans + G_avec) / 2), xytext=(N - 9, G_avec * 0.5),
            color="red", arrowprops=dict(arrowstyle="->", color="red"))
ax.set_xlabel("Années")
ax.set_ylabel("Gain (€)")
ax.set_title(f"Gain de {fmt(M)} placés à {r:.0%} sur {N} ans, avec et sans {frais:.1%} de frais annuels")
ax.yaxis.set_major_formatter(lambda y, _: f"{y:,.0f}".replace(",", " "))
ax.grid(True, alpha=0.3)
ax.legend(loc="upper left")
fig.tight_layout()
plt.show()
```
Qui affiche ce graphique

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img10.webp"
    alt="Gain de 1 000 € placés à 5% sur 35 ans, avec et sans 0.5% de frais annuels"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>0.5 % de frais annuels coûtent 849 €, soit 19 % du gain</figcaption>
</figure>


Marty, tu n'es pas encore le Mozart de la finance mais ton savoir-faire en Python m’impressionne. C'est "bô" et surtout c'est instructif. Bon, cela dit, je vais te calmer tout de suite. Comment tu peux résumer ton graphe en une phrase ?

Je note que :
* Sans les frais le gain est toujours de 4 516 €. Je commence à connaître ce chiffre par cœur.
* 0.5 % de frais c'est pas grand-chose (50 centimes pour 100 balles placés) et je comprends tout à fait que le banquier qui tient les comptes, verse les intérêts cumulés, etc. soit rémunéré.
* Je note quand même que 0.5 % par rapport à 5 % de rendement ça fait 10 % mais bon, OK, il faut que le banquier soit rémunéré.
* Avec les frais annualisés le gain passe à 3 667 €. Là, ça fait moins rêver que 4.5 k€ sans frais mais bon je dépose 1 000 €, je les "oublie" 35 ans et zou, je récupère 3.6 fois la somme à la sortie. Moi, ça me va.
* Heu, attends 2 minutes… À la fin, les 849 € de frais, c'est 19 % du gain. Là, pour le coup, je suis plus trop d'accord. Si les frais étaient de l'ordre de 0.5 % à 2 % du gain, je veux bien mais là, 19 %. C'est énorme. En plus j'apporte 100 % du capital, j'ai plus accès à mon argent pendant 35 ans et finalement, je découvre que le banquier a ponctionné 19 % du gain. Non, non, je suis pas d'accord du tout. Gilet jaune, rond-point et tous à la manif !

Ok Marty mais j'avais dit une phrase. Là, tu me racontes ta vie…

En une phrase Mamie ? T'es sûr ? Bon allez, je me lance : "**Si tu prêtes ton argent, tu prêtes attention aux frais.**"

Pas mal. Y a un financier (John Bogle, le fondateur de Vanguard) qui a dit un truc du style : "We investors as a group get precisely what we *don't* pay for. If we pay nothing, we get everything" (ISBN 978-1-119-40450-7, p42). J'aime bien car c'est le contre-pied de l'adage qui dit "On en a pour son argent". Dans le contexte de l'investissement, l'idée c'est que si tu paies des frais, tu n'obtiens pas le gain mais par contre si tu ne paies pas de frais, tu obtiens tout le gain.

Mais bon, on va garder ta phrase.

{: .fortytude-title }
> Note
>
>Le livre de John C. BOGLE sur [Amazon](https://amzn.eu/d/0iV9ZL8S){:target="_blank"}. Il existe en version audio, en français…

<figure style="max-width: 225px; margin: auto; text-align: center;">
<img src="./assets/img11.webp"
    alt="Couverture du livre The Little Book of Common Sense Investing de John C. Bogle, édition du 10e anniversaire"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le livre de John C. Bogle d'où vient l'exemple qui suit</figcaption>
</figure>


J'ai parlé du livre de BOGLE. À l'occasion lis-le. Mais sinon dans le chapitre 4, il prend l'exemple de 10 000$, placés 50 ans à 7 % par an avec 2 % de frais annuels. Tu peux changer les paramètres de ton script et confirmer qu'on retrouve ses chiffres.

Je suis assez confiant. Tiens voilà ce que j'obtiens. Le titre du graphe parle d'€ mais c'est pas le plus important :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img12.webp"
    alt="Gains pour 10 000$ placés 50 ans à 7% par an avec 2% de frais annuels"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On retrouve les chiffres de Bogle : 2 % de frais consomment 63 % du gain</figcaption>
</figure>

C'est parfait. Dans le livre il parle de 294 k$ et 114 k$ mais c'est parce qu'il parle de la somme totale et pas uniquement du gain. Du coup, nous sommes complètement raccord avec lui. Bravo.

Un dernier point. Tu as noté que dans ce cas, les coûts ont consommé **63 % du gain**. On en revient à ce que tu disais tout à l'heure. L'investisseur (celui qui investit, toi, moi)
1. il apporte 100 % de capital (10 000$ ici),
1. il assume tous les risques. Imagine que l'argent est placé sur des actions qui montent et qui descendent. La banque n'assume aucun risque. Si les actions baissent c'est toi qui perds et qui paie les frais,
1. il n'accède pas à son argent pendant 50 ans, il ne fait aucun retrait pour bénéficier au maximum des intérêts composés.

Et à la fin, au lieu de 100 % du gain, l'investisseur ne récupère que 37 % de ce dernier. Le reste est dans la poche de la banque. Oui, je sais, c'est confiscatoire, honteux tout ce que tu veux mais cela doit vraiment t'inciter **à prêter attention aux frais**.

Et tu te rappelles ce que je te disais tout à l'heure ? Le rendement, tu en subis une partie seulement. Ben voilà, on y est. Le rendement brut (les 7 % de BOGLE), c'est le marché qui le décide et toi, tu n'y peux rien. Mais le rendement net (7 % - 2 % = 5 %), c'est celui qui travaille pour toi, et les 2 % de frais, eux, c'est toi qui choisis de les payer ou pas. **Le rendement brut, tu le subis, le rendement net tu le pilotes.**

Oui mais Mamie là, tu exagères… 2 % de frais annuels personne ne va signer ça. Non ?

Détrompe-toi Marty. Tu dis ça parce que je t'ai mis le nez dedans ce matin et que tu en as pris conscience (bravo). Mais, entre nous, qui prend le temps d'ouvrir Excel pour faire une espèce de simulation ? Qui cherche un site Web pour faire les calculs d'intérêts et de frais composés que nous avons faits ? Tout le monde se dit que 2 % c'est 2 € de frais si je place 100 € mais personne ne réalise vraiment que ça c'est vrai uniquement pour la première année et qu'ensuite ça se cumule.

Tiens, j'ai cru comprendre que tu étais assez proche de la petite Jennifer PARKER. Sa mère est venue me voir le mois dernier car son banquier voulait lui faire signer un contrat et elle voulait mon avis. Regarde, j'ai fait une photocopie d'une partie du document :


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img13.webp"
    alt="Extrait d'un relevé de contrat d'assurance vie : performance brute, frais de gestion et performance finale des supports en unités de compte"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le contrat proposé à la mère de Jennifer : 1.33 % de frais pour 2.96 % de performance brute</figcaption>
</figure>

Maintenant que je sais ce que tu sais, je peux te poser la question : qu'est-ce que tu regardes en premier, qu'est-ce que tu notes ?

Ben j'en sais rien Mamie… Déjà, je lis les en-têtes de colonne et je vois :
* Colonne 1 - Performance brute sur 1 an : ça c'est le rendement
* Colonne 3 - dont frais rétrocédés : ça, ça doit dire que la société qui émet le contrat paie des commissions à celui qui fait signer le contrat. En plus c'est annuel. Le vendeur a donc tout intérêt à ce que le client garde le contrat le plus longtemps possible. Mais du coup ça veut dire que le banquier de la mère de Jennifer est intéressé à la chose et qu'il agit plus en commercial qu'en conseiller patrimonial.
* Colonne 5 - FG avec une étoile : ça, ce sont les frais de gestion. 1 %
* Colonne 7 - Performance finale : 1.63 %

Ah oui… En fait on nous vend un contrat qui rapporte 2.96 % mais finalement, il ne rapporte que 1.63 % car il y a 1.33 % de frais annuel. Les frais accaparent $$\frac{1.33}{2.96}=45\%$$ du gain auquel on pourrait s'attendre.

Du coup, je trouve très bien que toutes les informations soient écrites noir sur blanc dans le contrat. Mais "nom de Zeus" qui va prendre le temps de lire ça, qui va avoir le temps de vraiment comprendre à quelle sauce ses gains partent en fumée, ou plus exactement dans la poche de la banque ?

Eh, Marty, on est en 2026. Du coup voilà ce que j'ai montré à Mme PARKER :

* Une photocopie pour avoir une version PDF
* Copier-coller dans ChatGPT ou Claude pour lui demander son avis

Tiens regarde ce que cela donne. Sa réponse est beaucoup plus longue mais bon c'est clair, les frais sont élevés, trop élevés.

<figure style="max-width: 600px; margin: auto; text-align: center;">
<img src="./assets/img14.webp"
    alt="Réponse d'un assistant IA qui analyse les frais du contrat : 1.33% de frais annuels absorbent près de 45% de la performance brute"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'avis d'un assistant IA sur les frais du contrat</figcaption>
</figure>

Du coup, j'ai conseillé à la "manman" de la belle Jennifer de trouver un contrat d'assurance vie (ou autre chose), en ligne, un truc facile à comprendre avec des frais annuels les plus bas possible. Normalement, elle repasse ici demain après-midi pour qu'on fasse le point sur ce qu'elle a déniché.

Bon allez, maintenant que tu sais de quoi on parle, on va parler de ton PEA, tu vas voir ça va être court.


<!-- ###################################################################### -->
### Ce qu'il faut retenir
{: .no_toc }

* **Si tu prêtes ton argent, tu prêtes attention aux frais.**
* Les frais se composent comme les intérêts, mais à l'envers. Chez BOGLE, 2 % de frais annuels sur 50 ans consomment 63 % du gain.
* Le rendement brut, tu le subis, le rendement net (brut moins les frais) tu le pilotes.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Mise en application, le PEA Jeune de Marty

{: .fortytude-title }
> Note
>
> *Le contenu suivant est fourni uniquement à titre informatif et éducatif. Il ne constitue en aucun cas un conseil en investissement, une recommandation financière ou une incitation à acheter ou vendre des produits financiers. Investir en bourse, notamment dans des ETF, comporte un risque de perte en capital. Les performances passées ne préjugent pas des performances futures. Faites toujours vos propres recherches ou consultez un conseiller financier agréé avant toute décision.*





Je te l'ai dit, j'ai demandé à ton père de t'ouvrir un **PEA Jeune** dans une banque en ligne.

Pourquoi "Jeune" ? Parce que pour ouvrir un PEA classique il faut être majeur **et** avoir son propre foyer fiscal. Toi, tu es majeur depuis hier (encore bon anniversaire mon chéri) mais tu es toujours rattaché au foyer fiscal de tes parents. Le PEA Jeune est fait pour ça : il est réservé aux 18-25 ans encore rattachés au foyer de leurs parents.

Pourquoi en ligne ? Pour limiter les frais bien sûr ! En plus je suis persuadée qu'à moyen terme (10-20 ans) les banques classiques vont disparaître. Aux yeux de leurs DAF qui gèrent avec une feuille Excel, leurs réseaux d'agences coûtent trop cher, localement les conseillers ne peuvent plus prendre de décision sans consulter "le siège", elles sont lentes, pas compétitives… En plus, elles investissent toutes dans des banques en ligne. C'est un signe qui ne trompe pas.

Pourquoi PEA ? Parce que comparé à un livret A qui en 2026 rapporte péniblement [1.6 %](https://www.magnolia.fr/placement/produits-epargne/reglementes/livret-a/historique){:target="_blank"} sans risque, dans un PEA, tu peux acheter des actions. C'est plus risqué mais sur les 20 dernières années, en moyenne annuelle, on parle de plus de 10 % par an pour le S&P 500 (hors dividendes réinvestis) et de 6 % pour le CAC 40 Français (là aussi hors dividendes réinvestis).

Bref, un PEA Jeune dans une banque en ligne. Je crois qu'il a ouvert ça chez Boursobank mais on s'en fiche ce serait pareil chez les autres.

En plus, depuis les années 90 (c'est pas tout jeune non plus, je sais) les investisseurs comme toi et moi peuvent investir sur des paniers d'actions. En fait, tu achètes une "action" qui "recopie" les variations du CAC40 ou du S&P 500 par exemple. Ça c'est super car si une des 500 actions du S&P 500 se casse la figure, l'indice ne s'écroule pas complètement. En plus, ni toi ni moi n'y connaissons quoi que ce soit, il y a donc très peu de chance pour qu'on déniche, achète et garde une action de l'Apple ou du NVIDIA "de d'en" 20 ans.

Sinon, bonne nouvelle, les frais annuels des ETF sont en général faibles (0.5 %, 0.05 %). Tiens, regarde ce que je peux afficher sur le site [JustETF](https://www.justetf.com/fr/search.html?search=ETFS&sortOrder=asc&sortField=ter&productGroup=epg-longOnly&ls=XPAR&pea=true&distributionPolicy=distributionPolicy-accumulating&fsg=more100&resetPage=true){:target="_blank"} après un filtrage rapide :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img15.webp"
    alt="Exemples d'ETF éligibles au PEA, classés par frais."
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Des ETF éligibles au PEA avec des frais annuels très faibles</figcaption>
</figure>

Prends le temps de lire la quatrième colonne… Ça laisse rêveur. Non ?

Enfin avec une banque en ligne, généralement les frais des passages d'ordres sont gratuits et les droits de garde sont à 0 % aussi. T'inquiète ils se rattrapent ailleurs.

Si tu compares, par exemple, avec ce que propose la Caisse d'Épargne (ce serait similaire avec une autre banque classique) tu vas découvrir que les passages d'ordres coûtent entre 0.5 % (via internet) ou carrément 1.2 % quand l'ordre est passé depuis l'agence.

En plus il y a des droits de garde qui sont facturés au semestre et dont le taux dépend, bien sûr, du montant. Vas-y, explique-moi en quoi une ligne dans une base de données où il y a écrit 100 k€ coûte plus cher à garder qu'une autre ligne sur laquelle il y a écrit 10 k€. Ils se fichent de nous. Ne me crois pas. Va vérifier par toi-même sur cette [page](https://www.boursedescredits.com/guide-pea-caisse-epargne-avis-frais-courtage-conditions-pea-6681.php){:target="_blank"} par exemple.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img16.webp"
    alt="Les frais du PEA à la Caisse d'Épargne selon BourseDesCrédits au 17/10/26"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Dans une banque classique, courtage et droits de garde s'ajoutent aux frais</figcaption>
</figure>

Bref un PEA Jeune, dans une banque en ligne dans lequel tu achètes des ETF. On va choisir ces derniers "capitalisants". Cela veut dire que les dividendes sont tout de suite réinvestis. Cela permet de bénéficier des intérêts composés. Comme les rendements $$r$$ sont élevés, qu'il y a peu de frais et que tu vas laisser du temps au temps ça devrait bien se passer.

Tu n'y connais rien donc à titre d'exemple, je te propose de faire très simple et de choisir ce que font pas mal de gens :

* Un ETF qui réplique l'indice des capitalisations des plus grandes sociétés des pays développés (code [ISIN FR001400U5Q4](https://www.amundietf.fr/fr/professionnels/produits/equity/amundi-pea-monde-msci-world-ucits-etf/fr001400u5q4){:target="_blank"} par exemple).
* Un ETF qui réplique l'indice des capitalisations des plus grandes sociétés des pays émergents (code [ISIN FR0013412020](https://www.amundietf.fr/fr/professionnels/produits/equity/amundi-pea-emergent-msci-emerging-esg-transition-ucits-etf-acc/fr0013412020){:target="_blank"}).
* Je te propose de les répartir en 80/20.

Juste pour s'amuser… Avant que tu n'arrives, je suis allée sur le site [TradingView](https://fr.tradingview.com/){:target="_blank"} et j'ai regardé l'historique de l'ETF qui s'appelle "Amundi MSCI World Swap UCITS ETF (CW8)" et dont le code ISIN est LU1681043599. Il est capitalisant et il a été créé le 16 juin 2009. Sa valeur au départ, à l'ouverture était de 81.24 et sa valeur à la fermeture le 02 novembre 2026 était de 708.80.

Peux-tu me calculer le taux de croissance annualisé (CAGR) s'il te plaît ?

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img17.webp"
    alt="Graphique mensuel en chandeliers de l'ETF Amundi MSCI World Swap (CW8) sur TradingView, de 81.24 en 2009 à 708.80 en novembre 2026"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>L'ETF CW8 de juin 2009 à novembre 2026 : de 81.24 à 708.80</figcaption>
</figure>

Du coup, je sais même pas ce que c'est que le CAGR. Je vais sur [Wikipédia](https://en.wikipedia.org/wiki/Compound_annual_growth_rate){:target="_blank"} et je vois :

$$
CAGR = (\frac{\textrm{Valeur finale}}{\textrm{Valeur initiale}})^{\frac{1}{n}} - 1
$$

En fait le CAGR c'est rien d'autre que le rendement composé équivalent. À la fin on pourra dire qu'entre 2009 et 2026 tout s'est passé comme si on avait bénéficié d'un rendement composé de x % et ce même si entre-temps l'indice a connu des hauts et des bas.

Maintenant, il faut que je sois prudent car j'ai des dates de jour précis. Donc j'utilise le web et je trouve qu'entre le 16/06/2009 et le 02/11/2026 inclus il y a 6 349 jours. Pour convertir ça en années je dois diviser par 365.25 à cause des années bissextiles. Du coup, j'arrive à :

$$
(\frac{\textrm{708.8}}{\textrm{81.24}})^{\frac{1}{\frac{6349}{365.25}}} - 1 = (8.7247)^{0.0575} -1 = 1.1326 - 1 = 0.1326 = 13.26\%
$$

Waouh ! 13 % par an pendant 17 ans ! Mamie, faut tout mettre là-dessus, tout de suite !

Doucement cow-boy. Regarde la date de départ : juin 2009. Ça ne te dit rien ? Non, bien sûr, tu avais quoi, 1 an… En 2008 il y a eu la crise des subprimes et les bourses mondiales ont perdu autour de 40 % (les banques ont perdu 400 milliards de dollars toutes seules, comme des grandes). À l'occasion lis le livre ou regarde le film [The Big Short](https://fr.wikipedia.org/wiki/The_Big_Short_:_Le_Casse_du_si%C3%A8cle){:target="_blank"} (il est disponible sur Netflix. Édifiant).

Quoi qu'il en soit, le point le plus bas a été touché en mars 2009. Autrement dit, ton ETF débute quasiment au fond du trou. Forcément, quand on part du sous-sol, la vue depuis le toit est spectaculaire. Si on avait lancé le calcul début 2008, juste avant la chute, le CAGR aurait été bien plus modeste. En plus, l'indice est calculé en dollars et sur la période le dollar s'est apprécié face à l'euro, ce qui a gonflé un peu la performance vue depuis la France.

Bref, retiens ça : **un CAGR dépend énormément de la date de départ et de la date d'arrivée**. Quand quelqu'un t'annonce un rendement annualisé, la première question à poser c'est "entre quand et quand ?".

Ok, mais du coup, 2008, si j'avais été là… j'aurais perdu 40 % ?

Sur le papier, oui. Et c'est le point le plus important de toute cette matinée, alors ouvre grand tes oreilles. Les 10 % par an dont on va parler, c'est une **moyenne** sur des décennies. Dans la vraie vie, il y aura des années à +25 % et des années à -30 %. Ça monte par l'escalier et ça descend par l'ascenseur. Ceux qui ont paniqué et tout vendu en mars 2009 ont transformé une perte sur le papier en perte réelle. Ceux qui n'ont rien fait, ou mieux, qui ont continué à acheter chaque mois, ont tout récupéré en quelques années et ils sont aujourd'hui à +13 % par an. Les intérêts composés, ça ne marche que si tu laisses le temps faire son boulot. Le jour où les marchés s'effondrent, et ce jour viendra, plusieurs fois, la meilleure chose à faire c'est… rien. Éteins la télé, va manger un kebab et ne touche à rien.

Facile à dire Mamie…

Je sais. C'est même la chose la plus difficile de toute cette histoire. Les maths, tu les as. Le sang froid, ça s'apprend.

Bien. Maintenant, peux-tu m'afficher le graphe précédent mais en utilisant les 5500 € de tes 16 ans, 10.00 % de rendement (tu notes qu'en prenant 10 % au lieu de 13 % je prends une bonne marge de sécurité, justement à cause de cette date de départ très favorable) et 0.2 % de frais. Enfin, on va imaginer que tu commences à faire travailler ton argent à partir de demain et que tu prendras ta retraite à 70 ans (70-18 = 52 ans d'investissement).

Allez, montre-moi ce que cela donnerait avec le graphe précédent mais dans le Notebook crée une nouvelle cellule car on va devoir prendre en compte d'autres éléments.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img18.webp"
    alt="Gain de 5 500 € placés à 10% sur 52 ans, avec et sans 0.2% de frais annuels"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>5 500 € pendant 52 ans à 10 % : environ 700 k€ de gain, frais déduits</figcaption>
</figure>


J'y crois pas Mamie. On arrive à 700 k€ de gain, et encore, c'est après les frais. Si je meurs à 100 ans ça veut dire que je vais avoir un complément de retraite d'environ $$\frac{700000}{30 \cdot 12}\approx 2000$$ €. Ça va être la fête à l'EHPAD !

Oui, mais non… On en parle tout de suite.


<!-- ###################################################################### -->
### Ce qu'il faut retenir
{: .no_toc }

* Un PEA (Jeune) dans une banque en ligne : accès aux actions, pas de frais de courtage ni de droits de garde.
* Des ETF plutôt que des actions en direct : un panier de centaines de sociétés, donc du risque dilué et des frais annuels très faibles (0.05 % à 0.5 %).
* Des ETF capitalisants : les dividendes sont réinvestis automatiquement, les intérêts composés travaillent à plein.
* Le CAGR, c'est le rendement composé équivalent : $$CAGR = (\frac{\textrm{Valeur finale}}{\textrm{Valeur initiale}})^{\frac{1}{n}} - 1$$. Avec des dates précises, $$n$$ = nombre de jours / 365.25.
* Un CAGR dépend énormément des dates de départ et d'arrivée. Toujours se demander "entre quand et quand ?".
* Pour une simulation, prendre un rendement inférieur au rendement historique (10 % au lieu de 13 %) : c'est une **marge de sécurité**.
* Un rendement moyen de 10 % cache des années à -30 %. Les intérêts composés ne fonctionnent que si on ne vend pas en pleine panique. Pendant un krach, la meilleure chose à faire c'est souvent rien.
* 5 500 € à 10 % pendant 52 ans avec 0.2 % de frais génèrent environ 700 k€ de gain. Les frais mangent quand même 70 k€ (9 % du gain).




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

700 k€ de gain, vraiment ? Mamie n'est pas d'accord. L'[épisode 04]({%link docs/03_maths/022_interets_composes/interets_composes_04.md%}) ajoute l'inflation, un DCA de 1 % du salaire et les retraits à la retraite, puis fait le bilan de la matinée.




----

| Épisode précédent | Épisode suivant |
|:---|---:|
| [← Épisode 02 : Les élasticités]({%link docs/03_maths/022_interets_composes/interets_composes_02.md%}) | [Épisode 04 : Inflation, DCA et retraite →]({%link docs/03_maths/022_interets_composes/interets_composes_04.md%}) |
