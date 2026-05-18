---
title: Population Genomics
nav_order: 5
has_children: true
---

# Population Genomics

This module builds on the VCF generated in the WGS workflow and introduces the first core ideas used in population-level analysis.

[Why this module matters](about.md)

## Lessons

1. [Introduction to Population Genomics](01_population_genomics_overview.md)
2. [Understanding the Population VCF](02_understanding_population_vcf.md)
3. [Basic Variant Filtering](03_basic_variant_filtering.md)

Population genomics studies:

> genetic variation across many individuals using genome-scale data

Instead of studying:

```text
one gene
```

or

```text
a few markers
```

population genomics analyzes:

```text
thousands to millions of variants
```

across genomes.

This helps us understand:

- diversity
- relatedness
- ancestry
- evolution
- adaptation
- clustering
- population structure

---

# Why Is Population Genomics Important?

Population genomics helps answer questions such as:

### Are individuals genetically similar?

### Do samples form distinct clusters?

### Which samples are closely related?

### How much genetic variation exists?

### Are genomes highly similar or very different?

These questions are important in:

- conservation genomics
- wildlife biology
- evolutionary genetics
- epidemiology
- medical genomics
- microbial genomics

---

# From Module 03 → Module 04

In the WGS module, we focused on:

```text
How do we generate variants?
```

Now we focus on:

```text
How do we interpret variants?
```

This is the transition from:

```text
Doing genomics
        ↓
Interpreting genomics
```

---

# Our Dataset

We will continue using:

```text
E. coli whole genome sequencing data
```

Why?

Because:

✅ small genome  
✅ fast analyses  
✅ beginner-friendly  
✅ multiple samples  
✅ real sequencing data

Most importantly:

> we generated these variants ourselves.

This makes the learning process much more meaningful.

---

# What Will We Analyze?

We will use:

```text
ecoli_population.vcf
```

to explore:

### Variant Filtering

How do we remove poor-quality variants?

---

### Genetic Similarity

Which samples are genetically similar?

---

### Principal Component Analysis (PCA)

Can samples cluster genetically?

---

### Phylogenetic Relationships

Can we reconstruct relationships between samples?

---

### Genetic Diversity

How much variation exists?

---

### Basic Population Statistics

Simple measures of genomic variation.

---

# A Real Population Genomics Workflow

In real genomics research:

```text
VCF File
      ↓
Quality Filtering
      ↓
Population Analyses
      ↓
Biological Interpretation
```

This is the workflow we will follow.

---

# Tools We Will Use

In this module, we will use:

| Tool | Purpose |
|---|---|
| bcftools | Variant statistics |
| vcftools | VCF filtering |
| PLINK | Population analyses |
| IQ-TREE | Phylogenetic analysis |
| R | Visualization and PCA |

These are real tools used in genomics research labs.

---

# Why Filtering Matters

Not all variants are reliable.

Some may arise from:

- sequencing errors
- poor alignment
- low coverage
- technical artifacts

Good genomics begins with:

```text
high-quality variants
```

So we first learn:

# Filtering

before interpretation.

---

# Why PCA Matters

PCA (Principal Component Analysis) is one of the most widely used techniques in genomics.

It helps us visualize:

```text
genetic similarity
```

between samples.

Genetically similar samples often:

```text
cluster together
```

This becomes one of the first major visualizations students encounter in genomics.

---

# Why Trees Matter

Phylogenetic trees help us understand:

> genetic relationships

Questions like:

```text
Which samples are most closely related?
```

become easier to answer visually.

---

# Learning Philosophy of This Module

This workshop is designed to be:

✅ beginner-friendly  
✅ hands-on  
✅ visually intuitive  
✅ biologically meaningful

We focus on:

```text
understanding concepts
```

not memorizing commands.

At every step we will ask:

```text
What does this result biologically mean?
```

---

# Folder Structure

Expected project structure:

```text
04_population_genomics/
│
├── README.md
│
├── 01_population_genomics_overview.md
├── 02_understanding_population_vcf.md
├── 03_basic_variant_filtering.md
├── 04_vcftools_basics.md
├── 05_plink_conversion.md
├── 06_pca_analysis.md
├── 07_phylogenetic_tree.md
├── 08_genetic_diversity_basics.md
├── 09_intro_to_population_statistics.md
├── 10_complete_popgen_pipeline.sh
│
├── results/
├── scripts/
└── figures/
```

---

# What You Will Learn

By the end of this module, you will know how to:

- understand a multi-sample VCF
- filter variants
- calculate simple statistics
- perform PCA
- interpret clustering
- generate phylogenetic trees
- understand genetic diversity
- think like a population genomicist

Most importantly:

> you will know how to interpret genomic variation.

---

# A Quick Preview of What We Will Do

We will transform:

```text
VCF File
```

into:

```text
Biological insights
```

For example:

```text
Samples
↓
Genetic clustering
↓
PCA plot
```

and

```text
Samples
↓
Genomic distance
↓
Phylogenetic tree
```

This is where genomics becomes biologically exciting.

---

# Before We Begin

Make sure you have:

✅ completed Module 03  
✅ generated:

```text
ecoli_population.vcf
```

✅ working Conda environment

If not, finish the WGS module first.

---


In the WGS module, we learned:

> How to generate genomic data.

In this module, we will learn:

> How to understand what the data actually means.

Welcome to the world of:

# Population Genomics
