---
title: Population Genomics Basics
parent: Genomics Basics
nav_order: 7
---

# Introduction to Population Genomics

## From Individual Genomes to Populations

Sequencing a single genome tells us about one individual.

But biology becomes much more interesting when we compare genomes across:
- populations
- species
- geographic regions
- time periods

This field is called:
# Population Genomics

Population genomics studies genetic variation across many individuals using genome-scale data.

It combines:
- genomics
- evolution
- population genetics
- statistics
- bioinformatics

Population genomics helps scientists understand:
- evolution
- migration
- adaptation
- genetic diversity
- ancestry
- conservation

---

# What Is a Population?

A population is:
> a group of individuals of the same species living in a particular area and capable of interbreeding

Examples:
- Bengal tigers in Sundarbans
- river dolphins in the Ganga
- human populations from different regions

Different populations may differ genetically because of:
- geography
- isolation
- adaptation
- history

---

# Why Study Populations Genetically?

Population genomics helps answer questions such as:
- Are two populations genetically connected?
- Is a population becoming inbred?
- Did populations mix in the past?
- Are populations adapting to different environments?
- How much genetic diversity exists?

These questions are important in:
- conservation biology
- evolution
- medicine
- agriculture

---

# Genetic Diversity

One of the most important concepts in population genomics is:
# Genetic Diversity

Genetic diversity refers to:
> the amount of genetic variation within a population

Higher diversity generally means:
- healthier populations
- greater adaptability
- lower inbreeding risk

Low diversity may indicate:
- bottlenecks
- isolation
- small population size

---

# Why Genetic Diversity Matters

Populations with low diversity may struggle to:
- adapt to environmental change
- resist diseases
- survive long-term

This is a major concern in endangered species conservation.

---

# Population Structure

Different populations are often genetically different.

This pattern is called:
# Population Structure

Population structure develops because of:
- geographic isolation
- limited migration
- natural selection
- historical separation

---

# Example of Population Structure

Imagine tiger populations in:
- Central India
- Northeast India
- Sundarbans

Even though all are tigers, they may show:
- different allele frequencies
- distinct genetic signatures

---

# Allele Frequency

Allele frequency means:
> how common an allele is in a population

Example:

```text
Allele A = 80%
Allele G = 20%
```

Different populations often have different allele frequencies.

Population genomics studies these patterns genome-wide.

---

# Gene Flow

Gene flow means:
> movement of genes between populations

Occurs through:
- migration
- interbreeding

Gene flow tends to:
- reduce genetic differences
- increase connectivity

---

# Genetic Drift

Genetic drift refers to:
> random changes in allele frequencies over time

Especially strong in:
- small populations

Drift can cause:
- loss of diversity
- random fixation of alleles

---

# Natural Selection

Natural selection increases alleles that improve survival or reproduction.

Population genomics can detect:
- adaptive regions
- signatures of selection
- environment-associated variants

---

# Mutation

Mutations create new genetic variation.

Without mutation:
- no new alleles would arise
- evolution would stop

Mutation is the ultimate source of genetic diversity.

---

# Bottlenecks

A bottleneck occurs when population size drastically decreases.

Consequences:
- loss of genetic diversity
- increased inbreeding
- stronger genetic drift

Many endangered species show bottleneck signatures.

---

# Founder Effect

When a small number of individuals start a new population:
- only part of the original diversity is carried forward

This is called:
# Founder Effect

---

# Inbreeding

Inbreeding occurs when closely related individuals reproduce.

Consequences may include:
- reduced fitness
- harmful recessive alleles
- inbreeding depression

Population genomics helps measure inbreeding levels.

---

# SNPs in Population Genomics

Population genomics relies heavily on:
# SNP data

Millions of SNPs across genomes provide information about:
- ancestry
- relatedness
- diversity
- migration
- adaptation

---

# Genome-Wide Data

Earlier population genetics used:
- a few markers
- microsatellites
- mitochondrial DNA

Modern population genomics uses:
- thousands to millions of genome-wide SNPs

This greatly improves resolution.

---

# Principal Component Analysis (PCA)

PCA is a dimensionality reduction method used to visualize genetic variation.

It helps identify:
- clusters
- population separation
- relatedness

Individuals genetically similar often cluster together.

---

# Example PCA Interpretation

If individuals from the same region cluster together:
- this suggests population structure

Separated clusters indicate:
- genetic differentiation

---

# ADMIXTURE Analysis

ADMIXTURE estimates:
> ancestry proportions in individuals

Example:
An individual may show:
- 70% ancestry from population A
- 30% ancestry from population B

This helps detect:
- mixed ancestry
- historical gene flow

---

# FST (Fixation Index)

FST measures:
> genetic differentiation between populations

Interpretation:

| FST Value | Meaning |
|---|---|
| Near 0 | Very similar populations |
| Higher values | Greater differentiation |

Used extensively in:
- conservation genetics
- evolutionary biology

---

# Phylogenetics

Population genomics can reconstruct:
- evolutionary relationships
- population history

Using:
- phylogenetic trees
- genomic distances

---

# Effective Population Size (Ne)

Effective population size refers to:
> the number of individuals effectively contributing genes to the next generation

Often smaller than actual population size.

Important in:
- conservation biology
- evolutionary genetics

---

# Linkage Disequilibrium (LD)

LD refers to:
> non-random association of alleles at different genomic positions

Important in:
- GWAS
- demographic analysis
- selection studies

---

# Selection Signatures

Population genomics can identify:
- genomic regions under selection

Examples:
- disease resistance
- environmental adaptation
- domestication genes

---

# Conservation Genomics

Population genomics is extremely important in wildlife conservation.

Researchers use it to:
- estimate diversity
- identify isolated populations
- detect inbreeding
- guide captive breeding
- prioritize conservation units

---

# Real Conservation Example

Population genomics may reveal:
- one tiger population is genetically isolated
- another has healthy gene flow
- a small population has dangerously low diversity

These findings directly influence conservation decisions.

---

# Why Computational Biology Is Essential

Population genomics involves:
- massive SNP datasets
- complex statistical analyses
- high computational requirements

Researchers commonly use:
- Linux
- R
- Python
- HPC systems

---

# Common Population Genomics Tools

| Tool | Purpose |
|---|---|
| PLINK | SNP analysis |
| ADMIXTURE | Ancestry estimation |
| VCFtools | Variant processing |
| PCAngsd | PCA from sequencing data |
| IQ-TREE | Phylogenetic analysis |

---

# Typical Population Genomics Workflow

```text
DNA Sequencing
       ↓
FASTQ Files
       ↓
Alignment
       ↓
BAM Files
       ↓
Variant Calling
       ↓
VCF Files
       ↓
Filtering
       ↓
Population Genomics Analyses
```

---

# Challenges in Population Genomics

Common challenges:
- missing data
- sequencing errors
- low coverage
- population sampling bias
- computational demands

Careful filtering and analysis are essential.

---

# Why Population Genomics Is Exciting

Population genomics allows scientists to:
- reconstruct evolutionary history
- study adaptation in real time
- understand biodiversity
- guide conservation strategies
- investigate ancient migration

It connects:
- genomics
- evolution
- ecology
- computation

---

# Important Terms

| Term | Meaning |
|---|---|
| Population | Group of interbreeding individuals |
| Genetic Diversity | Amount of variation |
| Gene Flow | Movement of genes |
| Genetic Drift | Random allele frequency change |
| Bottleneck | Sharp population reduction |
| PCA | Genetic clustering analysis |
| ADMIXTURE | Ancestry estimation |
| FST | Population differentiation |
| Inbreeding | Related individuals reproducing |

---

# Recommended YouTube Videos

## Population Genomics Basics
- [Introduction to Population Genomics](https://youtu.be/WhFKPaRnTdQ?si=l6mgX1YoTu6WPdmu)

## ADMIXTURE Analysis
- [ADMIXTURE Analysis Basics](https://youtu.be/Lg2gNbf2PPc?si=gOTXJz-889YIjjMX)

## Genetic Drift and Gene Flow
- [Population Genetics Concepts Explained](https://youtu.be/SRWXEMlI0_U?si=PT98Y1vBRcGzu8t2)

## Conservation Genetics
- [Conservation Genetics Explained](https://youtu.be/yuavInlQwBE?si=ilB_vs58yvv5P-kE)

---

# Practice Questions

1. What is genetic diversity and why is it important?

2. What does FST measure?

3. How does gene flow affect populations?

4. What is the difference between genetic drift and natural selection?

5. Why are SNPs useful in population genomics?

---

# Try It Yourself

Every concept on this page (diversity, FST, PCA, ADMIXTURE, inbreeding) is practised hands-on in the
[Population Genomics module](../04_population_genomics/), using a simulated dataset of four blackbuck populations.
