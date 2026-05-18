---
title: Understanding the Population VCF
parent: Population Genomics
nav_order: 3
---

# Understanding the Population VCF File

## Our Starting Point

In Module 03, we generated:

```text
ecoli_population.vcf
```

This file contains:

> genetic variants detected across multiple samples

Now we need to understand:

> What exactly is stored inside this file?

Because almost every population genomics analysis begins with:

# A Multi-Sample VCF

Before doing:
- PCA
- phylogenetic trees
- clustering
- diversity statistics

we must first understand:

```text
how variation is represented
```

inside a VCF.

---

# What Is Different About a Population VCF?

In the WGS module, we looked at:

```text
sample1.vcf
```

That contained variants for:

```text
one sample
```

Now we are using:

```text
ecoli_population.vcf
```

This contains variants for:

```text
multiple individuals
```

Meaning:

Instead of asking:

```text
What differs from reference?
```

we ask:

```text
How do individuals differ from each other?
```

This is a major shift in thinking.

---

# Step 1: Locate the Population VCF

Move into the WGS project:

```bash
cd 03_wgs_variant_calling_pipeline
```

Check file:

```bash
ls results/variants
```

Expected:

```text
ecoli_population.vcf
```

---

# Step 2: View the Beginning of the File

Run:

```bash
head results/variants/ecoli_population.vcf
```

You will see:

```text
##fileformat=VCFv4.2
##source=bcftools
...
#CHROM POS ID REF ALT QUAL FILTER INFO FORMAT sample1 sample2 sample3 sample4
```

Looks intimidating?

Don't worry.

We will decode it step-by-step.

---

# Two Major Sections of a VCF

## 1. Metadata Section

Starts with:

```text
##
```

Contains:

- software info
- filters
- formatting
- annotations

Example:

```text
##fileformat=VCFv4.2
```

Usually not analyzed directly.

---

## 2. Variant Table

Starts with:

```text
#CHROM
```

This is where the important biology lives.

---

# Step 3: View Only Variant Records

Hide metadata:

```bash
grep -v "^#" \
results/variants/ecoli_population.vcf | head
```

Example:

```text
NC_000913.3 1054 . A G 99 PASS . GT 1 0 1 1
```

This represents:

> one genomic variant

shared across multiple samples.

---

# Understanding Each Column

---

## CHROM

Example:

```text
NC_000913.3
```

Represents:

> chromosome or genomic contig

For us:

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

## REF

Example:

```text
A
```

Represents:

> reference allele

The base in:

```text
reference genome
```

---

## ALT

Example:

```text
G
```

Represents:

> alternate allele

Meaning:

```text
A → G
```

variant exists.

---

## QUAL

Example:

```text
99
```

Confidence score.

Higher:

```text
more reliable SNP
```

---

## FILTER

Example:

```text
PASS
```

Meaning:

```text
variant passed filters
```

Good-quality SNP.

---

## FORMAT

Example:

```text
GT
```

Means:

# Genotype

How variants are represented for each sample.

---

# Sample Columns

After FORMAT:

you see:

```text
sample1
sample2
sample3
sample4
```

These columns contain:

> genotype information

for each individual.

This is what makes population genomics possible.

---

# Step 4: Understand Genotypes

You may see:

```text
0
1
0/0
0/1
1/1
```

These represent:

# Alleles

---

## Meaning of Numbers

| Number | Meaning |
|---|---|
| 0 | Reference allele |
| 1 | Alternate allele |

---

# Example Interpretation

Suppose:

```text
REF = A
ALT = G
```

Then:

---

## 0/0

Means:

```text
A A
```

No variant.

Same as reference.

---

## 0/1

Means:

```text
A G
```

Heterozygous.

---

## 1/1

Means:

```text
G G
```

Variant present.

---

# Important Note About Bacteria

Our organism:

```text
E. coli
```

is:

# Haploid

Meaning:

```text
one chromosome copy
```

instead of:

```text
two copies
```

like humans.

So genotype representation may look simpler:

```text
0
1
```

instead of:

```text
0/0
0/1
1/1
```

Still useful for learning population genomics.

---

# Step 5: Count Total Variants

How many SNPs exist?

Run:

```bash
grep -v "^#" \
results/variants/ecoli_population.vcf | wc -l
```

This gives:

```text
number of variants
```

across samples.

---

# Step 6: Check Sample Names

View VCF header:

```bash
grep "^#CHROM" \
results/variants/ecoli_population.vcf
```

You will see:

```text
sample1 sample2 sample3 sample4
```

These are:

> individuals being compared

---

# Step 7: View a Few Variants

Inspect:

```bash
grep -v "^#" \
results/variants/ecoli_population.vcf | head -5
```

Ask yourself:

### Which samples have the variant?

### Which match the reference?

### Are some samples genetically similar?

Already:

you are beginning to think like a population genomicist.

---

# Step 8: Basic VCF Statistics

Run:

```bash
bcftools stats \
results/variants/ecoli_population.vcf \
> results/variants/population_stats.txt
```

View:

```bash
head results/variants/population_stats.txt
```

This gives:

- SNP counts
- variant types
- summary statistics

Very useful for QC.

---

# Why Multi-Sample VCFs Matter

Without a multi-sample VCF:

we cannot compare individuals.

With a population VCF:

we can ask:

```text
Who is genetically similar?
```

and

```text
Who is genetically different?
```

This enables:

- PCA
- clustering
- phylogenetics
- diversity analyses

---

# Important Mindset Shift

In WGS:

we focused on:

```text
sample vs reference
```

Now:

we focus on:

```text
sample vs sample
```

This is:

# Population Thinking

---

# Practice Commands

## View VCF header

```bash
head results/variants/ecoli_population.vcf
```

---

## View variants only

```bash
grep -v "^#" \
results/variants/ecoli_population.vcf | head
```

---

## Count variants

```bash
grep -v "^#" \
results/variants/ecoli_population.vcf | wc -l
```

---

## View sample names

```bash
grep "^#CHROM" \
results/variants/ecoli_population.vcf
```

---

## Generate statistics

```bash
bcftools stats \
results/variants/ecoli_population.vcf \
> results/variants/population_stats.txt
```

---

# What Happens Next?

Before doing PCA or trees,

we must first improve our data quality.

Because:

> not all SNPs are trustworthy.

Next we learn:

# Variant Filtering

to remove:

- low-quality variants
- weak evidence
- noisy SNPs

This is standard practice in population genomics.

---
