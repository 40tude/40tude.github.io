---
layout: default
lang: en-US
title: "Chapter 16 - Greedy"
description: "Greedy algorithms in Rust: take the locally best choice and never look back, when it works, how to trust it, and my 3 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_16.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 16 - Greedy
{: .no_toc }

Take the best choice right now and never come back to it. Simple to code, harder to trust.
{: .lead }

<div align="center">
<img src="../assets/chap_16.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 16 label, the chapter on greedy" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 16 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

A greedy algorithm makes the locally optimal choice at each step: jump as far as possible, start after the station where the tank went negative, give one more candy than the neighbor. The code is short and usually $$O(n)$$. The difficulty is elsewhere: a greedy choice is only correct when we can argue that it never prevents the optimal solution. When no such argument exists, dynamic programming is often the safer route.

## When to reach for it

* A single pass seems enough, and earlier choices never need to be revised.
* Reachability or minimum number of steps (jump game).
* Constraints with neighbors that can be satisfied in two passes, left to right then right to left.

## In Rust

* `iter().enumerate()` gives index and value together; `.rev()` makes the second pass trivial.
* Keep running values in plain variables: greedy algorithms rarely need more than a few of them.
* Write a brute force version first on small inputs and compare: it is the cheapest way to catch a wrong greedy idea.

## Problems in this chapter

{%- assign cip_probs = site.pages | where: "dir", page.dir | where_exp: "p", "p.name != 'index.md'" | sort: "title" -%}
{%- for p in cip_probs -%}{%- unless p.title contains 'bonus' %}
* [{{ p.title }}]({{ p.url | relative_url }}): {{ p.description }}
{%- endunless -%}{%- endfor -%}
{%- for p in cip_probs -%}{%- if p.title contains 'bonus' %}
* [{{ p.title }}]({{ p.url | relative_url }}): {{ p.description }}
{%- endif -%}{%- endfor %}

## Other chapters

All the chapters, with every problem, are listed on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}).
