---
title: Binning
parent: Metagenomics
nav_order: 9
---

# Binning: Recovering Genomes

> **Environment:** `conda activate meta_assembly` (until Step 6)

## The Puzzle

Our assembly contains thousands of contigs from 10 genomes, all mixed together.

**Binning** sorts contigs into groups (**bins**), each ideally one genome.
A good bin is a **metagenome-assembled genome (MAG)**.

---

# How Can We Tell Contigs Apart?

Binning tools use two clues:

### Clue 1: Sequence composition

Every genome has its own "accent": its GC content and how often each short word (for example `ATG`, `GCA`) appears.
Contigs from the same genome have a similar composition.

### Clue 2: Coverage across samples

If a species is abundant in A1–A3 and rare in H1–H3, **all** its contigs show that same pattern:

```text
                 H1   H2   H3   A1   A2   A3
contig_1 (Kpn)    1    2    1   10   12    9
contig_2 (Kpn)    2    1    1   11   10   10    ← same pattern: same genome
contig_3 (Bth)   10    9   11    2    1    2    ← different pattern
```

This is why having **several samples** makes binning much better.

---

# Step 1: Index the Contigs

To measure coverage, we map each sample's reads to the contigs, as in Module 03.

```bash
bowtie2-build --threads 4 results/assembly/contigs.fa results/mapping/contigs
```

---

# Step 2: Map Each Sample

```bash
for s in H1 H2 H3 A1 A2 A3
do
  echo "Mapping ${s}..."
  bowtie2 \
    -x results/mapping/contigs \
    -1 results/clean/${s}_R1.fastq.gz \
    -2 results/clean/${s}_R2.fastq.gz \
    -p 4 2> results/mapping/${s}.bowtie2.log \
  | samtools sort -@ 2 -o results/mapping/${s}.sorted.bam
  samtools index results/mapping/${s}.sorted.bam
done
```

The `|` sends the alignments straight into `samtools sort`, so no large SAM file is written.

Check the mapping rates:

```bash
grep -H "overall alignment rate" results/mapping/*.bowtie2.log
```

> **Question:** What fraction of reads mapped back? Reads that do not map come from parts of genomes that were not assembled.

---

# Step 3: Calculate Coverage per Contig

MetaBAT2 includes a helper that makes a coverage table from the BAM files:

```bash
jgi_summarize_bam_contig_depths \
  --outputDepth results/binning/depth.txt \
  results/mapping/*.sorted.bam

head -3 results/binning/depth.txt | cut -f1-5
```

| Column | Meaning |
|---|---|
| contigName | contig |
| contigLen | length |
| totalAvgDepth | average depth across all samples |
| `<sample>.sorted.bam` | depth in that sample |
| `<sample>.sorted.bam-var` | variation of the depth along the contig |

---

# Step 4: Run MetaBAT2

```bash
metabat2 \
  -i results/assembly/contigs.fa \
  -a results/binning/depth.txt \
  -o results/binning/bins/bin \
  -m 1500 \
  -t 4 \
  --seed 1
```

| Option | Meaning |
|---|---|
| `-i` | contigs |
| `-a` | coverage table |
| `-o .../bin` | output prefix, which gives `bin.1.fa`, `bin.2.fa`, ... |
| `-m 1500` | only bin contigs of at least 1,500 bp |
| `--seed 1` | reproducible results |

```bash
ls results/binning/bins/
```

> **Question:** How many bins did you get? How many genomes are in the community?

---

# Step 5: Bin Statistics

```bash
seqkit stats -a -T results/binning/bins/*.fa | column -t
```

The table is wide. Look at the columns `num_seqs` (contigs), `sum_len` (bin size) and `N50`.
Compare the bin sizes with the genome sizes in Lesson 2.

---

> **Switch environment:** `conda activate meta_taxonomy`

---

# Step 6: Who Is in Each Bin?

We classify the contigs of each bin with Kraken2:

```bash
mkdir -p results/binning/kraken
for f in results/binning/bins/*.fa
do
  b=$(basename $f .fa)
  kraken2 --db db/mock_kraken --threads 4 \
    --output results/binning/kraken/${b}.kraken \
    --report results/binning/kraken/${b}.kreport \
    $f 2> /dev/null
done
```

Then summarise:

```bash
python scripts/summarise_bins.py
```

Example output:

```text
bin     contigs size_Mb N50_bp   unclassified_pct main_species                      purity_pct completeness_pct
bin.1   ...     ...     ...      ...              Bacteroides thetaiotaomicron      ...        ...
...
```

| Column | Meaning |
|---|---|
| main_species | the species that most of the bin's DNA belongs to |
| purity_pct | % of the bin's classified DNA that belongs to that species (100 = no contamination) |
| completeness_pct | DNA assigned to that species ÷ its true genome size |

---

# How Good Are Our MAGs?

Common standards for MAG quality:

| Quality | Completeness | Contamination |
|---|---|---|
| high | > 90% | < 5% |
| medium | ≥ 50% | < 10% |
| low | < 50% | < 10% |

> In real projects nobody knows the true genome, so completeness and contamination are estimated from **marker genes** that almost every bacterium carries exactly once.
> The standard tool is **CheckM2**. We can use the true genome sizes only because our data are simulated.

---

# The Mystery Bin

One bin should be reported as **unknown (not in database)**: most of its contigs are unclassified.

This is a genome that read-based profiling missed completely.
In a real study this could be a **new species**.

How would you find out what it is? Try this:

1. Take the longest contig of that bin:

   ```bash
   seqkit sort -l -r results/binning/bins/bin.N.fa | seqkit head -n 1 > mystery_contig.fa
   ```

   (replace `N` with the bin number)

2. Open [NCBI BLAST](https://blast.ncbi.nlm.nih.gov/Blast.cgi), choose **Nucleotide BLAST**, paste the sequence and run it.

> **Question:** Which organism is it? Is it the species you suspected in Lesson 5?

---

# Practice Questions

1. Which two clues does MetaBAT2 use to group contigs?
2. Why does binning work better with more samples?
3. A bin has 98% completeness and 30% contamination. Is it a good MAG? What might have happened?
4. Why might closely related species, such as *E. coli* and *K. pneumoniae*, be harder to separate into clean bins?

---

# What Happens Next?

We have genomes. Next we ask **what they can do**, by finding and annotating their genes.
