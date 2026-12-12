---
layout: default
lang: en-US
title: "Chapter 05 - Sliding Windows"
description: "Sliding windows in Rust: grow and shrink a window over contiguous elements instead of recomputing, when to use it, and 3 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_05.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 05 - Sliding Windows
{: .no_toc }

A window that slides over the array, growing on the right and shrinking on the left, instead of recomputing every subarray from scratch.
{: .lead }

<div align="center">
<img src="../assets/chap_05.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 05 label, the chapter on sliding windows" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 5 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

We keep a window `[left, right]` over contiguous elements, plus some state about its content (a sum, counts of characters). The right edge moves forward at every step. When the window breaks the constraint, the left edge moves forward until it is valid again. Each element enters and leaves the window once, so $$O(n)$$ instead of the $$O(n^2)$$ of every substring.

## When to reach for it

* The question is about a contiguous substring or subarray.
* We want the longest, the shortest, or the number of windows that respect a constraint.
* The window has a fixed size (anagrams of a given word) or a dynamic one (longest substring without repeated characters).

## In Rust

* For lowercase English letters, a `[usize; 26]` indexed by `(b - b'a') as usize` beats a `HashMap`, and two such arrays compare with `==`.
* Work on bytes (`s.as_bytes()`), not on `chars()`, when the alphabet is ASCII.
* For a general alphabet, `HashMap<char, usize>` or `HashSet<char>` hold the window state.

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
