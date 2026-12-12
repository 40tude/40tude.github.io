---
layout: default
lang: en-US
title: "Coding Interview Patterns in Rust"
description: "My Rust solutions to every problem of the book Coding Interview Patterns, bonus included: 19 chapters, from two pointers to dynamic programming."
image: docs/06_programmation/rust/007_coding_interview_patterns/assets/book_cover.webp
parent: "Rust"
has_toc: false   # the Just the Docs auto list of children (127 flat links) duplicates "All chapters and problems"
# math: mathjax
date:               2025-06-22 15:00:00 +0000
last_modified_date: 1964-02-25 15:00:00 +0000   # Ne tient pas compte de cette page dans les pages récemment mises à jour car la vignette ne s'affiche pas bien
# last_modified_date: 2025-11-19 11:00:00 +0000
nav_order: 900
permalink: /coding_interview_patterns/
---

# Coding Interview Patterns in Rust

My solutions in **Rust** for all the problems in the book : ISBN-10: [1736049135](https://amzn.eu/d/e3MFYEf)
* Including Bonus.pdf
* Every chapter and every problem are listed at the bottom of this page: [All chapters and problems](#all-chapters-and-problems)

<div align="center">
<img src="{{ '/docs/06_programmation/rust/007_coding_interview_patterns/assets/book_cover.webp' | relative_url }}" alt="Cover of the book Coding Interview Patterns, Nail Your Next Coding Interview, by Alex Xu and Shaun Gunawardane, ByteByteGo" width="300" loading="lazy"/>
</div>



## How to
* Everything is on [Github](https://github.com/40tude/rust_coding_interview)
* One directory per chapter (01_two_pointers ... 19_math_and_geometry)
* In the directories, the number at the beginning of the filename (e.g., ``10_xxx.ipynb``, ``14_yyy.ipynb``) corresponds to the page number in the book.
* When the filename starts with `bonus_` the exercice is one of the ``bonus.pdf``
* A copy of ``bonus.pdf`` is available in the ``/assets`` directory





## In most notebooks
* I do **NOT** provide any explanation about the [algorithm]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#algorithm). Read the book.
* There is a recap of the challenge at the top of the page
* Then you will find the following sections
    * **The point** : The tip or the trick to keep in mind about the puzzle
    * **Complexity** : Recap of the time & space complexities
    * <span style="color:red"><b>TODO : </b></span>  This is mostly for me
    * **About Rust** :
        * You will find here a list of [function]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) [calls]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke), [idioms]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#programming-idioms), constructs...
        * There is no order, no priority
        * This is mostly for me since I'm learning Rust
        * I can repeat some items from one solution to another if I have trouble to keep them in mind
        * I usually confirm if the code of the cell has been executed in the [Rust Playground](https://play.rust-lang.org/)
    * There may be cells with code that doesn't work and I explain why
    * If there are multiple versions of the same solution
        * I explain the changes from one version to the next.
        * If it make sense, I highlight if one of the versions is my <span style="color:#b54708"><b>Preferred solution</b></span>
        * When we come back to a notebook with several versions, the lime color makes it easy to find the one I prefer (this is purely personal)

This how the beginning of a notebook may look like :

<div align="center">
<img src="{{ '/docs/06_programmation/rust/007_coding_interview_patterns/assets/exercice_header.png' | relative_url }}" alt="Notebook header for Identify All Interval Overlaps: the point of the solution, its O(n+m) time complexity and notes about Rust" width="450" loading="lazy"/>
</div>

## About the sample code
* All code examples are self-contained. By that, I mean that, unlike the code presented in the book or in the associated [GitHub repository](https://github.com/ByteByteGoHq/coding-interview-patterns), they are not just isolated functions; instead, each example includes a ``main()`` function where I demonstrate how to [invoke]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) the function and how to initialize any required data structures.
* For example, in [Chapter 11](https://github.com/40tude/rust_coding_interview/tree/main/11_trees), which covers binary trees, all the solutions I provide create the trees used in the chapter and display the results. The idea is really that each piece of code should be self-sufficient and easy to run.
* Yes, it results in more code, but I find it much more practical.
* In most of the code examples, I try to keep the names of functions, variables... identical to those in the book.

<div align="center">
<img src="{{ '/docs/06_programmation/rust/007_coding_interview_patterns/assets/cell.png' | relative_url }}" alt="Notebook cell Base implementation: the Rust pair_sum_sorted function with two pointers and its outputs [2, 3], [0, 2] and []" width="900" loading="lazy"/>
<p><i>Click on the image above to enlarge it.</i></p>
</div>


## What if you don't run Rust code in Jupyter Notebook
* Shame on you 😁. Read this [README](https://github.com/40tude/py_coding_interview/blob/main/README.md).
* You can copy and paste the code of the cell of interest either :
    1. In a local project on your PC. Read this page where I share [my setup on Windows 11](https://www.40tude.fr/docs/06_programmation/rust/005_my_rust_setup_win11/my_rust_setup_win11.html).
    1. A better solution is to start by using the [Rust Playground](https://play.rust-lang.org/).
    1. In both cases, you may have to **uncomment** the line : ``fn main(){``


## This may help
* The page where I explain how to [Use Rust in Jupyter Notebooks on Windows](https://www.40tude.fr/docs/06_programmation/rust/001_rust_jupyter/rust_jupyter.html)
* [My repo with code in Python](https://github.com/40tude/py_coding_interview).
    * In the [README](https://github.com/40tude/py_coding_interview/blob/main/README.md) I explain why I believe it is better to use Jupyter Notebooks in this learning context.
* The [repo of the book](https://github.com/ByteByteGoHq/coding-interview-patterns)

<!-- ## About contributions
This project is developed for personal and educational purposes. Feel free to explore and use it to enhance your own learning in Rust and algorithm.

Given the nature of the project, external contributions are not actively sought nor encouraged. However, constructive feedback aimed at improving the project (in terms of speed, accuracy, comprehensiveness, etc.) is welcome. Please note that this project is being created as a hobby and is unlikely to be maintained once my initial goal has been achieved. -->


## All chapters and problems

Each chapter page sums up the pattern in a few lines and links to its problems. In the book, regular problems come first, then the bonus ones.

{%- comment -%} Source folder, not page.dir: this page has a permalink, so its URL no longer contains the folder. {%- endcomment -%}
{%- assign cip_here = page.path | remove: "index.md" | prepend: "/" -%}
{%- assign cip_chapters = site.pages | where: "name", "index.md" | where_exp: "p", "p.dir contains cip_here" | where_exp: "p", "p.dir != cip_here" | sort: "dir" -%}
{%- for ch in cip_chapters %}
* **[{{ ch.title }}]({{ ch.url | relative_url }})**
{%- assign cip_probs = site.pages | where: "dir", ch.dir | where_exp: "p", "p.name != 'index.md'" | sort: "title" -%}
{%- for p in cip_probs -%}{%- unless p.title contains 'bonus' %}
    * [{{ p.title }}]({{ p.url | relative_url }})
{%- endunless -%}{%- endfor -%}
{%- for p in cip_probs -%}{%- if p.title contains 'bonus' %}
    * [{{ p.title }}]({{ p.url | relative_url }})
{%- endif -%}{%- endfor -%}
{%- endfor %}
