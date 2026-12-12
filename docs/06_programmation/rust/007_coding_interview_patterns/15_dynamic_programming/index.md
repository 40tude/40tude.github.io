---
layout: default
lang: en-US
title: "Chapter 15 - Dynamic Programming"
description: "Dynamic programming in Rust: overlapping subproblems, memoization vs tables, reducing space, and my 9 solved problems from knapsack to LCS."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_15.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 15 - Dynamic Programming
{: .no_toc }

When the same subproblems come back again and again, compute each one once and store the result.
{: .lead }

<div align="center">
<img src="../assets/chap_15.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 15 label, the chapter on dynamic programming" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 15 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

Dynamic programming applies when the answer to a problem is built from the answers to smaller versions of the same problem, and those smaller versions overlap. Top-down, we write the natural recursion and memoize it. Bottom-up, we fill a table from the smallest cases. Very often, only the previous row or the two previous values are needed, and the memory drops from $$O(n^2)$$ to $$O(n)$$, or from $$O(n)$$ to $$O(1)$$.

## When to reach for it

* Count the number of ways to do something.
* Minimum or maximum cost under constraints.
* "Longest" subsequence or substring, and choices to take or leave items (knapsack).

## In Rust

* `vec![vec![0; cols + 1]; rows + 1]` builds a table with an extra row and column for the base cases.
* Using `i32::MAX` as "impossible" breaks on `+ 1`: use `saturating_add`, or `Option<i32>`.
* For memoization, a `Vec<Option<T>>` indexed by the state is faster and simpler than a `HashMap` when the state is a small integer.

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
