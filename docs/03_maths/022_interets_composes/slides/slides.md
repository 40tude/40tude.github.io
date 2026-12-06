<!--
Edit and watch the slides locally (live reload):
    reveal-md slides.md --watch
Custom styles, if needed: ./css/custom.css

Build the slides before committing and pushing to GitHub:
    ./build-slides.ps1 slides
-->

<link rel="stylesheet" href="css/custom.css">

<!-- .slide: class="title-slide" data-background-image="./assets/img00.webp" data-background-opacity="0.35" -->

<div class="title-band">
<h1>Intérêts composés</h1>
<p class="cyan" style="font-size:43px">Montant, taux ou durée : quel levier ?</p>
<p class="muted lead"><em>Pourquoi 2% de frais peuvent manger 60% de vos gains sur 50 ans. Avec des maths de terminale et un peu de Python.</em></p>
</div>

Note: Bienvenue. Aujourd'hui on reprend la formule des intérêts composés et on se pose une question simple : parmi le montant placé, le rendement et la durée, quel levier compte le plus ? On verra aussi pourquoi les frais et l'inflation sont des intérêts composés à l'envers.

---

## Le cadeau de Mamie

<div class="row" style="grid-template-columns: 5.2fr 3.5fr">
<img src="./assets/img01.webp" alt="Marty et sa grand-mère discutent placement"/>
<div class="stack">
<div class="card"><p class="gold"><strong>Rappel (il y a 2 ans)</strong></p><p class="small">1 000 € placés à 5% pendant 35 ans donnent environ 5 500 €.</p></div>
<p><strong>Marty a 18 ans. Son père lui a ouvert un PEA Jeune.</strong></p>
<p>Mamie lui confie 1 000 € et pose le défi :<br/><strong class="cyan">comment en tirer le meilleur ?</strong></p>
</div>
</div>
<p class="muted"><em>Un dialogue, trois paramètres, et beaucoup de leçons sur la finance personnelle.</em></p>

Note: Le fil rouge : Marty, 18 ans, et sa grand-mère, ancienne banquière. Il y a deux ans on avait vu que 1 000 euros à 5% pendant 35 ans donnent environ 5 500 euros. Aujourd'hui on va plus loin : comprendre quel paramètre pèse le plus.

---

## Une formule, trois leviers

<div class="card formula-lg">$$G = \color{#22D3EE}{M}\left[(1+\color{#F5B942}{r})^{\color{#E14FD7}{n}} - 1\right]$$</div>
<div class="row" style="grid-template-columns: 1fr 1fr 1fr">
<div class="card stack"><div class="middle"><span class="icon "><img src="./assets/icon_euro.webp" alt=""/></span><span class="var cyan">M</span></div><div><p>le montant initial</p><p class="muted small">Exemple : 1 000 €</p></div></div>
<div class="card stack"><div class="middle"><span class="icon "><img src="./assets/icon_percent.webp" alt=""/></span><span class="var gold">r</span></div><div><p>le rendement annuel</p><p class="muted small">Exemple : 5% = 0.05</p></div></div>
<div class="card stack"><div class="middle"><span class="icon "><img src="./assets/icon_hourglass.webp" alt=""/></span><span class="var magenta">n</span></div><div><p>la durée en années</p><p class="muted small">Exemple : 35 ans</p></div></div>
</div>
<p class="lead"><span class="muted">Application : </span><strong class="gold">1 000 € à 5% sur 35 ans = 4 516 € de gain</strong></p>

Note: Le gain, c'est le montant final moins le montant initial. On factorise par M et on obtient G égale M fois, entre crochets, 1 plus r puissance n, moins 1. Trois leviers : le montant M, le rendement r et la durée n. Avec 1 000 euros à 5% pendant 35 ans, le gain vaut 4 516 euros.

---

## Et si on double chaque levier ?

<div class="row" style="grid-template-columns: 5.9fr 2.75fr">
<img src="./assets/chart_levers.webp" alt="Gain après doublement de chaque levier : 4 516, 9 032, 27 102 et 29 426 euros"/>
<div class="stack">
<div class="card"><p class="stat gold">x2</p><p>Doubler la mise double le gain. C'est linéaire.</p></div>
<div class="card"><p class="stat cyan">x6</p><p>Doubler le rendement ou la durée multiplie le gain par 6 environ.</p></div>
</div>
</div>

Note: Premier test, simple : on double chaque paramètre. Doubler la mise, 2 000 euros au lieu de 1 000, double le gain : 9 000 euros. Doubler le rendement, 10% au lieu de 5%, donne 27 000 euros. Doubler la durée, 70 ans au lieu de 35, donne 29 000 euros. Le montant agit de façon linéaire, le rendement et la durée de façon explosive.

---

## Dérivée partielle : on bloque tout sauf un

<div class="row" style="grid-template-columns: 5.4fr 3.75fr">
<img src="./assets/img07.webp" alt="Un snowboarder au sommet d'une colline"/>
<div class="stack">
<div class="middle"><span class="icon sm"><img src="./assets/icon_snowflake.webp" alt=""/></span><strong>Une colline : z = f(x, y)</strong></div>
<p>Vers le nord, seul y varie : une pente.</p>
<p>Vers l'ouest, seul x varie : une autre pente.</p>
<p>Chaque direction a sa propre dérivée.</p>
</div>
</div>
<div class="card alt row" style="grid-template-columns: 1fr 1fr; align-items: center">
<div class="formula" style="background:none">$$\frac{\partial G}{\partial \color{#22D3EE}{M}},\ \frac{\partial G}{\partial \color{#F5B942}{r}},\ \frac{\partial G}{\partial \color{#E14FD7}{n}}$$</div>
<p><em>Quand un seul levier bouge, de combien bouge le gain ?</em></p>
</div>

Note: Pour aller plus loin que le test du doublement, on calcule les dérivées partielles. L'image du snowboard : au sommet d'une colline, si on part vers le nord seul y change ; vers l'ouest, seul x change. Chaque direction a sa pente. Une dérivée partielle, c'est étudier la formule en bloquant tous les paramètres sauf un.

---

## Trois dérivées, trois comportements

<div class="row" style="grid-template-columns: 1fr 1fr 1fr">
<div class="card stack"><p class="cyan" style="font-size:32px"><strong>Constante</strong></p><div class="formula">$$\frac{\partial G}{\partial \color{#22D3EE}{M}} = (1+\color{#F5B942}{r})^{\color{#E14FD7}{n}} - 1$$</div><p>Une droite. Chaque millier d'euros en plus rapporte toujours 4 516 € de plus.</p></div>
<div class="card stack"><p class="gold" style="font-size:32px"><strong>Fonction puissance</strong></p><div class="formula">$$\frac{\partial G}{\partial \color{#F5B942}{r}} = M\,n\,(1+\color{#F5B942}{r})^{n-1}$$</div><p>Un point de rendement vaut 491 € à 1%, mais 8 942 € à 10%. 18 fois plus.</p></div>
<div class="card stack"><p class="magenta" style="font-size:32px"><strong>Exponentielle</strong></p><div class="formula">$$\frac{\partial G}{\partial \color{#E14FD7}{n}} = M\,(1+r)^{\color{#E14FD7}{n}}\ln(1+\color{#F5B942}{r})$$</div><p>Une année de plus rapporte environ r% de ce qui est déjà sur le compte.</p></div>
</div>
<div class="card alt"><p style="font-size:28px"><strong class="gold">Le montant agit en ligne droite. </strong><strong class="cyan">Le rendement et la durée agissent de façon explosive.</strong></p></div>

Note: Les trois dérivées racontent trois histoires. Par rapport au montant : une constante, donc une droite, effet linéaire. Par rapport au rendement : une fonction puissance qui grimpe vite. Un point de rendement vaut 491 euros quand on est à 1%, et près de 9 000 euros à 10%. Par rapport à la durée : il faut passer par l'exponentielle et le logarithme, et on obtient le montant accumulé fois ln(1+r). La vitesse de croissance est proportionnelle à ce qu'on a déjà : c'est la boule de neige.

---

## Le rendement : une courbe qui accélère

<div class="row" style="grid-template-columns: 6fr 2.8fr">
<img src="./assets/chart_rate.webp" alt="Gain en fonction du rendement, de 0 à 10 %, avec la tangente en 5 %"/>
<div class="stack">
<div class="card"><p class="muted small">+1 point à 5%</p><p class="stat cyan">+2 170 €</p><p class="small">La tangente prédit 1 839 € : elle sous-estime.</p></div>
<div class="card"><p class="gold"><strong>La dérivée est un outil local</strong></p><p class="small">Parfaite pour un petit pas. Loin de 5%, la tangente raconte n'importe quoi.</p></div>
</div>
</div>

Note: On bloque la mise à 1 000 euros et la durée à 35 ans, et on fait varier le rendement de 0 à 10%. La courbe est presque plate à gauche puis se redresse. La tangente en 5% a une pente de 1 839 euros par point. En vrai, passer de 5 à 6% rapporte 2 170 euros : la courbe est convexe, la tangente reste dessous et sous-estime. Attention aux unités : la dérivée est exprimée par 100% de rendement, il faut la diviser par 100 pour avoir l'effet d'un point.

---

## La durée : les dernières années rapportent le plus

<div class="row" style="grid-template-columns: 6fr 2.8fr">
<img src="./assets/chart_duration.webp" alt="Gain en fonction de la durée, de 0 à 70 ans, avec la tangente en 35 ans"/>
<div class="stack">
<div class="card"><p class="muted small">35 premières années</p><p class="stat">4 516 €</p></div>
<div class="card"><p class="muted small">35 années suivantes</p><p class="stat cyan">24 910 €</p></div>
<div class="card alt"><p><strong class="gold">Règle du 70 : </strong>ça double tous les 70 / 5 = 14 ans</p></div>
</div>
</div>

Note: Même exercice avec la durée. La courbe est presque plate pendant une vingtaine d'années puis elle décolle. La dérivée double à peu près tous les 14 ans : c'est la règle du 70, 70 divisé par 5. Conséquence : les 35 premières années rapportent 4 516 euros, les 35 suivantes près de 25 000. Cinq fois plus pour la même durée. Le temps, c'est le seul ingrédient qu'on ne peut pas racheter.

---

## Comparer des pommes avec des pommes

<p class="muted lead">Des euros, des points de %, des années : les dérivées n'ont pas les mêmes unités. On raisonne donc en relatif.</p>
<div class="row" style="grid-template-columns: 4.3fr 1.35fr 1.35fr 1.35fr; align-items: stretch">
<div class="card stack"><div class="formula" style="font-size:34px; background:none">$$E_x = \frac{\partial G}{\partial x}\,\frac{x}{G}$$</div><p class="small"><em>Si x augmente de 1%, de combien de % augmente G ?</em></p></div>
<div class="card center"><p class="stat cyan">1</p><p class="muted small">montant</p></div>
<div class="card center"><p class="stat gold">2.04</p><p class="muted small">rendement</p></div>
<div class="card center"><p class="stat magenta">2.09</p><p class="muted small">durée</p></div>
</div>
<div class="card alt middle"><span class="icon "><img src="./assets/icon_chart.webp" alt=""/></span><div><p class="gold"><strong>Lecture (1 000 €, 5%, 35 ans)</strong></p><p class="small">+1% de mise donne +1% de gain. +1% de rendement ou +1% de durée donnent environ +2% de gain. Vérifié à la main : 5% vers 5.05% donne +2.05%, 35 ans vers 35.35 ans donne +2.10%.</p></div></div>

Note: Mamie soulève un vrai problème : doubler des années et doubler un taux, ce n'est pas comparable. Les dérivées n'ont pas les mêmes unités. La bonne question est relative : si un paramètre augmente de 1%, de combien de pourcents augmente le gain ? C'est l'élasticité. Le montant a une élasticité de 1. Le rendement et la durée ont une élasticité d'environ 2 : plus 1% sur l'un ou l'autre, c'est environ plus 2% de gain.

---

## Plus on attend, plus le gain devient sensible

<div class="row" style="grid-template-columns: 6.2fr 2.6fr">
<img src="./assets/chart_elasticity.webp" alt="Élasticités du rendement, de la durée et du montant en fonction de la durée"/>
<div class="stack">
<div class="card"><p class="small"><strong>Les deux courbes se superposent</strong></p><p class="muted small">quelle que soit la durée.</p></div>
<div class="card"><p class="small"><strong>Elles croissent</strong></p><p class="muted small">1 au départ, 2 à 35 ans, 2.6 à 50 ans.</p></div>
<div class="card"><p class="small"><strong>Le montant reste à 1</strong></p><p class="muted small">toujours derrière.</p></div>
</div>
</div>

Note: En traçant les deux élasticités en fonction de la durée, on voit trois choses. Un : les deux courbes sont quasiment l'une sur l'autre. Deux : elles augmentent avec la durée, environ 1 au départ, 2 à 35 ans, plus de 2.6 à 50 ans. Plus le placement est long, plus le gain est sensible au rendement et à la durée. Trois : le montant reste bloqué à 1.

---

## Rendement contre durée : match nul

<div class="row" style="grid-template-columns: 5.3fr 3.4fr; align-items: stretch">
<div class="stack">
<div class="card stack grow" style="justify-content:center"><div class="formula" style="font-size:34px; background:none">$$\frac{E_{\color{#E14FD7}{n}}}{E_{\color{#F5B942}{r}}} = \left(\frac{1+\color{#F5B942}{r}}{\color{#F5B942}{r}}\right)\ln(1+\color{#F5B942}{r}) \approx 1 + \frac{\color{#F5B942}{r}}{2} = 1{,}025$$</div><p class="muted small">Il ne dépend que de r : ni de M, ni de n.</p></div>
<div class="card alt"><p class="gold"><strong>"Petit par rapport à quoi ?"</strong></p><p class="small">Avec ln(1+r) ≈ r on trouve 1.05. Le terme r²/2 négligé n'était pas petit : il était l'écart cherché.</p></div>
</div>
<div class="card accent stack">
<span class="icon dark"><img src="./assets/icon_hourglass_cyan.webp" alt=""/></span>
<p class="title-sm dark" style="font-size:36px; line-height:1.15">Le temps, tu le choisis.</p>
<p class="title-sm dark" style="font-size:36px; line-height:1.15">Le rendement, tu le subis.</p>
<p class="dark"><em>Il faut commencer tôt. Très tôt.</em></p>
</div>
</div>

Note: Pourquoi les deux élasticités sont-elles si proches ? On fait leur rapport : tout se simplifie et il reste (1+r) ln(1+r) sur r. Avec un développement limité à l'ordre 2, on trouve environ 1 plus r sur 2, soit 1.025 à 5%. Leçon au passage : avant de négliger un terme, demandez-vous petit par rapport à quoi. En relatif c'est match nul. Mais la durée, on la choisit, alors que le rendement, on le subit. D'où le conseil : commencer tôt.

---

## Les frais composés

<div class="row" style="grid-template-columns: 6fr 2.8fr">
<img src="./assets/chart_fees.webp" alt="Gain sur 35 ans sans frais et avec 0,5 % de frais annuels"/>
<div class="stack">
<div class="card"><p class="muted small">Coût des frais à 35 ans</p><p class="stat red">- 849 €</p><p>soit 19% du gain, pour "seulement" 0.5% par an.</p></div>
<div class="card alt"><p class="gold" style="font-size:28px"><em>"Si tu prêtes ton argent, tu prêtes attention aux frais."</em></p></div>
</div>
</div>

Note: Les frais annuels se soustraient au rendement : 5% devient 4.5%. Et comme le rendement est dans la puissance, l'effet se compose. Au bout de 35 ans, le gain passe de 4 516 à 3 667 euros. Les 849 euros de frais représentent 19% du gain. L'investisseur apporte tout le capital, prend tous les risques, et la banque prend presque un cinquième du résultat. Moralité : si tu prêtes ton argent, tu prêtes attention aux frais.

---

## L'exemple de John Bogle : 2% de frais sur 50 ans

<div class="row" style="grid-template-columns: 4.6fr 4.2fr">
<img src="./assets/chart_bogle.webp" alt="Gain de 10 000 dollars placés 50 ans : 284 570 sans frais, 104 674 avec 2 % de frais"/>
<div class="stack">
<div class="row" style="grid-template-columns: 2.3fr 1.6fr; gap: 24px">
<div class="card center"><p class="stat-xl red">63%</p><p>du gain part dans les frais</p></div>
<img src="./assets/img11.webp" alt="Couverture du livre Common Sense Investing de John Bogle"/>
</div>
<div class="card alt"><p class="gold" style="font-size:28px"><em>"If we pay nothing, we get everything."</em></p><p class="muted small">John C. Bogle, fondateur de Vanguard</p></div>
</div>
</div>

Note: Dans son livre Common Sense Investing, John Bogle prend 10 000 dollars placés 50 ans à 7%, avec 2% de frais annuels. Sans frais, le gain est d'environ 285 000 dollars. Avec les frais, environ 105 000. Les frais ont mangé 63% du gain. L'investisseur apporte 100% du capital, assume 100% des risques, et récupère 37% du gain. Le rendement brut, c'est le marché qui le décide. Le rendement net, c'est vous qui le pilotez.

---

## Lire un vrai contrat : où sont les frais ?

<img src="./assets/img13.webp" alt="Extrait d'un relevé d'assurance vie avec les frais de gestion"/>
<div class="row" style="grid-template-columns: 1fr 1fr 1fr 1fr; gap: 26px">
<div class="card"><p class="green" style="font-size:39px"><strong>2.96%</strong></p><p class="muted small">performance brute</p></div>
<div class="card"><p class="red" style="font-size:39px"><strong>- 1.33%</strong></p><p class="muted small">frais annuels</p></div>
<div class="card"><p class="" style="font-size:39px"><strong>1.63%</strong></p><p class="muted small">performance finale</p></div>
<div class="card"><p class="amber" style="font-size:39px"><strong>45%</strong></p><p class="muted small">du gain absorbé</p></div>
</div>

Note: Voici un extrait réel de relevé d'assurance vie. On vous vend 2.96% de performance brute. Mais il y a 0.33% de frais de gestion de l'actif, dont une partie rétrocédée au vendeur, plus 1% de frais du contrat. Au total 1.33% de frais annuels, et une performance finale de 1.63%. Les frais absorbent 45% du gain. Tout est écrit noir sur blanc, mais qui le lit ? Astuce : faites une photo, donnez-la à un assistant IA et demandez son avis.

---

## Le plan de Mamie pour Marty

<div class="row" style="grid-template-columns: 5.6fr 3.1fr">
<div class="stack" style="gap:14px">
<div class="card middle" style="padding:10px 20px"><span class="icon sm"><img src="./assets/icon_piggy.webp" alt=""/></span><div><p class="cyan"><strong>PEA Jeune</strong></p><p class="small">Une enveloppe fiscale pour les 18-25 ans rattachés au foyer de leurs parents. Accès aux actions.</p></div></div>
<div class="card middle" style="padding:10px 20px"><span class="icon sm"><img src="./assets/icon_bank.webp" alt=""/></span><div><p class="cyan"><strong>Banque en ligne</strong></p><p class="small">Pas de frais de courtage, pas de droits de garde. En agence : jusqu'à 1.2% par ordre.</p></div></div>
<div class="card middle" style="padding:10px 20px"><span class="icon sm"><img src="./assets/icon_globe.webp" alt=""/></span><div><p class="cyan"><strong>ETF capitalisants</strong></p><p class="small">Un panier de centaines de sociétés, frais de 0.05% à 0.5%, dividendes réinvestis.</p></div></div>
<div class="card middle" style="padding:10px 20px"><span class="icon sm"><img src="./assets/icon_chart.webp" alt=""/></span><div><p class="cyan"><strong>80% Monde / 20% Émergents</strong></p><p class="small">Simple, diversifié, sans avoir besoin de choisir les futures pépites.</p></div></div>
</div>
<div class="stack">
<div><img src="./assets/img15.webp" alt="Liste d'ETF éligibles au PEA classés par frais"/><p class="caption">ETF éligibles PEA, classés par frais (JustETF)</p></div>
<div class="card alt middle" style="align-items:flex-start"><span class="icon xs gold"><img src="./assets/icon_warning.webp" alt=""/></span><p class="muted xsmall">Contenu éducatif, pas un conseil en investissement. Risque de perte en capital. Les performances passées ne préjugent pas des performances futures.</p></div>
</div>
</div>

Note: Mise en pratique. Un PEA Jeune, car Marty a 18 ans mais dépend encore du foyer fiscal de ses parents. Dans une banque en ligne, pour éviter frais de courtage et droits de garde. Des ETF capitalisants : un panier de centaines d'actions, des frais très faibles, et les dividendes réinvestis automatiquement pour profiter des intérêts composés. Par exemple 80% sur un ETF Monde et 20% sur un ETF Émergents. Rappel : ceci n'est pas un conseil en investissement.

---

## Le CAGR : entre quand et quand ?

<div class="row" style="grid-template-columns: 5.4fr 3.3fr">
<div><img src="./assets/img17.webp" alt="Cours de l'ETF Amundi MSCI World de 2009 à 2026"/><p class="caption">Amundi MSCI World (CW8), 2009-2026. Source : TradingView</p></div>
<div class="stack">
<div class="card stack" style="gap:6px"><div class="formula" style="font-size:30px; background:none">$$CAGR = \left(\frac{V_f}{V_i}\right)^{\frac{1}{\color{#E14FD7}{n}}} - 1$$</div><p class="muted small center">81.24 vers 708.80 en 17.4 ans</p></div>
<div class="card center"><p class="stat cyan">13.26% / an</p></div>
<div class="card alt"><p class="small"><strong class="gold">Attention : </strong>départ en juin 2009, au fond du krach des <em>subprimes</em>. Pour simuler, on prend une marge de sécurité : 10%</p></div>
</div>
</div>

Note: Le CAGR, c'est le rendement composé équivalent : tout se passe comme si on avait eu un taux constant. Pour cet ETF Monde, de 81.24 en juin 2009 à 708.80 en novembre 2026, on trouve 13.26% par an. Mais la date de départ est juste après le krach de 2008 : on part du sous-sol, la vue du toit est forcément spectaculaire. Retenez : un CAGR dépend énormément des dates. Pour nos simulations on prend 10%, avec une marge de sécurité.

---

## L'ingrédient qui n'est dans aucune formule

<div class="card center" style="padding:44px 24px"><p class="gold" style="font-size:50px; line-height:1.2"><strong><em>Ça monte par l'escalier, ça descend par l'ascenseur</em></strong></p></div>
<div class="row" style="grid-template-columns: 1fr 1fr 1fr; align-items: stretch">
<div class="card stack"><div class="middle"><span class="icon red"><img src="./assets/icon_warning.webp" alt=""/></span><strong style="font-size:28px">-40% en 2008</strong></div><p class="small">Les bourses mondiales ont plongé. Une moyenne de 10% cache des années à -30%.</p></div>
<div class="card stack"><div class="middle"><span class="icon amber"><img src="./assets/icon_screen.webp" alt=""/></span><strong style="font-size:28px">Ne touche à rien</strong></div><p class="small">Vendre en panique transforme une perte sur le papier en perte réelle.</p></div>
<div class="card stack"><div class="middle"><span class="icon green"><img src="./assets/icon_repeat.webp" alt=""/></span><strong style="font-size:28px">Continue d'acheter</strong></div><p class="small">Ceux qui ont tenu, ou continué à investir, ont tout récupéré en quelques années.</p></div>
</div>

Note: C'est le point le plus important de la matinée. Les 10% par an sont une moyenne sur des décennies. Dans la vraie vie il y aura des années à plus 25% et des années à moins 30%. Ceux qui ont tout vendu en mars 2009 ont rendu leur perte définitive. Ceux qui n'ont rien fait, ou qui ont continué à acheter, ont tout récupéré. Le jour où les marchés s'effondrent, la meilleure chose à faire est souvent rien. Les maths, vous les avez. Le sang froid, ça s'apprend.

---

## L'autre ennemi silencieux : l'inflation

<div class="row" style="grid-template-columns: 3.6fr 5.1fr">
<div class="stack">
<img src="./assets/img19.webp" alt="Évolution des prix d'un menu kebab"/>
<div class="card"><p class="gold"><strong>Le menu kebab</strong></p><p class="small">6.50 € en 2020, 11 € en 2026. Avec 20 €, on passe de 3 menus à moins de 2.</p></div>
</div>
<div class="stack">
<div class="card stack" style="gap:4px"><p class="muted small">Euros constants</p><div class="formula" style="font-size:30px; background:none">$$V_{\text{constant}} = \frac{V_{\text{courant}}}{(1+\color{#34D399}{i})^{n}}$$</div><p class="small">À 2% par an, les prix doublent en 35 ans.</p></div>
<div class="card"><div class="formula" style="font-size:30px; background:none">$$\color{#F5B942}{r}_{\text{réel}} = \frac{1+\color{#F5B942}{r}}{1+\color{#34D399}{i}} - 1 \approx \color{#F5B942}{r} - \color{#34D399}{i}$$</div></div>
<div class="row" style="grid-template-columns: 1fr 1fr; gap: 24px">
<div class="card alt"><p class="green" style="font-size:39px"><strong>+7.8%</strong></p><p class="muted xsmall">10% avec 2% d'inflation</p></div>
<div class="card alt"><p class="magenta" style="font-size:39px"><strong>-1.7%</strong></p><p class="muted xsmall">Livret A 1.6%, inflation 3.4%</p></div>
</div>
</div>
</div>

Note: Troisième ennemi : l'inflation. Le menu kebab est passé d'environ 6.50 euros à 11 euros en cinq ans. L'argent n'a pas disparu, mais il achète moins. Pour comparer des montants séparés de plusieurs décennies, on raisonne en euros constants : on divise par 1 plus i puissance n. Et le rendement qui compte, c'est le rendement réel, à peu près r moins i. 10% avec 2% d'inflation, c'est 7.8% réels. Le Livret A à 1.6% avec 3.4% d'inflation, c'est moins 1.7% de pouvoir d'achat par an.

---

## Le PEA de Marty, de 18 à 100 ans

<div class="row" style="grid-template-columns: 5.4fr 3.3fr">
<div><img src="./assets/img21_top.webp" alt="Simulation du PEA de Marty de 18 à 100 ans"/><p class="caption">Rendement 10%, frais 0.2%, inflation 2%, DCA 1% du salaire, retraits 4% par an</p></div>
<div class="stack" style="gap:14px">
<div class="card" style="padding:10px 22px"><p class="" style="font-size:39px"><strong>31 800 €</strong></p><p class="muted xsmall">versés au total (5 500 € + DCA)</p></div>
<div class="card" style="padding:10px 22px"><p class="cyan" style="font-size:39px"><strong>373 k€</strong></p><p class="muted xsmall">capital à 70 ans, en euros d'aujourd'hui</p></div>
<div class="card" style="padding:10px 22px"><p class="gold" style="font-size:39px"><strong>999 € / mois</strong></p><p class="muted xsmall">1er complément net, euros d'aujourd'hui</p></div>
<div class="card alt"><p class="small"><strong class="magenta">Limites : </strong>rendement constant, pas de krach, pas de sécurisation du capital en fin de vie.</p></div>
</div>
</div>

Note: Tout ensemble. De 18 à 23 ans, seuls les 5 500 euros travaillent. De 23 à 70 ans, Marty verse automatiquement 1% de son salaire, soit 25 euros par mois au début. Au total il n'aura versé que 31 800 euros. À 70 ans, son PEA vaut plus d'un million en euros courants, environ 373 000 euros d'aujourd'hui. Ensuite il retire 4% par an : un premier complément d'environ 1 000 euros par mois en euros d'aujourd'hui, après prélèvements sociaux. Attention : simulation sans krach et à rendement constant. Les 4% sont pensés pour résister aux mauvaises années.

---

## Ce qu'il faut retenir

<div class="stack" style="gap:12px">
<div class="card row" style="grid-template-columns: 0.5fr 1.55fr 3.4fr 3fr; gap:18px; align-items:center; padding:10px 20px"><span class="var magenta" style="font-size:46px">n</span><strong>la durée</strong><span class="muted small">Même élasticité que le rendement, et c'est la seule qu'on choisit</span><span class="small">Commencer à 18 ans, pas à 40</span></div>
<div class="card row" style="grid-template-columns: 0.5fr 1.55fr 3.4fr 3fr; gap:18px; align-items:center; padding:10px 20px"><span class="var gold" style="font-size:46px">r</span><strong>le rendement net</strong><span class="muted small">Le brut se subit, les frais se choisissent</span><span class="small">Banque en ligne, ETF capitalisants, PEA</span></div>
<div class="card row" style="grid-template-columns: 0.5fr 1.55fr 3.4fr 3fr; gap:18px; align-items:center; padding:10px 20px"><span class="var cyan" style="font-size:46px">M</span><strong>le montant</strong><span class="muted small">Effet linéaire, mais il s'additionne chaque mois</span><span class="small">5 500 € + DCA automatique de 1% du salaire</span></div>
<div class="card row" style="grid-template-columns: 0.5fr 1.55fr 3.4fr 3fr; gap:18px; align-items:center; padding:10px 20px"><span class="var green" style="font-size:46px">i</span><strong>l'inflation</strong><span class="muted small">Elle ne se pilote pas, il faut la battre</span><span class="small">Raisonner en euros constants et en rendement réel</span></div>
</div>
<div class="card accent"><p style="font-size:32px">Et la ligne qu'aucune formule ne contient : <strong>le sang froid.</strong></p></div>

Note: Bilan. La même exponentielle travaille pour vous avec les intérêts composés, et contre vous avec les frais et l'inflation. La durée : même effet relatif que le rendement, mais c'est la seule qu'on choisit, donc on commence tôt. Le rendement net : on réduit les frais. Le montant : effet linéaire, mais un petit versement automatique chaque mois fait la différence. L'inflation : il faut la battre. Et surtout, le sang froid : le jour où tout s'effondre, on ne touche à rien. Le notebook Python est en lien sous la vidéo. Merci et à bientôt.
