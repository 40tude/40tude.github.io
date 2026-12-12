---
layout: default
lang: en-US
title: "Chapter 17 - Sort and Search"
description: "Sorting and searching in Rust: merge sort, quicksort, quickselect for the kth largest, three-way partitioning, and my 4 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_17.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 17 - Sort and Search
{: .no_toc }

Knowing how the classic sorts work, and when not to sort at all.
{: .lead }

<div align="center">
<img src="../assets/chap_17.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 17 label, the chapter on sort and search" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 17 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

Merge sort is stable and $$O(n \log n)$$ in every case, and it is the natural choice for a linked list. Quicksort sorts in place and is fast on average. Quickselect, its little brother, finds the kth largest element in $$O(n)$$ on average without sorting the whole array. Three-way partitioning (the Dutch national flag) sorts an array of three distinct values in a single pass.

## When to reach for it

* Sort a linked list, or implement a sort without the standard library.
* Find the kth largest or smallest element.
* An array with very few distinct values.

## In Rust

* `sort` is stable (merge based), `sort_unstable` is usually faster and sorts in place.
* `select_nth_unstable(k)` is quickselect, ready to use.
* `slice.swap(i, j)` and `split_at_mut` are the tools of in-place partitioning.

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
