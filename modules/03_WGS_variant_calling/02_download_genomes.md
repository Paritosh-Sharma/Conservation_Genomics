---
title: Download Genomes
parent: WGS Variant Calling
nav_order: 3
---

# Downloading a Real WGS Dataset

## Why Are We Using *E. coli*?

For this workshop, we will use a **real Whole Genome Sequencing (WGS) dataset** from:

```text
Escherichia coli (E. coli)
```

Why *E. coli*?

Because it is ideal for learning genomics.

Advantages:

 ☑ Small genome (~4.6 Mb)  
 ☑ Fast runtime on laptops  
 ☑ Real WGS sequencing data  
 ☑ Multiple samples for later population genomics  
 ☑ Fast alignment and variant calling  
 ☑ Minimal storage requirements

Most importantly:

> We will use the SAME dataset in the next Population Genomics module.

This means the variants generated here will later be used to study:
- genetic diversity
- clustering
- phylogenetics
- SNP variation
- population structure

This mirrors how real genomics research works.

---

# Project Goal

We will start with:

```text
Raw sequencing reads (FASTQ)
```

and eventually generate:

```text
A multi-sample VCF file
```

This VCF will later become the foundation for population genomics analyses.

---

# What Are We Downloading?

We need:

## 1. Sequencing Reads
These are the raw DNA sequences produced by the sequencing machine.

Format:

```text
FASTQ
```

---

## 2. Reference Genome
This is the genome against which sequencing reads will be aligned.

Format:

```text
FASTA
```

---

# Step 1: Move to Project Directory

Move to the project folder:

```bash
cd 03_wgs_variant_calling_pipeline
```

Move into the data directory:

```bash
cd data
```

Confirm location:

```bash
pwd
```

---

# Step 2: Download Real WGS Sequencing Data

We will use **real paired-end Illumina WGS data of *E. coli*** from public sequencing repositories.

Each sample has:

```text
R1 → Forward reads
R2 → Reverse reads
```

These represent sequencing from both ends of the DNA fragment.

---

## How to download sample fastq files?

Go to EMBL Browser. On the top right, you can see "Enter Accession". Paste the accession number one by one and click View. Scroll down, right click on the SRR hyperlinks, and copy the link address. Then paste it along with the `wget` command.

![EMBL Browser accession search](image.png)



![Copying SRR fastq link](image-1.png)

I have already provided the links, so you can directly run the commands below.

## Download Sample 1

```bash
wget ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR258/008/SRR2584868/SRR2584868_1.fastq.gz

wget ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR258/008/SRR2584868/SRR2584868_2.fastq.gz
```

Rename for simplicity:

```bash
mv SRR2584868_1.fastq.gz sample1_R1.fastq.gz
mv SRR2584868_2.fastq.gz sample1_R2.fastq.gz
```

---

## Download Sample 2

```bash
wget ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR258/009/SRR2584869/SRR2584869_1.fastq.gz

wget ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR258/009/SRR2584869/SRR2584869_2.fastq.gz
```

Rename:

```bash
mv SRR2584869_1.fastq.gz sample2_R1.fastq.gz
mv SRR2584869_2.fastq.gz sample2_R2.fastq.gz
```

---

## Download Sample 3

```bash
wget ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR258/000/SRR2584870/SRR2584870_1.fastq.gz

wget ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR258/000/SRR2584870/SRR2584870_2.fastq.gz
```

Rename:

```bash
mv SRR2584870_1.fastq.gz sample3_R1.fastq.gz
mv SRR2584870_2.fastq.gz sample3_R2.fastq.gz
```

---

## Download Sample 4

```bash
wget ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR258/001/SRR2584871/SRR2584871_1.fastq.gz

wget ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR258/001/SRR2584871/SRR2584871_2.fastq.gz
```

Rename:

```bash
mv SRR2584871_1.fastq.gz sample4_R1.fastq.gz
mv SRR2584871_2.fastq.gz sample4_R2.fastq.gz
```

---

# Step 3: Verify Downloads

List files:

```bash
ls
```

Expected:

```text
sample1_R1.fastq.gz
sample1_R2.fastq.gz
sample2_R1.fastq.gz
sample2_R2.fastq.gz
sample3_R1.fastq.gz
sample3_R2.fastq.gz
sample4_R1.fastq.gz
sample4_R2.fastq.gz
```

---

# Step 4: Understand File Naming

Example:

```text
sample1_R1.fastq.gz
```

Breakdown:

| Part | Meaning |
|---|---|
| sample1 | Sample name |
| R1 | Forward read |
| fastq | Sequencing file format |
| gz | Compressed file |

Similarly:

```text
sample1_R2.fastq.gz
```

means:
- reverse sequencing read

---

# Why Paired-End Sequencing?

Illumina sequencing usually reads DNA from:

```text
both ends
```

of the same fragment.

Advantages:
- better alignment
- improved accuracy
- better variant calling

---

# Step 5: Check File Sizes

View file sizes:

```bash
ls -lh
```

You should see files with sizes in:

```text
MB
```

---

# Step 6: Count Number of Files

Check:

```bash
ls | wc -l
```

Expected:

```text
8
```

---

# Step 7: Why Are Files Compressed?

Notice:

```text
.fastq.gz
```

The `.gz` means:

```text
gzip compression
```

Why compress?

Sequencing data becomes extremely large.

Compression:
- saves disk space
- speeds up transfers
- reduces storage cost

Most bioinformatics tools can directly read compressed FASTQ files.

You do **not** need to unzip them.

---

# Step 8: Download the Reference Genome

Move into the reference folder:

```bash
cd ../reference
```

Download the *E. coli* reference genome from NCBI:

```bash
wget https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/005/845/GCF_000005845.2_ASM584v2/GCF_000005845.2_ASM584v2_genomic.fna.gz
```

---

# Step 9: Decompress Reference Genome

Unzip:

```bash
gunzip GCF_000005845.2_ASM584v2_genomic.fna.gz
```

Rename for convenience:

```bash
mv GCF_000005845.2_ASM584v2_genomic.fna ecoli_reference.fa
```

---

# Step 10: Verify Reference Genome

List files:

```bash
ls
```

Expected:

```text
ecoli_reference.fa
```

View first few lines:

```bash
head ecoli_reference.fa
```

Expected output:

```text
>NC_000913.3 Escherichia coli ...
ATGCG...
```

This is the genome to which we will align sequencing reads.

---

# Step 11: Verify Project Structure

Move back to project root:

```bash
cd ..
```

Check structure:

```bash
tree
```

Expected:

```text
03_wgs_variant_calling_pipeline/
│
├── data/
│   ├── sample1_R1.fastq.gz
│   ├── sample1_R2.fastq.gz
│   ├── sample2_R1.fastq.gz
│   ├── sample2_R2.fastq.gz
│   ├── sample3_R1.fastq.gz
│   ├── sample3_R2.fastq.gz
│   ├── sample4_R1.fastq.gz
│   └── sample4_R2.fastq.gz
│
├── reference/
│   └── ecoli_reference.fa
│
├── results/
├── scripts/
├── envs/
└── logs/
```

---

# What Happens Next?

Now that we have:

☑ sequencing reads  
☑ multiple samples  
☑ a reference genome

we are ready to understand:

# FASTQ Files

Before analysis, we must understand:
- what sequencing reads look like
- how sequencing quality works
- how FASTQ files are structured

This will help us understand what exactly sequencing machines produce.

---

# Quick Recap

We downloaded:

### Sequencing Reads
```text
4 paired-end WGS samples
```

### Reference Genome
```text
ecoli_reference.fa
```

Together, these will allow us to perform:

```text
Alignment
↓
Variant Calling
↓
Multi-sample VCF generation
```

---
