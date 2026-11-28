---
title: ADMIXTURE
parent: Population Genomics
nav_order: 9
---

# Ancestry with ADMIXTURE

## The Question

PCA showed us clusters. ADMIXTURE asks a more specific question:

> If there were **K** ancestral populations, what fraction of each animal's genome comes from each of them?

Example output for one animal with K = 2:

```text
Cluster 1: 0.62
Cluster 2: 0.38
```

This animal has about 62% of its ancestry from cluster 1 and 38% from cluster 2.

---

# How ADMIXTURE Thinks

ADMIXTURE assumes:

- there are K ancestral populations, each with its own allele frequencies
- every animal's genome is a mix of these K populations
- SNPs are independent (so we use the **LD-pruned** data)

It then finds the allele frequencies and ancestry fractions that explain the genotypes best.

> **K is chosen by you.** ADMIXTURE does not know how many populations exist.
> So we run several values of K and compare them.

---

# Step 1: Run ADMIXTURE for K = 2 to 5

ADMIXTURE writes its output into the current folder, so we move there first.

```bash
cd results/admixture

for K in 2 3 4 5
do
  echo "Running K=${K}"
  admixture --cv -s 12345 ../plink/blackbuck_pruned.bed ${K} | tee log_K${K}.out
done

cd ../..
```

| Option | Meaning |
|---|---|
| `--cv` | calculate the cross-validation error |
| `-s 12345` | random seed, so results are reproducible |
| `../plink/blackbuck_pruned.bed` | input data |
| `${K}` | number of ancestral populations |
| `tee log_K${K}.out` | show the output and also save it to a file |

Each run takes a few seconds to a few minutes.

---

# The Output Files

```bash
ls results/admixture/
```

```text
blackbuck_pruned.2.P   blackbuck_pruned.2.Q   log_K2.out
blackbuck_pruned.3.P   blackbuck_pruned.3.Q   log_K3.out
...
```

| File | Contains |
|---|---|
| `.Q` | ancestry fractions: one row per animal, one column per cluster |
| `.P` | allele frequencies of each cluster |
| `log_K*.out` | the run log, including the CV error |

Look at a Q file:

```bash
head -3 results/admixture/blackbuck_pruned.3.Q
```

Each row adds up to 1.
The rows are in the same order as the animals in `blackbuck_pruned.fam`.

---

# Step 2: Choose K with Cross-Validation

```bash
grep -h "CV error" results/admixture/log_K*.out
```

```text
CV error (K=2): ...
CV error (K=3): ...
CV error (K=4): ...
CV error (K=5): ...
```

**Cross-validation** hides part of the data, predicts it, and measures the error.

- K too small: the model is too simple and predicts badly
- K too large: the model fits noise and predicts badly
- the **lowest CV error** is usually the best-supported K

> Treat the lowest CV error as a guide, not a rule.
> If two values of K are almost equal, prefer the smaller K and look at the bar plots.

---

# Step 3: Plot the Results

```bash
Rscript scripts/plot_admixture.R
```

This creates:

```text
figures/admixture_cv_error.png
figures/admixture_barplot.png
```

In the bar plot:

- each **thin vertical bar** is one animal
- **colours** are ancestry clusters
- rows are different values of K
- animals are grouped by population

> Cluster colours are arbitrary and can change between values of K.
> "Cluster 1" at K = 2 is not necessarily the same as "Cluster 1" at K = 3.

---

# Step 4: Interpret the Bar Plot

Work through the rows from top to bottom.

**K = 2**
Which population gets its own colour first?
The first split usually separates the most distinct group. Compare it with PC1 in your PCA.

**K = 3**
Do WST, NTH and CST each get their own colour?
What do the COR animals look like?

**K = 4 and K = 5**
Does the new cluster correspond to a real group?
Or is it split across many animals in small amounts?
Extra clusters that do not match any group usually mean K is too large.

---

# What You Should See

At **K = 3** (likely the lowest CV error):

| Population | Ancestry pattern |
|---|---|
| WST | mostly one cluster |
| NTH | mostly a second cluster |
| CST | almost entirely a third cluster |
| COR | a **mix** of the WST and NTH clusters, more WST than NTH |

The COR result agrees with PCA, where COR sat between WST and NTH and closer to WST.

Two independent methods telling the same story makes the conclusion stronger.

---

# Important Cautions

ADMIXTURE results are often over-interpreted.

| Caution | Explanation |
|---|---|
| clusters are not real populations | they are a statistical model |
| mixed bars do not always mean mixing | a population that sits between others, such as one along a cline, can also look mixed |
| strong drift creates its own cluster | a small, bottlenecked population often appears as a separate cluster even if it split recently |
| uneven sampling matters | large groups are more likely to get their own cluster |

---

# Practice Questions

1. What does one row of a `.Q` file represent?
2. Why do we use the LD-pruned dataset for ADMIXTURE?
3. If the CV error is lowest at K = 3, does that prove there are exactly three populations?
4. What information would you need to decide whether COR animals are hybrids or a separate old population?

---

# What Happens Next?

So far we asked **how populations are related**.

Next we ask **how much genetic variation each population holds**, and how different they are:

# Genetic Diversity and FST
