---
title: Alpha and Beta Diversity
parent: Metagenomics
nav_order: 7
---

# Alpha and Beta Diversity

> **Environment:** `conda activate meta_taxonomy`

## Two Kinds of Diversity

| | Alpha diversity | Beta diversity |
|---|---|---|
| Question | How diverse is **one** sample? | How different are **two** samples? |
| Measures | richness, Shannon, Simpson | Bray–Curtis dissimilarity |
| Plot | dot or box plot per group | PCoA ordination |

---

# Alpha Diversity Measures

Imagine two communities with the same 4 species:

```text
Community 1:  25%  25%  25%  25%      evenly spread
Community 2:  97%   1%   1%   1%      one species dominates
```

| Measure | What it counts | Community 1 | Community 2 |
|---|---|---|---|
| **Richness** | number of species | 4 | 4 |
| **Shannon index** | number **and** evenness | high (1.39) | low (0.17) |
| **Simpson index** | chance that two random reads are from different species | high (0.75) | low (0.06) |

Richness alone misses the difference. Shannon and Simpson capture it.

---

# Beta Diversity: Bray–Curtis

**Bray–Curtis dissimilarity** compares the species abundances of two samples:

| Value | Meaning |
|---|---|
| 0 | identical composition |
| 1 | no species in common |

With many samples, we get a table of all pairwise distances.
**PCoA** (principal coordinates analysis) turns this table into a 2D map.
It is similar to the PCA in the Population Genomics module: samples close together have similar communities.

---

# Step 1: Run the Diversity Script

```bash
Rscript scripts/plot_diversity.R
```

It prints:

1. a table of richness, Shannon and Simpson for each sample
2. the Bray–Curtis distance matrix
3. a PERMANOVA test

And it creates:

```text
figures/alpha_diversity.png
figures/beta_diversity_pcoa.png
results/diversity/alpha_diversity.tsv
results/diversity/bray_curtis.tsv
```

---

# Step 2: Interpret Alpha Diversity

Open `figures/alpha_diversity.png`.

> **Question:** Which group has the higher Shannon index?

You may find that **richness is the same** in both groups: all 9 database species are detected everywhere.
But the antibiotic group is **dominated** by a few species, so its **Shannon index is lower**.

This is typical: antibiotics often do not wipe species out completely, but they make the community **uneven**.

> In real data, richness depends strongly on **sequencing depth**: more reads find more rare species.
> Always compare samples with similar numbers of reads, or subsample them to the same depth (rarefaction).

---

# Step 3: Interpret Beta Diversity

Open `figures/beta_diversity_pcoa.png`.

- Do samples cluster by group?
- Which axis separates healthy from antibiotic samples?
- Are the samples within one group identical? Why not?

Look at the distance matrix that was printed:

- distances **within** a group should be small
- distances **between** groups should be large

---

# Step 4: Is the Difference Significant? PERMANOVA

**PERMANOVA** (`adonis2` in the vegan package) tests whether groups differ in composition.

It shuffles the group labels many times and checks how often a difference as large as the real one appears by chance.

```text
         Df SumOfSqs      R2      F Pr(>F)
group     1      ...    0.9x    ...   0.1
```

| Value | Meaning |
|---|---|
| R2 | share of the variation explained by group (0 to 1) |
| Pr(>F) | p-value |

**Why might p be only about 0.1, even when R2 is very high?**

With 3 vs 3 samples, there are only 20 ways to split 6 samples into two groups of 3.
The real split is one of them, so the p-value can never be very small.

> **Lesson:** small studies cannot reach strong statistical significance, however clear the pattern.
> Plan enough samples per group, often 10 or more.

---

# Practice Questions

1. Two samples have the same richness but different Shannon indices. What does that tell you?
2. What does a Bray–Curtis value of 0.9 mean?
3. Why is it risky to compare richness between a sample with 1 million reads and one with 100,000 reads?
4. Why can't PERMANOVA give p < 0.05 with 3 samples per group?

---

# What Happens Next?

So far we compared reads with a database.

Next we take the **assembly-based** route: join reads into longer pieces of genome, without needing a database at all.
