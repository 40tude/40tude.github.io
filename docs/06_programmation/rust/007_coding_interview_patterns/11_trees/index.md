---
layout: default
lang: en-US
title: "Chapter 11 - Trees"
description: "Binary trees in Rust: depth-first recursion, breadth-first levels, binary search trees, and Rc RefCell nodes. Links to my 13 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_11.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 11 - Trees
{: .no_toc }

Most tree problems are solved in two ways: recursion that goes deep first, or a queue that goes level by level.
{: .lead }

<div align="center">
<img src="../assets/chap_11.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 11 label, the chapter on trees" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 11 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

With a depth-first search, we solve the problem for the left and right subtrees, then combine the two answers at the current node: height, balance, maximum path. With a breadth-first search, a queue visits the tree level by level: rightmost nodes, widest level. In a binary search tree, an in-order traversal visits the values in sorted order.

The chapter also has an [introduction page]({%link docs/06_programmation/rust/007_coding_interview_patterns/11_trees/189_intro.md%}) with my notes on the key ideas and a checklist.

## When to reach for it

* Height, balance, symmetry, paths: think depth-first recursion.
* Anything "per level": think breadth-first with a queue.
* A binary search tree: use its ordering to skip whole subtrees.

## In Rust

* Nodes are often `Option<Rc<RefCell<TreeNode>>>`, LeetCode style: `borrow()` to read, `borrow_mut()` to modify, `Rc::clone` to share.
* `std::collections::VecDeque` is the queue of the breadth-first search.
* A recursive helper that returns a tuple (for example height and balanced) avoids visiting the same subtree twice.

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
