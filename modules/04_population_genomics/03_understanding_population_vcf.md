---
title: Understanding the Population VCF
parent: Population Genomics
nav_order: 4
---

# Understanding the Population VCF

## Our Starting Point

We now have:

```text
data/blackbuck_raw.vcf.gz
```

This file contains:

> the genotypes of 50 animals at every variable site in their genomes

Almost every population genomics analysis starts from a **multi-sample VCF** like this.

Before doing PCA, trees or diversity statistics, we must understand how variation is stored inside it.

All commands in this module are run from the `blackbuck_popgen/` folder with the environment active:

```bash
cd blackbuck_popgen
conda activate popgen_workshop
```

---

# What Is Different About a Population VCF?

In the WGS module, a single-sample VCF answered:

```text
How does this sample differ from the reference?
```

A population VCF answers:

```text
How do individuals differ from each other?
```

This is the shift from **sample vs reference** to **sample vs sample**.

---

# Step 1: Look at the Header

The VCF is compressed, so we use `bcftools view` (or `zcat`) instead of `head` alone.

```bash
bcftools view -h data/blackbuck_raw.vcf.gz | head -12
```

```text
##fileformat=VCFv4.2
##source=simulate_blackbuck_popgen.py (msprime); SIMULATED teaching data
##contig=<ID=chr1,length=12000000>
##contig=<ID=chr2,length=10000000>
##contig=<ID=chr3,length=8000000>
##contig=<ID=chr4,length=6000000>
##INFO=<ID=DP,Number=1,Type=Integer,Description="Total read depth (simulated)">
##FORMAT=<ID=GT,Number=1,Type=String,Description="Genotype">
##FORMAT=<ID=DP,Number=1,Type=Integer,Description="Read depth (simulated)">
#CHROM  POS  ID  REF  ALT  QUAL  FILTER  INFO  FORMAT  WST01  WST02 ...
```

Lines starting with `##` are **metadata**. They describe:

- the chromosomes (`##contig`) and their lengths
- what each INFO and FORMAT field means

The line starting with a single `#` is the **column header**.

---

# Step 2: List the Samples

```bash
bcftools query -l data/blackbuck_raw.vcf.gz
```

Count them:

```bash
bcftools query -l data/blackbuck_raw.vcf.gz | wc -l
```

Expected:

```text
50
```

Each sample is one animal, and each has its own column in the VCF.

---

# Step 3: Look at the Variants

Show the first three variant lines without the header:

```bash
bcftools view -H data/blackbuck_raw.vcf.gz | head -3 | cut -f1-12
```

`cut -f1-12` shows the 9 fixed columns plus the first 3 samples. One line looks like this (your values will differ):

```text
chr1  1534  .  G  T  187.3  .  DP=812  GT:DP  0/0:15  0/1:19  0/0:12
```

---

# Understanding Each Column

| Column | Example | Meaning |
|---|---|---|
| CHROM | chr1 | chromosome |
| POS | 1534 | position on the chromosome |
| ID | . | variant name (none here) |
| REF | G | base in the reference genome |
| ALT | T | alternate base seen in some animals |
| QUAL | 187.3 | confidence that the variant is real |
| FILTER | . | no filters applied yet |
| INFO | DP=812 | total reads across all samples |
| FORMAT | GT:DP | what is stored in each sample column |
| WST01... | 0/1:19 | genotype and read depth for this animal |

---

# Step 4: Understand Diploid Genotypes

Blackbuck are **diploid**: every animal has two copies of each chromosome.

So each genotype has two alleles separated by `/`:

| Genotype | Alleles (REF = G, ALT = T) | Name |
|---|---|---|
| `0/0` | G G | homozygous reference |
| `0/1` | G T | heterozygous |
| `1/1` | T T | homozygous alternate |
| `./.` | ? ? | missing (no call) |

`0` means the REF allele, `1` means the ALT allele.

Compare with E. coli in Module 03: bacteria are haploid, so their genotypes were just `0` or `1`.
Heterozygous genotypes only exist in diploid (or polyploid) organisms.
That is why we can measure **heterozygosity** and **inbreeding** in this dataset.

---

# Step 5: Understand the Depth Field

`0/1:19` means:

```text
GT = 0/1   the animal is heterozygous
DP = 19    19 reads covered this position in this animal
```

More reads give more confidence.

A genotype called from 2 reads is much less trustworthy than one from 20 reads.

---

# Step 6: Extract Genotypes as a Table

`bcftools query` turns a VCF into a simple table.

```bash
bcftools query \
  -f '%CHROM\t%POS\t%REF\t%ALT[\t%GT]\n' \
  data/blackbuck_raw.vcf.gz | head -5 | cut -f1-10
```

| Part | Meaning |
|---|---|
| `%CHROM %POS %REF %ALT` | print these columns |
| `[\t%GT]` | repeat for every sample: a tab and its genotype |
| `\n` | new line after each variant |

Now look across a row and ask:

- Which animals carry the ALT allele?
- Are carriers from the same population?

You are already thinking like a population geneticist.

---

# Step 7: Count Variants

```bash
bcftools view -H data/blackbuck_raw.vcf.gz | wc -l
```

Count per chromosome:

```bash
bcftools view -H data/blackbuck_raw.vcf.gz | cut -f1 | uniq -c
```

Longer chromosomes should carry more variants.
Is that true here?

---

# Step 8: Count Genotypes in One Sample

How many sites are heterozygous in WST01? In CST01?

```bash
bcftools query -s WST01 -f '[%GT]\n' data/blackbuck_raw.vcf.gz | sort | uniq -c
bcftools query -s CST01 -f '[%GT]\n' data/blackbuck_raw.vcf.gz | sort | uniq -c
```

Example output:

```text
    ... ./.
    ... 0/0
    ... 0/1
    ... 1/1
```

Compare the number of `0/1` genotypes between the two animals.

> **Question:** If one animal has far fewer heterozygous sites than another, what might that tell us about its population?

We will come back to this in Lessons 9 and 10.

---

# Step 9: Look at the QUAL Values

```bash
bcftools query -f '%QUAL\n' data/blackbuck_raw.vcf.gz | head -20
```

Most values are high, but some are very low.

Low-QUAL variants may be sequencing errors.
In the next lesson we check this properly before filtering anything.

---

# Practice Commands

```bash
# header
bcftools view -h data/blackbuck_raw.vcf.gz | head -12

# sample names
bcftools query -l data/blackbuck_raw.vcf.gz

# first variants (first 3 samples)
bcftools view -H data/blackbuck_raw.vcf.gz | head -3 | cut -f1-12

# genotype table
bcftools query -f '%CHROM\t%POS\t%REF\t%ALT[\t%GT]\n' data/blackbuck_raw.vcf.gz | head

# variant count
bcftools view -H data/blackbuck_raw.vcf.gz | wc -l

# genotype counts for one animal
bcftools query -s WST01 -f '[%GT]\n' data/blackbuck_raw.vcf.gz | sort | uniq -c
```

---

# Practice Questions

1. What is the difference between `0/1` and `1/1`?
2. Why can't a bacterial VCF contain `0/1` genotypes?
3. What does `./.:1` mean?
4. Which column would you use to judge whether a variant is real?

---

# What Happens Next?

Not every variant and not every sample in a raw VCF can be trusted.

Before filtering, we **look** at the data:

# Quality Check

We will measure quality, depth, missing data and allele frequencies, and plot them.
