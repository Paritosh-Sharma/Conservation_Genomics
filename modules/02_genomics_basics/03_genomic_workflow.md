---
title: Genomic Workflow
parent: Genomics Basics
nav_order: 3
---

# Genomics Workflow

## From Biological Sample to Biological Insight

Modern genomics is not a single experiment.

It is a multi-step workflow involving:
- molecular biology
- sequencing technologies
- computation
- statistics
- bioinformatics

A genomics project usually starts with a biological sample and ends with biological interpretation.

Understanding the workflow is extremely important because every genomics analysis follows some variation of these steps.

---

# The Big Picture

A simplified genomics workflow looks like this:

```text
Sample Collection
        ↓
DNA Extraction
        ↓
Library Preparation
        ↓
DNA Sequencing
        ↓
Raw Reads (FASTQ)
        ↓
Quality Control
        ↓
Read Alignment
        ↓
Alignment Files (SAM/BAM)
        ↓
Variant Calling
        ↓
VCF Files
        ↓
Population/Functional Analysis
        ↓
Biological Interpretation
```

Each step produces data that becomes input for the next step.

---

# Step 1: Sample Collection

Everything begins with biological samples.

Examples:
- blood
- tissue
- saliva
- hair
- leaf samples
- environmental DNA (eDNA)

The quality of the sample strongly affects downstream sequencing results.

---

# Important Considerations During Sampling

Researchers must consider:
- contamination
- storage conditions
- sample labeling
- preservation methods
- metadata recording

Poor sample handling can ruin sequencing experiments.

---

# Step 2: DNA Extraction

DNA is isolated from cells using extraction protocols.

Goal:
- obtain clean, high-quality DNA

Researchers check:
- DNA concentration
- purity
- integrity

Common instruments:
- Nanodrop
- Qubit
- TapeStation
- Bioanalyzer

---

# Why DNA Quality Matters

Poor-quality DNA can cause:
- sequencing failure
- fragmented reads
- poor coverage
- alignment problems

High Molecular Weight (HMW) DNA is especially important for:
- long-read sequencing
- genome assembly

---

# Step 3: Library Preparation

Sequencing machines cannot directly sequence raw genomic DNA.

DNA must first be converted into a:
> sequencing library

Library preparation includes:
- fragmentation
- adapter ligation
- amplification (sometimes)

---

# DNA Fragmentation

DNA is broken into smaller fragments.

Methods:
- mechanical shearing
- enzymatic digestion

Fragment size depends on:
- sequencing platform
- experiment type

---

# Adapters

Adapters are short artificial DNA sequences attached to fragments.

They allow:
- sequencing primers to bind
- fragments to attach to flow cells
- sample indexing/barcoding

---

# Indexing / Barcoding

Multiple samples can be sequenced together using:
- unique barcode sequences

This process is called:
> multiplexing

Later, reads are separated computationally.

---

# Step 4: DNA Sequencing

Prepared libraries are loaded into sequencing platforms such as:
- Illumina
- Nanopore
- PacBio

The sequencing machine generates:
- raw sequencing reads

These reads are stored digitally.

---

# Raw Sequencing Data

Raw reads are usually stored in:
- FASTQ files

FASTQ files contain:
- DNA sequences
- quality scores

Example:

```text
@READ_001
ATGCGTAGCTA
+
IIIIIIIIIII
```

Millions of reads are generated during sequencing.

---

# Step 5: Quality Control (QC)

Raw sequencing data must be checked before analysis.

This step identifies:
- low-quality reads
- adapter contamination
- sequencing biases
- GC-content abnormalities

---

# Common QC Tools

| Tool | Purpose |
|---|---|
| FastQC | Read quality assessment |
| MultiQC | Summarizes QC reports |
| fastp | Read filtering and trimming |

---

# Why QC Is Important

Poor-quality reads can produce:
- false variants
- bad alignments
- misleading results

Quality control improves downstream accuracy.

---

# Trimming and Filtering

Researchers often remove:
- adapters
- low-quality bases
- very short reads

This process improves data quality.

---

# Step 6: Read Alignment

Reads are mapped to a:
> reference genome

This process is called:
# Alignment

Alignment answers:
- where each read originated in the genome

---

# Reference Genome

A reference genome is a standard genome used for comparison.

Examples:
- human reference genome
- tiger genome assembly
- rice genome assembly

---

# Alignment Tools

Common aligners:

| Tool | Purpose |
|---|---|
| BWA | Short-read alignment |
| Bowtie2 | Fast alignment |
| minimap2 | Long-read alignment |

---

# Alignment Output Files

Alignment results are stored as:
- SAM files
- BAM files

---

# SAM vs BAM

| Format | Description |
|---|---|
| SAM | Text-based alignment file |
| BAM | Compressed binary version |

BAM is used more commonly because it is smaller and faster.

---

# Step 7: Variant Calling

After alignment, researchers identify genetic differences.

This process is called:
# Variant Calling

Variants include:
- SNPs
- insertions
- deletions

---

# Example SNP

```text
Reference: A
Sample:    G
```

This single-base difference is a SNP.

---

# Variant Calling Tools

| Tool | Purpose |
|---|---|
| bcftools | Variant calling |
| GATK | Genome analysis toolkit |
| FreeBayes | Variant detection |

---

# Variant Files

Variants are usually stored in:
- VCF (Variant Call Format) files

VCF files contain:
- genomic positions
- reference alleles
- alternate alleles
- genotype information

---

# Step 8: Downstream Analysis

After variants are identified, researchers perform biological analyses.

Examples:
- population structure
- admixture
- phylogenetics
- GWAS
- selection scans
- diversity analysis

---

# Population Genomics Examples

Researchers may study:
- inbreeding
- migration
- bottlenecks
- adaptation
- evolutionary relationships

---

# Common Downstream Tools

| Tool | Purpose |
|---|---|
| PLINK | Population genetics |
| ADMIXTURE | Ancestry analysis |
| VCFtools | Variant filtering |
| IQ-TREE | Phylogenetics |

---

# Step 9: Biological Interpretation

The final goal is not just data generation.

The goal is:
> biological understanding

Researchers interpret results in the context of:
- evolution
- disease
- ecology
- conservation
- molecular biology

---

# Why Bioinformatics Is Essential

Modern genomics produces enormous datasets.

A single sequencing project may generate:
- hundreds of gigabytes
- millions of reads
- thousands of variants

Researchers need computational tools to:
- automate workflows
- process large files
- run analyses efficiently

---


# Workflow Automation

Researchers often automate analyses using:
- shell scripts
- workflow managers

Examples:
- Snakemake
- Nextflow

Automation improves:
- speed
- reproducibility
- scalability

---

# Reproducibility in Genomics

A major goal in computational biology is:
# reproducibility

This means:
- the same analysis can be repeated
- using the same data and workflow
- producing identical results

Bioinformatics pipelines help achieve reproducible science.

---

# Challenges in Genomics Workflows

Common challenges:
- massive datasets
- computational requirements
- storage limitations
- sequencing errors
- contamination
- software dependencies

This is why computational training is important for genomics researchers.

---

# Important File Types in a Workflow

| File Type | Purpose |
|---|---|
| FASTQ | Raw sequencing reads |
| FASTA | Reference sequences |
| SAM/BAM | Alignment files |
| VCF | Variant files |
| BED | Genomic intervals |

You will encounter these repeatedly in bioinformatics.

---

# A Realistic Simplified Workflow Example

```text
Blood Sample
     ↓
DNA Extraction
     ↓
Illumina Sequencing
     ↓
FASTQ Files
     ↓
FastQC
     ↓
BWA Alignment
     ↓
BAM File
     ↓
bcftools Variant Calling
     ↓
VCF File
     ↓
PLINK Population Analysis
```

This is very close to real genomics workflows.

---

# Recommended YouTube Videos

## Complete NGS Workflow
- [NGS Workflow Explained](https://www.youtube.com/watch?v=0ATGCnTAKtE&utm_source=chatgpt.com)

## FASTQ, BAM and VCF Explained
- [Understanding Genomics File Formats](https://www.youtube.com/watch?v=K9qJFoSxP7Y&utm_source=chatgpt.com)

## Read Alignment Basics
- [Sequence Alignment Explained](https://www.youtube.com/watch?v=8R-CVV3nTtY&utm_source=chatgpt.com)

## Variant Calling Basics
- [Variant Calling Explained](https://www.youtube.com/watch?v=6jXf8mT5z3Q&utm_source=chatgpt.com)

## Introduction to Bioinformatics Pipelines
- [Bioinformatics Pipeline Basics](https://www.youtube.com/watch?v=5lf6V3t6M0M&utm_source=chatgpt.com)

---

