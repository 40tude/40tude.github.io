---
layout: default
lang: en-US
title: "Chapter 12 - Tries"
description: "Tries in Rust: prefix trees for words, insert and search in O(length), wildcard search, word search on a board. Links to my 3 solved problems."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/chap_12.webp
parent: "Coding Interview Patterns in Rust"
nav_exclude: true
math: mathjax
date:               2026-12-01 10:00:00
last_modified_date: 2026-12-12 22:16:39
---

# Chapter 12 - Tries
{: .no_toc }

A tree of characters where words share their prefixes. Search time depends on the length of the word, not on the size of the dictionary.
{: .lead }

<div align="center">
<img src="../assets/chap_12.webp" alt="Coding Interview Patterns book cover with the Rust logo and a CHAP 12 label, the chapter on tries" width="300" loading="lazy"/>
</div>

This page is the entry point of chapter 12 of my Rust solutions to the book *Coding Interview Patterns*. It sums up the pattern in a few lines, then lists the problems of the chapter. As explained on the [series page]({%link docs/06_programmation/rust/007_coding_interview_patterns/index.md%}), the detailed explanations of the [algorithms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm) are in the book.

## The idea

Each node of a trie has one child per possible next character and a flag that marks the end of a word. Inserting or looking up a word walks down one node per character. Since common prefixes are stored once, a trie can prune a search as soon as a prefix leads nowhere, which is what makes Find All Words on a Board fast.

## When to reach for it

* Prefix questions: autocomplete, "starts with".
* Dictionaries with wildcard search.
* Searching many words at once on a grid, combined with backtracking.

## In Rust

* Children can be a `HashMap<char, TrieNode>` (any alphabet) or `[Option<Box<TrieNode>>; 26]` (lowercase letters).
* With `#[derive(Default)]` on the node, `node.children.entry(c).or_default()` walks and creates in one line.
* Walk the trie iteratively with a `&mut` cursor: it is simpler than a recursive insert in Rust.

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
