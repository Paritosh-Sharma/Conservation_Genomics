---
title: Variant Filtering
parent: Population Genomics
nav_order: 6
---

# Variant Filtering

## Why Do We Filter Variants?

A raw VCF contains real variants **and** errors.

If we analyze errors as if they were real:

❌ PCA shows patterns that are not biological  
❌ trees join the wrong animals  
❌ diversity and inbreeding estimates are wrong

In the previous lesson we looked at the data and chose thresholds.
Now we apply them, one step at a time, and count what each step removes.

```text
Raw VCF
   ↓  Step 1: keep biallelic SNPs only
   ↓  Step 2: remove low-quality variants (QUAL ≤ 30)
   ↓  Step 3: remove failed samples
   ↓  Step 4: remove sites with too much missing data
   ↓  Step 5: remove very rare variants (MAF < 0.05)
Filtered VCF
```

---

# Step 1: Keep Biallelic SNPs

Most population genomics tools expect SNPs with exactly two alleles.

```bash
bcftools view \
  -v snps -m2 -M2 \
  data/blackbuck_raw.vcf.gz \
  -Oz -o results/filtered/step1_snps.vcf.gz
```

| Option | Meaning |
|---|---|
| `-v snps` | keep SNPs only (no indels) |
| `-m2 -M2` | at least 2 and at most 2 alleles |
| `-Oz` | write compressed VCF |
| `-o` | output file |

Our simulated data only contain biallelic SNPs, so nothing is removed here.
In real data this step often removes thousands of indels and multiallelic sites.

---

# Step 2: Filter by Variant Quality

```bash
bcftools view \
  -i 'QUAL>30' \
  results/filtered/step1_snps.vcf.gz \
  -Oz -o results/filtered/step2_qual30.vcf.gz
```

`-i` means **include** only variants where the expression is true.

Compare counts:

```bash
bcftools view -H results/filtered/step1_snps.vcf.gz | wc -l
bcftools view -H results/filtered/step2_qual30.vcf.gz | wc -l
```

The difference should be roughly the size of the low-QUAL group in your QUAL histogram.

---

# Step 3: Remove Failed Samples

From the quality check, find samples with more than 20% missing genotypes:

```bash
awk 'NR > 1 && $5 > 0.2 {print $1}' results/stats/raw.imiss \
  > results/filtered/samples_to_remove.txt

cat results/filtered/samples_to_remove.txt
```

| Part | Meaning |
|---|---|
| `NR > 1` | skip the header line |
| `$5 > 0.2` | F_MISS (column 5) above 20% |
| `{print $1}` | print the sample name |

You should see the low-depth sample you noticed in Lesson 4.

Remove it:

```bash
bcftools view \
  -S ^results/filtered/samples_to_remove.txt \
  results/filtered/step2_qual30.vcf.gz \
  -Oz -o results/filtered/step3_good_samples.vcf.gz

bcftools query -l results/filtered/step3_good_samples.vcf.gz | wc -l
```

`-S ^file` means **all samples except** those listed in the file.

Expected:

```text
49
```

> **Why remove samples before sites?**
> A failed sample is missing at thousands of sites.
> If we filtered sites first, it would drag many good sites below the missingness threshold.

---

# Step 4: Filter Sites by Missing Data

```bash
vcftools \
  --gzvcf results/filtered/step3_good_samples.vcf.gz \
  --max-missing 0.9 \
  --recode --recode-INFO-all \
  --stdout | bgzip -c > results/filtered/step4_missing.vcf.gz
```

| Option | Meaning |
|---|---|
| `--max-missing 0.9` | keep sites genotyped in at least 90% of samples |
| `--recode` | write a new VCF with the sites that pass |
| `--recode-INFO-all` | keep all INFO fields |
| `--stdout \| bgzip -c` | write to the screen and compress it into a file |

The name `--max-missing` is confusing: `0.9` means **at most 10% missing**.

> **Keep this file.** We will use `step4_missing.vcf.gz` for **diversity** in Lesson 9, because diversity estimates need the rare variants that Step 5 removes.

---

# Step 5: Filter by Minor Allele Frequency

```bash
vcftools \
  --gzvcf results/filtered/step4_missing.vcf.gz \
  --maf 0.05 \
  --recode --recode-INFO-all \
  --stdout | bgzip -c > results/filtered/blackbuck_filtered.vcf.gz

tabix -p vcf results/filtered/blackbuck_filtered.vcf.gz
```

This removes variants where the minor allele is below 5%.

With 49 animals (98 chromosomes), MAF 0.05 means the minor allele must appear at least 5 times.

---

# Why Filter Rare Variants?

Rare variants are real biology, but for **population structure** they are a problem:

- a variant seen in one animal says nothing about how populations relate
- sequencing errors also look like rare variants
- thousands of rare variants add noise to PCA and ADMIXTURE

So:

| Analysis | Use MAF filter? | File |
|---|---|---|
| PCA, ADMIXTURE, FST, trees, ROH | yes | `blackbuck_filtered.vcf.gz` |
| nucleotide diversity, heterozygosity | no | `step4_missing.vcf.gz` |

---

# Step 6: Count What Each Step Removed

```bash
for f in data/blackbuck_raw.vcf.gz \
         results/filtered/step1_snps.vcf.gz \
         results/filtered/step2_qual30.vcf.gz \
         results/filtered/step3_good_samples.vcf.gz \
         results/filtered/step4_missing.vcf.gz \
         results/filtered/blackbuck_filtered.vcf.gz
do
  n=$(bcftools view -H "$f" | wc -l)
  echo -e "$(basename "$f")\t$n"
done | column -t
```

Write the numbers in a table in your notes. Every methods section of a paper reports these numbers.

---

# Step 7: Check the Filtered Data

Run the same quality checks on the filtered VCF:

```bash
F=results/filtered/blackbuck_filtered.vcf.gz
bcftools query -f '%QUAL\n' $F > results/stats/filtered_qual.txt
vcftools --gzvcf $F --missing-indv --out results/stats/filtered
vcftools --gzvcf $F --depth        --out results/stats/filtered
vcftools --gzvcf $F --missing-site --out results/stats/filtered
vcftools --gzvcf $F --freq2        --out results/stats/filtered

Rscript scripts/plot_qc.R filtered
```

Compare `figures/raw_*.png` with `figures/filtered_*.png`:

- the low-QUAL group is gone
- every remaining sample has low missingness
- no site has more than 10% missing data
- there are no variants with MAF below 0.05

---

# Make a Sample List per Population

Many tools need a file of sample names for each population.
We make them from the **filtered** VCF, so the removed sample is not included:

```bash
bcftools query -l results/filtered/blackbuck_filtered.vcf.gz \
  > results/filtered/samples_kept.txt

for pop in WST NTH CST COR
do
  grep "^${pop}" results/filtered/samples_kept.txt > results/filtered/pop_${pop}.txt
  echo "$pop: $(wc -l < results/filtered/pop_${pop}.txt) samples"
done
```

Expected:

```text
WST: 15 samples
NTH: 14 samples
CST: 15 samples
COR: 5 samples
```

---

# Practice Questions

1. What does `--max-missing 0.9` keep?
2. Why do we keep `step4_missing.vcf.gz` instead of deleting it?
3. With 20 diploid animals, how many copies of an allele correspond to MAF = 0.05?
4. A reviewer asks why you removed a sample. What evidence from Lesson 4 would you show?

---

# What Happens Next?

Many population genomics tools do not read VCF files directly.

Next we convert our data into **PLINK** format and remove SNPs that carry redundant information.
