---
layout: default
lang: en-US
title: "Chapter 01 - Two Pointers"
description: "Two pointers in Rust: replace nested loops with two indexes that move through the array, when to use the pattern, and my 6 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_01.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 01 - Two Pointers
{: .no_toc }

Two indexes walking through the same array instead of two nested loops. One of the simplest patterns, and one of the most rewarding.
{: .lead }

<div align="center">
<img src="../assets/chap_01.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 01 label, the chapter on two pointers" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 1 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

Testing every pair with two nested loops costs $$O(n^2)$$. With two pointers, we keep two indexes and move one of them at each step, based on what we just saw. Most of the time they start at both ends of a sorted array and move inward. Sometimes they both go forward, one reading and one writing. Either way, every element is visited once: $$O(n)$$ time and $$O(1)$$ extra space.

## When to reach for it

* The input is sorted, or sorting it first is acceptable, and we look for a pair or a triplet.
* We compare elements from both ends: palindromes, containers, mirrored structures.
* We must rearrange an array in place, like moving all the zeros to the end.

## In Rust

* Indexes are `usize`: `right -= 1` when `right == 0` panics in debug builds. Check the loop condition (`while left < right`) before moving.
* `nums.swap(i, j)` swaps two elements of a slice without fighting the borrow checker.
* For strings, work on `s.as_bytes()`: indexing a `&str` by position is not allowed, bytes are.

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
