---
title: 40tude.fr
lang: fr
layout: home
# nav_order: 1
nav_exclude: true
# jekyll-seo-tag: the home page is a site, not an article (og:type, JSON-LD @type)
seo:
  type: WebSite
date:               2024-12-25 12:00:00 +0000
last_modified_date: 1964-02-25 11:14:06
---

{% comment %}
  Home page: header + "À découvrir" (random) + "Publiés récemment" + "Mis à jour récemment".
  "Publiés récemment" links to derniers_articles.md (its `latest_count` gives the label).
  4 cards per section. "À découvrir" count is also NB in assets/js/home.js.
  - Articles = home/articles.html (pages under docs/ with a parent, no index.md).
  - Card data = home/article_info.html, card markup = home/article_card.html.
  - Styles: "Home page" block in _sass/custom/custom.scss.
  - assets/js/home.js redraws "À découvrir" on every visit from /articles.json;
    the build-time draw below is what visitors without JS get.
  Liquid comments like this one are stripped at build time: nothing reaches the HTML.
{% endcomment %}
{%- include home/articles.html -%}
{%- assign home_tops = site.pages | where: "name", "index.md" | where_exp: "c", "c.path contains 'docs/'" | where_exp: "c", "c.parent == nil" -%}

<header class="home-hero">
  <h1>40tude<span>.fr</span></h1>
  <p>Notes, tutos et retours d'expérience : Rust, Python, C++, maths, Windows, Linux, ML, moto sur circuit et snowboard.</p>
  <div class="home-stats">
    <span><b>{{ home_articles.size }}</b> articles</span>
    <span><b>{{ home_tops.size }}</b> catégories</span>
    <span><a href="{% link a_propos.md %}">À propos du site</a></span>
    <span><a href="https://github.com/40tude/40tude.github.io/discussions" target="_blank">Commentaires</a></span>
  </div>
</header>

<section class="home-section">
  <div class="home-section-head">
    <h2>À découvrir</h2>
    <button class="home-reroll" id="home-reroll" type="button" title="Afficher 4 autres articles au hasard" hidden>
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m18 14 4 4-4 4"/><path d="m18 2 4 4-4 4"/><path d="M2 18h1.973a4 4 0 0 0 3.3-1.7l5.454-7.6a4 4 0 0 1 3.3-1.7H22"/><path d="M2 6h1.972a4 4 0 0 1 3.096 1.466"/><path d="M22 18h-6.041a4 4 0 0 1-3.3-1.8l-.359-.45"/></svg>
      Autre sélection
    </button>
  </div>
  <ul class="home-cards" id="home-random" data-src="{{ '/articles.json' | relative_url }}">
  {%- comment -%} Build-time draw: 4 top-level categories, one article in each (folder docs/<category>/) {%- endcomment -%}
  {%- assign home_draw = home_tops | sample: 4 -%}
  {%- for home_cat in home_draw -%}
    {%- assign home_cat_dir = home_cat.path | remove: 'index.md' -%}
    {%- assign home_pick = home_articles | where_exp: "p", "p.path contains home_cat_dir" | sample -%}
    {%- if home_pick -%}
      {%- include home/article_info.html p=home_pick -%}
      {%- include home/article_card.html -%}
    {%- endif -%}
  {%- endfor -%}
  </ul>
</section>

{%- comment -%}
  home_seen: ai_group values already shown, shared by the two sections below so a
  folder or series listed in "Publiés récemment" is not repeated in "Mis à jour".
{%- endcomment -%}
{%- assign home_seen = '' | split: '' -%}

<section class="home-section">
  {%- assign home_latest = site.pages | where: "name", "derniers_articles.md" | first -%}
  <div class="home-section-head">
    <h2>Publiés récemment</h2>
    <a class="home-more" href="{{ home_latest.url | relative_url }}">Les {{ home_latest.latest_count }} derniers <span aria-hidden="true">→</span></a>
  </div>
  <ul class="home-cards">
  {%- comment -%}
    4 most recently created articles (front matter `date`), one per folder or series
    (ai_group): for a series, its newest episode. Nil dates sorted first, so last after reverse.
  {%- endcomment -%}
  {%- assign home_sorted = home_articles | sort: 'date', 'first' | reverse -%}
  {%- assign home_n = 0 -%}
  {%- for home_p in home_sorted -%}
    {%- include home/article_info.html p=home_p created=true -%}
    {%- if home_seen contains ai_group -%}{%- continue -%}{%- endif -%}
    {%- assign home_seen = home_seen | push: ai_group -%}
    {%- include home/article_card.html -%}
    {%- assign home_n = home_n | plus: 1 -%}
    {%- if home_n == 4 -%}{%- break -%}{%- endif -%}
  {%- endfor -%}
  </ul>
</section>

<section class="home-section">
  <div class="home-section-head"><h2>Mis à jour récemment</h2></div>
  <ul class="home-cards">
  {%- comment -%}
    4 most recently modified articles (last_modified_date, set by the pre-commit hook),
    one per folder or series (ai_group), so a multi-part article shows up once,
    skipping those already in "Publiés récemment".
  {%- endcomment -%}
  {%- assign home_sorted = home_articles | sort: 'last_modified_date' | reverse -%}
  {%- assign home_n = 0 -%}
  {%- for home_p in home_sorted -%}
    {%- include home/article_info.html p=home_p -%}
    {%- if home_seen contains ai_group -%}{%- continue -%}{%- endif -%}
    {%- assign home_seen = home_seen | push: ai_group -%}
    {%- include home/article_card.html -%}
    {%- assign home_n = home_n | plus: 1 -%}
    {%- if home_n == 4 -%}{%- break -%}{%- endif -%}
  {%- endfor -%}
  </ul>
</section>

<script src="{{ '/assets/js/home.js' | relative_url }}" defer></script>
