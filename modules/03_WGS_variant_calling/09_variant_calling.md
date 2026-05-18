---
title: Variant Calling
parent: WGS Variant Calling
nav_order: 10
---

# Variant Calling with BCFtools

## The Moment We Have Been Working Toward

We now have:

✅ sequencing reads  
✅ aligned BAM files  
✅ sorted and indexed data  
✅ prepared reference genome

Now we can finally ask:

> How is each sample genetically different from the reference genome?

This process is called:

# Variant Calling

Variant calling identifies:

- SNPs (single nucleotide polymorphisms)
- insertions
- deletions

These variants are the foundation of:

- population genomics
- evolutionary genetics
- disease genomics
- conservation genetics
- clinical genomics

---

# What Is a Variant?

Suppose the reference genome contains:

```text
A
```

But sequencing reads consistently show:

```text
G
```

Then:

```text
A → G
```

is identified as a:

# SNP

Similarly:

If extra bases appear:

```text
Insertion
```

If bases are missing:

```text
Deletion
```

---

# How Does Variant Calling Work?

Variant calling compares:

```text
Aligned reads
```

against:

```text
Reference genome
```

and asks:

```text
Do the reads consistently differ?
```

If yes:

```text
Potential variant
```

---

# Tool We Will Use

We will use:

# BCFtools

BCFtools is one of the most widely used tools for:

- SNP calling
- variant processing
- VCF generation

Why?

✅ lightweight  
✅ fast  
✅ easy for beginners  
✅ widely used

---

# Two-Step Variant Calling Workflow

We will use:

```text
mpileup
↓
call
```

---

# Step 1: Create Variant Folder

Make output directory.

```bash
mkdir -p results/variants
```

---

# What Is mpileup?

`mpileup` examines:

```text
all aligned reads
```

at every genomic position.

Example:

Position:

```text
105
```

Reads:

```text
A
A
A
G
A
```

The tool summarizes:

```text
base evidence
```

for variant calling.

---

# Step 2: Variant Calling for One Sample

Let us start with:

```text
sample1
```

Run:

```bash
bcftools mpileup \
-Ou \
-f reference/ecoli_reference.fa \
results/sorted_bam/sample1.sorted.bam \
| bcftools call \
-mv \
-Ov \
-o results/variants/sample1.vcf
```

---

# Understanding This Command

## Part 1: mpileup

```bash
bcftools mpileup
```

Reads alignment data.

---

### Option

```bash
-Ou
```

Output uncompressed BCF stream.

Efficient for piping.

---

### Reference Genome

```bash
-f reference/ecoli_reference.fa
```

Reference sequence.

---

### Input BAM

```bash
results/sorted_bam/sample1.sorted.bam
```

Aligned reads.

---

## Pipe (`|`)

This symbol means:

```text
send output directly
to next command
```

Very important in Linux bioinformatics.

---

## Part 2: Variant Calling

```bash
bcftools call
```

Identifies variants.

---

### Option

```bash
-m
```

Multiallelic caller.

---

### Option

```bash
-v
```

Only output variant sites.

Ignore positions identical to reference.

---

### Option

```bash
-Ov
```

Output VCF format.

---

### Output

```bash
-o results/variants/sample1.vcf
```

Save result.

---

# Step 3: Check Output

List files:

```bash
ls results/variants
```

Expected:

```text
sample1.vcf
```

---

# Step 4: Inspect the VCF File

View beginning:

```bash
head results/variants/sample1.vcf
```

You will see:

```text
##fileformat=VCFv4.2
#CHROM POS ID REF ALT QUAL FILTER INFO
```

This is:

# Variant Call Format (VCF)

The standard genomics format for storing variants.

---

# Step 5: View Only Variant Records

Ignore metadata:

```bash
grep -v "^#" \
results/variants/sample1.vcf | head
```

You should see something like:

```text
NC_000913.3  105  .  A  G
```

Meaning:

At genomic position:

```text
105
```

Reference:

```text
A
```

Observed variant:

```text
G
```

---

# Understanding VCF Columns

Example:

```text
CHROM POS ID REF ALT QUAL FILTER INFO
```

| Column | Meaning |
|---|---|
| CHROM | Chromosome/contig |
| POS | Position |
| REF | Reference allele |
| ALT | Variant allele |
| QUAL | Variant confidence |
| FILTER | Pass/fail |
| INFO | Extra details |

---

# Step 6: Count Variants

Count variant sites:

```bash
grep -v "^#" \
results/variants/sample1.vcf | wc -l
```

This gives:

```text
number of variants
```

---

# Step 7: Variant Calling for All Samples

Now run for all samples.

```bash
for sample in sample1 sample2 sample3 sample4
do
    bcftools mpileup \
    -Ou \
    -f reference/ecoli_reference.fa \
    results/sorted_bam/${sample}.sorted.bam \
    | bcftools call \
    -mv \
    -Ov \
    -o results/variants/${sample}.vcf
done
```

---

# Check Results

```bash
ls results/variants
```

Expected:

```text
sample1.vcf
sample2.vcf
sample3.vcf
sample4.vcf
```

---

# Step 8: Create a Multi-Sample VCF

For population genomics later:

we want:

```text
one combined VCF
```

Run:

```bash
bcftools mpileup \
-Ou \
-f reference/ecoli_reference.fa \
results/sorted_bam/*.sorted.bam \
| bcftools call \
-mv \
-Ov \
-o results/variants/ecoli_population.vcf
```

This generates:

```text
one VCF
for all samples
```

Very important for:

- PCA
- phylogeny
- SNP filtering
- population genomics

---

# Verify Multi-Sample VCF

Check:

```bash
ls results/variants
```

Expected:

```text
ecoli_population.vcf
```

---

# Count Variants

```bash
grep -v "^#" \
results/variants/ecoli_population.vcf | wc -l
```

You now have:

> a real genomic variant dataset

generated from raw sequencing reads.

---

# Folder Structure So Far

```text
03_wgs_variant_calling_pipeline/
│
├── results/
│   ├── variants/
│   │   ├── sample1.vcf
│   │   ├── sample2.vcf
│   │   ├── sample3.vcf
│   │   ├── sample4.vcf
│   │   └── ecoli_population.vcf
│
│   ├── sorted_bam/
│   ├── fastqc/
│   └── multiqc/
```

---

# Practice Commands

## Variant calling

```bash
bcftools mpileup \
-Ou \
-f reference/ecoli_reference.fa \
results/sorted_bam/sample1.sorted.bam \
| bcftools call \
-mv \
-Ov \
-o results/variants/sample1.vcf
```

---

## View VCF

```bash
head results/variants/sample1.vcf
```

---

## View only variants

```bash
grep -v "^#" \
results/variants/sample1.vcf | head
```

---

## Count variants

```bash
grep -v "^#" \
results/variants/sample1.vcf | wc -l
```

---

## Multi-sample VCF

```bash
bcftools mpileup \
-Ou \
-f reference/ecoli_reference.fa \
results/sorted_bam/*.sorted.bam \
| bcftools call \
-mv \
-Ov \
-o results/variants/ecoli_population.vcf
```

---

# What Happens Next?

We now have:

# A VCF File

But:

> What exactly is inside it?

In the next section, we will learn:

- how to read VCF files
- genotype interpretation
- SNP understanding
- allele representation
- filtering basics

This VCF will become the foundation for our next module:

# Population Genomics

---


You have just completed one of the most important workflows in genomics:

```text
FASTQ
↓
Alignment
↓
BAM
↓
Variant Calling
↓
VCF
```
