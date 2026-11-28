---
title: The Example Dataset
parent: Population Genomics
nav_order: 3
---

# The Example Dataset: Simulated Blackbuck

## Why Not Use the E. coli VCF?

In Module 03 we called variants in 4 E. coli isolates.

That dataset cannot support most population genomics analyses:

| Analysis | Needs | E. coli VCF |
|---|---|---|
| PCA | many individuals | only 4 |
| FST | two or more populations | one population |
| ADMIXTURE | several source populations | one population |
| Heterozygosity, inbreeding | diploid genomes | bacteria are haploid |

So we use a dataset built for teaching.

---

# Meet the Blackbuck

The blackbuck (*Antilope cervicapra*) is an antelope of Indian grasslands.

Many of its populations live in protected areas separated by farmland and towns.
This is a common situation in conservation, and a good setting for population genomics questions:

- Are the populations still connected?
- Is any population losing diversity?
- Is any population becoming inbred?

---

# Our Four Populations

```text
                 ┌──────────────┐        ┌──────────────┐
                 │ WST          │  a few │ NTH          │
                 │ Western      │◄──────►│ Northern     │
                 │ grasslands   │migrants│ plains       │
                 │ large        │        │ medium       │
                 └──────┬───────┘        └──────┬───────┘
                        │ 60%                   │ 40%
                        └──────────┬────────────┘
                                   ▼
                          ┌──────────────┐
                          │ COR Corridor │
                          │ founded      │
                          │ recently     │
                          └──────────────┘

                 ┌──────────────┐
                 │ CST Coastal  │   isolated for a long time,
                 │ sanctuary    │   recently crashed to a few
                 │ small        │   dozen animals
                 └──────────────┘
```
<img width="1408" height="768" alt="image" src="https://github.com/user-attachments/assets/52f923ce-7249-4086-8545-3a64bc2dcaeb" />


| Code | Population | Animals sampled |
|---|---|---|
| WST | Western grasslands | 15 |
| NTH | Northern plains | 15 |
| CST | Coastal sanctuary | 15 |
| COR | Corridor | 5 |
| | **Total** | **50** |

> **Important:** these data are **simulated**.
> The populations, sizes and history are invented for teaching.
> They are not results for real blackbuck.

---

# How Is the Dataset Made?

We use a program called **msprime**.

msprime simulates how DNA is passed down through generations in populations with a history that we choose:

- population sizes
- when populations split
- migration between them
- bottlenecks

It then adds mutations, which become our SNPs.

Our script then makes the data look like a real `bcftools call` output, including real-world problems:

| Planted problem | Why it happens in real data |
|---|---|
| ~4% false SNPs with low QUAL | sequencing and alignment errors |
| one sample with very low depth | a failed library |
| scattered missing genotypes | low coverage at some sites |

You will find and fix these problems in Lessons 4 and 5.

Because the true history is known, you can **check every result** against an answer key at the end.

---

# Step 1: Create the Project Folder

```bash
mkdir -p blackbuck_popgen
cd blackbuck_popgen

mkdir -p data scripts figures
mkdir -p results/{stats,filtered,plink,pca,admixture,diversity,fst,roh,tree}
```

Check:

```bash
ls results
```

Expected:

```text
admixture  diversity  filtered  fst  pca  plink  roh  stats  tree
```

---

# Step 2: Get the Scripts

The scripts live in this course repository.

```bash
cd ..
git clone https://github.com/Paritosh-Sharma/Conservation_genomics.git
cp Conservation_genomics/modules/04_population_genomics/scripts/* blackbuck_popgen/scripts/
cd blackbuck_popgen
ls scripts
```

Expected:

```text
colours.R        plot_admixture.R  plot_pca.R  plot_roh.R   simulate_blackbuck_popgen.py
environment.yml  plot_diversity.R  plot_qc.R   plot_tree.R
```

---

# Step 3: Create the Conda Environment

All tools for this module are listed in `scripts/environment.yml`.

```bash
conda env create -f scripts/environment.yml
conda activate popgen_workshop
```

This may take a few minutes.

Check that the tools work:

```bash
bcftools --version | head -1
vcftools --version
plink --version
admixture 2>&1 | head -3
python -c "import msprime; print('msprime', msprime.__version__)"
Rscript -e 'library(ggplot2); library(ape); cat("R packages OK\n")'
```

> **Apple Silicon Mac users (M1/M2/M3):** if conda cannot find `admixture`, create the environment for Intel Macs instead.
> macOS runs it automatically through Rosetta:
>
> ```bash
> CONDA_SUBDIR=osx-64 conda env create -f scripts/environment.yml
> ```
>
> **Windows users:** use the same terminal and conda setup that you used for Module 03.

---

# Step 4: Simulate the Dataset

```bash
python scripts/simulate_blackbuck_popgen.py --outdir data --seed 42
```

You will see progress for each chromosome:

```text
Simulating chr1 (12 Mb)...
  ... real SNPs + ... artefact SNPs
Simulating chr2 (10 Mb)...
...
Wrote data/blackbuck_raw.vcf: 50 samples, ... variants
```

The exact numbers depend on the seed.
Everyone who uses `--seed 42` gets **exactly the same dataset**.

---

# What Is the Seed?

Simulations use random numbers.

The **seed** fixes the starting point of the random number generator, so:

```text
same seed  →  same dataset
new seed   →  new dataset with the same history
```

This is called **reproducibility**.

Later, try `--seed 7`. The numbers change, but the biological pattern should stay the same.

---

# Step 5: Compress and Index the VCF

Real VCFs are almost always stored compressed with **bgzip** and indexed with **tabix**.

```bash
bgzip data/blackbuck_raw.vcf
tabix -p vcf data/blackbuck_raw.vcf.gz
ls -lh data
```

Expected files:

```text
blackbuck_raw.vcf.gz       compressed VCF
blackbuck_raw.vcf.gz.tbi   index (allows fast jumps to any region)
popmap.txt                 which sample belongs to which population
simulation_truth.txt       the answer key
```

> `bgzip` is not the same as `gzip`.
> bgzip compresses in blocks, so tools can jump to any position without reading the whole file.

---

# Step 6: Look at the Population Map

```bash
head data/popmap.txt
```

```text
sample	population
WST01	WST
WST02	WST
...
```

Count samples per population:

```bash
cut -f2 data/popmap.txt | tail -n +2 | sort | uniq -c
```

Expected:

```text
      5 COR
     15 CST
     15 NTH
     15 WST
```

Almost every population genomics project has a file like this.
It links **sample IDs** in the VCF to **biological groups**.

---

# Step 7: Do Not Open the Answer Key Yet

`data/simulation_truth.txt` describes the true history behind the data.

Real projects do not have an answer key.

Try to work out the history yourself from the analyses, then check in [Lesson 12](12_interpreting_results.md).

---

# Recap

You now have:

```text
blackbuck_popgen/
├── data/
│   ├── blackbuck_raw.vcf.gz
│   ├── blackbuck_raw.vcf.gz.tbi
│   ├── popmap.txt
│   └── simulation_truth.txt
├── scripts/
├── results/
└── figures/
```

and a working `popgen_workshop` environment.

---

# What Happens Next?

Next we open the VCF and learn how genotypes of **50 diploid animals** are stored in it.
