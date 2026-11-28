---
title: Diversity and FST
parent: Population Genomics
nav_order: 10
---

# Genetic Diversity and FST

## Two Different Questions

| Question | Measure |
|---|---|
| How much variation is **inside** a population? | nucleotide diversity (π), heterozygosity |
| How different are two populations **from each other**? | FST |

Conservation genetics relies on both:

- low diversity warns that a population may be losing its ability to adapt
- high FST shows that populations are isolated from each other

---

# Which File Do We Use?

For diversity we use the file **before** the MAF filter:

```text
results/filtered/step4_missing.vcf.gz
```

Why? Diversity is the sum of **all** variation, including rare variants.
Removing rare variants would make every population look less diverse than it is.

For FST we use the final filtered file.

---

# Part 1: Nucleotide Diversity (π)

**Nucleotide diversity (π)** is:

> the average proportion of bases that differ between two randomly chosen copies of the genome in a population

Example: π = 0.001 means two copies differ at about 1 base in every 1,000.

---

## Step 1: Calculate π per Population in Windows

We calculate π in 100-kb windows along the genome, separately for each population.

```bash
for pop in WST NTH CST COR
do
  vcftools \
    --gzvcf results/filtered/step4_missing.vcf.gz \
    --keep results/filtered/pop_${pop}.txt \
    --window-pi 100000 \
    --out results/diversity/${pop}
done
```

| Option | Meaning |
|---|---|
| `--keep` | use only the samples in this file |
| `--window-pi 100000` | calculate π in 100,000-bp windows |

Each run creates `results/diversity/<POP>.windowed.pi`:

```bash
head -3 results/diversity/WST.windowed.pi
```

| Column | Meaning |
|---|---|
| CHROM, BIN_START, BIN_END | the window |
| N_VARIANTS | variable sites in this window |
| PI | nucleotide diversity in this window |

Quick mean per population:

```bash
for pop in WST NTH CST COR
do
  awk -v p=$pop 'NR > 1 {s += $5; n++} END {printf "%s\tmean pi = %.6f\n", p, s/n}' \
    results/diversity/${pop}.windowed.pi
done
```

> **Note:** π calculated only from a VCF assumes that sites not in the VCF are invariant.
> This is fine for comparing populations within one dataset.
> Absolute values in published studies are usually calculated with all sites, including invariant ones.

---

# Part 2: Heterozygosity per Animal

**Heterozygosity** is the proportion of sites where an animal carries **two different alleles** (`0/1`).

It is measured for each individual, so we can see variation **within** populations too.

```bash
bcftools stats -s - results/filtered/step4_missing.vcf.gz \
  | grep "^PSC" > results/diversity/per_sample_counts.txt

head -3 results/diversity/per_sample_counts.txt | cut -f3-6
```

`-s -` asks bcftools for statistics for every sample.
The `PSC` lines (per-sample counts) contain:

| Column | Meaning |
|---|---|
| 3 | sample |
| 4 | homozygous reference (0/0) |
| 5 | homozygous alternate (1/1) |
| 6 | heterozygous (0/1) |

The plotting script divides the heterozygous count by the genome length (36 Mb) to give **heterozygous sites per kb**.

---

# Part 3: FST

**FST** measures how much of the total genetic variation is due to **differences between populations**.

| FST | Interpretation (rough guide) |
|---|---|
| 0 | populations are genetically identical |
| 0 – 0.05 | little differentiation |
| 0.05 – 0.15 | moderate differentiation |
| 0.15 – 0.25 | great differentiation |
| > 0.25 | very great differentiation |

Two things increase FST:

- **time** since the populations separated
- **drift**, which is much faster in small populations

Gene flow decreases FST.

---

## Step 2: Calculate Pairwise FST

We use the Weir & Cockerham estimator in vcftools for every pair of populations.

```bash
pops=(WST NTH CST COR)
> results/fst/pairwise_fst.txt

for ((i = 0; i < ${#pops[@]}; i++))
do
  for ((j = i + 1; j < ${#pops[@]}; j++))
  do
    a=${pops[$i]}
    b=${pops[$j]}
    vcftools \
      --gzvcf results/filtered/blackbuck_filtered.vcf.gz \
      --weir-fst-pop results/filtered/pop_${a}.txt \
      --weir-fst-pop results/filtered/pop_${b}.txt \
      --out results/fst/${a}_vs_${b} 2> /dev/null
    fst=$(grep "weighted Fst" results/fst/${a}_vs_${b}.log | awk '{print $NF}')
    echo -e "${a}\t${b}\t${fst}" >> results/fst/pairwise_fst.txt
  done
done

column -t results/fst/pairwise_fst.txt
```

This is a nested loop: for every population `a`, compare it with every population `b` that comes after it in the list.
That gives 6 pairs.

vcftools reports two estimates in each log file:

```bash
grep "Fst estimate" results/fst/WST_vs_NTH.log
```

```text
Weir and Cockerham mean Fst estimate: ...
Weir and Cockerham weighted Fst estimate: ...
```

We use the **weighted** estimate. It gives more weight to SNPs with more information and is the one usually reported.

> COR has only 5 animals. FST values involving COR are less precise.

---

# Step 3: Plot Diversity and FST

```bash
Rscript scripts/plot_diversity.R
```

This creates:

```text
figures/diversity_pi.png              π per population
figures/diversity_heterozygosity.png  heterozygosity per animal
figures/fst_heatmap.png               pairwise FST
```

It also prints the mean π for each population.

---

# Interpreting Diversity

Rank the populations by π and by heterozygosity.

> **Question:** Which population has the lowest diversity? Is that consistent with what PCA and ADMIXTURE suggested?

What you should see:

```text
WST  >  NTH  >  CST
```

COR should be close to WST and NTH, because it was formed recently from both.

**Why is CST so low?**

Genetic drift removes variation faster in small populations.
A small population, or one that passed through a **bottleneck**, loses alleles by chance every generation.

---

# Interpreting FST

Look at `figures/fst_heatmap.png`.

- Every pair that includes **CST** should have high FST.
  CST is isolated and drifting fast.
- **WST vs NTH** should be lower, but above zero.
  They are separate but still exchange some migrants.
- **WST vs COR** should be the lowest.
  Most of COR's ancestry came from WST, very recently.

Notice that the FST pattern matches the PCA:
pairs that are far apart in PCA have high FST.

---

# Practice Questions

1. Why do we calculate diversity **before** the MAF filter?
2. Two populations have FST = 0.02. What does this suggest about gene flow between them?
3. Why can a small population have high FST with every other population, even if it separated recently?
4. Which population would you worry about most from a conservation point of view, and why?

---

# What Happens Next?

Low diversity is a warning sign.

Next we check whether the low-diversity population is also **inbred**, using runs of homozygosity.
