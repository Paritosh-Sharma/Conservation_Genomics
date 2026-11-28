---
title: Bracken and Krona
parent: Metagenomics
nav_order: 6
---

# Abundance with Bracken and Krona

> **Environment:** `conda activate meta_taxonomy`

## The Problem With Kraken2 Percentages

Kraken2 assigns some reads to a genus or family, because their k-mers are shared between related species.

```text
Enterobacterales   12,000 reads   ← could be E. coli or K. pneumoniae
  E. coli          40,000 reads
  K. pneumoniae    20,000 reads
```

So the species counts are too low, and species with close relatives in the database lose the most reads.

**Bracken** (Bayesian Re-estimation of Abundance after Classification with KrakEN) redistributes these reads to species, using the database to learn how often each species' reads stop at a higher level.

---

# Step 1: Prepare Bracken for Our Database

Bracken needs to know how reads of our length behave in our database.
This is done once per database and read length:

```bash
bracken-build -d db/mock_kraken -t 4 -k 35 -l 150
```

| Option | Meaning |
|---|---|
| `-d` | the Kraken2 database |
| `-k 35` | k-mer length used by Kraken2 |
| `-l 150` | read length |

This simulates reads from every genome in the database and takes a few minutes.

---

# Step 2: Run Bracken on Every Sample

```bash
for s in H1 H2 H3 A1 A2 A3
do
  bracken \
    -d db/mock_kraken \
    -i results/kraken/${s}.kreport \
    -o results/bracken/${s}.bracken \
    -w results/bracken/${s}.breport \
    -r 150 -l S -t 10
done
```

| Option | Meaning |
|---|---|
| `-i` | Kraken2 report |
| `-o` | Bracken table |
| `-w` | a new report in Kraken2 format, with the corrected counts |
| `-r 150` | read length (must match `bracken-build`) |
| `-l S` | estimate abundance at **species** level |
| `-t 10` | ignore species with fewer than 10 reads (removes noise) |

Look at one table:

```bash
column -t results/bracken/H1.bracken
```

| Column | Meaning |
|---|---|
| name | species |
| kraken_assigned_reads | reads Kraken2 gave to this species |
| added_reads | reads Bracken moved here from higher levels |
| new_est_reads | final estimate |
| fraction_total_reads | share of all species-level reads |

---

# Step 3: Plot the Community Composition

```bash
Rscript scripts/plot_taxonomy.R
```

This prints a table of percentages and creates:

```text
figures/taxonomy_barplot.png
results/bracken/species_percent_table.tsv
```

Each bar is one sample, and each colour is one species.

> **Question:** Describe in one sentence how antibiotic treatment changed the community.

---

# Step 4: Interactive Krona Charts

**Krona** shows the whole taxonomy as a zoomable pie chart in your web browser.

Convert each Bracken report into Krona's input format:

```bash
for s in H1 H2 H3 A1 A2 A3
do
  kreport2krona.py -r results/bracken/${s}.breport -o results/krona/${s}.krona.txt
done
```

Make one chart file with all 6 samples:

```bash
ktImportText \
  results/krona/H1.krona.txt,H1 results/krona/H2.krona.txt,H2 results/krona/H3.krona.txt,H3 \
  results/krona/A1.krona.txt,A1 results/krona/A2.krona.txt,A2 results/krona/A3.krona.txt,A3 \
  -o results/krona/all_samples.krona.html
```

`file,name` gives each sample a name inside the chart.

Open `results/krona/all_samples.krona.html` in your web browser.

- Click a slice to zoom in. Click the centre to zoom out.
- Use the sample list at the top left to switch between samples.

---

# Step 5: How Accurate Were We?

This step is only possible because the data are simulated.

```bash
Rscript scripts/compare_to_truth.R
```

This creates `figures/bracken_vs_truth.png` with two panels:

| Panel | Compares Bracken with |
|---|---|
| left | the true share of **reads** from each species |
| right | the true share of **cells** of each species |

Points on the dashed line mean perfect agreement.

---

# Interpreting the Comparison

**Left panel (reads):** points should lie close to the line, slightly **above** it.
The species that is missing from the database contributes no reads to the estimate, so every other species gets a slightly larger share.

**Right panel (cells):** points are more scattered.
Species with **large genomes** (*B. thetaiotaomicron*, *K. pneumoniae*) are **overestimated**.
Species with **small genomes** (*B. longum*, *S. aureus*) are **underestimated**.

This is Key Idea 2 from Lesson 1: **reads are not cells**.
Some tools correct for genome size. Always check what your abundances mean.

And one species has an estimate of **zero**, even though it is in the samples.
You have now found the missing species. In Lesson 8 we will recover its genome anyway.

---

# Practice Questions

1. Why does Bracken increase the number of reads assigned to species?
2. What does `-t 10` protect against?
3. Why are species with large genomes overestimated when we compare with cell numbers?
4. Which species is missing from the database? Which evidence from Lessons 4 and 5 supports your answer?

---

# What Happens Next?

We can see the communities differ. Next we **measure** that difference with diversity statistics.
