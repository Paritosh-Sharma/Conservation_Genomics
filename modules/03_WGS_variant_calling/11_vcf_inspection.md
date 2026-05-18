---
title: VCF Inspection
parent: WGS Variant Calling
nav_order: 12
---

# Understanding VCF Files

## We Have Variants — But What Do They Mean?

After completing:

```text
FASTQ
↓
Alignment
↓
BAM
↓
Sorting + Indexing
↓
Variant Calling
↓
VCF
```

we now have:

```text
sample1.vcf
```

and

```text
ecoli_population.vcf
```

These files contain:

> genetic variants detected in our sequencing data

But an important question remains:

> What exactly is inside a VCF file?

This file becomes the foundation for:

- population genomics
- SNP analysis
- evolutionary studies
- clinical genomics
- conservation genetics

Understanding VCF files is one of the most important genomics skills.

---

# What Is a VCF File?

VCF stands for:

# Variant Call Format

A VCF file stores:

- SNPs
- insertions
- deletions
- genotype information
- variant quality information

Think of a VCF as:

> a catalogue of genomic differences

between:

```text
sample genome
```

and

```text
reference genome
```

---

# Step 1: Inspect the VCF File

View the beginning:

```bash
head results/variants/sample1.vcf
```

You will see something like:

```text
##fileformat=VCFv4.2
##source=bcftools
#CHROM POS ID REF ALT QUAL FILTER INFO
```

---

# Two Major Parts of a VCF

A VCF has:

## 1. Metadata

Lines beginning with:

```text
##
```

Example:

```text
##fileformat=VCFv4.2
```

Contains:
- software info
- filters
- annotations
- metadata

---

## 2. Variant Table

Starts with:

```text
#CHROM
```

This is the main data table.

---

# Step 2: View Only Variants

Remove metadata:

```bash
grep -v "^#" \
results/variants/sample1.vcf | head
```

Example:

```text
NC_000913.3  1054  .  A  G  99  PASS  .
```

This represents:

> one variant position

---

# Understanding VCF Columns

Let us decode this:

```text
NC_000913.3  1054  .  A  G  99  PASS  .
```

---

## CHROM

Example:

```text
NC_000913.3
```

Represents:

> chromosome or contig

For our dataset:

```text
E. coli chromosome
```

---

## POS

Example:

```text
1054
```

Represents:

> genomic position

Meaning:

```text
Position 1054
```

on the chromosome.

---

## ID

Example:

```text
.
```

Usually:

```text
known variant ID
```

Often empty (`.`) in newly called variants.

---

## REF (Reference Allele)

Example:

```text
A
```

This is:

> base present in the reference genome

---

## ALT (Alternate Allele)

Example:

```text
G
```

This is:

> observed variant base

Meaning:

```text
A → G
```

SNP detected.

---

## QUAL

Example:

```text
99
```

Represents:

> confidence score

Higher score:

```text
more reliable variant
```

Low quality:

```text
possible false positive
```

---

## FILTER

Example:

```text
PASS
```

Means:

```text
variant passed quality checks
```

Possible outcomes:

| Value | Meaning |
|---|---|
| PASS | Good variant |
| LowQual | Low confidence |

---

## INFO

Contains:

```text
extra information
```

Example:
- depth
- allele counts
- annotations

May initially look complicated.

That is okay.

---

# Step 3: Count Variants

How many SNPs?

Run:

```bash
grep -v "^#" \
results/variants/sample1.vcf | wc -l
```

This gives:

```text
total number of variants
```

---

# Step 4: Compare Samples

Check:

```bash
grep -v "^#" \
results/variants/sample2.vcf | wc -l
```

Then compare:

```text
sample1 vs sample2
```

Different samples may have:

```text
different SNP counts
```

Why?

Because genomes differ.

---

# Step 5: Inspect Multi-Sample VCF

Now inspect:

```bash
head results/variants/ecoli_population.vcf
```

This is more exciting.

Because now we have:

> variants across multiple individuals

---

# View Variant Records

Run:

```bash
grep -v "^#" \
results/variants/ecoli_population.vcf | head
```

You may see:

```text
CHROM POS REF ALT ... sample1 sample2 sample3 sample4
```

This is:

# Multi-Sample VCF

Very important for:

- population genomics
- PCA
- phylogenetics
- ancestry
- diversity analysis

---

# Understanding Genotypes

In multi-sample VCFs:

you may see:

```text
0/0
0/1
1/1
```

These are:

# Genotypes

---

## 0/0

Means:

```text
same as reference
```

No variant.

---

## 0/1

Means:

```text
heterozygous
```

One reference allele.

One alternate allele.

---

## 1/1

Means:

```text
variant present
```

Homozygous alternate.

---

# Important Note About Bacteria

Because *E. coli* is:

```text
haploid
```

genotypes may look simpler than in humans.

Still useful for learning VCF structure.

---

# Step 6: Search Specific Variants

Find chromosome positions:

```bash
grep -v "^#" \
results/variants/sample1.vcf | head
```

Pick one position.

Then inspect it again in:

# IGV

This connects:

```text
VCF prediction
↓
Visual evidence
```

Very powerful concept.

---

# Step 7: Filter Variants by Quality

Sometimes low-quality variants appear.

Keep only good-quality variants:

```bash
bcftools filter \
-i 'QUAL>30' \
results/variants/sample1.vcf \
-o results/variants/sample1_filtered.vcf
```

---

# Why Filter Variants?

Poor-quality variants may result from:

- sequencing errors
- bad alignments
- low coverage

Filtering improves:

```text
confidence
```

in downstream analyses.

Very important for:

- population genomics
- clinical genomics

---

# Useful Commands

## View beginning

```bash
head results/variants/sample1.vcf
```

---

## View only variants

```bash
grep -v "^#" \
results/variants/sample1.vcf | head
```

---

## Count variants

```bash
grep -v "^#" \
results/variants/sample1.vcf | wc -l
```

---

## Filter high-quality SNPs

```bash
bcftools filter \
-i 'QUAL>30' \
results/variants/sample1.vcf \
-o results/variants/sample1_filtered.vcf
```

---

## Count filtered variants

```bash
grep -v "^#" \
results/variants/sample1_filtered.vcf | wc -l
```

---

# Why VCF Matters So Much

VCF files are central to:

- population genomics
- GWAS
- ancestry analysis
- conservation genetics
- disease genomics
- evolutionary biology

Most modern genomics begins with:

```text
VCF data
```

---

# What Happens Next?

You have now completed:

# A Real WGS Pipeline

```text
FASTQ
↓
Quality Control
↓
Alignment
↓
BAM
↓
Sorting + Indexing
↓
Variant Calling
↓
VCF
↓
IGV Visualization
```

Next, we will automate everything using:

# A Complete Pipeline Script

So students can run:

```bash
bash run_pipeline.sh
```

and execute the full workflow automatically.

---

VCF files are the language of genomic variation.

If FASTQ represents:

```text
raw sequencing
```

then VCF represents:

> biological differences encoded in genomes.
