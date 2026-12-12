---
title: Derniers articles
layout: default
lang: fr
nav_exclude: true
permalink: /derniers_articles/
description: "Les derniers articles publiés sur 40tude.fr, du plus récent au plus ancien : Rust, Python, C++, maths, Windows, Linux, ML, moto et snowboard."
latest_count: 20    # number of articles listed; change it here only, the home page link label reads it too
date:               2026-12-12 12:00:00
last_modified_date: 2026-12-12 16:20:08
---

{% comment %}
  The `latest_count` most recently created articles (front matter `date`), same
  cards as the home page. Unlike "Publiés récemment" on the home page, no
  de-duplication by folder or series: every episode of a series is listed.
  Card data = home/article_info.html, card markup = home/article_card.html,
  styles = "Home page" block in _sass/custom/custom.scss.
{% endcomment %}
{% comment %}
  Title and lead in raw HTML, without id: Just the Docs' heading anchors would
  otherwise copy the h1 id into every card h3 (see the home page, same reason).
{% endcomment %}
{%- include home/articles.html -%}

<h1>Les {{ page.latest_count }} derniers articles</h1>

<p class="lead">Du plus récent au plus ancien, toutes catégories confondues. Pour le reste, il y a les catégories dans le menu et la recherche en haut de page.</p>

<ul class="home-cards">
{%- comment -%} Nil dates sorted first, so last after reverse {%- endcomment -%}
{%- assign latest_sorted = home_articles | sort: 'date', 'first' | reverse -%}
{%- for latest_p in latest_sorted limit: page.latest_count -%}
  {%- include home/article_info.html p=latest_p created=true -%}
  {%- include home/article_card.html -%}
{%- endfor -%}
</ul>
