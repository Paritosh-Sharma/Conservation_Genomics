---
title: Antibiotic Resistance Genes
parent: Metagenomics
nav_order: 11
---

# Antibiotic Resistance Genes

> **Environment:** `conda activate meta_assembly` (until Step 5)

## Why Look for Resistance Genes?

Antimicrobial resistance (AMR) is one of the biggest threats to global health.

The gut is a **reservoir** of resistance genes:

- antibiotics kill sensitive bacteria, so resistant ones take over
- resistance genes on **plasmids** can move between species
- resistant bacteria from the gut can cause infections that are hard to treat

Screening metagenomes for resistance genes is used in hospitals, in sewage surveillance and in **One Health** studies that link human, animal and environmental health.

---

# The Tool: ABRicate

**ABRicate** compares contigs with databases of known resistance genes.

```bash
abricate --list
```

| Database | Contents |
|---|---|
| `card` | Comprehensive Antibiotic Resistance Database |
| `resfinder` | acquired resistance genes |
| `ncbi` | NCBI AMRFinder reference genes |
| `vfdb` | virulence factors |
| `plasmidfinder` | plasmid replicons |

We use **CARD**.

> ABRicate finds **genes**, not **resistance**. A gene that is present may not be expressed.
> Clinical decisions need laboratory testing.

---

# Step 1: Screen the Whole Assembly

```bash
abricate --db card --threads 4 results/assembly/contigs.fa \
  > results/amr/contigs_card.tsv

column -t -s$'\t' results/amr/contigs_card.tsv | cut -c1-200 | head -20
```

Important columns:

| Column | Meaning |
|---|---|
| SEQUENCE | contig carrying the gene |
| GENE | gene name |
| %COVERAGE | % of the reference gene found |
| %IDENTITY | % identity with the reference gene |
| RESISTANCE | antibiotic class(es) |

Count the hits:

```bash
tail -n +2 results/amr/contigs_card.tsv | wc -l
```

> **Tip:** a hit with high identity (> 90%) and high coverage (> 80%) is reliable.
> Lower values may be a related gene, or a gene split across two contigs.

---

# Step 2: Which Antibiotic Classes?

```bash
tail -n +2 results/amr/contigs_card.tsv | cut -f15 | tr ';' '\n' | sort | uniq -c | sort -k1,1nr
```

This takes the RESISTANCE column (15), puts one class per line, and counts them.

---

# Step 3: Screen Each Bin

Which genome carries which genes?

```bash
abricate --db card --threads 4 results/binning/bins/*.fa > results/amr/bins_card.tsv
abricate --summary results/amr/bins_card.tsv > results/amr/bins_card_summary.tsv
column -t -s$'\t' results/amr/bins_card_summary.tsv | cut -c1-200
```

The summary has one row per bin and one column per gene.

Look up the species of each bin in `results/binning/bin_summary.tsv`.

> **Question:** Which bins carry the most resistance genes? Which species are they?

---

# Step 4: Genes Outside the Bins

Count the genes in the whole assembly and in the bins:

```bash
echo "assembly: $(tail -n +2 results/amr/contigs_card.tsv | wc -l)"
echo "bins:     $(grep -vc '^#' results/amr/bins_card.tsv)"
```

Some genes are found in the assembly but in **no bin**.

Resistance genes often sit on **plasmids**, transposons and other mobile elements:

- their coverage differs from the chromosome (plasmids can have several copies per cell)
- their composition differs (they came from other species)
- they can be shared by several species

So binning often leaves them out. This is an important limitation of MAGs.

---

> **Switch environment:** `conda activate meta_taxonomy`

---

# Step 5: How Common Is Each Gene in Each Sample?

We know the read depth of every contig in every sample (from Lesson 8).
The depth of a contig carrying a resistance gene tells us how abundant that gene is in each sample.

```bash
Rscript scripts/plot_amr.R
```

This creates:

```text
figures/amr_heatmap.png
results/amr/amr_genes_with_bins.tsv
```

In the heatmap:

- rows are resistance genes, labelled with their bin and species (or "not binned")
- columns are samples
- darker colour means higher depth, so more copies of that gene in the sample

---

# Interpreting the Results

You should see:

1. Many resistance genes come from ***Klebsiella pneumoniae***.
   The strain in our community (HS11286) is a known **multi-drug-resistant** hospital strain, with resistance genes including a **carbapenemase** (KPC). Carbapenems are antibiotics of last resort.
2. ***Enterococcus faecalis*** (strain V583) is a **vancomycin-resistant** strain, so look for `van` genes.
3. Almost every resistance gene has **much higher depth in the antibiotic samples**.

The story fits together:

```text
antibiotic treatment
    → sensitive gut bacteria decline
    → resistant opportunists (Klebsiella, Enterococcus) bloom
    → resistance genes become more abundant in the gut
```

This pattern is called **enrichment of the resistome**, and it is seen in real patients after antibiotic treatment.

> Some hits come from **efflux pumps** and other genes that almost every bacterium carries (for example in *E. coli*).
> These are "intrinsic" resistance genes. They are less worrying than acquired genes such as KPC that can spread between species.

---

# Practice Questions

1. Why does finding a resistance gene not prove that a bacterium is resistant?
2. Why are resistance genes on plasmids often missing from bins?
3. Why does the depth of resistance genes increase in the antibiotic samples?
4. Why are carbapenemase genes such as KPC a particular concern?

---

# What Happens Next?

In the final lesson we bring everything together, and check our results against the answer key.
