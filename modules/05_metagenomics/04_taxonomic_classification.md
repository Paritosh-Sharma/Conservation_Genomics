---
title: Taxonomic Classification
parent: Metagenomics
nav_order: 5
---

# Taxonomic Classification with Kraken2

> **Environment:** `conda activate meta_taxonomy`

## The Question

We have 6 million short reads. For each read we want to know:

> Which organism did this read come from?

Aligning millions of reads to thousands of genomes would be very slow.
**Kraken2** uses a faster trick: **k-mers**.

---

# How Kraken2 Works

A **k-mer** is a short piece of DNA of length k. Kraken2 uses k = 35.

```text
Read:     ATGCGTACGTTAGC...   (150 bp)
k-mers:   ATGCGTACGTTAGC...   (first 35 bp)
           TGCGTACGTTAGC...   (next 35 bp, shifted by 1)
           ...
```

The database stores which organism (or group of organisms) each k-mer belongs to.

For each read, Kraken2:

1. looks up every k-mer in the database
2. maps each k-mer onto the **tree of life**
3. assigns the read to the most specific branch that its k-mers support

```text
                 Bacteria
                /        \
       Bacteroidota    Pseudomonadota
            |                |
       Bacteroides      Enterobacterales
        /       \         /         \
 B. theta   B. fragilis  E. coli   K. pneumoniae
```

If the k-mers of a read are shared by *E. coli* and *K. pneumoniae*, the read is assigned to their common ancestor (Enterobacterales), not to a species.

This shared-ancestor approach is called **LCA** (lowest common ancestor).

---

# Kraken2 Databases

A Kraken2 database needs:

- the genome sequences
- the NCBI taxonomy (the tree of life)

Ready-made databases exist. The "Standard" database is about 80 GB, and smaller versions are 8 GB or 16 GB.

To keep this workshop small, we build our **own** database from 9 of our 10 genomes.
This takes a few minutes and about 1 GB of disk space.

> In a real study you would use a large standard database.
> Even then, many organisms are missing, which is why one is missing from ours.

---

# Step 1: Download the NCBI Taxonomy

```bash
kraken2-build --download-taxonomy --skip-maps --db db/mock_kraken
```

| Option | Meaning |
|---|---|
| `--download-taxonomy` | download the NCBI tree of life (names and parent–child links) |
| `--skip-maps` | skip the very large accession-to-taxonomy tables: our sequences already contain their taxonomy ID |
| `--db` | database folder |

> If the download fails, add `--use-ftp` and try again.

---

# Step 2: Add Our Genomes

Our sequences already carry their species ID in the header:

```bash
grep ">" db/kraken_library.fna | head -3
```

```text
>Btheta__NC_004663.1|kraken:taxid|818
...
```

`kraken:taxid|818` tells Kraken2 that this sequence belongs to taxonomy ID 818, *Bacteroides thetaiotaomicron*.

```bash
kraken2-build --add-to-library db/kraken_library.fna --db db/mock_kraken --no-masking
```

`--no-masking` skips the masking of low-complexity regions, which needs an extra tool. That is fine for a small database.

---

# Step 3: Build the Database

```bash
kraken2-build --build --db db/mock_kraken --threads 4
```

When it finishes, the database folder contains:

```bash
ls db/mock_kraken/
```

```text
hash.k2d   opts.k2d   taxo.k2d   library/   taxonomy/   ...
```

The three `.k2d` files are the database itself.

---

# Step 4: Classify One Sample

```bash
kraken2 \
  --db db/mock_kraken \
  --threads 4 \
  --paired \
  --gzip-compressed \
  --report results/kraken/H1.kreport \
  --output results/kraken/H1.kraken \
  results/clean/H1_R1.fastq.gz results/clean/H1_R2.fastq.gz
```

| Option | Meaning |
|---|---|
| `--paired` | the two files are read pairs; classify each pair together |
| `--report` | summary report (the most useful output) |
| `--output` | one line per read pair |

Kraken2 prints how many sequences were classified:

```text
500000 sequences (...) processed in ...
  ... sequences classified (...%)
  ... sequences unclassified (...%)
```

> **Question:** What percentage was unclassified? Remember: our database is missing one species.

---

# Step 5: Read the Kraken2 Report

```bash
head -30 results/kraken/H1.kreport
```

| Column | Example | Meaning |
|---|---|---|
| 1 | 23.51 | % of all reads in this branch (including everything below it) |
| 2 | 117552 | reads in this branch |
| 3 | 1520 | reads assigned **exactly** here, not lower |
| 4 | S | rank: U unclassified, D domain, P phylum, C class, O order, F family, G genus, S species |
| 5 | 818 | NCBI taxonomy ID |
| 6 | Bacteroides thetaiotaomicron | name (indented by rank) |

Show only species lines:

```bash
awk -F'\t' '$4 == "S"' results/kraken/H1.kreport | sort -t$'\t' -k1,1gr
```

---

# Step 6: Classify All Samples

```bash
for s in H1 H2 H3 A1 A2 A3
do
  kraken2 \
    --db db/mock_kraken --threads 4 \
    --paired --gzip-compressed \
    --report results/kraken/${s}.kreport \
    --output results/kraken/${s}.kraken \
    results/clean/${s}_R1.fastq.gz results/clean/${s}_R2.fastq.gz \
    2> results/kraken/${s}.log
done

grep -H "unclassified" results/kraken/*.log
```

---

# Step 7: The Per-Read Output

```bash
head -3 results/kraken/H1.kraken
```

| Column | Meaning |
|---|---|
| 1 | C = classified, U = unclassified |
| 2 | read name |
| 3 | taxonomy ID assigned |
| 4 | read length(s) |
| 5 | k-mer hits along the read |

These files are large. You can delete them at the end of the module.
The reports are what we use next.

---

# Interpreting the Results

Compare the healthy and antibiotic samples:

```bash
for s in H1 A1
do
  echo "== ${s} =="
  awk -F'\t' '$4 == "S" || $4 == "U"' results/kraken/${s}.kreport | sort -t$'\t' -k1,1gr | head -6
done
```

You should notice:

- healthy samples are dominated by *Bacteroides* and *Bifidobacterium*
- antibiotic samples are dominated by *Klebsiella*, *Enterococcus* and *E. coli*
- **unclassified** reads are much more common in the healthy samples

> **Question:** Which species do you think is missing from the database, and why does it make the healthy samples have more unclassified reads?

---

# Practice Questions

1. What is a k-mer?
2. Why are some reads assigned to a genus or family rather than a species?
3. What is the difference between columns 2 and 3 of a Kraken2 report?
4. A real sample has 60% unclassified reads. Give two possible reasons.

---

# What Happens Next?

Many reads stop at the genus or family level, so the species percentages in the Kraken2 report are **underestimates**.

Next we fix this with **Bracken**, and explore the results in interactive **Krona** charts.
