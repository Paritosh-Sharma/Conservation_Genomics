---
title: Population Genomics
nav_order: 5
has_children: true
---

# Population Genomics

In the WGS module we learned how to **generate** variants.

In this module we learn how to **interpret** variants across many individuals.

[Why this module matters](about.md)

## Lessons

1. [Introduction to Population Genomics](01_population_genomics_overview.md)
2. [The Example Dataset: Simulated Blackbuck](02_example_dataset.md)
3. [Understanding the Population VCF](03_understanding_population_vcf.md)
4. [Quality Check Before Filtering](04_quality_check.md)
5. [Variant Filtering](05_variant_filtering.md)
6. [PLINK and LD Pruning](06_plink_and_ld_pruning.md)
7. [Principal Component Analysis (PCA)](07_pca_analysis.md)
8. [Ancestry with ADMIXTURE](08_admixture.md)
9. [Genetic Diversity and FST](09_diversity_and_fst.md)
10. [Inbreeding and Runs of Homozygosity](10_inbreeding_and_roh.md)
11. [Genetic Distance and Trees](11_genetic_distance_tree.md)
12. [Putting It All Together](12_interpreting_results.md)

Complete script: [13_complete_popgen_pipeline.sh](13_complete_popgen_pipeline.sh)

---

# Our Dataset

The E. coli VCF from Module 03 has only **4 haploid isolates from one population**.
That is too small for most population genomics methods:

| Analysis | Needs | E. coli VCF |
|---|---|---|
| PCA | many individuals | 4 |
| FST | two or more populations | 1 |
| ADMIXTURE | several populations | 1 |
| Heterozygosity, inbreeding | diploid genomes | haploid |

So in this module we use a **simulated dataset of blackbuck** (*Antilope cervicapra*), an Indian antelope.

| Code | Population | Samples | Story |
|---|---|---|---|
| WST | Western grasslands | 15 | large, healthy population |
| NTH | Northern plains | 15 | medium population, some gene flow with WST |
| CST | Coastal sanctuary | 15 | small, isolated, recently crashed in size |
| COR | Corridor | 5 | recently formed by animals from WST and NTH |

> The data are **simulated**. The populations and their history are invented for teaching.
> They are not results for real blackbuck.

Why simulate?

✅ small and fast: runs on a laptop  
✅ diploid, multiple populations  
✅ the true history is known, so you can **check your answers**  
✅ it contains realistic problems (bad SNPs, a bad sample) to find and fix

---

# The Workflow

```text
Simulate dataset (msprime)
        ↓
Raw VCF
        ↓
Quality check  →  Filtering
        ↓
PLINK format  →  LD pruning
        ↓
PCA · ADMIXTURE · Diversity · FST · ROH · Tree
        ↓
Biological interpretation
```

---

# Tools We Will Use

| Tool | Purpose |
|---|---|
| msprime | simulate the example dataset |
| bcftools | VCF statistics and filtering |
| vcftools | filtering, diversity, FST |
| PLINK 1.9 | LD pruning, PCA, ROH, distances |
| ADMIXTURE | ancestry proportions |
| R (ggplot2, ape) | plots and trees |

All of them are installed in one conda environment in [Lesson 2](02_example_dataset.md).

---

# Folder Structure

Module files in this repository:

```text
04_population_genomics/
├── index.md, about.md
├── 01_population_genomics_overview.md
├── 02_example_dataset.md
├── 03_understanding_population_vcf.md
├── 04_quality_check.md
├── 05_variant_filtering.md
├── 06_plink_and_ld_pruning.md
├── 07_pca_analysis.md
├── 08_admixture.md
├── 09_diversity_and_fst.md
├── 10_inbreeding_and_roh.md
├── 11_genetic_distance_tree.md
├── 12_interpreting_results.md
├── 13_complete_popgen_pipeline.sh
└── scripts/
    ├── environment.yml
    ├── simulate_blackbuck_popgen.py
    ├── colours.R
    ├── plot_qc.R
    ├── plot_pca.R
    ├── plot_admixture.R
    ├── plot_diversity.R
    ├── plot_roh.R
    └── plot_tree.R
```

Your working folder, which you create in Lesson 2:

```text
blackbuck_popgen/
├── data/        raw VCF, population map, answer key
├── scripts/     copied from this module
├── results/     everything we calculate
└── figures/     every plot
```

---

# What You Will Learn

By the end of this module you will be able to:

- read a multi-sample diploid VCF
- check data quality and find bad SNPs and bad samples
- filter variants with sensible thresholds
- run PCA and ADMIXTURE and interpret them
- measure genetic diversity, FST and inbreeding
- build a tree of individuals
- turn all of this into a conservation-style conclusion

---

# Before We Begin

You should have:

✅ completed Module 01 (Linux) and Module 03 (WGS variant calling)  
✅ Miniconda installed (see [Tool Installations](../03_WGS_variant_calling/01_tool_installations.md))  
✅ about 1 GB of free disk space

Welcome to **Population Genomics**.
