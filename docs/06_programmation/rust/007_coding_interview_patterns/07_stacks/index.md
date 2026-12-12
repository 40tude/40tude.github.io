---
layout: default
lang: en-US
title: "Chapter 07 - Stacks"
description: "Stacks in Rust: last in, first out, matching parentheses, monotonic stacks for the next larger element, and my 6 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_07.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 07 - Stacks
{: .no_toc }

Last in, first out. A stack remembers what we must come back to, in reverse order.
{: .lead }

<div align="center">
<img src="../assets/chap_07.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 07 label, the chapter on stacks" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 7 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

A stack is the right tool when the most recent pending item is the next one to handle: an opening bracket waiting for its closing one, an operand waiting for its operator. A monotonic stack, whose values stay sorted, finds the next larger element of every item in a single pass, in $$O(n)$$ instead of $$O(n^2)$$.

## When to reach for it

* Nested structures and matching pairs: parentheses, tags, [expressions]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#expressions).
* "Next larger" or "next smaller" element questions.
* Repeated removal of adjacent items, undo operations, or a queue built from two stacks.

## In Rust

* A `Vec` is the stack: `push`, `pop` and `last`. `pop` returns an `Option`, so an unbalanced expression shows up as `None`, not as a crash.
* For a double-ended queue (maximums of a sliding window), use `std::collections::VecDeque`.
* Store indexes rather than values in a monotonic stack: the value is one lookup away, the position is not.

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
