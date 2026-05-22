---
title: SAM to BAM
parent: WGS Variant Calling
nav_order: 8
---

# Converting SAM to BAM

## Why Convert SAM Files?

After alignment, we generated:

```text
SAM files
```

Example:

```text
sample1.sam
```

These files contain:

- alignment positions
- read information
- mapping quality
- sequence data

But there is a problem.

SAM files are:

❌ very large  
❌ text-based  
❌ slow to process

For real genomics projects, SAM files can become:

```text
hundreds of gigabytes
```

Researchers therefore convert them into:

# BAM files

---

# What Is a BAM File?

BAM stands for:

```text
Binary Alignment/Map
```

Think of BAM as:

> compressed version of a SAM file

Advantages:

☑ smaller size  
☑ faster processing  
☑ efficient storage  
☑ compatible with downstream tools

Most genomics analyses work with:

```text
BAM
```

instead of:

```text
SAM
```

---

# SAM vs BAM

| Feature | SAM | BAM |
|---|---|---|
| Format | Text | Binary |
| Human-readable | Yes | No |
| File Size | Large | Smaller |
| Speed | Slower | Faster |
| Used in analysis | Rarely | Commonly |

---

# Tool We Will Use

We will use:

# SAMtools

SAMtools is one of the most important bioinformatics tools.

Used for:
- SAM/BAM conversion
- sorting
- indexing
- filtering
- statistics

---

# Step 1: Create BAM Directory

Make output folder.

```bash
mkdir -p results/bam
```

---

# Step 2: Convert One Sample First

Convert:

```text
sample1.sam
```

Run:

```bash
samtools view \
-bS results/alignment/sample1.sam \
> results/bam/sample1.bam
```

---

# Understanding This Command

### Program

```bash
samtools view
```

Used to view and manipulate alignment files.

---

### Option

```bash
-bS
```

Meaning:

| Flag | Meaning |
|---|---|
| `-b` | Output BAM format |
| `-S` | Input is SAM |

---

### Input

```bash
results/alignment/sample1.sam
```

SAM alignment file.

---

### Output

```bash
results/bam/sample1.bam
```

Compressed BAM file.

---

# Step 3: Check BAM File

List files:

```bash
ls results/bam
```

Expected:

```text
sample1.bam
```

Check file size:

```bash
ls -lh results/bam
```

Notice:

```text
BAM is much smaller than SAM
```

---

# Compare File Sizes

Check:

```bash
ls -lh results/alignment/sample1.sam

ls -lh results/bam/sample1.bam
```

You will usually see:

```text
BAM << SAM
```

This compression is very important for genomics.

---

# Why Can't We Open BAM Normally?

BAM files are:

```text
binary
```

So:

```bash
cat sample1.bam
```

will show unreadable symbols.

Instead use:

```bash
samtools view
```

---

# Step 4: View BAM Content

Run:

```bash
samtools view results/bam/sample1.bam | head
```

You should see:

```text
READ001 ...
READ002 ...
```

This looks similar to SAM because:

```text
samtools view
```

temporarily converts BAM back into readable text.

---

# Step 5: Count Alignments

Count mapped reads:

```bash
samtools view -c \
results/bam/sample1.bam
```

This counts:

```text
alignment records
```

inside BAM.

---

# Step 6: Convert All Samples Automatically

Instead of manually converting:

Use a loop.

```bash
for sample in sample1 sample2 sample3 sample4
do
    samtools view \
    -bS results/alignment/${sample}.sam \
    > results/bam/${sample}.bam
done
```

---

# Check Output

```bash
ls results/bam
```

Expected:

```text
sample1.bam
sample2.bam
sample3.bam
sample4.bam
```

---

# Step 7: Optional Cleanup

Once BAM conversion succeeds:

You can remove SAM files.

Why?

Because:

```text
SAM files are huge
```

Run:

```bash
rm results/alignment/*.sam
```

Only do this:

> after confirming BAM files exist.

---

# Verify BAM Integrity

Quick test:

```bash
samtools quickcheck \
results/bam/sample1.bam
```

No output usually means:

```text
file is okay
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
│   │
│   ├── bam/
│   │   ├── sample1.bam
│   │   ├── sample2.bam
│   │   ├── sample3.bam
│   │   └── sample4.bam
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

## Convert SAM → BAM

```bash
samtools view \
-bS results/alignment/sample1.sam \
> results/bam/sample1.bam
```

---

## View BAM

```bash
samtools view \
results/bam/sample1.bam | head
```

---

## Count reads

```bash
samtools view -c \
results/bam/sample1.bam
```

---

## Convert all samples

```bash
for sample in sample1 sample2 sample3 sample4
do
    samtools view \
    -bS results/alignment/${sample}.sam \
    > results/bam/${sample}.bam
done
```

---

# What Happens Next?

We now have:

```text
BAM files
```

But they are still **unsorted**.

For variant calling, BAM files must be:

```text
Sorted
↓
Indexed
```

This allows rapid access to genomic positions.

That will be our next step.

---
