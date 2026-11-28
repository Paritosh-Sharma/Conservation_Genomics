---
title: Putting It All Together
parent: Metagenomics
nav_order: 12
---

# Putting It All Together

## The Clinic's Questions

At the start, the clinic asked:

> How did antibiotics change the gut community?
> Are resistance genes more common after treatment?

You now have evidence from two independent routes: **reads** and **assemblies**.

---

# Step 1: Fill In Your Results Table

| Question | Healthy (H1–H3) | Antibiotic (A1–A3) | Where to find it |
|---|---|---|---|
| Top 3 species | | | `results/bracken/species_percent_table.tsv` |
| Unclassified reads (%) | | | `results/kraken/*.log` |
| Mean Shannon index | | | `results/diversity/alpha_diversity.tsv` |
| Separate in the PCoA? | | | `figures/beta_diversity_pcoa.png` |
| Resistance gene depth | | | `figures/amr_heatmap.png` |

And for the assembly route:

| Question | Your answer | Where to find it |
|---|---|---|
| Assembly size and N50 | | `results/assembly/quast/report.txt` |
| Number of bins | | `results/binning/bin_summary.tsv` |
| High-quality MAGs (> 90% complete, > 95% pure) | | `results/binning/bin_summary.tsv` |
| Species of the "unknown" bin | | your BLAST result |
| Bins with the most glycoside hydrolases | | `results/prokka/function_summary.tsv` |
| Bins with the most resistance genes | | `results/amr/bins_card_summary.tsv` |

---

# Step 2: Write Your Conclusion

Before opening the answer key, write a short paragraph for the clinic.
Use words such as "consistent with" and "suggests". Your data come from only 6 samples.

---

# Step 3: Check the Answer Key

```bash
column -t data/truth_abundance.tsv | head -21
```

The **mean** compositions used to simulate the samples (% of cells):

| Species | Healthy | Antibiotic | In database? |
|---|---|---|---|
| *Bacteroides thetaiotaomicron* | 24 | 4 | yes |
| *Bacteroides fragilis* | 15 | 3 | yes |
| *Bifidobacterium longum* | 14 | 2 | yes |
| *Akkermansia muciniphila* | 12 | 1 | **no** |
| *Escherichia coli* | 10 | 18 | yes |
| *Lactiplantibacillus plantarum* | 9 | 3 | yes |
| *Staphylococcus aureus* | 6 | 5 | yes |
| *Enterococcus faecalis* | 5 | 24 | yes |
| *Klebsiella pneumoniae* | 4 | 26 | yes |
| *Clostridioides difficile* | 1 | 14 | yes |

Each sample varies randomly around these means.

---

# How Each Analysis Recovered the Truth

| True feature | Evidence you found |
|---|---|
| healthy guts dominated by *Bacteroides*, *Bifidobacterium* | Kraken2/Bracken bar plot |
| antibiotics → *Klebsiella*, *Enterococcus*, *C. difficile* bloom | bar plot, Krona |
| antibiotic communities are less even | lower Shannon index |
| the groups differ in composition | clear separation in the PCoA, high PERMANOVA R² |
| *Akkermansia* missing from the database | more unclassified reads in healthy samples; zero in Bracken; an "unknown" bin identified by BLAST |
| reads ≠ cells | Bracken vs truth: large genomes overestimated |
| *Bacteroides* digest fibre | many glycoside hydrolases in *Bacteroides* bins |
| resistance genes in *K. pneumoniae* and *E. faecalis* | ABRicate on bins; higher depth in antibiotic samples |
| plasmid genes are hard to bin | resistance genes found in the assembly but not in bins |

Read-based and assembly-based results **agree**, and each found something the other could not:

- **reads** gave abundances for every sample quickly
- **assembly** found the organism the database missed, and showed which genome carries which genes

---

# Step 4: A Report for the Clinic

> After antibiotic treatment, the gut communities shifted from a diverse community dominated by *Bacteroides* and *Bifidobacterium* to a less even community dominated by *Klebsiella pneumoniae*, *Enterococcus faecalis*, *E. coli* and *Clostridioides difficile*.
>
> The treated samples also lost much of the community's capacity to break down dietary fibre, and contained more antibiotic resistance genes, including genes conferring resistance to carbapenems (*Klebsiella*) and vancomycin (*Enterococcus*).
>
> These results are consistent with antibiotic-associated dysbiosis. With 3 samples per group, they should be confirmed in a larger study.

---

# What Simulations Teach and What They Don't

| Our simulation | Real data |
|---|---|
| 10 species | hundreds to thousands of species |
| every genome is known | many species are unknown |
| no host DNA | often lots of human DNA |
| 1 strain per species | several strains of the same species |
| small database | large databases (tens of GB) |
| MAG quality from true genomes | estimated with CheckM2 |

The workflow you learned is the same. Real data need bigger computers, bigger databases and more care.

---

# Step 5: Experiment

Open `scripts/make_mock_community.py` and change `GROUP_PROFILES` or `NOISE_SD`. For example:

| Change | What do you expect? |
|---|---|
| make the antibiotic profile the same as the healthy profile | groups overlap in the PCoA; PERMANOVA R² drops |
| set `NOISE_SD = 1.0` | samples vary more within groups |
| change `in_database` for Akk to `yes` in `scripts/genomes.tsv` | fewer unclassified reads; no "unknown" bin |
| use `--n_reads 300000` | fewer and less complete MAGs |

Then rerun everything:

```bash
bash scripts/14_complete_metagenomics_pipeline.sh
```

The script is [14_complete_metagenomics_pipeline.sh](14_complete_metagenomics_pipeline.sh). It overwrites `results/`, so rename that folder first if you want to keep a run.

**Predict the result before you run it.** Then check.

---

# Final Practice Questions

1. Name one thing read-based profiling found that assembly could not, and one thing assembly found that read-based profiling could not.
2. Why did *Akkermansia* produce unclassified reads rather than being misclassified as another species?
3. A colleague reports that "*Klebsiella* increased 6-fold after antibiotics". What would you ask them?
4. How would you design a real study to answer the clinic's question?

---

# What Happens Next?

This module used shotgun sequencing to study a gut **microbiome**.

The last two lessons are case studies of another common use of environmental DNA in wildlife biology:

# [Diet from Dung](12_case_study_dung_diet.md)

How to find out what a wild animal eats, and which microbes it carries, from shotgun sequencing of its dung, followed by
the alternative method, [DNA metabarcoding](13_case_study_diet_metabarcoding.md).
