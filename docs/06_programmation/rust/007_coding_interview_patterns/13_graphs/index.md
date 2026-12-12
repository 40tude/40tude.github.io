---
layout: default
lang: en-US
title: "Chapter 13 - Graphs"
description: "Graphs in Rust: adjacency lists, BFS and DFS, topological sort, union-find, Dijkstra and minimum spanning trees. Links to my 11 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_13.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 13 - Graphs
{: .no_toc }

Nodes, edges, and a visited set. Behind the variety of graph problems, a handful of algorithms come back again and again.
{: .lead }

<div align="center">
<img src="../assets/chap_13.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 13 label, the chapter on graphs" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 13 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

A graph is stored as an adjacency list. Depth-first and breadth-first searches explore it with a visited set; breadth-first search also gives the shortest path when edges have no weight. A grid is a graph too, each cell linked to its neighbors. Beyond that, a few classics: topological sort for prerequisites, union-find for merging communities, Dijkstra for weighted shortest paths, and a minimum spanning tree to connect points at the lowest cost.

The chapter also has an [introduction page]({%link docs/06_programmation/rust/007_coding_interview_patterns/13_graphs/247_introduction.md%}) with my notes on the key ideas and a checklist.

## When to reach for it

* Islands, regions, infections spreading on a grid.
* Shortest path or minimum number of steps.
* Dependencies, ordering, cycles, connected components.

## In Rust

* `Vec<Vec<usize>>` is a simple adjacency list, `Vec<bool>` a visited set.
* On a grid, compute neighbors with signed offsets and check the bounds before converting back to `usize`.
* Dijkstra uses `BinaryHeap<Reverse<(u32, usize)>>` to always pop the closest node first.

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
