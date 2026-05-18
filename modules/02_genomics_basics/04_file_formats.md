---
title: File Formats
parent: Genomics Basics
nav_order: 4
---

# File Formats in Genomics

## Why File Formats Matter

Modern genomics generates enormous amounts of data.

Every step of a genomics workflow produces files:
- raw sequencing reads
- alignments
- variants
- annotations
- genomic coordinates

Understanding file formats is one of the most important foundational skills in bioinformatics.

Many beginners struggle because they use tools without understanding:
- what files contain
- what each format represents
- how files move through a pipeline

This module will help you understand the most important genomics file formats.

---

# A Simplified Workflow

```text
Sequencing
    ↓
FASTQ
    ↓
Alignment
    ↓
SAM/BAM
    ↓
Variant Calling
    ↓
VCF
```

Each step produces a different file type.

---

# FASTA Format

FASTA is one of the simplest biological file formats.

It stores:
- DNA sequences
- RNA sequences
- protein sequences

---

# FASTA Structure

Example:

```text
>Human_chr1
ATGCGTAGCTAGCTAGCTA
```

---

# FASTA Components

| Symbol | Meaning |
|---|---|
| `>` | Header line |
| Sequence below | Biological sequence |

---

# Uses of FASTA

FASTA is commonly used for:
- reference genomes
- gene sequences
- protein databases

Examples:
- human reference genome
- mitochondrial genome
- transcript sequences

---

# FASTQ Format

FASTQ stores:
- sequencing reads
- quality scores

This is the standard format for raw sequencing data.

---

# FASTQ Structure

Example:

```text
@READ_001
ATGCGTAGCTA
+
IIIIIIIIIII
```

---

# FASTQ Components

| Line | Meaning |
|---|---|
| `@READ_001` | Read identifier |
| `ATGCGTAGCTA` | DNA sequence |
| `+` | Separator |
| `IIIIIIIIIII` | Quality scores |

---

# Why Quality Scores Matter

Sequencing machines can make mistakes.

FASTQ quality scores indicate:
- confidence in each base call

Higher quality:
- more reliable sequence

Lower quality:
- higher probability of sequencing error

---

# Phred Quality Scores

Quality scores are often represented as:
> Phred scores

Higher scores indicate:
- lower error probability

Approximate interpretation:

| Q Score | Error Probability |
|---|---|
| Q10 | 1 in 10 |
| Q20 | 1 in 100 |
| Q30 | 1 in 1000 |

Q30 is generally considered good-quality sequencing.

---

# Paired-End FASTQ Files

Illumina sequencing commonly generates:
- paired-end reads

Files usually look like:

```text
sample_R1.fastq.gz
sample_R2.fastq.gz
```

---

# Meaning of R1 and R2

| File | Meaning |
|---|---|
| R1 | Forward read |
| R2 | Reverse read |

Both reads originate from opposite ends of the same DNA fragment.

---

# Compressed Files

Sequencing data is huge.

FASTQ files are commonly compressed using:
- gzip

Compressed files end with:

```text
.gz
```

Example:

```text
sample.fastq.gz
```

---

# SAM Format

SAM stands for:

```text
Sequence Alignment/Map
```

SAM files store:
- aligned sequencing reads

After alignment, reads are mapped to a reference genome.

---

# SAM File Structure

Example:

```text
READ001  0  chr1  100  60  50M  *  0  0  ATGC...  IIII...
```

SAM files contain:
- read names
- chromosome positions
- alignment information
- quality metrics

---

# Why SAM Files Become Huge

SAM files are:
- text-based
- human-readable

But they become extremely large for real datasets.

Therefore, researchers usually convert SAM to BAM.

---

# BAM Format

BAM is:
> Binary version of SAM

Advantages:
- compressed
- faster
- smaller
- efficient for computation

Most genomics analyses use BAM instead of SAM.

---

# BAM Index Files

BAM files are often indexed.

Index files end with:

```text
.bai
```

Example:

```text
sample.bam
sample.bam.bai
```

Indexes allow rapid access to genomic regions.

---

# Reference Genome Files

Reference genomes are usually stored as:
- FASTA files

Example:

```text
human_genome.fa
```

Index files may include:

```text
.fa.fai
.dict
```

---

# VCF Format

VCF stands for:

```text
Variant Call Format
```

VCF files store:
- SNPs
- insertions
- deletions
- genotype information

VCF is one of the most important formats in genomics.

---

# Simplified VCF Example

```text
#CHROM POS ID REF ALT QUAL FILTER INFO
chr1  105  .  A  G  99  PASS  .
```

---

# Meaning of VCF Columns

| Column | Meaning |
|---|---|
| CHROM | Chromosome |
| POS | Position |
| REF | Reference allele |
| ALT | Alternate allele |
| QUAL | Variant confidence |
| FILTER | Quality filter result |

---

# Genotype Example

Example genotypes:

```text
0/0
0/1
1/1
```

Meaning:

| Genotype | Interpretation |
|---|---|
| 0/0 | Homozygous reference |
| 0/1 | Heterozygous |
| 1/1 | Homozygous alternate |

---

# BED Format

BED files store:
- genomic coordinates

Used for:
- genomic intervals
- annotation regions
- masking regions

Example:

```text
chr1  1000  2000
```

---

# GFF and GTF Files

These files contain:
- genome annotations

Examples:
- genes
- exons
- transcripts

Widely used in:
- transcriptomics
- genome annotation

---

# Common File Extensions

| Extension | Meaning |
|---|---|
| `.fa` / `.fasta` | FASTA |
| `.fastq` | FASTQ |
| `.sam` | SAM |
| `.bam` | BAM |
| `.vcf` | Variant file |
| `.bed` | Genomic intervals |
| `.gff` / `.gtf` | Annotation files |

---

# File Flow in a Genomics Pipeline

```text
Reference Genome → FASTA

Sequencing → FASTQ

Alignment → SAM/BAM

Variant Calling → VCF

Annotation → GFF/GTF
```

Understanding this flow is extremely important.

---

# Why Bioinformaticians Must Understand File Formats

Without understanding formats, students often:
- misuse tools
- confuse file types
- break pipelines
- lose data

Understanding formats helps researchers:
- debug workflows
- interpret results
- build pipelines
- automate analyses

---

# Viewing Files in Linux

Common Linux commands:

## View file
```bash
less sample.vcf
```

---

## Count lines
```bash
wc -l sample.fastq
```

---

## View beginning of file
```bash
head sample.fastq
```

---

## Search text
```bash
grep chr1 sample.vcf
```

These commands are essential in bioinformatics.

---

# Important Concepts

## Compression
Large genomics files are usually compressed.

---

## Indexing
Allows rapid searching/access.

---

## Binary vs Text Formats

| Type | Example |
|---|---|
| Text | FASTA, FASTQ, VCF |
| Binary | BAM |

Binary formats are faster and smaller.

---

# Real Pipeline Example

```text
sample_R1.fastq.gz
sample_R2.fastq.gz
        ↓
BWA Alignment
        ↓
sample.bam
        ↓
Variant Calling
        ↓
sample.vcf
```

This is very close to real genomics workflows.

---

# Recommended YouTube Videos

## FASTQ Explained
- [FASTQ File Format Explained](https://www.youtube.com/watch?v=2Tz7fWevJ6s&utm_source=chatgpt.com)

## SAM and BAM Files
- [Understanding SAM/BAM Files](https://www.youtube.com/watch?v=6qIzP9jB0yQ&utm_source=chatgpt.com)

## VCF Files Explained
- [VCF File Format Basics](https://www.youtube.com/watch?v=8m6hHRlKwxY&utm_source=chatgpt.com)

## Bioinformatics File Formats
- [Common Bioinformatics File Formats](https://www.youtube.com/watch?v=QkM5g5f0s1A&utm_source=chatgpt.com)

## Linux Commands for Bioinformatics
- [Linux Commands for Bioinformatics Beginners](https://www.youtube.com/watch?v=oxuRxtrO2Ag&utm_source=chatgpt.com)

---

# Practice Questions

1. What is the difference between FASTA and FASTQ?

2. Why are BAM files preferred over SAM files?

3. What information is stored in a VCF file?

4. What is the purpose of quality scores in FASTQ?

5. Why are genomics files often compressed?

---

Once you understand:
- FASTQ
- BAM
- VCF
- FASTA

many genomics pipelines become much easier to understand.
