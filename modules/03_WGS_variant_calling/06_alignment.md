---
title: Alignment
parent: WGS Variant Calling
nav_order: 6
---

# Read Alignment with BWA

## From Raw Reads to Genomic Positions

We now have:

✅ sequencing reads (FASTQ)  
✅ quality-checked data  
✅ indexed reference genome

The next question is:

> Where do these sequencing reads belong in the genome?

This step is called:

# Read Alignment

Alignment maps sequencing reads to their most likely position in the reference genome.

This transforms:

```text
Disconnected DNA fragments
```

into:

```text
Genomic coordinates
```

Without alignment:

❌ no genomic positions  
❌ no variant calling  
❌ no biological interpretation

---

# What Is Alignment?

Suppose we have a sequencing read:

```text
ATGCTAAC
```

And a reference genome:

```text
ATCGATGCTAACGGTAGC
```

The aligner finds:

```text
ATGCTAAC
```

inside the genome.

Now we know:

```text
where the read belongs
```

This process happens:

```text
millions of times
```

during a WGS analysis.

---

# What Tool Are We Using?

We will use:

# BWA

BWA stands for:

```text
Burrows-Wheeler Aligner
```

It is one of the most widely used tools for:

```text
short-read alignment
```

especially for:

- Illumina data
- WGS
- population genomics
- variant calling

---

# Why BWA?

Advantages:

✅ fast  
✅ accurate  
✅ widely used in research  
✅ standard for Illumina reads

For paired-end WGS data:

we will use:

# bwa mem

---

# What Is `bwa mem`?

`mem` stands for:

```text
Maximal Exact Matches
```

It is the recommended BWA algorithm for:

```text
Illumina paired-end reads
```

---

# Input and Output

### Input

```text
FASTQ reads
+
Reference genome
```

---

### Output

```text
SAM file
```

SAM =

```text
Sequence Alignment/Map
```

Contains:

- read positions
- alignment information
- mapping quality

---

# Step 1: Create Alignment Folder

Make directory:

```bash
mkdir -p results/alignment
```

---

# Step 2: Align One Sample First

Let us first align:

```text
sample1
```

Run:

```bash
bwa mem \
reference/ecoli_reference.fa \
data/sample1_R1.fastq.gz \
data/sample1_R2.fastq.gz \
> results/alignment/sample1.sam
```

---

# Understanding This Command

### Program

```bash
bwa mem
```

Run alignment.

---

### Reference Genome

```bash
reference/ecoli_reference.fa
```

Genome to align against.

---

### Forward Reads

```bash
data/sample1_R1.fastq.gz
```

---

### Reverse Reads

```bash
data/sample1_R2.fastq.gz
```

Together:

```text
paired-end reads
```

---

### Output

```bash
> results/alignment/sample1.sam
```

Save alignment result into:

```text
sample1.sam
```

---

# Why Does Alignment Take Time?

The aligner compares:

```text
millions of reads
```

against:

```text
millions of bases
```

Even for *E. coli*, this may take:

```text
a few minutes
```

Large mammalian genomes can take:

```text
hours
```

---

# Step 3: Check Alignment Output

List files:

```bash
ls results/alignment
```

Expected:

```text
sample1.sam
```

Check file size:

```bash
ls -lh results/alignment
```

You may notice:

```text
SAM files are large
```

This is normal.

---

# Step 4: Inspect the SAM File

View first lines:

```bash
head results/alignment/sample1.sam
```

You will see:

```text
@SQ
@PG
READ001 ...
READ002 ...
```

Looks complicated?

Do not worry.

We will understand it.

---

# What Is Inside a SAM File?

A SAM file contains:

### Header section

Starts with:

```text
@
```

Contains metadata.

Example:

```text
@SQ
```

Reference sequence information.

---

### Alignment records

Contain:

- read ID
- chromosome
- genomic position
- alignment score
- sequence

---

# Simplified SAM Example

```text
READ001  99  chr1  105  60  100M
```

Meaning:

| Column | Meaning |
|---|---|
| READ001 | Read name |
| chr1 | Chromosome |
| 105 | Position |
| 60 | Mapping quality |
| 100M | Alignment pattern |

---

# Mapping Quality

Important concept:

# MAPQ

Represents:

> confidence in alignment position

Higher score:

```text
more reliable alignment
```

Lower score:

```text
uncertain alignment
```

---

# Step 5: Count Alignment Lines

Check size:

```bash
wc -l results/alignment/sample1.sam
```

Large numbers are expected.

Because:

```text
millions of reads
```

were aligned.

---

# Why Do We Not Keep SAM Files?

Problem:

SAM files are:

❌ huge  
❌ slow  
❌ text-based

Solution:

# BAM files

BAM is:

```text
compressed binary version of SAM
```

Advantages:

✅ smaller  
✅ faster  
✅ efficient

This is what researchers usually use.

---

# Step 6: Align All Samples

Instead of running one by one:

Run a loop.

```bash
for sample in sample1 sample2 sample3 sample4
do
    bwa mem \
    reference/ecoli_reference.fa \
    data/${sample}_R1.fastq.gz \
    data/${sample}_R2.fastq.gz \
    > results/alignment/${sample}.sam
done
```

---

# What Is Happening Here?

The loop automatically runs:

```text
sample1
sample2
sample3
sample4
```

This is called:

# Automation

Very important in bioinformatics.

Instead of repeating commands manually.

---

# Check Results

```bash
ls results/alignment
```

Expected:

```text
sample1.sam
sample2.sam
sample3.sam
sample4.sam
```

---

# Folder Structure So Far

```text
03_wgs_variant_calling_pipeline/
│
├── data/
│
├── reference/
│
├── results/
│   ├── alignment/
│   │   ├── sample1.sam
│   │   ├── sample2.sam
│   │   ├── sample3.sam
│   │   └── sample4.sam
│   │
│   ├── fastqc/
│   └── multiqc/
│
├── scripts/
├── envs/
└── logs/
```

---

# Practice Commands

## Run alignment

```bash
bwa mem \
reference/ecoli_reference.fa \
data/sample1_R1.fastq.gz \
data/sample1_R2.fastq.gz \
> results/alignment/sample1.sam
```

---

## View SAM header

```bash
head results/alignment/sample1.sam
```

---

## Count lines

```bash
wc -l results/alignment/sample1.sam
```

---

## Align all samples

```bash
for sample in sample1 sample2 sample3 sample4
do
    bwa mem \
    reference/ecoli_reference.fa \
    data/${sample}_R1.fastq.gz \
    data/${sample}_R2.fastq.gz \
    > results/alignment/${sample}.sam
done
```

---

# What Happens Next?

We now have:

```text
SAM alignment files
```

But researchers rarely work with SAM directly.

Why?

Because SAM files are:

```text
large and inefficient
```

Next we will:

# Convert SAM → BAM

Then:

```text
Sort
↓
Index
↓
Prepare for Variant Calling
```

---


Before alignment:

```text
DNA fragments
```

After alignment:

```text
genomic coordinates
```
