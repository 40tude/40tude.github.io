---
layout: default
lang: en-US
title: "Chapter 02 - Hash Maps and Hash Sets"
description: "Hash maps and hash sets in Rust: trade memory for speed with O(1) lookups, when to use them, entry API tips, and my 5 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_02.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 02 - Hash Maps and Hash Sets
{: .no_toc }

When we keep asking "have I already seen this value?", a hash map or a hash set answers in constant time.
{: .lead }

<div align="center">
<img src="../assets/chap_02.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 02 label, the chapter on hash maps and hash sets" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 2 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

We trade memory for time. Instead of scanning the array again for every element, we remember what we have seen in a structure with $$O(1)$$ average lookup. For the unsorted pair sum, we store each number and look for its complement. A set answers membership questions; a map also stores something about each key: a count, an index, a list.

## When to reach for it

* We need to know if a value was already seen, or how many times.
* The input is unsorted and sorting it would cost $$O(n \log n)$$ or destroy the original indexes.
* We must detect duplicates, group items, or check constraints row by row (Sudoku).

## In Rust

* `*map.entry(key).or_insert(0) += 1` counts occurrences in one line.
* `HashSet::insert` returns `false` when the value is already there: a free duplicate check.
* Keys must implement `Hash` and `Eq`, so `f64` cannot be a key. And the iteration order is not deterministic: sort the output before comparing it in a test.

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
