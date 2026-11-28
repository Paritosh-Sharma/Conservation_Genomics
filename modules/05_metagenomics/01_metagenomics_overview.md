---
title: Introduction to Metagenomics
parent: Metagenomics
nav_order: 2
---

# Introduction to Metagenomics

## One Genome vs. Many Genomes

In the WGS module:

```text
one culture  →  one genome  →  reads all come from the same organism
```

In metagenomics:

```text
one sample  →  hundreds of species  →  reads come from all of them, mixed together
```

Imagine shredding 100 different books, mixing the pieces, and trying to work out:

- which books were in the pile
- how many copies of each
- what each book says

That is metagenomics.

---

# Two Ways to Study a Microbial Community

## 1. Amplicon Sequencing (16S rRNA)

We amplify and sequence **one marker gene**, usually the bacterial **16S rRNA gene**.

```text
DNA → PCR of the 16S gene → sequence → "who is there?"
```

✅ cheap, so many samples can be sequenced  
✅ well-established databases  
❌ usually identifies only to genus level  
❌ tells us nothing about the other genes (function, resistance)  
❌ PCR bias distorts abundances

## 2. Shotgun Metagenomics

We sequence **all the DNA** in the sample, in random fragments.

```text
DNA → fragment everything → sequence → "who is there, and what can they do?"
```

✅ species or even strain-level identification  
✅ all genes: metabolism, virulence, antibiotic resistance  
✅ whole genomes can be reconstructed  
❌ more expensive and more data  
❌ needs more computing

**This module uses shotgun metagenomics.**

---

# Two Ways to Analyze Shotgun Data

| | Read-based | Assembly-based |
|---|---|---|
| Idea | classify each read directly | join reads into longer contigs first |
| Answers | Who is there? How much? | Which genomes and genes are there? |
| Speed | fast | slower |
| Unknown organisms | missed if not in the database | can be recovered as new genomes |
| Tools in this module | Kraken2, Bracken | MEGAHIT, MetaBAT2, Prokka, ABRicate |

Real studies usually do **both**, and so will we.

---

# Key Idea 1: Relative Abundance

Sequencing tells us **proportions**, not absolute numbers.

```text
Sample A:  50% Bacteroides, 50% E. coli
Sample B:  50% Bacteroides, 50% E. coli
```

Sample A could contain 10 times more bacteria than sample B, but the proportions look identical.

So when *Klebsiella* goes from 5% to 25%, it means:

> *Klebsiella* became a **larger share** of the community

not necessarily that there are more *Klebsiella* cells.

---

# Key Idea 2: Reads Are Not Cells

A bigger genome produces more DNA, and therefore more reads, per cell.

```text
Species X: genome 6 Mb  →  1 cell gives 6 Mb of DNA
Species Y: genome 2 Mb  →  1 cell gives 2 Mb of DNA
```

With equal numbers of cells, X produces **3 times more reads** than Y.

We will see this effect in our own data in Lesson 5.

---

# Key Idea 3: You Only Find What Is in Your Database

Read classifiers compare reads with a **reference database**.

If an organism is not in the database:

- its reads stay **unclassified**, or
- they are wrongly assigned to a relative

In real samples, a large share of reads is often unclassified.
Our dataset contains one organism that is deliberately missing from the database. Watch for it.

---

# Key Idea 4: Diversity

| Term | Question | Example |
|---|---|---|
| **Alpha diversity** | How diverse is **one** sample? | number of species, Shannon index |
| **Beta diversity** | How different are **two** samples? | Bray–Curtis dissimilarity |

Healthy guts usually have **high alpha diversity**.
Antibiotics often reduce it.

---

# Key Idea 5: MAGs

**Binning** groups contigs that come from the same organism into a draft genome.

Such a genome is called a **metagenome-assembled genome (MAG)**.

MAGs have revealed thousands of species that have never been grown in a lab.

---

# The Workflow of This Module

```text
FASTQ reads
   ↓  fastp                      quality control
   ↓  Kraken2 + Bracken          who is there, and how much?
   ↓  vegan (R)                  how diverse?
   ↓  MEGAHIT                    assemble contigs
   ↓  Bowtie2 + MetaBAT2         recover genomes (MAGs)
   ↓  Prokka                     what genes do they have?
   ↓  ABRicate                   which resistance genes, and in whom?
Biological interpretation
```

---

# Practice Questions

1. Why can't most environmental microbes be studied by culturing?
2. Give one advantage of shotgun sequencing over 16S amplicon sequencing.
3. Why does a 25% share of reads not necessarily mean 25% of cells?
4. What happens to reads from an organism that is not in the database?
5. What is the difference between alpha and beta diversity?

---

# What Happens Next?

Next we build our example dataset: a mock gut community made from 10 real bacterial genomes.
