---
layout: default
lang: en-US
title: "Chapter 04 - Fast and Slow Pointers"
description: "Fast and slow pointers in Rust: Floyd's cycle detection, the middle of a list, implicit sequences like happy numbers. Links to 3 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_04.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 04 - Fast and Slow Pointers
{: .no_toc }

Two pointers moving at different speeds. If they meet, there is a cycle. When the fast one reaches the end, the slow one is halfway.
{: .lead }

<div align="center">
<img src="../assets/chap_04.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 04 label, the chapter on fast and slow pointers" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 4 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

The slow pointer moves one step at a time, the fast one two steps. On a list with a cycle, the fast pointer eventually catches up with the slow one: this is Floyd's cycle detection, in $$O(n)$$ time and $$O(1)$$ space, without storing visited nodes. On a list without a cycle, when the fast pointer reaches the end, the slow pointer stands in the middle.

## When to reach for it

* Detect a cycle in a linked list, or in any sequence where each value determines the next one.
* Find the middle of a list in a single pass.
* The "list" may be implicit: for happy numbers, the next node is the sum of the squares of the digits.

## In Rust

* With `Option<Box<Node>>`, two cursors are only possible with shared references: walk with `as_ref()` and `as_deref()`.
* A real cycle needs shared ownership, hence `Rc<RefCell<Node>>`, and `Rc::ptr_eq` to compare nodes by identity, not by value.
* On implicit sequences, there is no list at all: two variables and a `next(n)` [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) are enough.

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
