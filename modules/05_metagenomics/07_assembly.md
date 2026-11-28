---
title: Metagenome Assembly
parent: Metagenomics
nav_order: 8
---

# Metagenome Assembly

> **Environment:** `conda activate meta_assembly`

## Why Assemble?

Reads are only 150 bp long. From a single read we cannot see:

- complete genes (a typical gene is about 1,000 bp)
- which genes sit next to each other
- organisms that are not in any database

**Assembly** joins overlapping reads into longer sequences called **contigs**.

```text
reads:     ATGCGTAC
              CGTACGGT
                 ACGGTTAG
                     TTAGCCAT
contig:    ATGCGTACGGTTAGCCAT
```

---

# Why Metagenome Assembly Is Hard

| Single-genome assembly | Metagenome assembly |
|---|---|
| one genome | many genomes mixed together |
| even coverage | coverage differs 100-fold between species |
| repeats within one genome | similar sequences shared between related species |

Assemblers for metagenomes are designed to cope with uneven coverage.
We use **MEGAHIT**: fast, and economical with memory, which makes it good for laptops.

---

# Co-assembly

We can assemble each sample separately, or **pool all samples** into one assembly.

| | Separate assemblies | Co-assembly |
|---|---|---|
| Coverage per genome | lower | higher (reads from all samples) |
| Rare species | often fragmented | assembled better |
| Mixing of strains | less | more |
| Needed for binning across samples | needs extra steps | easy: one set of contigs |

Our samples are small, so we **co-assemble**.
Species that are rare in the healthy samples (*C. difficile*, *K. pneumoniae*) are common in the antibiotic samples, and the other way round.

---

# Step 1: Prepare the Input Lists

MEGAHIT accepts comma-separated lists of files:

```bash
R1=$(ls results/clean/*_R1.fastq.gz | paste -sd, -)
R2=$(ls results/clean/*_R2.fastq.gz | paste -sd, -)
echo $R1
```

`paste -sd, -` joins lines into one line separated by commas.
Because both lists are sorted the same way, the R1 and R2 files stay in matching order.

---

# Step 2: Run MEGAHIT

```bash
megahit \
  -1 $R1 \
  -2 $R2 \
  --min-contig-len 1000 \
  -t 4 \
  -o results/assembly/megahit
```

| Option | Meaning |
|---|---|
| `-1`, `-2` | forward and reverse reads (all samples) |
| `--min-contig-len 1000` | keep contigs of at least 1,000 bp |
| `-t 4` | 4 threads |
| `-o` | output folder (must **not** already exist) |

This takes about **15 to 40 minutes** on a laptop. A good time for a tea break.

> If you run it again, first remove the old folder: `rm -r results/assembly/megahit`

---

# Step 3: Look at the Contigs

```bash
ls results/assembly/megahit/
grep -c ">" results/assembly/megahit/final.contigs.fa
grep ">" results/assembly/megahit/final.contigs.fa | head -3
```

```text
>k141_12 flag=1 multi=8.0000 len=2310
```

| Part | Meaning |
|---|---|
| `k141_12` | contig name (built with k = 141) |
| `multi=8.0000` | approximate k-mer coverage |
| `len=2310` | contig length in bp |

Make a short copy with a simpler name for the next lessons:

```bash
cp results/assembly/megahit/final.contigs.fa results/assembly/contigs.fa
```

---

# Step 4: Assembly Statistics

```bash
seqkit stats -a -T results/assembly/contigs.fa | column -t
```

Or with QUAST, which writes a full report:

```bash
quast.py results/assembly/contigs.fa -o results/assembly/quast -t 4
cat results/assembly/quast/report.txt
```

Key numbers:

| Statistic | Meaning |
|---|---|
| # contigs | number of contigs |
| Total length | total assembled bases |
| Largest contig | longest contig |
| **N50** | half of the assembly is in contigs at least this long |

Our 10 genomes add up to about 40 Mb.

> **Question:** What is the total length of your assembly? Is it more or less than 40 Mb? Why?

---

# Step 5: Compare With the True Genomes (Simulation Only)

Because we know the genomes, **metaQUAST** can measure how much of each genome was assembled:

```bash
REFS=$(ls data/genomes/*.fna | grep -v all_genomes | paste -sd, -)

metaquast.py results/assembly/contigs.fa \
  -r $REFS \
  -o results/assembly/metaquast \
  -t 4

cat results/assembly/metaquast/summary/TXT/Genome_fraction.txt
```

**Genome fraction** is the percentage of each reference genome covered by contigs.

> **Question:** Which genomes were assembled best? Which worst? Does this match how abundant they were across all 6 samples?

You should see:

- abundant genomes are assembled well, often 90% or more
- low-coverage genomes are fragmented and incomplete
- the species missing from the Kraken2 database is assembled too: assembly does not need a database

---

# Practice Questions

1. Why are metagenome assemblies more fragmented than single-genome assemblies?
2. What is N50?
3. Why does co-assembly help rare species?
4. Why is our assembly shorter than 40 Mb?

---

# What Happens Next?

We now have thousands of contigs from 10 genomes, all mixed together.

Next we sort them back into genomes: **binning**.
