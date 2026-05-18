# Learn Genomics

This repository is a beginner-friendly learning resource for students, lab members, and researchers who want to build practical skills in genomics and bioinformatics.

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
- [modules/01_linux_basics](/home/asus/Learn_genomics/modules/01_linux_basics)

Main entry file:
- [modules/01_linux_basics/README.md](/home/asus/Learn_genomics/modules/01_linux_basics/README.md)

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
- [modules/02_genomics_basics](/home/asus/Learn_genomics/modules/02_genomics_basics)

Main entry file:
- [modules/02_genomics_basics/README.md](/home/asus/Learn_genomics/modules/02_genomics_basics/README.md)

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
- [modules/03_WGS_variant_calling](/home/asus/Learn_genomics/modules/03_WGS_variant_calling)

Main entry file:
- [modules/03_WGS_variant_calling/README.md](/home/asus/Learn_genomics/modules/03_WGS_variant_calling/README.md)

### 4. Population Genomics

Folder present and reserved for the next module:
- [modules/04_population_genomics](/home/asus/Learn_genomics/modules/04_population_genomics)

### 5. Clinical Genomics

Folder present and reserved for a future module:
- [modules/05_clinical_genomics](/home/asus/Learn_genomics/modules/05_clinical_genomics)

## Repository Structure

```text
Learn_genomics/
├── README.md
├── modules/
│   ├── 01_linux_basics/
│   ├── 02_genomics_basics/
│   ├── 03_WGS_variant_calling/
│   ├── 04_population_genomics/
│   └── 05_clinical_genomics/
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
5. Clinical Genomics

## Notes

- The `docs/` directory contains rendered course material.
- The `testing/` directory contains small example sequencing files used for practice.
- Some later modules are still under development.
