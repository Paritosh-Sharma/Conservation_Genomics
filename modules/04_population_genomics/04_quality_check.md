---
title: Quality Check Before Filtering
parent: Population Genomics
nav_order: 5
---

# Quality Check Before Filtering

## Look Before You Filter

A common beginner mistake is to copy filtering thresholds from a paper without looking at the data.

Good practice is:

```text
Measure  →  Plot  →  Decide thresholds  →  Filter
```

In this lesson we measure five things:

| Check | Question | Tool |
|---|---|---|
| QUAL | Are some variants probably errors? | bcftools |
| Missing data per sample | Did any sample fail? | vcftools |
| Depth per sample | Was any sample sequenced too lightly? | vcftools |
| Missing data per site | Are some sites unreliable? | vcftools |
| Allele frequency | How many variants are very rare? | vcftools |

---

# Step 1: Overall Summary with bcftools stats

```bash
bcftools stats data/blackbuck_raw.vcf.gz > results/stats/raw.stats
grep "^SN" results/stats/raw.stats
```

Example output:

```text
SN  0  number of samples:              50
SN  0  number of records:              ...
SN  0  number of SNPs:                 ...
SN  0  number of indels:               0
SN  0  number of multiallelic sites:   0
```

`SN` means **summary numbers**.

Our dataset only has biallelic SNPs, so the indel and multiallelic counts are zero.
In real data they usually are not, and we deal with them during filtering.

---

# Step 2: Extract Variant Quality

```bash
bcftools query -f '%QUAL\n' data/blackbuck_raw.vcf.gz > results/stats/raw_qual.txt
```

How many variants have QUAL below 30?

```bash
awk '$1 < 30' results/stats/raw_qual.txt | wc -l
```

---

# Step 3: Missing Data per Sample

```bash
vcftools \
  --gzvcf data/blackbuck_raw.vcf.gz \
  --missing-indv \
  --out results/stats/raw
```

This creates `results/stats/raw.imiss`.

```bash
sort -k5,5gr results/stats/raw.imiss | head -5
```

| Column | Meaning |
|---|---|
| INDV | sample name |
| N_DATA | number of genotypes |
| N_MISS | number of missing genotypes |
| F_MISS | fraction missing |

`sort -k5,5gr` sorts by column 5 (F_MISS), largest first.

> **Question:** Does one sample stand out?

---

# Step 4: Mean Depth per Sample

```bash
vcftools \
  --gzvcf data/blackbuck_raw.vcf.gz \
  --depth \
  --out results/stats/raw

sort -k3,3g results/stats/raw.idepth | head -5
```

`raw.idepth` has the columns `INDV`, `N_SITES` and `MEAN_DEPTH`.
Here we sort by depth, smallest first.

> **Question:** Is the sample with the most missing data also the one with the lowest depth?

That link is not a coincidence.
With very few reads, the variant caller often cannot decide on a genotype, so it reports `./.`.

---

# Step 5: Missing Data per Site

```bash
vcftools \
  --gzvcf data/blackbuck_raw.vcf.gz \
  --missing-site \
  --out results/stats/raw
```

This creates `results/stats/raw.lmiss`. Column 6 (`F_MISS`) is the fraction of samples with no genotype at that site.

How many sites are missing in more than 10% of samples?

```bash
awk 'NR > 1 && $6 > 0.1' results/stats/raw.lmiss | wc -l
```

---

# Step 6: Allele Frequencies

```bash
vcftools \
  --gzvcf data/blackbuck_raw.vcf.gz \
  --freq2 \
  --out results/stats/raw
```

This creates `results/stats/raw.frq` with the frequency of each allele at each site.

The **minor allele frequency (MAF)** is the frequency of the less common allele.

| MAF | Meaning |
|---|---|
| 0.5 | both alleles equally common |
| 0.1 | minor allele in 10% of chromosomes |
| 0.01 | very rare: 1 copy among 100 chromosomes (50 diploid animals) |

---

# Step 7: Plot Everything

```bash
Rscript scripts/plot_qc.R raw
```

This creates five plots in `figures/`:

| File | Shows |
|---|---|
| `raw_qual.png` | histogram of QUAL |
| `raw_missing_per_sample.png` | missing data for each animal |
| `raw_depth_per_sample.png` | mean depth for each animal |
| `raw_missing_per_site.png` | histogram of missingness per site |
| `raw_maf.png` | histogram of minor allele frequency |

Open them with your file browser or any image viewer.

---

# How to Read the Plots

### QUAL histogram

You should see **two groups**:

```text
low QUAL (below 30)      a small group       likely errors
high QUAL (40 to 225)    the large majority  likely real
```

The red dashed line at QUAL = 30 separates them.
This is the evidence we use to choose our QUAL threshold.

---

### Missing data per sample

Most animals have very little missing data.

One animal has far more than the rest, well above the red line at 20%.
Write down its name.

---

### Depth per sample

Most animals have a mean depth of about 12× to 20×.

The same animal has a depth of only about 3×.

This is a **failed sample**. In real life you would re-sequence it or drop it.

---

### Missing data per site

Most sites have almost no missing data.

A tail of sites has a lot. Many of these are the low-QUAL artefacts.

---

### MAF histogram

There are many rare variants (MAF close to 0).

This is normal: most new mutations are rare.
But very rare variants carry little information about **population structure**, and errors often look rare too.

---

# Decisions From This Lesson

| Observation | Decision |
|---|---|
| a separate group of variants with QUAL < 30 | keep QUAL > 30 |
| one sample with very high missingness and low depth | remove that sample |
| a tail of sites with high missingness | keep sites called in ≥ 90% of samples |
| many very rare variants | for structure analyses, keep MAF ≥ 0.05 |

Each threshold now has a reason that comes from the data.

---

# Practice Questions

1. Why should you remove bad samples **before** filtering sites by missingness?
2. If a sample has a mean depth of 3×, why would many of its genotypes be missing?
3. Why might sequencing errors appear as rare variants?
4. Would you use the same thresholds for a 5× and a 30× sequencing project?

---

# What Happens Next?

Now we apply these decisions:

# Variant Filtering
