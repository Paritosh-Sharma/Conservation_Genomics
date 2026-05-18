---
title: Tool Installations
parent: WGS Variant Calling
nav_order: 1
---

# Conda and Environment Setup

## Why Do We Need This Step?

Before we can analyze sequencing data, we need to install the software used in genomics pipelines.

Unlike normal software, bioinformatics tools often have:
- many dependencies
- version conflicts
- operating system requirements

Installing them manually can become frustrating.

This is why computational biology heavily uses:

# Conda

Conda helps us:
- install tools easily
- manage software versions
- avoid dependency conflicts
- create reproducible environments

Think of Conda as a **software manager for scientific computing**.

---

# What Is an Environment?

A Conda environment is an isolated workspace containing specific software.

For example:

You may have:

```text
Environment 1 → genomics tools
Environment 2 → machine learning
Environment 3 → R packages
```

Each environment stays independent.

This prevents software conflicts.

---

# Why This Matters in Bioinformatics

Bioinformatics pipelines often fail because:

```text
Tool A needs version X
Tool B needs version Y
```

Conda environments solve this problem.

For this workshop, we will create one environment called:

```text
wgs_workshop
```

This environment will contain all tools needed for:
- quality control
- alignment
- BAM processing
- variant calling

---

# Step 1: Install Miniconda

We will use:

# Miniconda

Miniconda is a lightweight version of Conda.

---

## Check if Conda Is Already Installed

Open terminal and type:

```bash
conda --version
```

If Conda is installed, you will see something like:

```text
conda 24.x.x
```

If not, continue below.

---

# Installing Miniconda (Linux)

Go to:

[Miniconda Download Page](https://docs.conda.io/en/latest/miniconda.html?utm_source=chatgpt.com)

Or install directly using terminal.

---

## Download Installer

```bash
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh
```

---

## Run Installer

```bash
bash Miniconda3-latest-Linux-x86_64.sh
```

Press:

```text
Enter
```

to scroll through license agreement.

Then type:

```text
yes
```

when asked:

```text
Do you accept the license terms?
```

---

## Installation Location

Default location is usually fine.

Press:

```text
Enter
```

---

## Initialize Conda

At the end, Conda asks:

```text
Do you wish to initialize Miniconda?
```

Type:

```text
yes
```

---

# Restart Terminal

Close terminal and open it again.

Or run:

```bash
source ~/.bashrc
```

---

# Verify Installation

Check:

```bash
conda --version
```

Expected:

```text
conda xx.x.x
```

---

# Step 2: Update Conda

Always update Conda first.

```bash
conda update -n base -c defaults conda
```

Type:

```text
y
```

when asked.

---

# Step 3: Install Mamba (Recommended)

Conda dependency solving can sometimes be slow.

We will install:

# Mamba

Mamba is a much faster package installer for Conda.

Install:

```bash
conda install -n base -c conda-forge mamba
```

Verify:

```bash
mamba --version
```

---

# Step 4: Create the Workshop Environment

Now create an isolated environment.

```bash
mamba create -n wgs_workshop
```

Type:

```text
y
```

when prompted.

---

# Activate Environment

```bash
conda activate wgs_workshop
```

Your terminal should now show:

```text
(wgs_workshop)
```

This means the environment is active.

---

# Step 5: Add Bioinformatics Channels

Bioinformatics software is usually installed from:

- conda-forge
- bioconda

Configure channels:

```bash
conda config --add channels defaults
conda config --add channels bioconda
conda config --add channels conda-forge
conda config --set channel_priority flexible
```

---

# Step 6: Install Required Tools

Install all workshop software.

```bash
mamba install bwa samtools bcftools fastqc multiqc wget
```

What these tools do:

| Tool | Purpose |
|---|---|
| bwa | Sequence alignment |
| samtools | BAM processing |
| bcftools | Variant calling |
| fastqc | Read quality control |
| multiqc | QC report summarization |
| wget | Download datasets |

---

# Step 7: Verify Installation

Check versions.

---

## BWA

```bash
bwa
```

---

## SAMtools

```bash
samtools --version
```

---

## bcftools

```bash
bcftools --version
```

---

## FastQC

```bash
fastqc --version
```

---

## MultiQC

```bash
multiqc --version
```

If commands run successfully:

🎉 Installation worked.

---

# Step 8: Create Workshop Directory Structure

Good organization is extremely important.

Create folders:

```bash
mkdir -p 03_wgs_variant_calling_pipeline/{data,reference,results,scripts,envs,logs}
```

Move inside project folder:

```bash
cd 03_wgs_variant_calling_pipeline
```

View structure:

```bash
tree
```

Expected:

```text
03_wgs_variant_calling_pipeline/
│
├── data/
├── envs/
├── logs/
├── reference/
├── results/
└── scripts/
```

---

# Step 9: Save Environment (Optional but Recommended)

Export environment:

```bash
conda env export > environment.yml
```

Why?

This allows anyone to recreate the exact software setup:

```bash
conda env create -f environment.yml
```

This improves:
- reproducibility
- collaboration
- debugging

---

# Common Errors and Fixes

## Error 1: Command Not Found

Example:

```text
conda: command not found
```

Fix:

```bash
source ~/.bashrc
```

or restart terminal.

---

## Error 2: Environment Not Activating

Try:

```bash
conda init bash
source ~/.bashrc
```

Then reopen terminal.

---

## Error 3: Solver Taking Forever

Use:

```bash
mamba
```

instead of:

```bash
conda install
```

---

## Error 4: Permission Issues

Avoid using:

```bash
sudo conda
```

Never install Conda with sudo.

---

# Quick Test

Run:

```bash
which bwa
which samtools
which bcftools
```

You should see paths pointing to:

```text
miniconda/envs/wgs_workshop/
```

This confirms tools are installed inside your environment.

---

# What Happens Next?

Now that our computational environment is ready, we will:

# Download a Real Small WGS Dataset

We will use:
- multiple sequencing samples
- real FASTQ files
- a small genome

This same dataset will later be reused in the **Population Genomics module**.

---

You are now ready to run your first real genomics pipeline.
