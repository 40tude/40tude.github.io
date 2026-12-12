---
layout: default
lang: en-US
title: "Chapter 09 - Intervals"
description: "Intervals in Rust: sort then sweep, merge overlapping ranges, count overlaps with start and end events, and my 3 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_09.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 09 - Intervals
{: .no_toc }

Sort the intervals, then sweep them from left to right. Most interval problems end up there.
{: .lead }

<div align="center">
<img src="../assets/chap_09.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 09 label, the chapter on intervals" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 9 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

Once the intervals are sorted by start, two consecutive intervals overlap if the second one starts before the first one ends. Merging, intersecting or counting overlaps then takes one pass. To know how many intervals overlap at the busiest moment, split every interval into a start event and an end event, sort the events, and count.

## When to reach for it

* Meetings, bookings, time ranges, schedules.
* Merge, intersect or count overlapping ranges.
* The maximum number of things happening at the same time.

## In Rust

* `intervals.sort_by_key(|i| i.0)` sorts by start; tuples also compare lexicographically with a plain `sort`.
* With half-open intervals, an end and a start at the same time do not overlap: process the end event first.
* A small struct with `#[derive(Debug, Clone, Copy)]` reads better than `(i32, i32)` once the code grows.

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
