---
title: PCA
parent: Population Genomics
nav_order: 8
---

# Principal Component Analysis (PCA)

## The Problem

Our pruned dataset has 49 animals and thousands of SNPs.

Each animal is a point in a space with thousands of dimensions.
We cannot look at that.

**PCA** finds the few directions along which animals differ the most, and lets us plot them in 2D.

---

# The Idea in One Picture

Imagine measuring height and weight of animals:

```text
weight
  │          ● ●
  │        ● ●
  │      ● ●            PC1 = the main direction of difference
  │    ● ●                    ("overall size")
  │  ● ●
  └──────────────── height
```

Most of the variation lies along one diagonal line. That line is **PC1**.

**PC2** is the next most important direction, at right angles to PC1, and so on.

In genomics, each SNP is one "measurement". PCA finds the main directions of genetic difference.

---

# What PCA Tells Us

| Pattern in the PCA plot | Possible meaning |
|---|---|
| tight separate clusters | distinct populations with little gene flow |
| one big mixed cloud | one population, no structure |
| a population far from the others | long isolation, or strong genetic drift |
| individuals between two clusters | mixed ancestry |
| a single outlier | sample problem, mislabeling, or a migrant |

> **PCA is descriptive.** It shows patterns. It does not prove why they exist.

---

# Step 1: Run PCA in PLINK

```bash
plink \
  --bfile results/plink/blackbuck_pruned \
  --allow-extra-chr \
  --pca 10 \
  --out results/pca/blackbuck
```

`--pca 10` calculates the first 10 principal components.

Outputs:

```text
blackbuck.eigenvec   position of each animal on each PC
blackbuck.eigenval   how much variation each PC explains
```

```bash
head -3 results/pca/blackbuck.eigenvec | cut -d' ' -f1-5
cat results/pca/blackbuck.eigenval
```

The `.eigenvec` columns are: family ID, individual ID, PC1, PC2, PC3, ...

---

# Step 2: Plot the PCA

```bash
Rscript scripts/plot_pca.R
```

This creates:

```text
figures/pca_PC1_PC2.png
figures/pca_PC2_PC3.png
figures/pca_scree.png
```

---

# Step 3: Read the Scree Plot First

`pca_scree.png` shows how much variation each PC explains.

- A few tall bars followed by short bars mean there are a few real axes of structure.
- With **K** distinct groups, you often see about **K − 1** important PCs.

> **Question:** How many PCs stand out? What does that suggest about the number of groups?

The percentages are relative to the 10 PCs that PLINK calculated, so treat them as approximate.

---

# Step 4: Interpret PC1 vs PC2

Open `figures/pca_PC1_PC2.png`.

Ask yourself:

1. Which population is separated on **PC1**, the strongest axis?
2. Are WST and NTH separate, or mixed together?
3. Where do the 5 COR animals sit?
4. Is any population much more **spread out** than the others?

Write your answers down before reading on.

---

# What You Should See

**CST stands apart.**
Its strong separation on PC1 suggests long isolation, strong genetic drift, or both.
Small, isolated populations change allele frequencies quickly by chance, which pushes them away from the rest in PCA.

**WST and NTH form two neighbouring clusters.**
They are related but distinguishable, which suggests limited gene flow between them.

**COR sits between WST and NTH.**
This is the signature of **mixed ancestry**. Being closer to one side suggests more ancestry from that side.

Open `figures/pca_PC2_PC3.png` as well. Sometimes groups that overlap on PC1 separate on a later PC.

---

# Common Pitfalls

| Pitfall | Why it matters |
|---|---|
| no LD pruning | linked regions can create false clusters |
| unequal sample sizes | big groups dominate the first PCs |
| related individuals | a family can form its own cluster |
| low-quality samples | they often appear as outliers |
| over-interpreting distance | distances on a PCA plot are not exact genetic distances |

> **Try it:** rerun PLINK on the **unpruned** `results/plink/blackbuck` and compare the plots.
> Do the main patterns change?

---

# Practice Questions

1. What does PC1 represent?
2. Why is CST separated from all other populations?
3. What does the position of COR suggest about its origin?
4. A sample from WST appears inside the NTH cluster. List three possible explanations.

---

# What Happens Next?

PCA suggested that COR animals have mixed ancestry.

Next we **estimate** those ancestry proportions for each animal with:

# ADMIXTURE
