---
layout: default
lang: en-US
title: "Chapter 18 - Bit Manipulation"
description: "Bit manipulation in Rust: AND, OR, XOR and shifts, clearing the lowest set bit, masks, count_ones, and my 4 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_18.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 18 - Bit Manipulation
{: .no_toc }

A few operators on bits replace loops, sets and extra memory.
{: .lead }

<div align="center">
<img src="../assets/chap_18.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 18 label, the chapter on bit manipulation" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 18 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

Bit tricks rely on a handful of identities. `x & (x - 1)` clears the lowest set bit. `x ^ x` is zero, so XOR-ing every number of an array leaves only the one that appears once. Masks such as `0x5555_5555` select the even bits, `0xAAAA_AAAA` the odd ones, and shifts move them into place.

The chapter also has an [introduction page]({%link docs/06_programmation/rust/007_coding_interview_patterns/18_bit_manipulation/393_introduction.md%}) with my notes on the key ideas and a checklist.

## When to reach for it

* Counting set bits, parity, powers of two.
* Finding the element that appears once among pairs.
* Swapping, reversing or extracting bits.

## In Rust

* `count_ones`, `leading_zeros` and `trailing_zeros` are built into every integer type.
* Work on unsigned types (`u32`): shifts and masks on signed values are a trap.
* Shifting by the width of the type or more panics in debug builds: `1u32 << 32` is an error, not zero.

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
