---
title: Introduction to Population Genomics
parent: Population Genomics
nav_order: 2
---

# Introduction to Population Genomics

## From One Genome to Many Genomes

In the WGS module, we focused on:

```text
one sample
↓
variant calling
```

But genomics becomes much more interesting when we compare:

```text
many individuals
```

This is the foundation of:

# Population Genomics

Population genomics studies:

> genetic variation across multiple individuals using genome-scale data

Instead of studying:

```text
one gene
```

or

```text
a few markers
```

we study:

```text
thousands of genomic variants
```

simultaneously.

---

# Why Compare Multiple Individuals?

Imagine you sequence:

### Four individuals

Will their genomes be:

```text
100% identical?
```

Usually:

```text
No
```

Even individuals of the same species differ genetically.

These differences help us understand:

- ancestry
- relatedness
- diversity
- adaptation
- evolutionary history

---

# The Central Question of Population Genomics

Most population genomics questions are versions of:

> How genetically similar or different are individuals?

For example:

### Are samples genetically clustered?

### Are some samples closely related?

### Is genetic diversity high or low?

### Are certain variants common?

---

# Why Does Genetic Variation Exist?

Genetic variation arises through:

### Mutation

DNA changes over time.

Example:

```text
A → G
```

---

### Recombination

Genetic mixing between parents.

---

### Selection

Some variants may provide advantages.

---

### Drift

Random genetic changes over generations.

---

# Important Terms You Should Know

Before moving further, let us understand some essential terminology.

---

# What Is a Population?

A population is:

> a group of individuals capable of exchanging genes

Examples:

- blackbuck population
- river dolphin population
- bacterial isolates

In our workshop:

we are studying:

```text
four populations of (simulated) blackbuck
```

Blackbuck are diploid mammals, like us.
Each animal carries two copies of every chromosome, one from each parent.

---

# What Is Genetic Diversity?

Genetic diversity means:

> amount of variation within genomes

High diversity:

```text
more genetic differences
```

Low diversity:

```text
more similarity
```

High diversity is generally considered:

```text
healthier for populations
```

because it improves adaptability.

---

# What Is a SNP?

We already learned:

# SNP

Single Nucleotide Polymorphism.

Example:

Reference:

```text
A
```

Variant:

```text
G
```

SNPs are:

> the basic units of population genomics

Thousands of SNPs together help reveal:

```text
population patterns
```

---

# Alleles

Different versions of a variant are called:

# Alleles

Example:

```text
A or G
```

Two possible alleles.

---

# Allele Frequency

Allele frequency means:

> how common a variant is

Example:

Suppose:

```text
A appears 80%
G appears 20%
```

Then:

```text
A allele frequency = 0.8
G allele frequency = 0.2
```

Population genomics studies these patterns across genomes.

---

# Why VCF Files Matter

Population genomics usually starts with:

# VCF files

Because VCF contains:

```text
who has which variants
```

This allows us to compare:

```text
sample vs sample
```

genetically.

---

# Example Question

Suppose we have animals from four places:

```text
WST01 ... WST15   Western grasslands
NTH01 ... NTH15   Northern plains
CST01 ... CST15   Coastal sanctuary
COR01 ... COR05   Corridor
```

We can ask:

### Which samples are genetically closest?

### Which are genetically distant?

### Do they form clusters?

Population genomics helps answer these.

---

# Population Genomics Workflow

Typical workflow:

```text
VCF File
      ↓
Quality Filtering
      ↓
Genetic Statistics
      ↓
PCA
      ↓
Phylogenetic Tree
      ↓
Biological Interpretation
```

This is what we will do in this module.

---

# What Is PCA?

PCA stands for:

# Principal Component Analysis

A method for visualizing:

```text
genetic similarity
```

Samples genetically similar tend to:

```text
cluster together
```

Example:

```text
Population A → cluster
Population B → cluster
```

Very widely used in genomics.

---

# What Is a Phylogenetic Tree?

A phylogenetic tree shows:

> genetic relationships

Example:

```text
sample1 ─┐
         ├── closely related
sample2 ─┘

sample3 ───── distant
```

Useful for:
- ancestry
- evolution
- isolate relationships

---

# Why Filtering Comes First

Raw variants are not always reliable.

Some SNPs may result from:

- sequencing errors
- low coverage
- bad alignments

Before analysis:

we filter variants.

This is standard practice.

---

# Why Visualization Matters

Population genomics is exciting because we can actually:

```text
see genetic patterns
```

Examples:

### PCA plots

Clusters appear visually.

---

### Trees

Relationships become intuitive.

---

### Diversity statistics

Help interpret genomic variation.

---

# Important Mindset

Population genomics is not about memorizing software.

Instead ask:

```text
What biological question am I asking?
```

Then choose:

```text
appropriate analysis
```

Example:

Question:

```text
Who is related?
```

Analysis:

```text
phylogenetic tree
```

---

# Our Goal in This Module

We will learn to transform:

```text
VCF
```

into:

```text
Biological understanding
```

using:

- filtering
- statistics
- PCA
- phylogeny
- interpretation

---

# Quick Recap

In Module 03 we generated a VCF for 4 E. coli isolates.

That was perfect for learning variant calling, but population genomics needs:

- many individuals
- more than one population
- diploid genomes (for heterozygosity and inbreeding)

So in the next lesson we create a larger, diploid, multi-population example dataset, and use it to ask:

```text
How are samples genetically related?
```

This is the essence of:

# Population Genomics

---

# What Happens Next?

Before running analyses, we need data.

Next we set up the software and generate:

# The Example Dataset

a simulated VCF of 50 blackbuck from four populations.

---

Population genomics is where:

```text
genomics
+
evolution
+
statistics
```

come together to explain biological variation.
