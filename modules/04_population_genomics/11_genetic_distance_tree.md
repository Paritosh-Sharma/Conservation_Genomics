---
title: Genetic Distance and Trees
parent: Population Genomics
nav_order: 12
---

# Genetic Distance and Trees

## From Genotypes to Distances

A simple way to compare two animals is to count how different their genotypes are.

At each SNP, two diploid animals can share:

| Genotypes | Alleles shared | Example |
|---|---|---|
| identical | 2 | `0/1` and `0/1` |
| one allele in common | 1 | `0/0` and `0/1` |
| nothing in common | 0 | `0/0` and `1/1` |

Averaged over all SNPs, this gives **identity by state (IBS)**:

```text
IBS = 1        genetically identical
distance = 1 − IBS
```

---

# Step 1: Calculate the Distance Matrix

```bash
plink \
  --bfile results/plink/blackbuck_pruned \
  --allow-extra-chr \
  --distance square 1-ibs \
  --out results/tree/blackbuck
```

| Option | Meaning |
|---|---|
| `--distance` | calculate distances between all pairs of animals |
| `square` | write a full matrix (every animal vs every animal) |
| `1-ibs` | distance = 1 − IBS |

Outputs:

```text
blackbuck.mdist      49 × 49 distance matrix
blackbuck.mdist.id   animal names, in the same order as the rows
```

Look at the top-left corner:

```bash
head -5 results/tree/blackbuck.mdist | cut -f1-5
```

The diagonal is 0: every animal has zero distance to itself.

---

# Step 2: Build a Neighbour-Joining Tree

**Neighbour-joining (NJ)** builds a tree from a distance matrix by repeatedly joining the closest pair.

```bash
Rscript scripts/plot_tree.R
```

This creates:

```text
figures/nj_tree.png              the tree, coloured by population
results/tree/blackbuck_nj.nwk    the tree in Newick format
```

The Newick file can be opened in tree viewers such as **FigTree** or **iTOL**.

---

# Step 3: Read the Tree

Open `figures/nj_tree.png`.

- Do animals from the same population group together?
- Which population forms the most distinct group, on the longest branch?
- Where are the COR animals?

What you should see:

- **CST** animals form a tight group on a long branch.
  The long branch reflects strong drift. The tight group reflects that the animals are closely related to each other.
- **WST** and **NTH** each form their own groups, closer to each other than to CST.
- **COR** animals sit **between** or **within** the WST and NTH groups.

---

# A Tree of Individuals Is Not a Species Tree

This tree shows **how similar individual animals are**.

It does **not** show:

- the order in which populations split
- the true history when there is gene flow

Mixed animals like COR do not fit on a tree, because a tree can only show **splitting**, never **merging**.
Methods such as ADMIXTURE, or more advanced ones like TreeMix, are needed for that.

> **Advanced (optional):** IQ-TREE builds maximum-likelihood trees from sequence alignments.
> For SNP data, convert the VCF to PHYLIP format first (for example with the `vcf2phylip` script).
> For population-level questions, an NJ tree of distances is usually enough.

---

# Practice Questions

1. What is the distance between two animals that have the same genotype at every SNP?
2. Why do CST animals sit on a long branch?
3. Why can a tree not represent the history of the COR population correctly?
4. Which analyses in this module are better suited to show gene flow?

---

# What Happens Next?

You have now run every analysis in the module.

In the final lesson we put the results together, and check them against the answer key.
