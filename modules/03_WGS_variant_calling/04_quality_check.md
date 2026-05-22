---
title: Quality Check
parent: WGS Variant Calling
nav_order: 5
---

# Quality Control of Sequencing Reads (FastQC)

## Why Quality Control Matters

Before analyzing sequencing data, researchers ask:

> Is my sequencing data actually good?

Sequencing machines are powerful, but not perfect.

Raw sequencing data may contain:
- low-quality bases
- sequencing errors
- adapter contamination
- biased nucleotide composition
- duplicated reads

If we ignore poor-quality data:

❌ alignments become worse  
❌ false SNPs may appear  
❌ variant calling becomes unreliable

This is why **Quality Control (QC)** is one of the first and most important steps in genomics.

---

# What Is FastQC?

We will use a widely used tool called:

# FastQC

FastQC examines sequencing reads and generates reports about:

- sequencing quality
- GC content
- sequence duplication
- adapter contamination
- read length
- overrepresented sequences

Think of FastQC as:

> a health checkup for sequencing data.

---

# Step 1: Activate Environment

Activate the workshop environment.

```bash
conda activate wgs_workshop
```

Check FastQC installation:

```bash
fastqc --version
```

Expected output:

```text
FastQC v0.xx.x
```

---

# Step 2: Create Output Folder

Move into project directory.

```bash
cd 03_wgs_variant_calling_pipeline
```

Create QC results folder:

```bash
mkdir -p results/fastqc
```

---

# Step 3: Run FastQC on One Sample

Start with one file.

```bash
fastqc data/sample1_R1.fastq.gz \
-o results/fastqc
```

---

# What Does This Command Mean?

```bash
fastqc
```

runs FastQC.

---

```bash
data/sample1_R1.fastq.gz
```

input FASTQ file.

---

```bash
-o results/fastqc
```

saves results in:

```text
results/fastqc
```

---

# Step 4: Run FastQC on All Files

Instead of one file, we can analyze all FASTQ files.

Run:

```bash
fastqc data/*.fastq.gz \
-o results/fastqc
```

This uses:

```bash
*
```

called a wildcard.

Meaning:

```text
all FASTQ files
```

---

# Step 5: Check Results

Go to results folder:

```bash
ls results/fastqc
```

You should see:

```text
sample1_R1_fastqc.html
sample1_R1_fastqc.zip
sample1_R2_fastqc.html
sample1_R2_fastqc.zip
...
```

---

# What Are These Files?

Each sample produces:

### HTML Report

```text
sample1_R1_fastqc.html
```

This is the visual report.

---

### ZIP File

```text
sample1_R1_fastqc.zip
```

Contains raw FastQC statistics.

Usually not opened manually.

---

# Step 6: Open FastQC Report

In Linux GUI:

```bash
xdg-open results/fastqc/sample1_R1_fastqc.html
```

Or double-click the HTML file.

This opens a browser report.

---

# Understanding FastQC Results

You will see many sections with symbols:

🟢 Pass  
🟡 Warning  
🔴 Fail

Do not panic if everything is not green.

Even good sequencing data often has warnings.

What matters is interpretation.

---

# Important FastQC Sections

We will focus only on the most important ones.

---

# 1. Basic Statistics

Shows:

- total reads
- read length
- GC content
- sequencing encoding

Questions to ask:

```text
Did sequencing work?
Do read lengths look correct?
```

---

# 2. Per Base Sequence Quality

Very important.

Shows:

> sequencing quality across read positions

Good-quality reads:

```text
High quality across most positions
```

Often:

```text
Quality decreases at read ends
```

especially in Illumina data.

---

# How to Interpret

Good:

```text
Mostly green region
```

Bad:

```text
Strong drop into red region
```

Poor-quality tails may require trimming.

---

# 3. Per Sequence Quality Scores

Shows:

> overall read quality distribution

Good data:

```text
Peak at high quality
```

Low-quality peak:

```text
potential problem
```

---

# 4. Per Base GC Content

GC =

```text
Guanine + Cytosine
```

Expected GC pattern depends on organism.

For *E. coli*:

moderate GC content is normal.

Unexpected patterns may indicate:
- contamination
- sequencing bias

---

# 5. Sequence Duplication Levels

Measures:

> repeated identical reads

Some duplication is normal.

Very high duplication may indicate:
- PCR bias
- library issues

---

# 6. Adapter Content

Very important.

Sometimes sequencing adapters remain in reads.

Example problem:

```text
Adapter contamination
```

This can interfere with:
- alignment
- variant calling

If severe:

```text
Trimming required
```

---

# What Is Trimming?

Trimming removes:

- adapters
- low-quality bases

Common tools:

| Tool | Purpose |
|---|---|
| fastp | Read trimming |
| Trimmomatic | Quality trimming |
| cutadapt | Adapter removal |

For our small workshop dataset:

> We will skip trimming unless QC looks very poor.

Why?

To keep the workflow beginner-friendly.

---

# Step 7: Summarize Reports with MultiQC

Instead of opening many reports individually:

Use:

# MultiQC

Run:

```bash
multiqc results/fastqc \
-o results/multiqc
```

---

# What Does MultiQC Do?

Combines:

```text
many FastQC reports
```

into:

```text
one summary report
```

Very useful for multi-sample genomics.

---

# Open MultiQC Report

```bash
xdg-open results/multiqc/multiqc_report.html
```

You now see QC summary for:

```text
all samples together
```

---

# Expected Outcome

After QC you should know:

☑ sequencing worked  
☑ read quality is acceptable  
☑ no major contamination  
☑ data is ready for alignment

---

# A Real Bioinformatics Mindset

Never trust raw data blindly.

Always ask:

```text
Is my sequencing good?
Could there be errors?
Should I clean the reads?
```

QC is where good genomics begins.

---

# Folder Structure After QC

Your project should now look like:

```text
03_wgs_variant_calling_pipeline/
│
├── data/
├── reference/
├── results/
│   ├── fastqc/
│   └── multiqc/
│
├── scripts/
├── envs/
└── logs/
```

---

# Practice Commands

## Run FastQC

```bash
fastqc data/*.fastq.gz \
-o results/fastqc
```

---

## Run MultiQC

```bash
multiqc results/fastqc \
-o results/multiqc
```

---

## View Results

```bash
ls results/fastqc
```

---

## Open Report

```bash
xdg-open results/multiqc/multiqc_report.html
```

---

# What Happens Next?

Now that our sequencing reads look good, we need to prepare the:

# Reference Genome

Before alignment, the genome must be:

```text
indexed
```

so tools like:

```text
BWA
```

can search it efficiently.

This will be our next step.

---

## Youtube Resource
(https://youtu.be/lUk5Ju3vCDM?si=YR68Pxp2tlt5WURv)


FastQC helps us answer:

> Can we trust our sequencing reads?
