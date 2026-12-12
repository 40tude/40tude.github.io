---
layout: default
lang: en-US
title: "Chapter 08 - Heaps"
description: "Heaps in Rust: BinaryHeap, min-heaps with Reverse, top k elements, merging sorted lists, running median. Links to my 4 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_08.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 08 - Heaps
{: .no_toc }

A heap always knows its largest (or smallest) element. Insertion and removal cost $$O(\log n)$$.
{: .lead }

<div align="center">
<img src="../assets/chap_08.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 08 label, the chapter on heaps" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 8 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

A heap is a priority queue. To keep the k best items of a stream, we keep a heap of size k and drop the worst one each time it overflows. To merge k sorted lists, a heap holds the current head of each list. To follow the median of a stream, two heaps hold the lower half and the upper half.

## When to reach for it

* Top k, k most frequent, kth largest questions.
* Merging several sorted sources.
* Data that arrives as a stream, where sorting everything again is not an option.

## In Rust

* `std::collections::BinaryHeap` is a max-heap. Wrap values in `std::cmp::Reverse` to get a min-heap.
* To order by a key, push tuples such as `(frequency, Reverse(word))`, or implement `Ord` on a small struct.
* `f64` does not implement `Ord`, so it cannot go into a `BinaryHeap` directly.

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
