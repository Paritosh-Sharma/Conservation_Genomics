---
title: Sorting and Indexing BAM
parent: WGS Variant Calling
nav_order: 9
---

# Sorting and Indexing BAM Files

## Why Are We Not Ready for Variant Calling Yet?

We now have:

☑ aligned reads  
☑ BAM files

But there is still one problem.

Our BAM files are:

```text
unsorted
```

This means reads are **not organized by genomic position**.

Variant calling tools expect reads to be arranged like this:

```text
Position 1
Position 2
Position 3
...
```

Instead of random order.

So before variant calling, we must:

```text
Sort
↓
Index
```

our BAM files.

---

# What Is Sorting?

Sorting means:

> arranging sequencing reads according to genomic coordinates

Example:

### Before Sorting

```text
Read → position 500
Read → position 20
Read → position 1000
Read → position 150
```

Random order.

---

### After Sorting

```text
Read → position 20
Read → position 150
Read → position 500
Read → position 1000
```

Ordered by genomic location.

---

# Why Is Sorting Important?

Sorting helps:

☑ faster searching  
☑ variant calling  
☑ genome visualization  
☑ efficient processing

Most downstream genomics tools require:

```text
sorted BAM
```

---

# Tool We Will Use

We will again use:

# SAMtools

Specifically:

```bash
samtools sort
```

---

# Step 1: Create Sorted BAM Folder

Make directory:

```bash
mkdir -p results/sorted_bam
```

---

# Step 2: Sort One Sample First

Sort:

```text
sample1.bam
```

Run:

```bash
samtools sort \
results/bam/sample1.bam \
-o results/sorted_bam/sample1.sorted.bam
```

---

# Understanding This Command

### Program

```bash
samtools sort
```

Sort BAM file.

---

### Input

```bash
results/bam/sample1.bam
```

Unsorted BAM.

---

### Output

```bash
-o results/sorted_bam/sample1.sorted.bam
```

Save sorted BAM.

---

# Step 3: Verify Output

Check:

```bash
ls results/sorted_bam
```

Expected:

```text
sample1.sorted.bam
```

---

# Step 4: Compare BAM vs Sorted BAM

View alignments:

### Original BAM

```bash
samtools view \
results/bam/sample1.bam | head
```

---

### Sorted BAM

```bash
samtools view \
results/sorted_bam/sample1.sorted.bam | head
```

Notice:

```text
genomic positions become ordered
```

---

# Step 5: Index the Sorted BAM

Now create an index.

Run:

```bash
samtools index \
results/sorted_bam/sample1.sorted.bam
```

---

# What Is Indexing?

Indexing creates:

> a lookup table for genomic positions

Think of it like:

```text
Book index
```

Instead of reading the whole genome file:

tools can instantly jump to:

```text
specific genomic regions
```

---

# What File Was Created?

Check:

```bash
ls results/sorted_bam
```

Expected:

```text
sample1.sorted.bam
sample1.sorted.bam.bai
```

---

# What Is `.bai`?

`.bai` =

# BAM Index File

This file enables:

- fast searching
- genome browsing
- variant calling

Never delete `.bai`.

It is important.

---

# Step 6: View BAM Statistics

Quick summary:

```bash
samtools flagstat \
results/sorted_bam/sample1.sorted.bam
```

This gives:

- mapped reads
- alignment percentage
- paired reads
- duplicates

Useful for checking alignment success.

---

# Step 7: Sort and Index All Samples

Instead of doing one by one:

Use a loop.

---

## Sort All BAM Files

```bash
for sample in sample1 sample2 sample3 sample4
do
    samtools sort \
    results/bam/${sample}.bam \
    -o results/sorted_bam/${sample}.sorted.bam
done
```

---

## Index All BAM Files

```bash
for sample in sample1 sample2 sample3 sample4
do
    samtools index \
    results/sorted_bam/${sample}.sorted.bam
done
```

---

# Check Results

```bash
ls results/sorted_bam
```

Expected:

```text
sample1.sorted.bam
sample1.sorted.bam.bai

sample2.sorted.bam
sample2.sorted.bam.bai

sample3.sorted.bam
sample3.sorted.bam.bai

sample4.sorted.bam
sample4.sorted.bam.bai
```

---

# Step 8: Optional Cleanup

After sorting succeeds:

You may remove unsorted BAM files.

```bash
rm results/bam/*.bam
```

Only do this:

> after confirming sorted BAM exists.

---

# Why Sorting + Indexing Matter

Without sorting:

❌ variant calling fails  
❌ genomic tools complain  
❌ random access impossible

Without indexing:

❌ tools become slow  
❌ genomic navigation impossible

Sorting and indexing are standard steps in every genomics pipeline.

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
│   ├── bam/
│   ├── sorted_bam/
│   │   ├── sample1.sorted.bam
│   │   ├── sample1.sorted.bam.bai
│   │   ├── sample2.sorted.bam
│   │   ├── sample2.sorted.bam.bai
│   │   └── ...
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

## Sort BAM

```bash
samtools sort \
results/bam/sample1.bam \
-o results/sorted_bam/sample1.sorted.bam
```

---

## Index BAM

```bash
samtools index \
results/sorted_bam/sample1.sorted.bam
```

---

## Alignment Summary

```bash
samtools flagstat \
results/sorted_bam/sample1.sorted.bam
```

---

## Sort all samples

```bash
for sample in sample1 sample2 sample3 sample4
do
    samtools sort \
    results/bam/${sample}.bam \
    -o results/sorted_bam/${sample}.sorted.bam
done
```

---

## Index all samples

```bash
for sample in sample1 sample2 sample3 sample4
do
    samtools index \
    results/sorted_bam/${sample}.sorted.bam
done
```

---

# What Happens Next?

Now we finally have:

☑ sorted BAM files  
☑ indexed BAM files

We are ready for:

# Variant Calling

This is where we identify:

```text
SNPs
Insertions
Deletions
```

and generate our:

# VCF file

This is the most exciting step of the workflow.

---
