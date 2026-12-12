---
layout: default
lang: en-US
title: "Chapter 03 - Linked Lists"
description: "Linked lists in Rust: pointer rewiring, dummy nodes, and why ownership makes this chapter harder in Rust. Links to my 8 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_03.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 03 - Linked Lists
{: .no_toc }

Every linked list problem is about rewiring pointers without losing a node. In Rust, it is also about ownership.
{: .lead }

<div align="center">
<img src="../assets/chap_03.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 03 label, the chapter on linked lists" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 3 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

A linked list is a chain of nodes, each one pointing to the next. Reversing a list, removing a node or detecting an intersection all come down to changing a few `next` pointers in the right order. Two classic tricks: a dummy node in front of the head, which removes the special cases, and two pointers kept a fixed distance apart, which finds the kth node from the end in one pass.

The chapter also has an [introduction page]({%link docs/06_programmation/rust/007_coding_interview_patterns/03_linked_lists/47_introduction.md%}) with my notes on the key ideas and a checklist.

## When to reach for it

* Reversal, removal, merging or reordering of nodes.
* We need the kth node from the end, or the node where two lists meet.
* A cache must evict the least recently used item: hash map plus doubly linked list (LRU cache).

## In Rust

* A singly linked list is usually `Option<Box<ListNode>>`. `Option::take()` moves a node out and leaves `None` behind: it is the key to most rewiring.
* As soon as two owners point to the same node (doubly linked list, intersection), we need `Rc<RefCell<Node>>`, and `Weak` for back pointers.
* Expect to fight the borrow checker here more than anywhere else in the book. It is normal, and instructive.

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
