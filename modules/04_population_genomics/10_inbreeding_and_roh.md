---
title: Inbreeding and ROH
parent: Population Genomics
nav_order: 11
---

# Inbreeding and Runs of Homozygosity

## What Is Inbreeding?

Inbreeding happens when related animals mate.

Their offspring can inherit the **same piece of DNA** from one common ancestor through both parents:

```text
          common ancestor
           /           \
       parent 1      parent 2      (related, for example cousins)
           \           /
              offspring
     inherits the same chromosome segment twice
```

Where this happens, both copies of the chromosome are identical.
The animal is **homozygous** along the whole segment.

In small populations, most animals are related, so inbreeding is hard to avoid.

---

# Why Does Inbreeding Matter?

Every genome carries a few harmful recessive alleles.
They are usually hidden in heterozygotes.

Inbreeding makes animals homozygous for these alleles, which can cause:

- lower survival and fertility
- disease
- reduced ability to cope with change

This is called **inbreeding depression**. It is a major concern for small, isolated wildlife populations.

---

# Two Ways to Measure Inbreeding

| Measure | Idea |
|---|---|
| **F** from heterozygosity | Is the animal more homozygous than expected? |
| **F_ROH** from runs of homozygosity | What fraction of the genome is in long homozygous stretches? |

---

# Part 1: Inbreeding Coefficient F

```bash
plink \
  --bfile results/plink/blackbuck_pruned \
  --allow-extra-chr \
  --het \
  --out results/roh/blackbuck

head results/roh/blackbuck.het
```

| Column | Meaning |
|---|---|
| O(HOM) | observed homozygous genotypes |
| E(HOM) | homozygous genotypes expected from the allele frequencies |
| N(NM) | non-missing genotypes |
| F | (O − E) / (N − E) |

How to read F:

| F | Meaning |
|---|---|
| about 0 | as heterozygous as expected |
| positive | more homozygous than expected, so possibly inbred |
| negative | more heterozygous than expected, for example a recent mix of two populations |

> **Caution:** PLINK calculates the expected values from the allele frequencies of **all 49 animals together**.
> When the dataset contains distinct populations, F is pushed up for animals from the most distinct one.
> This is called the **Wahlund effect**. F_ROH, below, does not have this problem.

---

# Part 2: Runs of Homozygosity (ROH)

A **run of homozygosity** is a long stretch of the genome with no heterozygous sites.

```text
Animal A:  0/1 0/0 1/1 0/1 0/0 0/1 1/1 0/1 0/0 0/1     normal mix
Animal B:  0/1 0/0 1/1 0/0 0/0 1/1 0/0 1/1 0/0 0/0 ... ← long ROH
                       └──────────────────────────────
```

Long ROH are the fingerprint of inbreeding.

The **length** of ROH tells us **when** the inbreeding happened:

| ROH length | Common ancestor |
|---|---|
| long (several Mb) | recent: a few generations ago |
| short (under 1 Mb) | distant: many generations ago |

Recombination breaks segments into smaller pieces every generation, so old shared segments are short.

---

## Step 1: Find ROH

ROH detection needs dense SNPs, so we use the **unpruned** dataset.

```bash
plink \
  --bfile results/plink/blackbuck \
  --allow-extra-chr \
  --homozyg \
  --homozyg-kb 500 \
  --homozyg-snp 50 \
  --homozyg-window-snp 50 \
  --homozyg-window-het 1 \
  --homozyg-window-missing 5 \
  --homozyg-density 50 \
  --homozyg-gap 1000 \
  --out results/roh/blackbuck
```

| Option | Meaning |
|---|---|
| `--homozyg-kb 500` | ROH must be at least 500 kb long |
| `--homozyg-snp 50` | and contain at least 50 SNPs |
| `--homozyg-window-snp 50` | scan the genome in windows of 50 SNPs |
| `--homozyg-window-het 1` | allow 1 heterozygous call per window (for genotyping errors) |
| `--homozyg-window-missing 5` | allow 5 missing calls per window |
| `--homozyg-density 50` | at least 1 SNP every 50 kb |
| `--homozyg-gap 1000` | split a ROH if two SNPs are more than 1000 kb apart |

These settings are a reasonable starting point. Real studies adjust them to the SNP density of their data.

---

## Step 2: Look at the Output

```bash
ls results/roh/
head -5 results/roh/blackbuck.hom
head -5 results/roh/blackbuck.hom.indiv
```

| File | Contains |
|---|---|
| `.hom` | one line per ROH: animal, chromosome, start, end, length (KB), number of SNPs |
| `.hom.indiv` | one line per animal: number of ROH (NSEG), total length (KB), average length (KBAVG) |

Which animals have the most ROH?

```bash
sort -k5,5gr results/roh/blackbuck.hom.indiv | head -10
```

---

## Step 3: Calculate F_ROH and Plot

**F_ROH** is the fraction of the genome covered by ROH:

```text
F_ROH = total length of ROH / genome length
      = KB / 36,000 kb
```

```bash
Rscript scripts/plot_roh.R
```

This prints the mean values per population and creates:

```text
figures/roh_froh.png             F_ROH for each animal, by population
figures/roh_nseg_vs_length.png   number of ROH vs total ROH length
figures/roh_F_comparison.png     F from --het vs F_ROH
results/roh/froh_per_individual.txt
```

---

# Interpreting the Results

**F_ROH plot**
Which population has the highest F_ROH?
Are all its animals inbred, or only some?

**Number vs total length**

```text
many ROH, large total length     →  small population or recent inbreeding
few ROH, small total length      →  large, outbred population
```

**F vs F_ROH**
Do the two measures agree on which animals are most inbred?

---

# What You Should See

- **CST** animals have many long ROH and by far the highest F_ROH.
  This matches the history suggested by earlier lessons: a small, isolated population with low diversity.
- **WST** has the fewest ROH: a large population where mates are rarely closely related.
- **COR** animals have few ROH and may show **negative F**.
  Their parents came from two different populations, which makes them extra heterozygous.

Putting it together:

```text
CST: low π  +  high FST  +  high F_ROH  =  small, isolated, inbred population
```

This combination is exactly what conservation geneticists look for when deciding which population needs help.

---

# Practice Questions

1. Why do we use the unpruned dataset for ROH?
2. An animal has a few very long ROH. What does this suggest about its parents?
3. Why can PLINK's F be misleading in a dataset with several populations?
4. Why might COR animals have negative F?

---

# What Happens Next?

Finally, we look at relationships between **individual animals** using genetic distances and a tree.
