---
title: Putting It All Together
parent: Population Genomics
nav_order: 13
---

# Putting It All Together

## The Question From the Beginning

At the start of this module, a forest department asked:

> Which blackbuck population needs help, and what kind of help?

You now have six independent lines of evidence. Let us combine them.

---

# Step 1: Fill In Your Results Table

Copy this table into your notes and fill it in from your own outputs.

| | WST | NTH | CST | COR | Where to find it |
|---|---|---|---|---|---|
| Position in PCA | | | | | `figures/pca_PC1_PC2.png` |
| Main ADMIXTURE cluster (K = 3) | | | | | `figures/admixture_barplot.png` |
| Mean π | | | | | output of `plot_diversity.R` |
| Mean heterozygosity per kb | | | | | `figures/diversity_heterozygosity.png` |
| Mean F_ROH | | | | | output of `plot_roh.R` |
| Mean number of ROH | | | | | output of `plot_roh.R` |

And the pairwise FST values:

```bash
column -t results/fst/pairwise_fst.txt
```

---

# Step 2: Write Your Interpretation

Before reading on, write two or three sentences about each population:

- Is it distinct from the others?
- Is it connected to any other population?
- Is its diversity high or low?
- Is it inbred?

This is the most important exercise in the module.

---

# Step 3: Compare With the Answer Key

Now open the answer key:

```bash
cat data/simulation_truth.txt
```

The true model behind the data:

| Population | Effective size (Ne) | True history |
|---|---|---|
| WST | 8,000 | large; separated from NTH 1,000 generations ago |
| NTH | 4,000 | medium; exchanges a few migrants with WST |
| CST | 2,000, then **50** in the last 80 generations | isolated for 3,000 generations, then a sharp crash |
| COR | 500 | founded 10 generations ago from **60% WST + 40% NTH** |

---

# How Each Analysis Recovered the Truth

| True event | Evidence you found |
|---|---|
| CST long isolated | separate on PC1, its own ADMIXTURE cluster, highest FST with everyone |
| CST crash to Ne 50 | lowest π and heterozygosity, highest F_ROH, many long ROH |
| WST and NTH separate but connected | separate PCA clusters, separate ADMIXTURE clusters, low but non-zero FST |
| WST larger than NTH | WST has higher π and fewer ROH |
| COR = 60% WST + 40% NTH | between WST and NTH on PCA, closer to WST; mixed bars at K = 3; lowest FST with WST; low or negative F |
| failed sample NTH07 | high missingness and low depth in QC; removed before analysis |
| sequencing errors | separate low-QUAL group; removed by `QUAL > 30` |

No single analysis told the whole story.
**Agreement between methods** is what makes a conclusion convincing.

---

# Step 4: Recommendations

A population geneticist might write:

> **CST (Coastal sanctuary)** has the lowest genetic diversity and the highest inbreeding of all populations, and is strongly differentiated from them.
> This is consistent with a small, isolated population that has recently declined.
> It is the highest priority for management.
> Options include habitat expansion to increase population size and, after careful assessment, **genetic rescue**: introducing a small number of animals from a large, diverse population such as WST.
>
> **WST and NTH** remain genetically diverse and still exchange some migrants. Maintaining connectivity between them is important.
>
> **COR** shows that animals from WST and NTH meet and breed there. The corridor is working and should be protected.

Note the wording: "consistent with", not "proves".
Genetic data support conclusions; they rarely prove them alone.

---

# What Simulations Teach and What They Don't

The simulation gave us an answer key, which real data never do.

But real data are messier:

| Simulation | Real data |
|---|---|
| clean, random mating within populations | family groups, unequal sex ratios |
| one simple history | many overlapping events |
| errors added in a simple way | complex errors from DNA quality, mapping and paralogs |
| known genome length and rates | often a draft reference genome and unknown rates |

The workflow you learned is the same. The interpretation needs more care.

---

# Step 5: Experiment

The best way to understand these methods is to change the history and see what happens.

Open `scripts/simulate_blackbuck_popgen.py` and edit `build_demography()`. Try:

| Change | What do you expect? |
|---|---|
| set the WST–NTH migration rate to `5e-3` | lower FST, WST and NTH merge in PCA |
| change the CST crash from 50 to 500 animals | higher CST diversity, fewer ROH |
| change COR proportions to `[0.2, 0.8]` | COR moves towards NTH in PCA and ADMIXTURE |
| use a different `--seed` | different numbers, same overall pattern |

Rerun the whole analysis with the [pipeline script](13_complete_popgen_pipeline.sh). Copy it into your project once, then run it from the `blackbuck_popgen/` folder:

```bash
cp ../Conservation_genomics/modules/04_population_genomics/13_complete_popgen_pipeline.sh scripts/
bash scripts/13_complete_popgen_pipeline.sh        # seed 42
bash scripts/13_complete_popgen_pipeline.sh 7      # a different seed
```

The pipeline overwrites `data/` and `results/`. To keep a run, rename those folders first.

Predict the result **before** you run it. Then check.

---

# What You Have Learned

```text
Raw VCF
   ↓  quality check and filtering      → trustworthy data
   ↓  PLINK and LD pruning             → independent SNPs
   ↓  PCA and ADMIXTURE                → structure and ancestry
   ↓  π, heterozygosity and FST        → diversity and differentiation
   ↓  F and ROH                        → inbreeding
   ↓  distance tree                    → relationships between animals
   ↓
Biological interpretation and recommendations
```

You can now take a multi-sample VCF from any diploid species and answer the core questions of population genomics.

---

# Final Practice Questions

1. Which two analyses most directly showed that COR has mixed ancestry?
2. Which three results together suggest that CST is small and inbred?
3. A colleague says, "ADMIXTURE found K = 3, so there are three species." What is wrong with this statement?
4. Name two ways real data would make this analysis harder.
5. If you could sequence 20 more animals, from which population would you choose them, and why?
