---
published: true
author: 40tude
lang: en-US
layout: default
title: "Half of All Developers Have Less Than 5 Years of Experience: Myth, Reality, and Why It Matters - 00"
description: "Half of all developers have less than five years of experience? Where the claim comes from and what the 2017 to 2025 survey data really says."
image: docs/06_programmation/005_50_percent_dev/assets/img03.webp
twitter:
  card: summary_large_image
parent: "Programmation"
# nav_order: 35
date:               2026-02-15 22:00:00
last_modified_date: 2026-12-14 00:04:55
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




<!-- <h2 align="center">
<span style="color:orange"><b> 🚧 This post is under construction 🚧</b></span>
</h2> -->




## Episode 00
{: .no_toc .fs-5 }


{: .note }
> This post is a series of **2 episodes**. It checks Uncle Bob's famous claim against the survey data, then asks what it means for technical education in the age of AI agents.
>
> * [Episode 00]({%link docs/06_programmation/005_50_percent_dev/50_percent_dev_5_years_xp.md%}) **(you are here)**: where the claim comes from, what the surveys say from 2017 to 2025, and the verdict.
> * [Episode 01]({%link docs/06_programmation/005_50_percent_dev/50_percent_dev_5_years_xp_01.md%}): why continuous education matters more than ever, and how to train engineers who lead AI systems.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* In 2017, the data was remarkably close to Uncle Bob’s prediction.
* For decades, the observation remained broadly accurate due to sustained industry growth.
* Starting in 2024, the growth rate of the developer population began to decelerate.
* The developer population is aging, changing the experience distribution.
* The core insight remains profoundly relevant: software engineering is still a young field with constant influx and insufficient knowledge transfer.


<figure style="max-width: 450px; margin: auto; text-align: center;">
<img src="./assets/img00.webp"
    alt="A developer with a laptop and a small white robot standing side by side in a spaceship, looking out at a galaxy"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Developers and AI, side by side: who will teach the next generation?</figcaption>
</figure>



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}

- TOC
{:toc}



<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 01 - Where Does the Claim Come From?

<!-- *Tracing the source to Uncle Bob Martin's keynotes* -->

You've probably heard it before, in a conference talk, a blog post, or a podcast: *"Half of all developers have less than five years of experience."* The statement is striking, almost alarming. It suggests an industry in perpetual adolescence, where the majority of practitioners are still figuring things out. But where does this claim actually originate, and is it true?

The primary source is **Robert C. Martin**, universally known as "Uncle Bob." Co-author of the [Agile Manifesto](https://agilemanifesto.org/){:target="_blank"}, author of *Clean Code* and *Clean Architecture*. One of the most influential voices in software craftsmanship, Martin has been making this argument in his famous "Future of Programming" talk since at least 2014. His reasoning is elegantly simple: if the number of programmers worldwide doubles every five years, then at any given moment, half of them must have been hired within the last five years.

If the reasoning is not crystal clear, read this page which explains [what is a percentage]({%link docs/03_maths/002_pourcentages/pourcentages.md%}){:target="_blank"} and where I take the time to explain exponential growth plus many other things like the rule of the 70 etc.

<!-- <figure style="text-align: center;">
<iframe loading="lazy" width="560" height="315" src="https://www.youtube.com/embed/ecIWPzGEbFc?si=ursHMV8_PrXlskjb&amp;start=3059" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>
<figcaption></figcaption>
</figure> -->

<figure style="max-width: 560px; margin: auto;">
<div style="position: relative; padding-bottom: 56.25%; height: 0;">
    <iframe loading="lazy"
    src="https://www.youtube.com/embed/ecIWPzGEbFc"
    title="&quot;Uncle&quot; Bob Martin - &quot;The Future of Programming&quot;"
    style="position: absolute; inset: 0; width: 100%; height: 100%;"
    allowfullscreen>
    </iframe>
</div>
<figcaption style="text-align: center;">
    Uncle Bob Martin, "The Future of Programming": the talk where the claim comes from
</figcaption>
</figure>


> *"The number of programmers in the world doubles every five years, which means that half the programmers in the world have less than five years of experience. And this leaves our industry in a state of perpetual inexperience."*
>
> Robert C. Martin, "The Future of Programming" (2016, repeated in every edition since)

Martin's reasoning begins in 1946 with Alan Turing writing the first lines of code, and traces exponential growth through to the present day. In his 2014 blog post "My Lawn," he estimated roughly 22 million programmers worldwide and calculated a growth rate of about 14.5% per year, a doubling time of approximately five years (because [70/15 ≃ 5]({%link docs/03_maths/002_pourcentages/pourcentages.md%}#la-règle-du-70){:target="_blank"}). The mathematical consequence is inescapable: if the population doubles every five years, the newest half of that population necessarily has less than five years of tenure.

This idea has been enormously influential. It's cited in podcasts (The Changelog #367), Hacker News threads, LinkedIn articles, conference talks, and countless blog posts. But does the data actually support it?




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 02 - What the Survey Data Actually Says

*Stack Overflow, Developer Nation, and JetBrains paint a nuanced picture*

Let's start with the most authoritative source of developer demographics: the Stack Overflow Developer Survey. With over 65,000 respondents in 2024 and 49,000+ in 2025, it's the largest annual snapshot of the developer community.

> **~50%** of developers had ≤5 years professional experience (SO 2017)
>
> *Stack Overflow Developer Survey 2017, 64,000+ respondents*

In 2017, when the claim was most frequently repeated, the data was remarkably close to Uncle Bob's prediction. Stack Overflow found that 50.1% of respondents had been coding professionally for five years or less. The number was even higher for mobile developers at software companies (60%). The claim, at that moment, was essentially true.


<!-- ###################################################################### -->
### Professional Coding Experience: Stack Overflow 2017
{: .no_toc }


<!--
| Experience range | % of developers |
|:-----------------|:-:|
| 0–2 years | **26.3%** 🔴 |
| 3–5 years | **23.8%** 🔴 |
| 6–10 years | 21.4% |
| 11–15 years | 12.6% |
| 16–20 years | 8.4% |
| 20+ years | 7.5% |

*🔴 = ≤5 years professional experience, totaling ~50.1%. Source: Stack Overflow Developer Survey 2017.*
-->



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img01.webp"
    alt="Bar chart of professional coding experience in 2017: 0-2 years 26%, 3-5 years 24% in red, then 21%, 13%, 8% and 7% for longer careers"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>In 2017, about 50.1% of developers had 5 years of professional experience or less. Source: Stack Overflow Developer Survey 2017</figcaption>
</figure>



But fast-forward to 2024, and the picture has shifted. The 2024 survey reports that 25% of professional developers have 1 to 4 years of work experience, while the majority of respondents are described as "early-to-mid career professionals" with nine or fewer years of experience. Crucially, the survey notes that respondents have started to "skew more experienced" compared to previous years.


<!-- ###################################################################### -->
### Professional Coding Experience: Stack Overflow 2024
{: .no_toc }

<!--
| Experience range | % of developers |
|:-----------------|:-:|
| 1–4 years | **25.0%** 🔴 |
| 5–9 years | 26.2% |
| 10–14 years | 20.3% |
| 15–19 years | 12.5% |
| 20–24 years | 8.4% |
| 25+ years | 7.6% |

🔴 *By 2024, only ~25% of professional developers report 1–4 years of experience. The population has aged. Source: Stack Overflow Developer Survey 2024.*
-->

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img02.webp"
    alt="Bar chart of professional coding experience in 2024: 1-4 years 25% in red, 5-9 years 26%, 10-14 years 20%, then 13%, 8% and 8%"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>By 2024, only about 25% of professional developers report 1 to 4 years of experience: the population has aged. Source: Stack Overflow Developer Survey 2024</figcaption>
</figure>

The 2025 survey reinforces this trend: 38% of respondents have been coding for 15+ years, and the age bracket 35+ has been growing steadily (from 31% in 2022 to 39% in 2024). The Developer Nation survey (SlashData, 2022) reported that close to 60% of developers had less than five years of experience, higher than Stack Overflow's figure, but using a broader definition that includes hobbyists and self-taught learners.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 03 - The Doubling Hypothesis in 2025

*Has the exponential growth continued?*

Uncle Bob's claim hinges on one key assumption: that the developer population doubles every five years. For decades, this was roughly accurate. But the latest data tells a more complex story.


<!-- ###################################################################### -->
### Global Developer Population (2018–2025)
{: .no_toc }


<!--
| Year | Developers (millions) | YoY Growth |
|:-----|:---------------------:|:----------:|
| 2018 | 23.0M | - |
| 2019 | 23.9M | +3.9% |
| 2020 | 24.5M | +2.5% |
| 2021 | 26.8M | +9.4% |
| 2022 | 31.0M | +15.7% |
| 2023 | 35.7M | +15.2% |
| 2024 | 43.0M | +20.4% |
| 2025 | 47.2M | +9.8% |

*Sources: Statista/Evans Data Corp (2018–2024), SlashData (2022–2025). Note: Different research firms use different methodologies. SlashData's 47M figure includes professionals + amateurs. Evans Data estimates 27M professionals in 2024. JetBrains estimates 20.8M professionals in 2025.*
 -->


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img03.webp"
    alt="Line chart of the global developer population from 2018 to 2025, rising from 23 million to 47 million, steepest between 2022 and 2024"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The developer population keeps growing, but no longer doubles every five years. Sources: Statista/Evans Data Corp (2018-2024), SlashData (2022-2025); methodologies differ between firms</figcaption>
</figure>



According to SlashData's 2025 report, the global developer population has reached 47.2 million (including both professionals and amateurs). Professional developers alone grew 70% in three years, from 21.8 million in 2022 to 36.5 million in 2025. But here's the key finding: **the growth rate is decelerating**. After a 21% spike in 2023–2024, growth dropped to just 10% in the last 12 months. SlashData warns this may mark the beginning of a plateau.

> **10%** annual growth rate (2024–2025), down from 21% the year before
>
> *SlashData, Global Developer Population Trends 2025*

This deceleration means the "doubling every five years" assumption is no longer holding. At a 10% annual growth rate, the doubling time stretches to about seven years. And the composition of that growth matters too: the amateur developer segment is actually shrinking (down over 1 million in the past year), while professionals are staying in the field longer.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 04 - The Developer Population Is Aging

*Fewer juniors entering, more seniors staying*


<!-- ###################################################################### -->
### Developer Age Distribution Shift (2022 → 2025)
{: .no_toc }


<!--
| Age group | Q1 2022 | Q1 2025 | Change |
|:----------|:-------:|:-------:|:------:|
| 18–24 | 33% | 23% | **−10 pts** 📉 |
| 25–34 | 30% | 29% | −1 pt |
| 35–44 | 22% | 26% | **+4 pts** 📈 |
| 45–54 | 10% | 14% | +4 pts |
| 55+ | 5% | 8% | +3 pts |

*Source: SlashData, Developer Nation surveys. The 18–24 age group dropped by 10 percentage points in just three years.*
 -->


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img04.webp"
    alt="Grouped bar chart of developer age groups in Q1 2022 and Q1 2025: 18-24 falls from 33% to 23% while 35-44, 45-54 and 55+ all grow"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>The 18-24 age group dropped by 10 percentage points in just three years. Source: SlashData, Developer Nation surveys</figcaption>
</figure>



This is perhaps the most striking finding. The developer community is getting *older*, not younger. The share of developers aged 18–24 fell from 33% in early 2022 to just 23% by early 2025, a dramatic 10-point decline in three years. Meanwhile, the 35–44 age bracket climbed from 22% to 26%.

The Stack Overflow 2025 survey corroborates this: 66% of professional developers are now between 25 and 44. The 35+ age group has been growing for three consecutive years.

Several forces explain this shift. First, the tech industry's 2023–2024 layoffs (347,600 workers over two years, according to industry trackers) disproportionately affected junior roles. Second, AI tools are enabling smaller, more senior teams to do more with less, reducing the need for entry-level hires. Third, software development has matured as a career path; people are staying longer instead of transitioning to management or leaving the field.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## 05 - The Verdict: Mostly True, But Evolving

*The claim was accurate and the underlying logic still matters*

**The original claim (Uncle Bob Martin, ~2014–2016):** Mathematically derived from the observation that the developer population doubles every five years. If true, half of all developers necessarily have <5 years of experience.

**Empirical support (2017):** Stack Overflow's 2017 survey confirmed 50.1% of professional developers had ≤5 years of professional experience. Developer Nation (2021–2022) reported ~60%.

**Current situation (2024–2025):** The figure has declined. Stack Overflow 2024 puts the <5 year group at roughly 25%. Growth is decelerating (10%/year), the population is aging, and junior entry has slowed.

**Verdict:** The claim was **substantially true** for two decades (roughly 2000–2020). It is now **becoming less accurate** as growth slows and the profession matures. However, the *core insight*, that software engineering is a young field with massive influx and insufficient knowledge transfer, remains profoundly relevant.


<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## To be continued

The famous 50% is softening, but the problem Uncle Bob pointed at has not gone away. In [Episode 01]({%link docs/06_programmation/005_50_percent_dev/50_percent_dev_5_years_xp_01.md%}), we will see why continuous education matters more than ever, and why AI raises the bar instead of lowering it.



----

| Previous episode | Next episode |
|:---|---:|
| | [Episode 01: Why it still matters →]({%link docs/06_programmation/005_50_percent_dev/50_percent_dev_5_years_xp_01.md%}) |
