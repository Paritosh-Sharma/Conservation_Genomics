---
title: Basic Variant Filtering
parent: Population Genomics
nav_order: 4
---

# Basic Variant Filtering

## Why Do We Filter Variants?

We now have:

```text
ecoli_population.vcf
```

This file contains:

> all detected genomic variants

But an important truth in genomics is:

> Raw variants are not always reliable.

Some variants may appear because of:

- sequencing errors
- low coverage
- poor alignment
- technical noise
- uncertain evidence

If we analyze poor-quality variants:

❌ misleading PCA  
❌ unreliable trees  
❌ false biological interpretation

This is why:

# Variant Filtering

is one of the most important steps in population genomics.

---

# Think of Filtering Like Cleaning Data

Suppose you collect field data.

Some measurements may be:

```text
incorrect
```

Would you analyze them blindly?

Usually:

```text
No
```

Similarly:

In genomics:

```text
raw VCF ≠ final dataset
```

We first clean the variants.

---

# What Do We Usually Filter?

Common filtering criteria:

### Variant Quality

Low-confidence SNPs are removed.

---

### Missing Data

Variants absent in many individuals are removed.

---

### Minor Allele Frequency (MAF)

Rare variants can sometimes introduce noise.

---

### Read Depth

Very low coverage variants may be unreliable.

---

# Tool We Will Use

We will use:

# BCFtools

and

# VCFtools

These are standard tools in population genomics.

---

# Step 1: Create Filtering Folder

Create results directory.

```bash
mkdir -p results/filtered_variants
```

---

# Step 2: Inspect Variant Quality

Before filtering:

let us understand the data.

Extract quality values:

```bash
bcftools query \
-f '%QUAL\n' \
results/variants/ecoli_population.vcf \
| head
```

You may see:

```text
99
80
40
12
```

Higher values:

```text
more confidence
```

Low values:

```text
less reliable
```

---

# What Is a Good QUAL Threshold?

Common beginner threshold:

```text
QUAL > 30
```

Why?

Because:

```text
higher confidence
```

while still retaining useful SNPs.

This is not universal.

Different projects use different thresholds.

But for learning:

```text
30
```

is a good start.

---

# Step 3: Filter by Variant Quality

Run:

```bash
bcftools filter \
-i 'QUAL>30' \
results/variants/ecoli_population.vcf \
-o results/filtered_variants/ecoli_qual30.vcf
```

---

# Understanding This Command

### `-i`

Means:

```text
include variants satisfying condition
```

---

### `'QUAL>30'`

Keep only variants with:

```text
quality greater than 30
```

---

### Output

Saved as:

```text
ecoli_qual30.vcf
```

---

# Step 4: Compare Variant Counts

Before filtering:

```bash
grep -v "^#" \
results/variants/ecoli_population.vcf | wc -l
```

---

After filtering:

```bash
grep -v "^#" \
results/filtered_variants/ecoli_qual30.vcf | wc -l
```

Ask:

```text
How many variants were removed?
```

---

# Step 5: Filter Missing Data

Sometimes variants are missing in samples.

Example:

```text
sample1 = SNP
sample2 = missing
sample3 = missing
sample4 = SNP
```

Too much missing data can distort analyses.

We can remove such SNPs.

---

## Missingness Filter

Run:

```bash
vcftools \
--vcf results/filtered_variants/ecoli_qual30.vcf \
--max-missing 0.8 \
--recode \
--out results/filtered_variants/ecoli_missing
```

---

# What Does This Mean?

```text
0.8 = 80%
```

Keep SNPs present in at least:

```text
80% of samples
```

Remove highly missing variants.

---

# Step 6: Understand Minor Allele Frequency (MAF)

Suppose:

4 samples.

Variant:

```text
A A A G
```

Only:

```text
1 sample
```

has:

```text
G
```

This is:

```text
rare allele
```

called:

# Minor Allele Frequency (MAF)

---

# Why Filter Rare Variants?

Very rare variants may:

- add noise
- distort clustering
- complicate PCA

Common beginner threshold:

```text
MAF > 0.05
```

Meaning:

```text
variant appears at least 5%
```

of the time.

---

# Step 7: Filter by MAF

Run:

```bash
vcftools \
--vcf results/filtered_variants/ecoli_missing.recode.vcf \
--maf 0.05 \
--recode \
--out results/filtered_variants/ecoli_final
```

---

# What Happened?

We now have:

```text
ecoli_final.recode.vcf
```

This is our:

# filtered population genomics dataset

This file will be used for:

- PCA
- clustering
- phylogenetic trees
- genomic statistics

---

# Step 8: Compare Variant Counts Again

Count:

```bash
grep -v "^#" \
results/filtered_variants/ecoli_final.recode.vcf | wc -l
```

Compare:

```text
Raw VCF
↓
Filtered VCF
```

How much changed?

---

# Why Filtering Matters

Imagine:

### No filtering

Noisy variants.

Messy PCA.

Misleading tree.

---

### Proper filtering

Cleaner biological signal.

Better interpretation.

This is why filtering is standard practice.

---

# Visualizing the Workflow

We started with:

```text
Raw VCF
```

Then:

```text
Quality filtering
        ↓
Missing data filtering
        ↓
MAF filtering
        ↓
High-quality VCF
```

This is:

# standard population genomics practice

---

# Practice Commands

## Count variants

```bash
grep -v "^#" \
results/variants/ecoli_population.vcf | wc -l
```

---

## Quality filtering

```bash
bcftools filter \
-i 'QUAL>30' \
results/variants/ecoli_population.vcf \
-o results/filtered_variants/ecoli_qual30.vcf
```

---

## Missingness filtering

```bash
vcftools \
--vcf results/filtered_variants/ecoli_qual30.vcf \
--max-missing 0.8 \
--recode \
--out results/filtered_variants/ecoli_missing
```

---

## MAF filtering

```bash
vcftools \
--vcf results/filtered_variants/ecoli_missing.recode.vcf \
--maf 0.05 \
--recode \
--out results/filtered_variants/ecoli_final
```

---

## Count filtered SNPs

```bash
grep -v "^#" \
results/filtered_variants/ecoli_final.recode.vcf | wc -l
```

---

# What Happens Next?

Now that we have:

```text
high-quality variants
```

we are ready for:

# Basic Population Genomics Statistics

We will learn:

- SNP counts
- allele frequencies
- missingness
- summary statistics

using:

# VCFtools

before moving into:

# PCA Analysis

---

# Final Thought

Filtering may seem boring,

but it is one of the most important steps in genomics.

Because:

> good biological conclusions depend on good-quality variants.
