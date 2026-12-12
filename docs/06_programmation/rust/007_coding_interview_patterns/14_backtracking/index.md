---
layout: default
lang: en-US
title: "Chapter 14 - Backtracking"
description: "Backtracking in Rust: build candidates step by step, explore, undo, prune. Permutations, subsets, N queens, and my 5 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_14.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 14 - Backtracking
{: .no_toc }

Choose, explore, undo. Backtracking builds every candidate one step at a time and gives up as soon as a path cannot succeed.
{: .lead }

<div align="center">
<img src="../assets/chap_14.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 14 label, the chapter on backtracking" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 14 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

A backtracking [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) adds one element to the current candidate, [calls]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) itself to go deeper, then removes the element to try the next option. Without pruning, it enumerates everything; with good pruning (a queen already attacked, a sum already too large), whole branches are skipped. The result size is often exponential, so the goal is to avoid useless work, not to reach a polynomial time.

## When to reach for it

* "All" permutations, subsets or combinations.
* Placement puzzles: N queens, Sudoku.
* Building strings from choices, like phone keypad letters.

## In Rust

* Pass the current candidate as `&mut Vec<T>`: `push` before the recursive call, `pop` after it.
* Push `candidate.clone()` into the results: the candidate itself keeps changing.
* A `Vec<bool>` of used elements is cheaper than searching the candidate for every check.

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
