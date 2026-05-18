---
title: IGV Visualization
parent: WGS Variant Calling
nav_order: 10
---

# Visualizing Variants in IGV (Online Version)

## Why Visualize Variants?

We have now completed:

```text
FASTQ
↓
Alignment
↓
BAM
↓
Sorting + Indexing
↓
Variant Calling
↓
VCF
```

At this point, we have:

> computationally predicted variants

But an important question remains:

> Can we actually SEE the variant in the sequencing reads?

Researchers do not blindly trust variant callers.

Instead, they visually inspect variants to check:

- Is the SNP supported by reads?
- Is sequencing coverage sufficient?
- Could this be sequencing error?
- Does alignment look suspicious?

For this, we use:

# IGV (Integrative Genomics Viewer)

---

# What Is IGV?

IGV stands for:

# Integrative Genomics Viewer

It is a genome browser used to visualize:

- BAM alignments
- sequencing coverage
- variants (VCF)
- SNP evidence
- genomic regions

IGV is widely used in:

- population genomics
- cancer genomics
- medical genomics
- evolutionary genomics
- clinical genomics

Think of IGV as:

> Google Maps for genomes

---

# Why Are We Doing This?

Until now:

```text
Variant caller says:
A → G SNP exists
```

But we have not seen the evidence ourselves.

In IGV, we will inspect:

```text
Reference genome
↓
Aligned reads
↓
Coverage
↓
Variant evidence
```

This helps us understand:

> how variant calling actually works.

---

# Step 1: Open Online IGV

We will use:

[IGV Web App](https://igv.org/app/?utm_source=chatgpt.com)

Open it in your browser.

You should see:

```text
Interactive genome browser
```

No installation required.

---

# Step 2: Load the Reference Genome

At the top menu:

```text
Genomes
↓
Load Genome from File
```

Select:

```text
reference/ecoli_reference.fa
```

This loads the *E. coli* reference genome.

Wait a few seconds.

---

# Step 3: Load BAM Alignment File

Now load sequencing alignments.

Go to:

```text
Tracks
↓
Local File
```

OR

```text
File
↓
Load from File
```

Select:

```text
results/sorted_bam/sample1.sorted.bam
```

IGV will automatically detect:

```text
sample1.sorted.bam.bai
```

if it exists in the same folder.

If prompted, also select:

```text
sample1.sorted.bam.bai
```

---

# Step 4: Load Variant File (VCF)

Now load the called variants.

Go to:

```text
Tracks
↓
Local File
```

Select:

```text
results/variants/sample1.vcf
```

You should now see:

```text
Alignment track
+
Variant track
```

inside IGV.

Congratulations 🎉

You are now visualizing real genomics data.

---

# Step 5: Get a Variant Position

We need a SNP position.

Run:

```bash
grep -v "^#" \
results/variants/sample1.vcf | head
```

Example output:

```text
NC_000913.3  1054  .  A  G
```

Meaning:

| Column | Meaning |
|---|---|
| NC_000913.3 | Chromosome |
| 1054 | Position |
| A | Reference allele |
| G | Alternate allele |

---

# Step 6: Search Variant Position in IGV

At the top search bar in IGV:

Type:

```text
NC_000913.3:1054
```

Press:

```text
Enter
```

IGV will jump to the exact genomic location.

---

# Step 7: Zoom In

At first:

```text
everything may look tiny
```

Use:

```text
Zoom +
```

or mouse scroll.

Keep zooming until individual sequencing reads become visible.

You should now see:

```text
stacked sequencing reads
```

called a:

# Read Pileup

---

# Understanding the IGV View

You will see three main sections.

![IGV visualization example](./images/igv-visualization.png)

---

## 1. Coverage Track

Top histogram.

Shows:

> how many sequencing reads support this region

High coverage:

```text
more confidence
```

Low coverage:

```text
less confidence
```

---

## 2. Reference Genome

Shows:

```text
expected/reference sequence
```

---

## 3. Read Alignments

These are:

```text
actual sequencing reads
```

mapped to the genome.

Most reads will match the reference.

But SNP positions often appear as:

```text
colored mismatches
```

---

# Step 8: Identify the Variant

Suppose:

Reference genome:

```text
A
```

But reads show:

```text
A
A
A
G
A
```

You will see:

```text
colored mismatch
```

at that position.

This is:

> visual evidence supporting the SNP

This is why the variant caller predicted:

```text
A → G
```

---

# Base Colors in IGV

Usually:

| Base | Color |
|---|---|
| A | Green |
| C | Blue |
| G | Orange/Brown |
| T | Red |

Colored mismatches often indicate:

```text
potential variants
```

---

# Step 9: Evaluate Confidence

Ask:

### Do many reads support the variant?

If yes:

```text
likely real variant
```

---

### Is coverage high?

Good.

More confidence.

---

### Only one weird read?

Could be:

```text
sequencing error
```

This is exactly why researchers inspect variants visually.

---

# Mini Exercise

Try exploring:

### First 5 variants

Run:

```bash
grep -v "^#" \
results/variants/sample1.vcf | head -5
```

Copy positions and inspect each in IGV.

Ask:

```text
Do reads support the SNP?
How strong is evidence?
```

---

# Common Beginner Problems

## BAM Doesn't Load

Cause:

```text
Missing index file (.bai)
```

Fix:

```bash
samtools index \
results/sorted_bam/sample1.sorted.bam
```

---

## Reads Not Visible

You need to:

```text
zoom in more
```

Very common issue.

---

## Wrong Genome Coordinates

Make sure:

```text
ecoli_reference.fa
```

was loaded first.

---

# Why Researchers Use IGV

Even after computational analysis,

scientists visually inspect:

- suspicious variants
- important SNPs
- disease mutations
- low-confidence regions

IGV acts as:

> a validation layer for genomics.

---

# What Happens Next?

We now have:

✅ generated variants  
✅ visually inspected them

Next we will learn:

# Understanding VCF Files

Including:

- genotype interpretation
- REF vs ALT alleles
- SNP representation
- filtering basics

This VCF will become the foundation for:

# Population Genomics Module

---

> You are literally seeing sequencing reads supporting a mutation.
