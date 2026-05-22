---
title: Indexing
parent: WGS Variant Calling
nav_order: 6
---

# Reference Genome Preparation

## Before Alignment, We Need a Reference Genome

We now have:

☑ sequencing reads (FASTQ)  
☑ quality-checked data  
☑ multiple samples

But we still cannot identify variants.

Why?

Because sequencing reads are only:

```text
small DNA fragments
```

We do not yet know:

> where these fragments belong in the genome.

To solve this, we need a:

# Reference Genome

---

# What Is a Reference Genome?

A reference genome is:

> a standard genome sequence used for comparison

It acts like a:

```text
map
```

for sequencing reads.

Example:

Suppose sequencing produced this read:

```text
ATGCTAAC
```

Where does it belong?

The aligner searches the reference genome and finds:

```text
Genome Position 1054
```

This process is called:

# Alignment

---

# Why Is Alignment Necessary?

Without alignment:

❌ we do not know genomic positions  
❌ variants cannot be detected  
❌ biological interpretation is impossible

Alignment helps us answer:

```text
Where does every read belong?
```

Only after alignment can we do:

```text
Variant Calling
```

---

# What Reference Are We Using?

We downloaded:

```text
ecoli_reference.fa
```

This is the reference genome for:

```text
Escherichia coli
```

Stored in:

```text
reference/
```

Check:

```bash
ls reference
```

Expected:

```text
ecoli_reference.fa
```

---

# Step 1: Inspect the Reference Genome

View first few lines:

```bash
head reference/ecoli_reference.fa
```

Example:

```text
>NC_000913.3 Escherichia coli ...
ATGCGTACCGTAGCTAGCTA...
```

---

# Understanding FASTA Format

Reference genomes are stored as:

# FASTA files

Structure:

```text
>Header
DNA sequence
```

Example:

```text
>chromosome_1
ATGCGTAGCTA
```

---

# Why Can't BWA Read FASTA Directly?

Imagine searching for:

```text
ATGCTAAC
```

inside a genome of:

```text
4.6 million bases
```

Doing this repeatedly for:

```text
millions of reads
```

would be very slow.

Solution:

# Indexing

---

# What Is Genome Indexing?

Indexing creates:

> searchable lookup structures

that allow fast searching.

Think of it like:

```text
Book without index → slow
Book with index → fast
```

Genome indexing makes alignment efficient.

---

# Step 2: Create Results Folder

Make alignment directory.

```bash
mkdir -p results/alignment
```

---

# Step 3: Index Reference Genome for BWA

Run:

```bash
bwa index reference/ecoli_reference.fa
```

This may take:

```text
a few seconds
```

because the *E. coli* genome is small.

---

# What Just Happened?

BWA created several index files.

Check:

```bash
ls reference
```

Expected:

```text
ecoli_reference.fa
ecoli_reference.fa.amb
ecoli_reference.fa.ann
ecoli_reference.fa.bwt
ecoli_reference.fa.pac
ecoli_reference.fa.sa
```

---

# What Are These Files?

These are:

# BWA Index Files

They allow:

```text
fast alignment
```

---

# Understanding Index Files

| File | Purpose |
|---|---|
| `.amb` | Ambiguous bases |
| `.ann` | Genome annotation metadata |
| `.bwt` | Burrows-Wheeler index |
| `.pac` | Packed sequence |
| `.sa` | Suffix array |

Do not edit these files.

They are generated automatically.

---

# Step 4: Create FASTA Index for SAMtools

BWA indexing is not enough.

Other tools such as:

```text
samtools
bcftools
```

also need indexing.

Run:

```bash
samtools faidx reference/ecoli_reference.fa
```

---

# Check Files

```bash
ls reference
```

Expected:

```text
ecoli_reference.fa.fai
```

---

# What Is `.fai`?

FASTA index file.

Allows rapid access to:

```text
specific genomic regions
```

instead of reading the whole genome.

Very useful in:
- alignment
- variant calling
- visualization

---

# Step 5: Inspect FASTA Index

View:

```bash
head reference/ecoli_reference.fa.fai
```

Example output:

```text
NC_000913.3    4641652
```

Meaning:

| Column | Meaning |
|---|---|
| Chromosome/Contig Name | Sequence ID |
| Length | Genome size |

---

# Why Preparation Matters

Without indexing:

❌ alignment fails  
❌ variant calling becomes impossible  
❌ tools become extremely slow

This is why:

```text
reference preparation
```

is always done before alignment.

---

# A Real Bioinformatics Mindset

Before running a tool, ask:

```text
What input does it require?
Does it need indexing?
What files are generated?
```

---

# Folder Structure So Far

Your project should now look like:

```text
03_wgs_variant_calling_pipeline/
│
├── data/
│
├── reference/
│   ├── ecoli_reference.fa
│   ├── ecoli_reference.fa.amb
│   ├── ecoli_reference.fa.ann
│   ├── ecoli_reference.fa.bwt
│   ├── ecoli_reference.fa.fai
│   ├── ecoli_reference.fa.pac
│   └── ecoli_reference.fa.sa
│
├── results/
│   ├── alignment/
│   ├── fastqc/
│   └── multiqc/
│
├── scripts/
├── envs/
└── logs/
```

---

---

# What Happens Next?

Now we are finally ready for:

# Read Alignment with BWA

We will take:

```text
FASTQ reads
```

and map them onto:

```text
the reference genome
```

to determine:

> where every sequencing read belongs.

This is one of the most important steps in genomics.

---

A reference genome acts as the coordinate system of genomics.

Without it:

> sequencing reads are just disconnected DNA fragments.

Alignment transforms those fragments into biological information.
````
