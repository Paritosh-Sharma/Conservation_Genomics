---
title: The Example Dataset
parent: Metagenomics
nav_order: 3
---

# The Example Dataset: A Mock Gut Community

## What Is a Mock Community?

A **mock community** is a mix of known organisms in known proportions.

Labs sequence mock communities to test their methods:
if the analysis does not recover what we put in, something is wrong.

We build our mock community **on the computer**:

```text
10 real genomes from NCBI
        ↓  choose how abundant each species is in each sample
        ↓  InSilicoSeq simulates Illumina reads
6 samples of realistic paired-end FASTQ files
```

> The genomes and their genes are real.
> The community compositions are invented for teaching.

---

# The 10 Species

| Short name | Species | Genome size | Typical role in the gut |
|---|---|---|---|
| Btheta | *Bacteroides thetaiotaomicron* | 6.3 Mb | fibre degrader, common in healthy guts |
| Bfrag | *Bacteroides fragilis* | 5.2 Mb | common gut member |
| Blong | *Bifidobacterium longum* | 2.3 Mb | beneficial, common in healthy guts |
| Akk | *Akkermansia muciniphila* | 2.7 Mb | mucus degrader, linked to gut health |
| Lplan | *Lactiplantibacillus plantarum* | 3.3 Mb | lactic acid bacterium, used as a probiotic |
| Ecoli | *Escherichia coli* | 4.6 Mb | normal gut member, can become dominant |
| Saur | *Staphylococcus aureus* | 2.8 Mb | opportunist |
| Efaec | *Enterococcus faecalis* | 3.4 Mb | opportunist, often antibiotic-resistant |
| Kpneu | *Klebsiella pneumoniae* | 5.7 Mb | opportunist, often multi-drug resistant |
| Cdiff | *Clostridioides difficile* | 4.3 Mb | causes disease after antibiotic treatment |

The two groups:

| Samples | Group | Expected pattern |
|---|---|---|
| H1, H2, H3 | healthy | diverse; dominated by *Bacteroides*, *Bifidobacterium*, *Akkermansia* |
| A1, A2, A3 | antibiotic | less diverse; opportunists bloom |

Each sample has its own random variation, just like real people.

**A twist:** one of these 10 species is deliberately **left out** of the database we build in Lesson 4.
Try to work out which one from the results alone.

---

# Step 1: Create the Project Folder

```bash
mkdir -p gut_metagenomics
cd gut_metagenomics

mkdir -p data db scripts figures
mkdir -p results/{qc,clean,kraken,bracken,krona,diversity,assembly,mapping,binning,prokka,amr}
```

---

# Step 2: Get the Scripts

If you already cloned the course repository for an earlier module, update it instead of cloning again:

```bash
cd ..
git clone https://github.com/Paritosh-Sharma/Conservation_genomics.git   # first time only
git -C Conservation_genomics pull                                         # if you already have it

cp Conservation_genomics/modules/05_metagenomics/scripts/* gut_metagenomics/scripts/
cp Conservation_genomics/modules/05_metagenomics/14_complete_metagenomics_pipeline.sh gut_metagenomics/scripts/
cd gut_metagenomics
ls scripts
```

---

# Step 3: Create the Two Conda Environments

```bash
conda env create -f scripts/environment_taxonomy.yml
conda env create -f scripts/environment_assembly.yml
```

This can take 10 to 20 minutes. Check:

```bash
conda env list
```

You should see `meta_taxonomy` and `meta_assembly`.

> **Which environment?** Each lesson starts with a box telling you which environment to activate.

---

> **Environment for the rest of this lesson:** `conda activate meta_taxonomy`

---

# Step 4: Download the Genomes from NCBI

The accession numbers are in `scripts/genomes.tsv`:

```bash
column -t scripts/genomes.tsv
```

Extract the accession column (column 2) without the header line:

```bash
cut -f2 scripts/genomes.tsv | tail -n +2 > data/accessions.txt
cat data/accessions.txt
```

Download all 10 genomes with the NCBI **datasets** tool:

```bash
datasets download genome accession \
  --inputfile data/accessions.txt \
  --include genome \
  --filename data/genomes.zip
```

Unzip:

```bash
python -m zipfile -e data/genomes.zip data/
ls data/ncbi_dataset/data/
```

You should see one folder per accession, each containing a `*_genomic.fna` file.

> `python -m zipfile -e` works everywhere. If you have `unzip` installed, `unzip data/genomes.zip -d data/` does the same.

---

# Step 5: Build the Mock Community

```bash
python scripts/make_mock_community.py \
  --genomes-tsv scripts/genomes.tsv \
  --ncbi-dir data/ncbi_dataset/data \
  --seed 42
```

The script prints each genome and then writes:

| File | Contents |
|---|---|
| `data/genomes/<name>.fna` | each genome, with readable sequence names such as `Ecoli__NC_000913.3` |
| `data/genomes/all_genomes.fna` | all 10 genomes together |
| `db/kraken_library.fna` | genomes for our Kraken2 database (only 9!) |
| `data/abundance/<sample>.txt` | how many reads each sequence should get in each sample |
| `data/metadata.tsv` | sample → group |
| `data/genome_info.tsv` | genome sizes and taxonomy IDs |
| `data/truth_abundance.tsv` | **the answer key**: do not open it yet |

Look at one abundance file:

```bash
head data/abundance/H1.txt
```

Each line is a sequence name and the share of reads it should receive.
Bigger genomes receive more reads per cell (see Key Idea 2 in Lesson 1).

---

# Step 6: Simulate the Reads

**InSilicoSeq** (`iss`) produces reads that look like real Illumina reads, including realistic sequencing errors and quality scores.

```bash
mkdir -p data/reads
i=0
for s in H1 H2 H3 A1 A2 A3
do
  i=$((i + 1))
  echo "Simulating ${s}..."
  iss generate \
    --genomes data/genomes/all_genomes.fna \
    --abundance_file data/abundance/${s}.txt \
    --model novaseq \
    --n_reads 1000000 \
    --seed ${i} \
    --cpus 4 \
    --compress \
    --output data/reads/${s}
done
```

| Option | Meaning |
|---|---|
| `--genomes` | the genomes to take reads from |
| `--abundance_file` | how many reads to take from each sequence |
| `--model novaseq` | error profile of an Illumina NovaSeq (150-bp reads) |
| `--n_reads 1000000` | 1 million reads per sample (500,000 pairs) |
| `--seed` | a different random seed for each sample |
| `--compress` | write `.fastq.gz` files |

This is one of the slowest steps: about 2 to 5 minutes per sample on a laptop.

> **Low on time or memory?** Use `--n_reads 400000`. Taxonomy will still work well, but assembly and binning will recover fewer genomes.

---

# Step 7: Check the Reads

```bash
ls -lh data/reads/
```

For each sample you should see:

```text
H1_R1.fastq.gz     forward reads
H1_R2.fastq.gz     reverse reads
H1_abundance.txt   the abundances InSilicoSeq used
```

Look at the first read:

```bash
zcat data/reads/H1_R1.fastq.gz | head -4
```

The read name tells you which genome it came from, for example `Btheta__NC_004663.1_...`.
Real reads never come with such labels. This is a privilege of simulated data, and we will **not** use it in the analysis.

---

# Recap

```text
gut_metagenomics/
├── data/
│   ├── genomes/            10 reference genomes
│   ├── reads/              6 samples × 2 FASTQ files
│   ├── metadata.tsv
│   ├── genome_info.tsv
│   └── truth_abundance.tsv (answer key)
├── db/kraken_library.fna   9 genomes for the database
├── scripts/
├── results/
└── figures/
```

---

# What Happens Next?

Before analysing reads, we check their quality:

# Read Quality Control
