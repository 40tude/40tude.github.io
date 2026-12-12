---
layout: default
lang: en-US
title: "Chapter 19 - Math and Geometry"
description: "Math and geometry in Rust: matrix traversal, integer overflow, slopes with GCD instead of floats, the Josephus problem, and 5 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_19.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 19 - Math and Geometry
{: .no_toc }

Careful arithmetic and careful boundaries. No new data structure, but plenty of traps.
{: .lead }

<div align="center">
<img src="../assets/chap_19.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 19 label, the chapter on math and geometry" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 19 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

These problems do not share one algorithm. Some are simulations with shrinking boundaries (spiral traversal). Some are about arithmetic limits (reversing a 32-bit integer without overflow). Some replace floating point with exact integers, like representing a slope by a pair reduced with the GCD to count collinear points. Others hide a recurrence, like the Josephus problem.

## When to reach for it

* Matrix traversals with boundaries that move.
* Results that may not fit in the integer type.
* Geometry where floating point comparisons would be fragile.

## In Rust

* `checked_mul` and `checked_add` return `None` on overflow instead of wrapping or panicking.
* The standard library has no `gcd`: a three-line recursive [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) does the job.
* A `HashMap<(i32, i32), usize>` keyed on the reduced slope counts the points on each line.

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
