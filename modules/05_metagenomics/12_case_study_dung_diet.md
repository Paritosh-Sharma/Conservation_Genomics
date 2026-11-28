---
title: "Case Study: Diet from Dung"
parent: Metagenomics
nav_order: 13
---

# Case Study: What Does a Wild Animal Eat? Diet from Dung

## The Question

A wildlife biologist wants to know:

> What do blackbuck eat, and does their diet change between the wet and dry seasons?

Watching animals feed is slow, and it misses plants eaten at night or in dense cover.
Studying stomach contents means killing animals, which is unacceptable for a protected species.

**Dung** is the answer. It is easy to collect, needs no contact with the animal, and contains small amounts of DNA from **everything the animal ate** in the previous day or two.

This lesson is a **case study**: it shows the complete pipeline you would use for a real project, with the commands for each step.
There is no example dataset to download.

---

# Shotgun or Metabarcoding?

Dung contains DNA from three sources:

```text
dung DNA
 ├── gut microbes        most of the DNA
 ├── the animal itself   host cells shed from the gut wall
 └── its food            usually a tiny fraction, and partly digested
```

| Approach | What it sequences | Good for |
|---|---|---|
| **Shotgun metagenomics** (this module) | all DNA, at random | gut microbiome, microbial genes, resistance genes |
| **DNA metabarcoding** (this case study) | one short **barcode** gene, amplified by PCR from the food group of interest | **diet**: which plants or prey were eaten |

With shotgun sequencing, almost all reads would come from microbes and very few from food.
Metabarcoding uses PCR to **enrich** the food DNA, so it is the standard method for diet studies.

> The same dung sample can be used for both: shotgun sequencing for the gut microbiome, and metabarcoding for the diet.

Metabarcoding is an **amplicon** method, like the 16S approach described in [Lesson 1](01_metagenomics_overview.md), but it targets plants or prey instead of bacteria.

---

# The Complete Pipeline

```text
FIELD
  1. Collect fresh dung, preserve it, record metadata, include field blanks
        ↓
LAB
  2. Extract DNA (with extraction blanks)
  3. Confirm which species left the dung (optional but recommended)
  4. PCR with a diet barcode marker (with PCR blanks, replicates, mock samples)
  5. Library preparation and Illumina sequencing
        ↓
BIOINFORMATICS
  6. Demultiplex and remove primers                     cutadapt
  7. Quality filtering, denoising, merging, chimeras    DADA2 → ASV table
  8. Assign taxonomy against a reference library        VSEARCH / BLAST
  9. Clean the data: remove contaminants and non-food   R
        ↓
ANALYSIS
 10. Diet composition: FOO and RRA                      R
 11. Diet diversity and comparisons between groups      R (vegan)
 12. Biological interpretation
```

The steps are described below.

---

# Step 1: Field Collection

| Decision | Good practice |
|---|---|
| Which dung? | **fresh** samples (ideally less than 1 day old); DNA degrades quickly in sun and rain |
| What part? | the **outer surface**, which is richest in diet and host DNA |
| Preservation | 96% ethanol, silica gel beads, or a commercial buffer; keep cool and dark; freeze as soon as possible |
| Contamination | new gloves and a sterile tool for each sample; never touch the dung with bare hands |
| Metadata | GPS position, date, freshness, habitat, season |
| Controls | a **field blank**: an open tube of preservative carried through the field and lab |
| Sample size | 20 to 30 or more samples per group (season, site); diet varies a lot between individuals |

---

# Step 2: DNA Extraction

Use a kit designed for stool or soil, because these remove PCR inhibitors such as plant compounds and bile salts.

Always include an **extraction blank**: a tube with no dung that goes through every step.

---

# Step 3: Who Left the Dung?

Blackbuck dung can look like chinkara or goat dung.
A short PCR of a mitochondrial gene (for example cytochrome *b* or 12S) confirms the **depositor species**.

This host DNA can also identify **individuals** (microsatellites or SNPs), linking this case study to [Population Genomics](../04_population_genomics/).

---

# Step 4: Choose the Barcode Marker

The marker depends on the diet:

| Diet | Common marker | Notes |
|---|---|---|
| plants (herbivores) | chloroplast **trnL** (P6 loop, primers *g* and *h*) | very short (10–143 bp), so it works on degraded DNA; often identifies only to genus or family |
| plants (more resolution) | **ITS2**, **rbcL** | longer; better species resolution, but more sensitive to degradation |
| vertebrate prey (carnivores) | mitochondrial **12S** (for example 12S-V5, or MiFish for fish) | needs a **blocking primer** so that the predator's own DNA is not amplified |
| insects and other invertebrates | mitochondrial **COI** | large reference databases |

For blackbuck, which are grazers, we choose **trnL (P6 loop)**:

```text
trnL-g   GGGCAATCCTGAGCCAA
trnL-h   CCATTGAGTCTCTGCACCTATC
```

> **Carnivore example:** for a leopard, you would use 12S-V5 with a **leopard-blocking primer**.
> Otherwise most reads would come from the leopard itself, not from its prey.

---

# Step 5: PCR and Sequencing Design

| Element | Why |
|---|---|
| **tagged primers** (a short unique sequence on each primer) | lets you pool many samples in one sequencing run |
| **PCR replicates** (2 or 3 per sample) | rare food items appear by chance; keep only taxa seen in more than one replicate |
| **PCR blank** | detects contamination in reagents |
| **positive control or mock mix** | a known mix of plant DNA to check the whole pipeline |
| Illumina MiSeq, paired-end | the short trnL amplicon is fully covered by both reads |

Your sequencing provider usually returns one pair of FASTQ files per sample (already demultiplexed).
If they return one big file, `cutadapt` can split it using the tags.

---

# Bioinformatics Setup

The tools are in a small conda environment in this module's `scripts/` folder:

```bash
conda env create -f scripts/environment_diet.yml
conda activate meta_diet
```

Suggested folder layout:

```text
dung_diet/
├── data/raw/          sample_R1.fastq.gz, sample_R2.fastq.gz
├── data/metadata.tsv  sample, season, site, type (sample / blank / mock)
├── reference/         trnL reference library (FASTA)
└── results/
```

---

# Step 6: Remove Primers with cutadapt

trnL amplicons are **shorter than the reads**, so each read runs through the amplicon into the other primer.
We remove both primers with a **linked adapter** (`...` joins the two primers):

```bash
mkdir -p results/trimmed
FWD=GGGCAATCCTGAGCCAA
REV=CCATTGAGTCTCTGCACCTATC
FWD_RC=TTGGCTCAGGATTGCCC          # reverse complement of FWD
REV_RC=GATAGGTGCAGAGACTCAATGG     # reverse complement of REV

for r1 in data/raw/*_R1.fastq.gz
do
  s=$(basename $r1 _R1.fastq.gz)
  cutadapt \
    -a "^${FWD}...${REV_RC}" \
    -A "^${REV}...${FWD_RC}" \
    --discard-untrimmed \
    --minimum-length 8 \
    -o results/trimmed/${s}_R1.fastq.gz \
    -p results/trimmed/${s}_R2.fastq.gz \
    $r1 data/raw/${s}_R2.fastq.gz > results/trimmed/${s}.cutadapt.log
done
```

| Option | Meaning |
|---|---|
| `-a "^FWD...REV_RC"` | read 1 must start with the forward primer; also trim the reverse primer if it appears at the end |
| `-A "^REV...FWD_RC"` | the same for read 2 |
| `--discard-untrimmed` | drop reads without the primer: they are not our amplicon |
| `--minimum-length 8` | trnL P6 can be very short |

---

# Step 7: ASVs with DADA2

**DADA2** corrects sequencing errors and returns **amplicon sequence variants (ASVs)**: exact sequences, each representing a real biological sequence.

Save this as `scripts/dada2_trnL.R` and run it with `Rscript scripts/dada2_trnL.R`:

```r
library(dada2)

r1 <- sort(list.files("results/trimmed", "_R1.fastq.gz", full.names = TRUE))
r2 <- sort(list.files("results/trimmed", "_R2.fastq.gz", full.names = TRUE))
samples <- sub("_R1.fastq.gz", "", basename(r1))

dir.create("results/filtered", showWarnings = FALSE)
f1 <- file.path("results/filtered", basename(r1))
f2 <- file.path("results/filtered", basename(r2))

# 1. Quality filtering. No truncLen: trnL amplicons differ in length.
out <- filterAndTrim(r1, f1, r2, f2, maxEE = c(2, 2), truncQ = 2,
                     minLen = 8, maxN = 0, rm.phix = TRUE, multithread = TRUE)

# 2. Learn the error model, then denoise each sample
err1 <- learnErrors(f1, multithread = TRUE)
err2 <- learnErrors(f2, multithread = TRUE)
d1 <- dada(f1, err = err1, multithread = TRUE)
d2 <- dada(f2, err = err2, multithread = TRUE)

# 3. Merge read pairs into full amplicons
merged <- mergePairs(d1, f1, d2, f2, minOverlap = 8)

# 4. ASV table, then remove chimeras (PCR artefacts)
seqtab <- makeSequenceTable(merged)
seqtab <- removeBimeraDenovo(seqtab, method = "consensus", multithread = TRUE)
rownames(seqtab) <- samples

# 5. Save the ASV table and the ASV sequences
asv_ids <- paste0("ASV", seq_len(ncol(seqtab)))
writeLines(paste0(">", asv_ids, "\n", colnames(seqtab)), "results/asvs.fasta")
colnames(seqtab) <- asv_ids
write.table(t(seqtab), "results/asv_table.tsv", sep = "\t", quote = FALSE)

# 6. Track how many reads survived each step
track <- cbind(out, merged = rowSums(seqtab))
print(track)
```

> Always check the `track` table. If most reads are lost at one step, adjust that step.

---

# Step 8: Assign Taxonomy

An ASV is just a sequence. To know which plant it is, we compare it with a **reference library** of trnL sequences.

| Reference option | Notes |
|---|---|
| a **local reference library**: sequence plants collected in the study area | the most reliable; also catches local species missing from public databases |
| sequences extracted from **GenBank/EMBL** for the marker | large, but has errors and gaps; tools such as CRABS or ecoPCR (OBITools) help build it |
| both combined | the best practice |

Global alignment with **VSEARCH**:

```bash
vsearch \
  --usearch_global results/asvs.fasta \
  --db reference/trnL_reference.fasta \
  --id 0.95 \
  --maxaccepts 10 \
  --blast6out results/asv_taxonomy_hits.tsv \
  --threads 4
```

| Option | Meaning |
|---|---|
| `--usearch_global` | align each ASV along its full length to the reference |
| `--id 0.95` | report matches of at least 95% identity |
| `--maxaccepts 10` | keep up to 10 hits, so we can see whether several species match equally well |

**Assign each ASV carefully:**

- if all the best hits are one species → species
- if the best hits are several species of the same genus → genus only
- if identity is below about 98% → likely a relative that is missing from the reference

> trnL P6 is short, so many grasses can only be identified to **genus or family**. Report what the data support.

Instead of a local file, you can also BLAST ASVs against GenBank: online at NCBI, or with `blastn -remote` for a few hundred sequences.

---

# Step 9: Clean the Data

This step decides whether your results can be trusted.

| Problem | Action |
|---|---|
| ASVs found in **blanks** | remove them, or subtract the blank's read count from every sample (the `decontam` R package does this statistically) |
| taxa seen in only **one PCR replicate** | remove: likely contamination or chance |
| samples with very few reads (for example < 1,000) | remove: unreliable |
| very rare ASVs in a sample (for example < 1% of its reads) | set to zero: may be cross-contamination between samples |
| **non-food** sequences | remove: human DNA, the host itself, crops from the lab, algae |
| unidentified ASVs | keep them, as "unidentified", and report how many reads they had |

---

# Step 10: Describe the Diet

Two standard measures:

| Measure | Formula | Answers |
|---|---|---|
| **FOO**: frequency of occurrence | % of samples in which a food taxon is present | How many animals ate it? |
| **RRA**: relative read abundance | mean, across samples, of each taxon's share of the reads | How much of the diet is it, roughly? |

```r
# Food taxa x samples: ASV read counts after cleaning (Step 9), summed per taxon
asv <- read.delim("results/asv_table_clean_by_taxon.tsv", row.names = 1)
prop <- sweep(asv, 2, colSums(asv), "/")         # share of reads per sample

FOO <- 100 * rowMeans(prop > 0.01)               # present if > 1% of the sample's reads
RRA <- 100 * rowMeans(prop)

diet <- data.frame(taxon = rownames(asv), FOO = round(FOO, 1), RRA = round(RRA, 1))
diet[order(-diet$RRA), ]
```

**FOO and RRA can disagree.** A plant eaten by every animal in small amounts has a high FOO but a low RRA.
Report both.

> **Reads are not biomass.** Plants differ in how many chloroplasts they have, how fast they are digested, and how well the primers amplify them.
> RRA is a rough guide to proportions, not an exact measurement.
> This is Key Idea 2 of this module again: reads are not cells, and reads are not grams of food.

---

# Step 11: Compare Groups

The same tools as [Lesson 6](06_diversity.md) work for diet:

| Question | Method |
|---|---|
| How varied is each animal's diet? | richness or Shannon index of food taxa per sample |
| Does the diet differ between wet and dry seasons? | Bray–Curtis (on proportions) or Jaccard (on presence/absence), PCoA, PERMANOVA |
| Which plants drive the difference? | compare FOO and RRA per season; indicator species analysis |
| How broad is the diet of the species? | Levins' niche breadth |

```r
library(vegan)
meta <- read.delim("data/metadata.tsv", row.names = 1)
meta <- meta[colnames(prop), , drop = FALSE]
d <- vegdist(t(prop), method = "bray")
adonis2(d ~ season, data = meta, permutations = 999)
```

---

# Step 12: Interpretation

An example conclusion:

> In the wet season, blackbuck diet was dominated by grasses (Poaceae), which were present in almost every sample.
> In the dry season, the diet broadened to include more legumes (Fabaceae) and shrubs, and crop plants appeared in samples collected near farmland.
> This suggests that dry-season food shortage pushes blackbuck towards crops, a likely source of conflict with farmers.

Diet results guide:

- **habitat management:** protect key food plants
- **human–wildlife conflict:** detect crop raiding
- **competition:** compare diets of wild herbivores and livestock
- **carnivore ecology:** what prey a predator depends on

---

# Caveats to Report

| Caveat | Why it matters |
|---|---|
| digestion | soft foods are digested faster and are under-detected |
| marker choice | every primer pair misses some taxa |
| reference gaps | unknown sequences cannot be named |
| secondary consumption | a carnivore's dung contains its prey's food too |
| contamination | without blanks you cannot prove a result is real |
| reads ≠ biomass | proportions are approximate |

---

# Summary: Shotgun vs. Diet Metabarcoding

| Step | Shotgun (Lessons 3–11) | Diet metabarcoding (this case study) |
|---|---|---|
| target | all DNA | one barcode gene from the food group |
| lab | DNA → library | DNA → PCR with tagged primers → library |
| controls | extraction blank | field, extraction and PCR blanks; PCR replicates; mock mix |
| read cleaning | fastp | cutadapt (primers) |
| core unit | reads, contigs, MAGs | ASVs (DADA2) |
| identification | Kraken2 database | marker reference library (VSEARCH / BLAST) |
| abundance | Bracken | FOO and RRA |
| diversity | vegan | vegan |

---

# Practice Questions

1. Why is metabarcoding better than shotgun sequencing for studying diet from dung?
2. Why do we need a blocking primer when studying a carnivore's diet?
3. A plant has FOO = 90% and RRA = 5%. What does this mean?
4. Why should every diet study include blanks and PCR replicates?
5. Your best trnL match for an ASV is 96% identical to a known grass. How would you report it?
6. Design a study: what markers would you use to study the diet of an omnivore such as a sloth bear?
