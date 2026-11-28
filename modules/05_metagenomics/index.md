---
title: Metagenomics
nav_order: 6
has_children: true
---

# Metagenomics

So far we sequenced **one organism at a time**.

Metagenomics sequences **all the DNA in a sample at once**: every bacterium, archaeon, virus and fungus in a gut, a soil sample or a river.

[Why this module matters](about.md)

## Lessons

1. [Introduction to Metagenomics](01_metagenomics_overview.md)
2. [The Example Dataset: A Mock Gut Community](02_example_dataset.md)
3. [Read Quality Control](03_read_qc.md)
4. [Taxonomic Classification with Kraken2](04_taxonomic_classification.md)
5. [Abundance with Bracken and Krona](05_abundance_and_krona.md)
6. [Alpha and Beta Diversity](06_diversity.md)
7. [Metagenome Assembly](07_assembly.md)
8. [Binning: Recovering Genomes](08_binning.md)
9. [Functional Annotation](09_functional_annotation.md)
10. [Antibiotic Resistance Genes](10_antibiotic_resistance.md)
11. [Putting It All Together](11_interpreting_results.md)
12. [Case Study: Diet from Dung (shotgun)](12_case_study_dung_diet.md)
13. [Case Study: Diet by Metabarcoding](13_case_study_diet_metabarcoding.md)

Complete script: [14_complete_metagenomics_pipeline.sh](14_complete_metagenomics_pipeline.sh)

---

# Our Dataset

We study the gut microbiome of **6 samples** in two groups:

| Samples | Group | Story |
|---|---|---|
| H1, H2, H3 | healthy | a diverse community dominated by gut "helpers" such as *Bacteroides* and *Bifidobacterium* |
| A1, A2, A3 | antibiotic-treated | the community after antibiotics: lower diversity, and opportunists such as *Klebsiella* and *Enterococcus* take over |

The reads are **simulated** from 10 real bacterial genomes downloaded from NCBI.

> The genomes are real. The community compositions are invented for teaching.
> They are not measurements from real people.

Why simulate?

✅ small: runs on a laptop with 8 GB RAM  
✅ the true composition is known, so you can **check your answers**  
✅ real genomes mean real genes, including real antibiotic resistance genes  
✅ one organism is hidden from the database, as happens in real studies

The module ends with two **case studies** on a different use of metagenomics:
finding out what a wild animal eats from DNA in its dung.
[Lesson 12](12_case_study_dung_diet.md) does it by shotgun sequencing of a host-depleted dung lysate, with its own simulated dataset;
[Lesson 13](13_case_study_diet_metabarcoding.md) describes the alternative, DNA metabarcoding.

---

# The Workflow

```text
                     Raw reads (FASTQ)
                            ↓
                   Quality control (fastp)
                            ↓
          ┌─────────────────┴──────────────────┐
          ↓                                    ↓
  READ-BASED: Who is there?          ASSEMBLY-BASED: What genomes and genes?
          ↓                                    ↓
  Kraken2 → Bracken → Krona           MEGAHIT assembly → QUAST
          ↓                                    ↓
  Alpha and beta diversity            Mapping → MetaBAT2 bins (MAGs)
                                               ↓
                                      Prokka genes · ABRicate resistance genes
          └─────────────────┬──────────────────┘
                            ↓
                Biological interpretation
```

---

# Tools We Will Use

| Tool | Purpose | Environment |
|---|---|---|
| NCBI datasets | download genomes | `meta_taxonomy` |
| InSilicoSeq | simulate Illumina reads | `meta_taxonomy` |
| fastp, MultiQC, SeqKit | read quality control | `meta_taxonomy` |
| Kraken2, Bracken | taxonomic profiling | `meta_taxonomy` |
| Krona | interactive taxonomy charts | `meta_taxonomy` |
| R (vegan, ggplot2) | diversity and plots | `meta_taxonomy` |
| MEGAHIT, QUAST | assembly | `meta_assembly` |
| Bowtie2, SAMtools | map reads to contigs | `meta_assembly` |
| MetaBAT2 | binning | `meta_assembly` |
| Prokka | gene annotation | `meta_assembly` |
| ABRicate | antibiotic resistance genes | `meta_assembly` |

We use **two conda environments**, because putting all of these tools in one environment often causes version conflicts.
Each lesson says which one to activate.

---

# What You Need

✅ completed Module 01 (Linux) and Module 03 (WGS)  
✅ Miniconda installed (see [Tool Installations](../03_WGS_variant_calling/01_tool_installations.md))  
✅ a laptop with at least **8 GB RAM** and about **10 GB free disk space**  
✅ an internet connection for the first lesson (genomes and taxonomy downloads)

Time: the whole module takes about one working day.
The slowest steps are read simulation, assembly and annotation, each taking 10 to 40 minutes on a laptop.

---

# Folder Structure

Module files in this repository:

```text
05_metagenomics/
├── index.md, about.md
├── 01_metagenomics_overview.md ... 11_interpreting_results.md
├── 12_case_study_dung_diet.md
├── 13_case_study_diet_metabarcoding.md
├── 14_complete_metagenomics_pipeline.sh
└── scripts/
    ├── environment_taxonomy.yml
    ├── environment_assembly.yml
    ├── environment_diet.yml        (Lesson 13 only)
    ├── dung_references.tsv         (Lesson 12)
    ├── make_dung_diet_dataset.py   (Lesson 12)
    ├── diet_profile.R              (Lesson 12)
    ├── genomes.tsv
    ├── make_mock_community.py
    ├── summarise_bins.py
    ├── common.R
    ├── plot_taxonomy.R
    ├── plot_diversity.R
    ├── compare_to_truth.R
    └── plot_amr.R
```

Your working folder, which you create in Lesson 2:

```text
gut_metagenomics/
├── data/      genomes, simulated reads, metadata, answer key
├── db/        our Kraken2 database
├── scripts/   copied from this module
├── results/   everything we calculate
└── figures/   every plot
```

Welcome to **Metagenomics**.
