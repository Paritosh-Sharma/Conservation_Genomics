---
title: "Case Study: Diet from Dung"
parent: Metagenomics
nav_order: 13
---

# Case Study: Diet from Dung by Shotgun Metagenomics

> **Environments:** `meta_taxonomy` and `meta_assembly` (from Lesson 2). Each step says which one to use.

## The Question

A wildlife biologist asks:

> What do blackbuck eat, and does their diet change between the wet and the dry season?
> Do they feed on crops near farmland?

Watching animals feed is slow and misses a lot. Killing animals to study their stomach contents is unacceptable.

**Dung** is the answer. It is easy to collect without touching the animal, and it contains DNA from everything the animal ate in the previous day or two, along with its gut microbes and some of its own cells.

In this case study we sequence the **whole dung lysate** (shotgun metagenomics) and get two results from the same reads:

- the **diet**, from plant DNA
- the **gut microbiome**, from microbial DNA

---

# What Is in a Dung Lysate?

```text
dung DNA
 ├── host (blackbuck)   nuclear + mitochondrial DNA from cells shed by the gut wall
 ├── gut microbes       bacteria and archaea: usually most of the DNA
 └── food plants        nuclear + chloroplast DNA, partly digested
```

If we sequence this as it is, many reads can be host DNA, wasting sequencing effort.

## Host DNA Depletion in the Lab

Our protocol **depletes host DNA** before sequencing, using a methylation-based kit (for example NEBNext Microbiome DNA Enrichment):

- vertebrate nuclear DNA is heavily **CpG-methylated**, so it binds the kit's methyl-binding protein and is removed
- bacterial DNA is not CpG-methylated, so it stays in the sample
- **chloroplast and mitochondrial DNA** are largely unmethylated, so they stay as well

So the sequenced sample contains:

| Source | Expected share of reads | Why |
|---|---|---|
| microbes | most | not methylated; most of the DNA in dung |
| plant **chloroplast** DNA | a few % | many copies per plant cell; not removed by depletion |
| host **mitochondrial** DNA | a little | not methylated, so it survives host depletion |
| host and plant nuclear DNA | very little | mostly removed by depletion |

This is why the diet signal in our data comes from **chloroplast genomes**, and the leftover host signal from the **mitochondrial genome**.

---

# The Pipeline

```text
FIELD + LAB
  fresh dung → DNA extraction (+ extraction blank) → host DNA depletion → shotgun sequencing
        ↓
BIOINFORMATICS
  1. Read QC                                     fastp
  2. Confirm the host species and remove host    Bowtie2 → mitogenomes of candidate species
  3. Classify all remaining reads                Kraken2 (plastids + microbes database)
  4. Re-estimate species abundance               Bracken
  5. Split plants from microbes                  R
  6. Remove contamination using the blank        R
  7. Diet: FOO and RRA; compare seasons          R (vegan)
        ↓
  Diet and microbiome from the same reads
```

---

# The Example Dataset

The reads are **simulated** from real sequences downloaded from NCBI:

| Group | Sequences | Role |
|---|---|---|
| 14 food plants + 2 non-food plants | complete **chloroplast genomes** | diet |
| 4 ruminant gut microbes | complete **genomes** | microbiome |
| blackbuck, chinkara, nilgai, goat | complete **mitochondrial genomes** | host check |
| potato | chloroplast genome | a lab **contaminant** |

The samples:

| Samples | Season | Site |
|---|---|---|
| W01–W06 | wet (monsoon) | remote grassland |
| D01–D03 | dry | next to farmland |
| D04–D06 | dry | remote grassland |
| BLANK | — | extraction blank: no dung |

> The sequences are real. The diets and proportions are invented for teaching.
> They are not results for real blackbuck.

The food plants are common in Indian grasslands: grasses such as doob (*Cynodon dactylon*), marvel grass (*Dichanthium*) and kusha (*Desmostachya*); trees and shrubs such as babul (*Vachellia nilotica*), mesquite and jharber (*Ziziphus nummularia*); and the crops wheat, chickpea and mustard.

**A twist:** one plant that blackbuck eat is **missing from the database**. Watch for strange results.

---

# Step 1: Set Up the Project

```bash
mkdir -p dung_diet
cd dung_diet
mkdir -p data/references db scripts figures
mkdir -p results/{qc,clean,host,nohost,kraken,bracken,diet}

cp ../Conservation_genomics/modules/05_metagenomics/scripts/* scripts/
```

(Update the course repository first with `git -C ../Conservation_genomics pull` if you cloned it earlier.)

---

> **Environment:** `conda activate meta_taxonomy`

---

# Step 2: Download the Reference Sequences

The list of sequences is in `scripts/dung_references.tsv`:

```bash
column -t -s$'\t' scripts/dung_references.tsv | cut -c1-120
```

**Microbial genomes** come from NCBI's genome database, so we use `datasets`:

```bash
awk -F'\t' '$7 == "genome" {print $2}' scripts/dung_references.tsv > data/microbe_accessions.txt

datasets download genome accession \
  --inputfile data/microbe_accessions.txt \
  --include genome \
  --filename data/microbes.zip

python -m zipfile -e data/microbes.zip data/
```

**Chloroplast and mitochondrial genomes** are single GenBank records, so we download them with NCBI's E-utilities:

```bash
awk -F'\t' '$7 == "nuccore" {print $1, $2}' scripts/dung_references.tsv |
while read short acc
do
  echo "Downloading ${short} (${acc})"
  curl -s "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=${acc}&rettype=fasta&retmode=text" \
    > data/references/${short}.fna
  sleep 1
done

grep -c ">" data/references/*.fna
```

Every file should contain exactly 1 sequence.
`sleep 1` waits one second between downloads, which keeps NCBI's servers happy.

---

# Step 3: Build the Dataset and Simulate Reads

```bash
python scripts/make_dung_diet_dataset.py --seed 7
```

This writes:

| File | Contents |
|---|---|
| `data/references/all_references.fna` | every sequence |
| `data/references/host_mitogenomes.fna` | the 4 ungulate mitogenomes |
| `db/dung_kraken_library.fna` | sequences for our Kraken2 database |
| `data/abundance/` | the composition of every sample |
| `data/metadata.tsv` | sample, season, site, type |
| `data/reference_info.tsv` | species, common names, groups |
| `data/truth_composition.tsv` | **the answer key**: do not open it yet |

Simulate the reads. Each sample has 200,000 read pairs, and the blank only 2,000:

```bash
mkdir -p data/reads
i=0
tail -n +2 data/metadata.tsv | while IFS=$'\t' read s season site type n_reads
do
  i=$((i + 1))
  echo "Simulating ${s}..."
  iss generate \
    --genomes data/abundance/${s}_genomes.fna \
    --abundance_file data/abundance/${s}.txt \
    --model novaseq --n_reads ${n_reads} --seed ${i} \
    --cpus 4 --compress --output data/reads/${s}
done
```

This takes about 1 minute per sample.
The whole case study needs about 3 GB of disk space, including about 200 MB for the per-sample FASTA files in `data/abundance/`.

---

# Step 4: Read QC

```bash
SAMPLES=$(tail -n +2 data/metadata.tsv | cut -f1)

for s in ${SAMPLES}
do
  fastp \
    -i data/reads/${s}_R1.fastq.gz -I data/reads/${s}_R2.fastq.gz \
    -o results/clean/${s}_R1.fastq.gz -O results/clean/${s}_R2.fastq.gz \
    --detect_adapter_for_pe --cut_right --cut_right_mean_quality 20 \
    --length_required 50 --thread 4 \
    --html results/qc/${s}.fastp.html --json results/qc/${s}.fastp.json \
    2> results/qc/${s}.fastp.log
done
```

The options are explained in [Lesson 3](03_read_qc.md).

---

> **Switch environment:** `conda activate meta_assembly`

---

# Step 5: Who Left the Dung? And Remove the Host

Blackbuck dung can look like the dung of chinkara, nilgai or goats that share the same grasslands.
The leftover host DNA tells us which species it was.

We map the reads to the mitogenomes of all 4 candidate species.
In the same step, `--un-conc-gz` saves the read pairs that do **not** map: these are our host-free reads.

```bash
SAMPLES=$(tail -n +2 data/metadata.tsv | cut -f1)

bowtie2-build data/references/host_mitogenomes.fna results/host/mito > /dev/null

for s in ${SAMPLES}
do
  bowtie2 -x results/host/mito \
    -1 results/clean/${s}_R1.fastq.gz -2 results/clean/${s}_R2.fastq.gz \
    -p 4 \
    --un-conc-gz results/nohost/${s}_R%.fastq.gz \
    2> results/host/${s}.bowtie2.log \
  | samtools sort -@ 2 -o results/host/${s}.bam
  samtools index results/host/${s}.bam
  samtools idxstats results/host/${s}.bam > results/host/${s}.idxstats
done
```

| Option | Meaning |
|---|---|
| `--un-conc-gz results/nohost/${s}_R%.fastq.gz` | write pairs that did not map; `%` becomes 1 and 2 |
| `samtools idxstats` | count the reads mapped to each reference sequence |

How many reads mapped to each species?

```bash
for s in ${SAMPLES}
do
  echo -n "${s}:  "
  awk '$3 > 0 {printf "%s=%d  ", $1, $3}' results/host/${s}.idxstats
  echo
done
```

`idxstats` columns are: sequence name, length, mapped reads, unmapped reads.

> **Question:** Which species do the host reads come from? Is it the same in every sample?
> What would it mean if one sample matched chinkara instead?

> **In a real project:** map to the host's **full genome** as well as its mitogenome, because some nuclear host DNA always survives depletion.

---

> **Switch environment:** `conda activate meta_taxonomy`

---

# Step 6: Build a Diet + Microbiome Kraken2 Database

Our database contains the chloroplast genomes, the microbes, the mitogenomes and the potato contaminant.

If you completed the main module, reuse its taxonomy download to save time:

```bash
mkdir -p db/dung_kraken
cp -r ../gut_metagenomics/db/mock_kraken/taxonomy db/dung_kraken/ \
  || kraken2-build --download-taxonomy --skip-maps --db db/dung_kraken
```

`||` means: if the copy fails (for example the folder does not exist), download the taxonomy instead.

```bash
kraken2-build --add-to-library db/dung_kraken_library.fna --db db/dung_kraken --no-masking
kraken2-build --build --db db/dung_kraken --threads 4
bracken-build -d db/dung_kraken -t 4 -k 35 -l 150
```

> **For real data**, Kraken2 can download all plastid genomes in NCBI RefSeq:
> `kraken2-build --download-library plastid --db <db>` (and `--download-library bacteria`, `archaea`, `mitochondrion`).
> Many local plants are still missing from public databases. Diet studies therefore often add plastomes sequenced from **voucher plants collected in the study area** (genome skimming).

---

# Step 7: Classify the Host-Free Reads

```bash
SAMPLES=$(tail -n +2 data/metadata.tsv | cut -f1)

for s in ${SAMPLES}
do
  kraken2 --db db/dung_kraken --threads 4 --paired --gzip-compressed \
    --report results/kraken/${s}.kreport --output results/kraken/${s}.kraken \
    results/nohost/${s}_R1.fastq.gz results/nohost/${s}_R2.fastq.gz \
    2> results/kraken/${s}.log

  bracken -d db/dung_kraken -i results/kraken/${s}.kreport \
    -o results/bracken/${s}.bracken -w results/bracken/${s}.breport \
    -r 150 -l S -t 10
done
```

Look at the plant part of one report. Viridiplantae is the green plants:

```bash
grep -A40 "Viridiplantae" results/kraken/W01.kreport | awk -F'\t' '$4 == "S" || $4 == "G" || $4 == "K"' | head -30
```

---

# Step 8: Diet Analysis

```bash
Rscript scripts/diet_profile.R
```

The script:

1. measures how much of each lysate is plants, bacteria, archaea and mammals
2. extracts the **plant** species from the Bracken tables
3. **subtracts** the reads found in the extraction blank from every sample, and drops plants below 1% of a sample's plant reads
4. calculates **FOO** and **RRA** per season, at species and genus level
5. compares seasons with Bray–Curtis distances, PCoA and PERMANOVA
6. compares the estimates with the truth

Outputs:

```text
results/diet/lysate_composition.tsv     figures/dung_lysate_composition.png
results/diet/diet_species_percent.tsv   figures/dung_diet_barplot.png
results/diet/foo_rra_species.tsv        figures/dung_diet_pcoa.png
results/diet/foo_rra_genus.tsv          figures/dung_diet_vs_truth.png
```

| Measure | Formula | Answers |
|---|---|---|
| **FOO**: frequency of occurrence | % of samples in which a plant makes up at least 1% of plant reads | How many animals ate it? |
| **RRA**: relative read abundance | mean share of plant reads | Roughly how much of the diet is it? |

---

# Interpreting the Results

### 1. Lysate composition

Open `figures/dung_lysate_composition.png`.

> **Question:** What percentage of reads are plant? Why is it so small?

Only a few percent of reads come from plants. Most are microbes.
That is why diet studies by shotgun sequencing need deep sequencing, and why host depletion matters: every host read removed is a read gained for diet and microbes.

### 2. The blank

The blank contains **potato** chloroplast DNA, plus traces of a grass and a gut bacterium.

- potato stands for a typical **lab contaminant**: DNA from food and plants handled in or near the lab easily gets into samples and reagents
- the grass and the bacterium are **cross-contamination** from real samples

Subtracting the blank removes potato from every sample. Without a blank, you might report that blackbuck eat potatoes!

### 3. Seasonal diet

Open `figures/dung_diet_barplot.png` and the FOO/RRA tables.

- **Wet season:** the diet is dominated by fresh grasses (doob, marvel grass, lovegrass)
- **Dry season:** more trees and shrubs (babul, mesquite, jharber), whose leaves and pods remain when the grasses dry out
- **Dry season, next to farmland:** **wheat, chickpea and mustard** appear: evidence of **crop feeding**, a source of conflict with farmers

`figures/dung_diet_pcoa.png` and the PERMANOVA test whether wet- and dry-season diets differ.
With 6 samples per season, a p-value of 0.01 or lower is possible here, unlike the 3 vs 3 design in Lesson 6.

### 4. The mystery crop

You will probably see **pearl millet** (*Cenchrus americanus*) in almost every sample, including remote wet-season samples far from any farm.

> **Question:** Is it believable that blackbuck in a remote grassland eat pearl millet? What else could explain this?

Check the truth comparison (`figures/dung_diet_vs_truth.png`) and the answer key:

```bash
grep -w "W01" data/truth_composition.tsv | column -t
```

The blackbuck actually ate **buffel grass** (*Cenchrus ciliaris*), a wild grass.
Buffel grass is **not in our database**, so its reads were assigned to its closest relative in the database: pearl millet, from the same genus.

This is one of the most common errors in diet studies:

> If the real food is missing from the database, its reads go to the **closest relative** in the database.
> Always ask whether a result is ecologically plausible, and report at **genus** level when the reference database is incomplete.

Look at the genus table (`foo_rra_genus.tsv`): at genus level, *Cenchrus* is correct.

### 5. The plant that was not eaten

*Calotropis procera* (aak) is in the database but never appears in the diet.
It is toxic, and our simulated blackbuck avoid it.
A plant in the database that never shows up is a useful check that the classifier is not simply assigning reads at random.

### 6. The microbiome, for free

The same reads also describe the gut microbiome: cellulose-degrading bacteria (*Fibrobacter*, *Ruminococcus*), *Xylanibacter* and the methane-producing archaeon *Methanobrevibacter*.
Open `results/bracken/W01.bracken` to see them.
You could now apply Lessons 5–6 to ask whether the microbiome also changes with season.

---

# Caveats to Report

| Caveat | Why it matters |
|---|---|
| **reads ≠ biomass** | leaves are rich in chloroplasts, while seeds, pods and roots have few. Pods of babul and mesquite are **underestimated** |
| digestion | soft plants are digested faster and leave less DNA |
| reference gaps | missing plants are assigned to relatives (the pearl millet problem) |
| identical plastomes | very closely related species may not be separable |
| host depletion bias | depletion also removes some plant nuclear DNA, so we rely on chloroplasts |
| contamination | without blanks, contaminants look like food |
| sequencing depth | plants eaten in small amounts may have too few reads to detect |

---

# Shotgun vs. Metabarcoding for Diet

There is a second way to study diet from dung: **DNA metabarcoding**, which amplifies a single barcode gene such as trnL by PCR.
It is described in [Lesson 13](13_case_study_diet_metabarcoding.md).

| | Shotgun (this lesson) | Metabarcoding (Lesson 13) |
|---|---|---|
| plant reads | a few % | almost all |
| PCR bias | none | yes |
| resolution | often species (whole plastomes) | often genus or family |
| microbiome too | yes | no |
| cost per sample | higher | lower |

---

# Practice Questions

1. Why do chloroplast and mitochondrial DNA survive methylation-based host depletion?
2. How did we confirm that the dung came from blackbuck and not chinkara?
3. Why did pearl millet appear in remote grassland samples? How would you fix this in a real study?
4. Why would mesquite pods be underestimated by read counts?
5. Potato was found in the blank. What would have happened without a blank?
6. Name two results you can get from the same shotgun data that metabarcoding of trnL could not give you.
