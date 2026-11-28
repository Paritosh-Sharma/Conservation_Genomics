---
title: PLINK and LD Pruning
parent: Population Genomics
nav_order: 7
---

# PLINK and LD Pruning

## What Is PLINK?

**PLINK** is one of the most widely used programs in population genetics.

It can:

- convert between genotype formats
- calculate PCA, heterozygosity, inbreeding and distances
- find runs of homozygosity
- run association studies (GWAS)

PLINK works fast because it stores genotypes in a compact **binary** format.

> We use **PLINK 1.9** (the command is `plink`). PLINK 2 (`plink2`) uses slightly different options.

---

# Step 1: Convert VCF to PLINK Binary Format

```bash
plink \
  --vcf results/filtered/blackbuck_filtered.vcf.gz \
  --double-id \
  --allow-extra-chr \
  --set-missing-var-ids @:# \
  --make-bed \
  --out results/plink/blackbuck
```

| Option | Meaning |
|---|---|
| `--vcf` | input VCF |
| `--double-id` | use the VCF sample name as both family ID and individual ID |
| `--allow-extra-chr` | accept chromosome names that are not human |
| `--set-missing-var-ids @:#` | name SNPs with no ID as `chromosome:position` |
| `--make-bed` | write binary PLINK files |
| `--out` | output prefix |

---

# The Three PLINK Files

```bash
ls results/plink/
```

```text
blackbuck.bed   genotypes (binary, not human-readable)
blackbuck.bim   one line per SNP
blackbuck.fam   one line per animal
blackbuck.log   what PLINK did
```

Look at the text files:

```bash
head -3 results/plink/blackbuck.bim
head -3 results/plink/blackbuck.fam
```

**.bim** columns:

| Column | Example | Meaning |
|---|---|---|
| 1 | 1 | chromosome |
| 2 | 1:1534 | SNP ID |
| 3 | 0 | genetic position (unknown here) |
| 4 | 1534 | position in bases |
| 5 | T | allele 1 (usually the minor allele) |
| 6 | G | allele 2 |

**.fam** columns: family ID, individual ID, father, mother, sex, phenotype.
Father, mother and sex are unknown here, so they are `0`, and the phenotype is `-9` (missing).

---

# Always Read the Log

```bash
cat results/plink/blackbuck.log
```

Look for lines like:

```text
... variants loaded from .bim file.
49 people (0 males, 0 females, 49 ambiguous) loaded from .fam.
```

> `ambiguous` sex is expected: our VCF has no sex information.

Checking the log is a habit that saves you from silent mistakes.

---

# What Is Linkage Disequilibrium (LD)?

SNPs that sit close together on a chromosome are usually inherited **together**.

```text
chromosome:  ──A────G──────C──────────────────T──
                └──┬──┘                       │
              close SNPs:                 far SNP:
           inherited together         inherited independently
```

This non-random association is called **linkage disequilibrium (LD)**.

If 20 SNPs in one block are always inherited together, they carry the information of **one** SNP, not 20.

---

# Why Remove Linked SNPs?

PCA and ADMIXTURE assume each SNP is **independent** evidence.

With strong LD:

- regions with many linked SNPs get too much weight
- a single long haplotype can create a fake "cluster" in PCA
- ADMIXTURE runs slower and its assumptions are broken

So before PCA and ADMIXTURE we **prune** SNPs in strong LD.

---

# Step 2: Find SNPs in Strong LD

```bash
plink \
  --bfile results/plink/blackbuck \
  --allow-extra-chr \
  --indep-pairwise 50 10 0.2 \
  --out results/plink/blackbuck_ld
```

`--indep-pairwise 50 10 0.2` means:

| Value | Meaning |
|---|---|
| 50 | look at windows of 50 SNPs |
| 10 | move the window 10 SNPs at a time |
| 0.2 | if two SNPs have r² > 0.2, remove one of them |

r² is a measure of LD from 0 (independent) to 1 (always inherited together).

This creates two lists:

```text
blackbuck_ld.prune.in    SNPs to keep
blackbuck_ld.prune.out   SNPs to remove
```

```bash
wc -l results/plink/blackbuck_ld.prune.in results/plink/blackbuck_ld.prune.out
```

---

# Step 3: Make the Pruned Dataset

```bash
plink \
  --bfile results/plink/blackbuck \
  --allow-extra-chr \
  --extract results/plink/blackbuck_ld.prune.in \
  --make-bed \
  --out results/plink/blackbuck_pruned
```

We now have two datasets:

| Dataset | SNPs | Used for |
|---|---|---|
| `blackbuck` | all filtered SNPs | runs of homozygosity (needs dense SNPs) |
| `blackbuck_pruned` | roughly independent SNPs | PCA, ADMIXTURE, distances and trees |

---

# Practice Questions

1. What is stored in the `.bed`, `.bim` and `.fam` files?
2. Why do SNPs that are close together tend to be in LD?
3. Why should we **not** prune before looking for runs of homozygosity?
4. What would happen to the number of pruned SNPs if you changed `0.2` to `0.5`?

---

# What Happens Next?

With independent SNPs ready, we can make the most famous plot in population genomics:

# PCA
