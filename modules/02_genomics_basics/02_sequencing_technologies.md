---
title: Sequencing Technologies
parent: Genomics Basics
nav_order: 2
---

# Sequencing Technologies

## Reading the Language of DNA

DNA contains biological information written using four bases:

```text
A  T  G  C
```

But how do scientists actually *read* this information?

The process of determining the exact order of DNA bases is called:

# DNA Sequencing

Sequencing technologies transformed biology forever.

Today scientists can:
- sequence entire genomes
- study ancient DNA
- track disease outbreaks
- analyze endangered species
- identify mutations
- study evolution at genome scale

Modern genomics exists because sequencing technologies became:
- faster
- cheaper
- massively scalable

---

# Before Sequencing

Before DNA sequencing existed, scientists could study:
- traits
- proteins
- inheritance patterns

But they could not directly read genetic information.

Sequencing allowed scientists to look directly into the code of life.

---

# The First Major Method: Sanger Sequencing

Developed by:
- :contentReference[oaicite:0]{index=0}

Sanger sequencing became the foundation of molecular genetics.

It was used for:
- early gene studies
- cloning projects
- the Human Genome Project

---

# How Sanger Sequencing Works (Simplified)

DNA replication normally adds bases:

```text
A T G C
```

Sanger sequencing uses special molecules called:
- dideoxynucleotides (ddNTPs)

These stop DNA synthesis at specific bases.

This creates DNA fragments of different lengths.

Scientists then separate fragments by size and determine the sequence.

---

# Characteristics of Sanger Sequencing

| Feature | Sanger Sequencing |
|---|---|
| Read Length | Long (~500–1000 bp) |
| Accuracy | Very high |
| Throughput | Low |
| Cost per base | Expensive |
| Speed | Slow compared to modern methods |

---

# Limitations of Sanger Sequencing

Sanger sequencing was revolutionary, but it had problems:
- low throughput
- expensive for large genomes
- time-consuming

Sequencing an entire human genome initially took:
- years
- billions of dollars

Scientists needed faster technologies.

---

# Next-Generation Sequencing (NGS)

Next-generation sequencing (NGS) refers to modern high-throughput sequencing technologies.

NGS changed biology completely because it allowed:
- millions of DNA fragments to be sequenced simultaneously

This massively reduced:
- time
- cost

and increased:
- throughput
- scalability

---

# Major Sequencing Platforms

Important modern sequencing technologies include:

| Technology | Company |
|---|---|
| Illumina Sequencing | Illumina |
| Oxford Nanopore Sequencing | Oxford Nanopore Technologies |
| PacBio Sequencing | Pacific Biosciences |

Each technology has strengths and weaknesses.

---

# Illumina Sequencing

Illumina is currently one of the most widely used sequencing technologies.

It produces:
- short reads
- high accuracy
- massive throughput

Widely used in:
- population genomics
- transcriptomics
- variant calling
- conservation genomics

---

# How Illumina Sequencing Works (Simplified)

## Step 1: DNA Fragmentation
DNA is broken into small fragments.

---

## Step 2: Adapter Addition
Special adapter sequences are attached.

---

## Step 3: Flow Cell Binding
DNA fragments attach to a flow cell surface.

---

## Step 4: Cluster Generation
Fragments are amplified into clusters.

---

## Step 5: Sequencing by Synthesis
Fluorescently labeled nucleotides are added.

Each incorporated base emits a signal detected by cameras.

---

# Illumina Characteristics

| Feature | Illumina |
|---|---|
| Read Length | Short (~150–300 bp) |
| Accuracy | Very high |
| Throughput | Extremely high |
| Cost per base | Low |
| Error Rate | Low |

---

# Short Reads vs Long Reads

## Short Reads
Examples:
- Illumina

Advantages:
- highly accurate
- cheaper
- high throughput

Disadvantages:
- difficult for repetitive regions
- genome assembly challenges

---

## Long Reads
Examples:
- Nanopore
- PacBio

Advantages:
- better genome assembly
- resolves structural variants
- spans repetitive regions

Disadvantages:
- historically higher error rates
- sometimes more expensive

---

# Oxford Nanopore Sequencing

One of the most exciting modern technologies.

Developed by:
- :contentReference[oaicite:1]{index=1}

Nanopore sequencing can produce:
- ultra-long reads
- portable sequencing
- real-time sequencing

---

# How Nanopore Sequencing Works

DNA passes through tiny protein pores called:
- nanopores

As DNA moves through the pore:
- electrical current changes

Different bases produce different signal patterns.

The system converts electrical signals into DNA sequences.

This is fundamentally different from fluorescence-based sequencing.

---

# Why Nanopore Is Revolutionary

Nanopore devices can be:
- portable
- small
- used in field conditions

Scientists have used Nanopore sequencing:
- in rainforests
- during disease outbreaks
- in remote areas
- even in space

---

# Nanopore Characteristics

| Feature | Nanopore |
|---|---|
| Read Length | Very long |
| Real-time sequencing | Yes |
| Portability | Excellent |
| Throughput | Moderate to high |
| Error Rate | Higher than Illumina (improving rapidly) |

---

# PacBio Sequencing

PacBio sequencing uses:
- Single Molecule Real-Time (SMRT) sequencing

Produces:
- highly accurate long reads

Very useful for:
- genome assembly
- structural variant detection
- complex genomes

---

# Sequencing Coverage

Coverage refers to:
> how many times a DNA region is sequenced

Example:

```text
10X coverage
```

means:
- each base is sequenced on average 10 times

Higher coverage usually means:
- greater confidence
- better variant detection

---

# Sequencing Reads

Sequencing machines produce:
- reads

A read is:
> a short or long DNA sequence generated by a sequencing machine

Example:

```text
ATGCGTAGCTA
```

Millions of reads are generated during sequencing.

---

# Paired-End Sequencing

Illumina commonly uses:
- paired-end sequencing

This means DNA fragments are sequenced from:
- both ends

Advantages:
- better alignment
- improved assembly
- better structural variant detection

---

# FASTQ Files

Raw sequencing reads are usually stored in:
- FASTQ files

FASTQ contains:
- sequence
- quality scores

Example:

```text
@READ_001
ATGCGTAC
+
IIIIIIII
```

You will work extensively with FASTQ files in bioinformatics.

---

# Sequencing Errors

No sequencing technology is perfect.

Errors can occur because of:
- chemistry limitations
- signal detection problems
- amplification biases

Different technologies have different error profiles.

---

# Quality Scores

Sequencing reads include quality information.

Higher quality scores indicate:
- greater confidence in base calls

Quality control is a major step in genomics workflows.

---

# Applications of Sequencing

DNA sequencing is used in:

## Medicine
- cancer genomics
- rare disease diagnosis
- personalized medicine

---

## Evolutionary Biology
- phylogenetics
- ancient DNA
- adaptation studies

---

## Conservation Genomics
- population structure
- genetic diversity
- inbreeding analysis

---

## Microbiology
- pathogen detection
- outbreak tracking
- microbiome studies

---

# The Cost Revolution

The cost of sequencing has dropped dramatically.

Early human genome:
- billions of dollars

Modern genome sequencing:
- sometimes less than $1000

This rapid cost reduction accelerated the genomics revolution.

---

# Why Sequencing Created Computational Biology

Modern sequencing produces enormous datasets.

Researchers must:
- store huge files
- align millions of reads
- detect variants
- run pipelines
- automate analyses

This is why genomics relies heavily on:
- Linux
- HPC systems
- bioinformatics tools
- scripting

Sequencing technology and computational biology evolved together.

---

# Important Terms

| Term | Meaning |
|---|---|
| Sequencing | Determining DNA base order |
| Read | DNA sequence generated by machine |
| Coverage | Average sequencing depth |
| Flow Cell | Surface used in Illumina sequencing |
| FASTQ | Raw sequencing file |
| Short Read | Small DNA read (~100–300 bp) |
| Long Read | Large sequencing read |
| Paired-End | Sequencing from both ends |

---

# Recommended YouTube Videos

## Sanger Sequencing
- [Sanger Sequencing Explained](https://www.youtube.com/watch?v=ev2j8djx_zY&utm_source=chatgpt.com)

## Illumina Sequencing
- [Illumina Sequencing Animation](https://www.youtube.com/watch?v=fCd6B5HRaZ8&utm_source=chatgpt.com)

## Oxford Nanopore Sequencing
- [Nanopore Sequencing Explained](https://www.youtube.com/watch?v=RcP85JHLmnI&utm_source=chatgpt.com)

## Next Generation Sequencing (NGS)
- [Next Generation Sequencing Basics](https://www.youtube.com/watch?v=mI0Fo9kaWqo&utm_source=chatgpt.com)

## PacBio Sequencing
- [PacBio SMRT Sequencing Overview](https://www.youtube.com/watch?v=v8p4ph2MAvI&utm_source=chatgpt.com)

---

# Final Thought

Sequencing technologies allowed scientists to directly read the code of life.

They transformed biology from:
- small-scale experiments
to
- genome-scale science

Modern genomics, bioinformatics, and computational biology all exist because DNA sequencing became fast, scalable, and accessible.
