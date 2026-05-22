---
title: FASTQ Files
parent: WGS Variant Calling
nav_order: 4
---

# Understanding FASTQ Files

## Before Analysis, Understand Your Data

We now have:

☑ sequencing reads  
☑ multiple samples  
☑ a reference genome

But before running any bioinformatics tool, a good researcher first asks:

> What does my data actually look like?

In genomics, raw sequencing data is usually stored in:

# FASTQ files

Understanding FASTQ is extremely important because:

> every genomics pipeline begins here.

---

# What Is a FASTQ File?

A FASTQ file stores:

1. DNA sequences (**reads**)  
2. Sequencing quality scores

It is the standard format for:

```text
Raw sequencing output
```

from sequencing machines like:

- Illumina
- Nanopore
- PacBio

In this workshop, we are working with:

```text
Illumina paired-end FASTQ files
```

---

# Why Is It Called FASTQ?

The name comes from:

```text
FASTA + Quality
```

FASTA stores only sequences.

FASTQ stores:

```text
Sequence + sequencing quality
```

This extra information is very important because sequencing machines can make mistakes.

---

# Step 1: Move Into Data Folder

Go to the data directory.

```bash
cd 03_wgs_variant_calling_pipeline/data
```

Check files:

```bash
ls
```

You should see:

```text
sample1_R1.fastq.gz
sample1_R2.fastq.gz
sample2_R1.fastq.gz
sample2_R2.fastq.gz
...
```

---

# Step 2: Why Can't We Open FASTQ Normally?

Our files end with:

```text
.gz
```

This means they are compressed.

If you try:

```bash
cat sample1_R1.fastq.gz
```

you will see unreadable text.

Instead, use:

```bash
zcat
```

or

```bash
gunzip -c
```

to inspect compressed files.

---

# Step 3: View the First Few Reads

Run:

```bash
zcat sample1_R1.fastq.gz | head
```

You should see something like:

```text
@SRR2584868.1
GATCGTAGCTAGCTAGCTAG
+
IIIIIIIIIIIIIIIIIIIII
```

Then another block:

```text
@SRR2584868.2
ATCGCGATCGATCGATCGA
+
IIIIIIIIIIIIIIIIIIII
```

This structure repeats millions of times.

---

# FASTQ Structure

Each sequencing read occupies:

```text
4 lines
```

Always.

Structure:

```text
Line 1 → Read ID
Line 2 → DNA Sequence
Line 3 → Separator (+)
Line 4 → Quality Scores
```

---

# Line 1: Read Identifier

Example:

```text
@SRR2584868.1
```

Contains:
- sequencing read ID
- machine metadata (sometimes)

Every read has a unique identifier.

---

# Line 2: DNA Sequence

Example:

```text
ATCGTAGCTAGCTAACGTA
```

This is the actual DNA sequence produced by the sequencing machine.

These short DNA fragments are called:

# Reads

---

# What Is a Read?

A read is:

> a DNA fragment sequenced by the machine

Instead of sequencing one giant chromosome in a single piece:

the machine breaks DNA into:

```text
millions of small fragments
```

and sequences each separately.

Later, bioinformatics reconstructs the genome.

---

# Line 3: The Separator

Example:

```text
+
```

Usually just:

```text
+
```

Separates sequence from quality information.

---

# Line 4: Quality Scores

Example:

```text
IIIIIIIIIIIIIIIII
```

This line represents:

> sequencing confidence

Each letter corresponds to a quality score for one base.

---

# Why Quality Matters

Sequencing machines are not perfect.

Sometimes they may misread bases.

Example:

Machine says:

```text
A
```

but actual base might be:

```text
G
```

Quality scores help estimate confidence.

---

# Phred Quality Scores

FASTQ quality uses:

# Phred scores

Higher score:

```text
higher confidence
```

Lower score:

```text
higher chance of sequencing error
```

---

# Simplified Quality Interpretation

| Score | Error Probability |
|---|---|
| Q10 | 1 in 10 |
| Q20 | 1 in 100 |
| Q30 | 1 in 1000 |
| Q40 | 1 in 10000 |

In genomics:

```text
Q30+
```

is generally considered good quality.

---

# Why Do We Care About Low Quality?

Poor quality reads can cause:

- false SNPs
- incorrect alignments
- bad variant calls

This is why:

```text
Quality Control (QC)
```

is a major genomics step.

---

# Step 4: Count Number of Reads

Because each read occupies:

```text
4 lines
```

We can estimate read count.

Run:

```bash
zcat sample1_R1.fastq.gz | wc -l
```

Suppose output:

```text
400000
```

Then:

```text
400000 ÷ 4 = 100000 reads
```

---

# Quick Command Trick

Count reads automatically:

```bash
echo $(( $(zcat sample1_R1.fastq.gz | wc -l) / 4 ))
```

This gives approximate read count.

---

# Step 5: View More Reads

View first 20 lines:

```bash
zcat sample1_R1.fastq.gz | head -20
```

Observe:

```text
Every 4 lines = 1 read
```

Try identifying:
- read ID
- sequence
- quality score

---

# Step 6: Compare R1 and R2 Files

Check first read:

```bash
zcat sample1_R1.fastq.gz | head
```

Then:

```bash
zcat sample1_R2.fastq.gz | head
```

Notice:

```text
Same DNA fragment
↓
Sequenced from opposite ends
```

This is called:

# Paired-End Sequencing

---

# Why Paired-End Reads Matter

Advantages:
- better genome alignment
- improved variant calling
- better assembly
- more confidence

This is why most WGS projects use:

```text
paired-end sequencing
```

---

# FASTQ File Naming Convention

Example:

```text
sample1_R1.fastq.gz
```

Meaning:

| Part | Meaning |
|---|---|
| sample1 | Sample name |
| R1 | Forward read |
| fastq | File format |
| gz | Compressed |

---

# Why FASTQ Files Are Huge

Sequencing generates:

```text
millions of reads
```

Even compressed files can be:
- GBs
- hundreds of GBs
- TBs

This is why genomics relies on:
- Linux
- HPC systems
- compression

---

# A Real Bioinformatics Mindset

Before using any tool, always ask:

```text
What kind of file is this?
What does it contain?
What does each line mean?
```

Good bioinformaticians inspect data first.

---

# Practice Commands

## View first read

```bash
zcat sample1_R1.fastq.gz | head -4
```

---

## View first 5 reads

```bash
zcat sample1_R1.fastq.gz | head -20
```

---

## Count lines

```bash
zcat sample1_R1.fastq.gz | wc -l
```

---

## Count reads

```bash
echo $(( $(zcat sample1_R1.fastq.gz | wc -l) / 4 ))
```

---

## Compare R1 and R2

```bash
zcat sample1_R1.fastq.gz | head

zcat sample1_R2.fastq.gz | head
```

---

# What Happens Next?

Now that we understand what sequencing reads look like, we will ask:

> Are these reads actually good quality?

The next step is:

# Quality Control (FastQC)

We will:
- check sequencing quality
- inspect GC content
- identify low-quality regions
- detect sequencing problems
---
