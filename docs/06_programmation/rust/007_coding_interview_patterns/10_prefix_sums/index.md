---
layout: default
lang: en-US
title: "Chapter 10 - Prefix Sums"
description: "Prefix sums in Rust: precompute running sums to answer any range sum in O(1), count subarrays with a hash map, and my 4 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_10.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 10 - Prefix Sums
{: .no_toc }

Precompute running sums once, then answer any range sum in constant time.
{: .lead }

<div align="center">
<img src="../assets/chap_10.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 10 label, the chapter on prefix sums" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 10 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

With `prefix[i]` the sum of the first `i` elements, the sum between two indexes is a single subtraction. Combined with a hash map of the prefix sums already seen, it counts the subarrays that sum to k in one pass. The same idea works with products: prefix and suffix products give the product of all the other elements without division.

The chapter also has an [introduction page]({%link docs/06_programmation/rust/007_coding_interview_patterns/10_prefix_sums/175_intro.md%}) with my notes on the key ideas and a checklist.

## When to reach for it

* Many range sum queries on the same array.
* Count or find subarrays whose sum equals a target.
* "Product of all elements except the current one" questions.

## In Rust

* A prefix array of length `n + 1` that starts with `0` removes the special case of ranges starting at index 0.
* `iter().scan(0, |acc, &x| { *acc += x; Some(*acc) })` builds the running sums.
* Use `i64` for the sums when the inputs are `i32`: sums overflow long before single values do.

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
