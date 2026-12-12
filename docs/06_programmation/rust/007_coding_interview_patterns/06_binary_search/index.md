---
layout: default
lang: en-US
title: "Chapter 06 - Binary Search"
description: "Binary search in Rust: halve the search space at each step, search on the answer, avoid usize underflow, and my 9 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_06.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 06 - Binary Search
{: .no_toc }

Halve the search space at every step. It works on sorted arrays, and on any question whose answer is monotonic.
{: .lead }

<div align="center">
<img src="../assets/chap_06.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 06 label, the chapter on binary search" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 6 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

Binary search keeps two bounds and looks at the middle. Depending on the value found there, it throws away half of the search space. After $$\log_2 n$$ steps, one candidate is left. The real power shows when we search on the answer rather than in an array: in Cutting Wood, we look for the highest cutting height that still yields enough wood, because "enough wood" is true up to a point and false after it.

The chapter also has an [introduction page]({%link docs/06_programmation/rust/007_coding_interview_patterns/06_binary_search/101_introduction.md%}) with my notes on the key ideas and a checklist.

## When to reach for it

* The input is sorted, even partially (rotated array, sorted matrix).
* We look for the first or last position that satisfies a condition, or an insertion index.
* The question reads "the largest (or smallest) value such that...": search on the answer.

## In Rust

* Compute the middle with `left + (right - left) / 2`, and watch `mid - 1` when `mid == 0` on `usize`.
* The standard library already has `slice::binary_search`, which returns `Err(index)` with the insertion index, and `partition_point` for the first element that breaks a [predicate]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#predicates).
* Decide the loop condition (`<` or `<=`) and the update (`mid` or `mid + 1`) together: the checklist of the introduction page is there for that.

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
