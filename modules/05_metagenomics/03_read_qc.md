---
title: Read Quality Control
parent: Metagenomics
nav_order: 4
---

# Read Quality Control

> **Environment:** `conda activate meta_taxonomy`  
> **Folder:** run every command from `gut_metagenomics/`

## Why QC Matters in Metagenomics

In Module 03 we checked read quality with FastQC.
The same problems exist in metagenomics: adapters, low-quality bases, very short reads.

There is one extra problem in metagenomics:

| Problem | Why it matters |
|---|---|
| low-quality bases | create false k-mers, which lead to wrong classifications |
| adapters | can join unrelated contigs in an assembly |
| **host DNA** | in a stool, skin or tissue sample, many reads may come from the human (or animal) host |

---

# Step 1: Basic Read Statistics

**SeqKit** quickly summarises FASTQ files:

```bash
seqkit stats -T data/reads/*_R1.fastq.gz | column -t
```

| Column | Meaning |
|---|---|
| num_seqs | number of reads |
| sum_len | total bases |
| min_len, avg_len, max_len | read lengths |

Every sample should have the same number of reads (500,000 per file) and 150-bp reads.

---

# Step 2: Clean the Reads with fastp

**fastp** trims adapters and low-quality bases, removes very short reads and writes a QC report, all in one step.

Run it for one sample first:

```bash
fastp \
  -i data/reads/H1_R1.fastq.gz \
  -I data/reads/H1_R2.fastq.gz \
  -o results/clean/H1_R1.fastq.gz \
  -O results/clean/H1_R2.fastq.gz \
  --detect_adapter_for_pe \
  --cut_right --cut_right_mean_quality 20 \
  --length_required 50 \
  --thread 4 \
  --html results/qc/H1.fastp.html \
  --json results/qc/H1.fastp.json
```

| Option | Meaning |
|---|---|
| `-i`, `-I` | input forward and reverse reads |
| `-o`, `-O` | cleaned output reads |
| `--detect_adapter_for_pe` | find and remove adapters automatically |
| `--cut_right --cut_right_mean_quality 20` | trim the read end once quality drops below 20 |
| `--length_required 50` | drop reads shorter than 50 bp after trimming |
| `--html`, `--json` | reports |

At the end, fastp prints a summary such as:

```text
Filtering result:
reads passed filter: ...
reads failed due to low quality: ...
reads failed due to too short: ...
```

---

# Step 3: Clean All Samples

```bash
for s in H1 H2 H3 A1 A2 A3
do
  fastp \
    -i data/reads/${s}_R1.fastq.gz -I data/reads/${s}_R2.fastq.gz \
    -o results/clean/${s}_R1.fastq.gz -O results/clean/${s}_R2.fastq.gz \
    --detect_adapter_for_pe \
    --cut_right --cut_right_mean_quality 20 \
    --length_required 50 \
    --thread 4 \
    --html results/qc/${s}.fastp.html --json results/qc/${s}.fastp.json \
    2> results/qc/${s}.fastp.log
done
```

`2> results/qc/${s}.fastp.log` saves the screen summary to a file instead of printing it.

---

# Step 4: Combine the Reports with MultiQC

```bash
multiqc results/qc -o results/qc/multiqc
```

Open `results/qc/multiqc/multiqc_report.html` in your web browser.

Check:

- What percentage of reads passed the filters in each sample?
- Is quality lower towards the end of the reads?
- Are all samples similar?

Simulated reads have no adapters, so adapter trimming does very little here.
Real data are usually messier.

---

# Step 5: Compare Before and After

```bash
seqkit stats -T data/reads/*_R1.fastq.gz results/clean/*_R1.fastq.gz | column -t
```

> **Question:** How many reads were removed? Is the average read length shorter after trimming? Why?

---

# What About Host DNA?

Real stool samples contain human DNA. Tissue or skin samples can contain mostly host DNA.

In a real project we would remove it by mapping reads to the host genome and keeping the reads that **do not** map:

```bash
# Example only: we do not run this, because our simulated data contain no human reads
bowtie2 -x human_index -1 R1.fastq.gz -2 R2.fastq.gz \
  --un-conc-gz sample_nohost_R%.fastq.gz -S /dev/null
```

Removing host reads:

- protects the privacy of human participants
- saves time in every later step
- prevents host reads from being misclassified as microbes

---

# Practice Questions

1. Why can low-quality bases lead to wrong taxonomic classifications?
2. Why is host DNA removal important for human samples, beyond saving time?
3. What does `--length_required 50` do?
4. Two samples have very different numbers of reads after QC. Why might that matter for diversity comparisons?

---

# What Happens Next?

With clean reads, we can ask the first big question:

# Who Is There?
