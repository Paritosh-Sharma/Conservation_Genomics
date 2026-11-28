---
title: Home
nav_order: 1
nav_exclude: true
---

# Conservation Genomics
![Repository overview](assets/images/repo-overview.png)

This repository is a beginner-friendly learning resource for students, lab members, and researchers who want to build practical skills in genomics and bioinformatics, with examples drawn from wildlife and conservation research.

It is organized as a step-by-step course, starting with Linux basics and moving toward real genomics analysis workflows.

## Learning Path

### 1. Linux Basics

Start here if you are new to the terminal.

This module covers:
- navigating directories and files
- viewing and editing text files
- searching and text processing
- permissions and processes
- compression and file transfer
- practice tasks and solutions

Module folder:
- [modules/01_linux_basics](modules/01_linux_basics/)

Main entry file:
- [modules/01_linux_basics/README.md](modules/01_linux_basics/README.md)

### 2. Genomics Basics

This module introduces the biological and conceptual foundation needed before doing real data analysis.

This module covers:
- DNA and genomes
- sequencing technologies
- genomics workflows
- common genomics file formats
- variants and SNPs
- basic population genomics concepts

Module folder:
- [modules/02_genomics_basics](modules/02_genomics_basics/)

Main entry file:
- [modules/02_genomics_basics/README.md](modules/02_genomics_basics/README.md)

### 3. WGS Variant Calling

This is the first hands-on analysis module in the repository.

This module covers:
- tool installation
- reference genome download
- FASTQ files
- quality checking
- indexing
- alignment
- SAM to BAM conversion
- sorting
- variant calling
- VCF inspection
- IGV visualization

Module folder:
- [modules/03_WGS_variant_calling](modules/03_WGS_variant_calling/)

Main entry file:
- [modules/03_WGS_variant_calling/README.md](modules/03_WGS_variant_calling/README.md)

### 4. Population Genomics

Hands-on analysis of a multi-population, diploid VCF, using a simulated blackbuck dataset generated with msprime.

This module covers:
- generating a reproducible example dataset
- quality checks and variant filtering
- PLINK format and LD pruning
- PCA and ADMIXTURE
- nucleotide diversity, heterozygosity and FST
- inbreeding and runs of homozygosity
- genetic distances and trees
- biological interpretation

Module folder:
- [modules/04_population_genomics](modules/04_population_genomics/)

Main entry file:
- [modules/04_population_genomics/index.md](modules/04_population_genomics/index.md)

### 5. Metagenomics

Shotgun metagenomics of a mock gut community: 6 samples (healthy vs antibiotic-treated) simulated from 10 real bacterial genomes.

This module covers:
- building a mock community and simulating reads
- read quality control
- taxonomic profiling with Kraken2, Bracken and Krona
- alpha and beta diversity
- metagenome assembly and binning (MAGs)
- functional annotation with Prokka
- antibiotic resistance genes with ABRicate
- biological interpretation
- case study: diet of a wild animal from dung (shotgun and metabarcoding)

Module folder:
- [modules/05_metagenomics](modules/05_metagenomics/)

Main entry file:
- [modules/05_metagenomics/index.md](modules/05_metagenomics/index.md)

### 6. Clinical Genomics

Planned for a future module.

## Repository Structure

```text
Conservation_genomics/
├── README.md
├── modules/
│   ├── 01_linux_basics/
│   ├── 02_genomics_basics/
│   ├── 03_WGS_variant_calling/
│   ├── 04_population_genomics/
│   └── 05_metagenomics/
├── docs/
└── testing/
```

## Who This Is For

This repository is intended for:
- wet-lab researchers starting computational work
- students learning genomics and bioinformatics
- beginners who want a structured path from Linux to real genomics pipelines

## Suggested Order

Follow the modules in this order:

1. Linux Basics
2. Genomics Basics
3. WGS Variant Calling
4. Population Genomics
5. Metagenomics
6. Clinical Genomics (planned)

## Notes

- The `docs/` directory contains rendered course material.
- The `testing/` directory contains small example sequencing files used for practice.
- Some later modules are still under development.
