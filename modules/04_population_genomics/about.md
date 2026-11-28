---
title: Why this module matters
parent: Population Genomics
nav_order: 1
---

# Why This Module Matters

## From Variants to Biology

In the WGS module, we learned how to transform:

```text
Raw Sequencing Reads (FASTQ)
        ↓
Alignment
        ↓
BAM Files
        ↓
Variant Calling
        ↓
VCF File
```

A VCF is a list of differences.

On its own it does not tell us anything about biology.

Now we ask:

> What biological meaning can we extract from these variants?

This is where **population genomics** begins.

---

# What Is Population Genomics?

Population genomics studies:

> genetic variation across many individuals using genome-scale data

Instead of one gene or a few markers, we analyze:

```text
thousands to millions of variants
```

across many genomes at once.

---

# Why Is Population Genomics Important?

It answers questions that matter for real decisions:

| Question | Analysis | Who uses the answer |
|---|---|---|
| Are these populations genetically distinct? | PCA, FST, ADMIXTURE | wildlife managers, taxonomists |
| Is this population losing diversity? | heterozygosity, π | conservation biologists |
| Is this population inbred? | F, runs of homozygosity | captive breeding programmes |
| Do animals move between reserves? | ADMIXTURE, FST | corridor planning |
| Which individuals are related? | distances, trees | breeding, forensics |

The same methods are used in:

- conservation genomics
- livestock and crop breeding
- human ancestry and medical genetics
- epidemiology and microbial genomics

---

# The Story We Will Analyze

We use a simulated dataset of four blackbuck populations:

```text
WST  Western grasslands   large, healthy
NTH  Northern plains      medium, some gene flow with WST
CST  Coastal sanctuary    small, isolated, recently crashed
COR  Corridor             new population founded from WST + NTH
```

Imagine a forest department asks you:

> Which population needs help, and what kind of help?

By the end of this module you will be able to answer with data.

Because the data are simulated, the true history is written in an answer key.
You will compare your results with it in the final lesson.

---

# What Makes This Module Different

In Module 03 we followed a pipeline step by step.

In this module, every analysis ends with the same question:

```text
What does this result biologically mean?
```

Commands are the easy part.
Interpretation is the skill.

---

[Start with Lesson 1: Introduction to Population Genomics](01_population_genomics_overview.md)
