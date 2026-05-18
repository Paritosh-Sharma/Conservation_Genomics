---
title: WGS Variant Calling
nav_order: 4
nav_exclude: true
---

# Whole Genome Sequencing (WGS) Variant Calling Workshop

## Welcome to Your First Real Genomics Pipeline

So far, we have learned:

- Linux basics
- genomics fundamentals
- sequencing technologies
- genomics workflows
- genomic file formats
- variants and SNPs

Now it is time to put everything together.

In this module, we will perform a **real Whole Genome Sequencing (WGS) analysis pipeline** — starting from raw sequencing reads and ending with a **VCF file containing genetic variants**.

This is the same foundational workflow used in:
- population genomics
- conservation genomics
- evolutionary biology
- disease genomics
- microbial genomics
- clinical genomics

By the end of this module, you will understand how scientists move from:

```text
Raw DNA sequencing data
        ↓
Biological interpretation
```

---

# What Is Whole Genome Sequencing (WGS)?

Whole Genome Sequencing (WGS) is the process of sequencing the **entire genome** of an organism.

Instead of studying:
- one gene
- a few markers
- one chromosome region

WGS captures:

> all genomic information present in an organism.

This allows researchers to study:
- mutations
- SNPs
- insertions/deletions
- population variation
- ancestry
- evolution
- disease-associated variants

---

# Why Learn WGS?

Modern biology increasingly depends on genomics.

Whether you work in:
- conservation biology
- wildlife genomics
- medical genetics
- microbiology
- evolutionary biology
- ecology

you will likely encounter sequencing data.

However, many students know theory but have never seen:

```text
Real FASTQ files
Real sequencing pipelines
Real variant calling
```

This module bridges that gap.

You will run an actual genomics workflow using command-line tools in Linux.

---

# Why Are We Using a Small Dataset?

Real WGS datasets can be enormous.

For example:

| Organism | Approximate Genome Size |
|---|---|
| Human | ~3.2 billion bp |
| Tiger | ~2.4 billion bp |
| Bacterial Genome | ~4–5 million bp |

A real mammalian WGS project may require:
- hundreds of gigabytes
- powerful servers
- long runtimes

That would overwhelm beginners.

Instead, we will use a **small real WGS dataset** that runs comfortably on a normal laptop.

This helps us focus on:
- concepts
- workflow understanding
- bioinformatics thinking

rather than computational limitations.

---

# Why Multiple Samples?

Instead of analyzing only one sample, we will work with:

> multiple individuals

Why?

Because in the next module (**Population Genomics**) we will reuse the same variants to study:

- population structure
- diversity
- relatedness
- ancestry
- clustering
- evolutionary patterns

This mirrors how genomics research is actually done.

---

# What Are We Going To Do?

We will start with **raw sequencing reads** and gradually transform them into **genetic variants**.

The workflow looks like this:

```text
Raw Sequencing Reads (FASTQ)
                ↓
Quality Control (FastQC)
                ↓
Reference Genome Preparation
                ↓
Read Alignment (BWA)
                ↓
SAM/BAM Processing
                ↓
Sorting and Indexing
                ↓
Variant Calling (bcftools)
                ↓
VCF File
```

Every file produced becomes the input for the next step.

This is how real genomics pipelines work.

---

# What Is Variant Calling?

Imagine two genomes:

```text
Reference Genome:
ATGCTAACCG

Sample Genome:
ATGCTAATCG
```

Notice this difference:

```text
C → T
```

This difference is called a:

> genetic variant

The process of computationally identifying such differences from sequencing data is called:

# Variant Calling

Variant calling helps us identify:
- SNPs
- insertions
- deletions
- genotype differences

These variants form the basis of:
- population genomics
- GWAS
- ancestry studies
- evolutionary analyses
- clinical genomics

---

# Why Is Variant Calling Important?

Because biological questions often come down to:

> How do genomes differ?

Examples:

### Conservation Biology
Are two populations genetically isolated?

### Disease Genomics
Does an individual carry a disease-causing mutation?

### Evolutionary Biology
Which genomic regions are under selection?

### Population Genomics
How genetically diverse are populations?

All of these start with:

```text
Variant Calling
```

---

# Tools We Will Use

We will use widely used genomics tools.

| Tool | Purpose |
|---|---|
| Conda | Install software |
| FastQC | Quality control |
| BWA | Sequence alignment |
| SAMtools | BAM processing |
| bcftools | Variant calling |

These are real tools used in genomics research labs.

---

# Why Conda?

Bioinformatics software installation is often challenging because tools have:
- dependencies
- version conflicts
- compatibility issues

We will use:

# Conda

Conda makes tool installation simple and reproducible.

Example:

```bash
conda install bwa
```

Instead of complicated manual installations.

This is standard practice in computational biology.

---

# What You Will Learn in This Module

By the end of this workshop, you will know how to:

- install genomics tools using Conda
- inspect sequencing data
- understand FASTQ files
- run quality control
- prepare a reference genome
- align reads to a reference
- generate BAM files
- sort and index alignments
- call variants
- understand VCF files

Most importantly:

> you will understand what is happening at every step.

---

# A Real Bioinformatics Mindset

In bioinformatics, we rarely move directly from:

```text
Raw Data → Results
```

Instead we think:

```text
What is my input?
↓
What transformation am I applying?
↓
What output does it produce?
↓
How does this connect to the next step?
```

This mindset is extremely important.

---

# Expected Folder Structure

During this workshop we will organize files like this:

```text
03_wgs_variant_calling_pipeline/
│
├── data/
├── reference/
├── results/
├── scripts/
└── envs/
```

Good organization is an important part of computational biology.

---

# A Quick Preview of the Workflow

Here is what you will eventually run:

```bash
# Quality control
fastqc sample.fastq.gz

# Alignment
bwa mem reference.fa sample_R1.fastq.gz sample_R2.fastq.gz > sample.sam

# Convert to BAM
samtools view -bS sample.sam > sample.bam

# Sort BAM
samtools sort sample.bam -o sample.sorted.bam

# Index BAM
samtools index sample.sorted.bam

# Variant Calling
bcftools mpileup -Ou -f reference.fa sample.sorted.bam | \
bcftools call -mv -Ov -o variants.vcf
```

Do not worry if this looks unfamiliar.

We will understand every command step-by-step.

---

# What Happens Next?

In the next files, we will:

1. Set up Conda and install tools  
2. Download a small real sequencing dataset  
3. Explore FASTQ files  
4. Run quality control  
5. Prepare the reference genome  
6. Align reads  
7. Process BAM files  
8. Call variants  
9. Understand VCF files

At the end, you will have generated your own real genomic variant dataset.

And we will reuse the same data in the **Population Genomics module**.

---

# Final Thought

This module is your transition from:

```text
Learning genomics
        ↓
Doing genomics
```

You are no longer only learning concepts.

You are now entering the world of **real computational genomics**.
