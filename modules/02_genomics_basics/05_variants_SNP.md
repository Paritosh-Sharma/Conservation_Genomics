---
title: Variants and SNPs
parent: Genomics Basics
nav_order: 6
---

# Variant and SNP Basics

## Why Genetic Variation Matters

No two individuals are genetically identical.

Even within the same species, genomes contain differences:
- single base changes
- insertions
- deletions
- large structural rearrangements

These differences are called:
# Genetic Variants

Genetic variation is the foundation of:
- evolution
- adaptation
- biodiversity
- disease susceptibility
- population genetics

Without variation, evolution cannot occur.

---

# What Is a Variant?

A variant is:
> any difference in DNA sequence compared to a reference genome

Example:

```text
Reference: A
Individual: G
```

This position differs between genomes.

---

# Types of Genetic Variants

Variants can range from:
- a single base
to
- millions of bases

Major types include:
- SNPs
- insertions
- deletions
- structural variants

---

# SNPs (Single Nucleotide Polymorphisms)

A SNP is:
> a single base difference in DNA sequence

Example:

```text
Reference: A
Variant:   G
```

This is the most common type of genetic variation.

---

# Why Are SNPs Important?

SNPs are widely used in:
- population genetics
- conservation genomics
- medical genomics
- ancestry analysis
- GWAS studies

Because SNPs are abundant throughout genomes, they act as:
> genetic markers

---

# Pronunciation

SNP is pronounced:
> “snip”

---

# Example of a SNP

```text
Individual 1: ATGCA
Individual 2: ATGGA
```

Difference:

```text
C → G
```

That single-base difference is a SNP.

---

# Polymorphism

A polymorphism means:
> a genetic variant commonly found within a population

SNPs become especially useful when they are:
- common
- heritable
- variable across individuals

---

# Alleles

Different versions of a genetic variant are called:
# Alleles

Example:

```text
Position:
A or G
```

Possible alleles:
- A allele
- G allele

---

# Genotype

The combination of alleles in an individual is called:
# Genotype

Examples:

| Genotype | Meaning |
|---|---|
| AA | Homozygous reference |
| AG | Heterozygous |
| GG | Homozygous alternate |

---

# Homozygous vs Heterozygous

## Homozygous
Both alleles are the same.

Examples:
```text
AA
GG
```

---

## Heterozygous
Alleles are different.

Example:
```text
AG
```

---

# Reference and Alternate Alleles

In variant analysis:

| Term | Meaning |
|---|---|
| Reference allele | Base in reference genome |
| Alternate allele | Variant base |

Example:

```text
Reference: A
Alternate: G
```

---

# Insertions

Insertion:
> extra bases added into DNA

Example:

```text
Reference: ATGC
Variant:   ATGCC
```

Extra:
```text
C
```

---

# Deletions

Deletion:
> bases removed from DNA

Example:

```text
Reference: ATGCC
Variant:   ATGC
```

One base is missing.

---

# Indels

Insertions and deletions together are often called:
# Indels

---

# Structural Variants

Large-scale genomic changes.

Examples:
- inversions
- duplications
- translocations
- large deletions

These can affect large genomic regions.

---

# Copy Number Variation (CNV)

Some genomic regions may exist in:
- extra copies
or
- fewer copies

These are called:
# Copy Number Variants

Important in:
- disease studies
- evolution
- adaptation

---

# Mutations vs Variants

Sometimes the terms overlap.

Generally:
- mutation often refers to a new or disease-causing change
- variant is a broader neutral term

---

# Where Do Variants Come From?

Variants arise through:
- DNA replication errors
- radiation
- chemicals
- recombination
- natural mutations over generations

---

# Variants and Evolution

Variation is the raw material for:
# Natural Selection

Without genetic variation:
- populations cannot adapt
- evolution cannot occur

Genetic diversity helps populations survive environmental changes.

---

# Variants in Conservation Genomics

Researchers study variants to:
- estimate genetic diversity
- detect inbreeding
- identify population structure
- guide conservation management

Low variation may indicate:
- bottlenecks
- small population size
- inbreeding risk

---

# Variant Calling

Sequencing data does not directly produce variants.

Researchers must identify variants computationally.

This process is called:
# Variant Calling

---

# Simplified Variant Calling Workflow

```text
FASTQ Reads
      ↓
Alignment to Reference Genome
      ↓
BAM File
      ↓
Variant Calling
      ↓
VCF File
```

---

# Variant Calling Tools

Common tools:

| Tool | Purpose |
|---|---|
| bcftools | Variant calling |
| GATK | Genome analysis |
| FreeBayes | SNP/variant detection |

---

# VCF Files

Variants are usually stored in:
# VCF (Variant Call Format)

Example:

```text
chr1  105  .  A  G
```

Meaning:
- chromosome 1
- position 105
- reference allele A
- alternate allele G

---

# Genotype Representation in VCF

Examples:

| Genotype | Meaning |
|---|---|
| 0/0 | Homozygous reference |
| 0/1 | Heterozygous |
| 1/1 | Homozygous alternate |

---

# Allele Frequency

Allele frequency measures:
> how common an allele is in a population

Example:

```text
A allele = 70%
G allele = 30%
```

Very important in:
- population genetics
- evolution
- medical studies

---

# Minor Allele Frequency (MAF)

The less common allele frequency is called:
# Minor Allele Frequency

Widely used in:
- GWAS
- population genomics
- filtering variants

---

# SNP Chips and Genotyping

Instead of sequencing entire genomes, researchers sometimes use:
# SNP arrays/chips

These test predefined SNP positions.

Advantages:
- cheaper
- faster
- useful for large populations

Common in:
- livestock genomics
- conservation studies
- human genetics

---

# Why Millions of SNPs Matter

Individually, one SNP may provide little information.

But millions of SNPs together can reveal:
- ancestry
- population structure
- evolutionary history
- adaptation patterns
- disease associations

---

# Population Genomics and SNPs

SNP datasets are used for:
- PCA analysis
- ADMIXTURE analysis
- phylogenetics
- FST calculations
- selection scans

These analyses help researchers understand populations genetically.

---

# SNP Density

SNP density refers to:
> how frequently SNPs occur across the genome

Different species show different levels of variation.

---

# False Variants

Not all detected variants are real.

False variants may occur because of:
- sequencing errors
- poor alignment
- low coverage
- contamination

This is why quality filtering is important.

---

# Filtering Variants

Researchers often filter variants based on:
- quality score
- depth
- missing data
- allele frequency

Filtering improves dataset reliability.

---

# Why Computational Biology Is Essential

Variant analysis involves:
- millions of genomic positions
- massive datasets
- statistical calculations

This is why genomics relies heavily on:
- Linux
- scripting
- HPC systems
- bioinformatics tools

---

# Important Terms

| Term | Meaning |
|---|---|
| Variant | DNA sequence difference |
| SNP | Single base variation |
| Allele | Different version of a variant |
| Genotype | Allele combination |
| Homozygous | Same alleles |
| Heterozygous | Different alleles |
| Indel | Insertion/deletion |
| Allele Frequency | Frequency in population |
| VCF | Variant file format |

---

# Real Example

Suppose researchers sequence tiger populations.

Using SNPs, they may discover:
- one population is highly inbred
- another population has higher diversity
- populations are genetically isolated

This information helps guide conservation decisions.

---

# Recommended YouTube Videos

## SNPs and Genetic Variation
- [SNPs Explained Simply](https://www.youtube.com/watch?v=UV8LQ8KkH6Q&utm_source=chatgpt.com)

## Variant Calling Basics
- [Variant Calling Explained](https://www.youtube.com/watch?v=6jXf8mT5z3Q&utm_source=chatgpt.com)

## VCF File Explained
- [VCF File Format Tutorial](https://www.youtube.com/watch?v=8m6hHRlKwxY&utm_source=chatgpt.com)

## Population Genetics Basics
- [Population Genetics Introduction](https://www.youtube.com/watch?v=Mehz7tCxjSE&utm_source=chatgpt.com)

## SNP Arrays and Genotyping
- [SNP Genotyping Explained](https://www.youtube.com/watch?v=74b2sF2R9vU&utm_source=chatgpt.com)

---

# Practice Questions

1. What is the difference between a SNP and an indel?

2. What is meant by heterozygous genotype?

3. Why are SNPs useful in population genomics?

4. What information is stored in a VCF file?

5. Why is variant filtering important?

---

Genetic variation is the foundation of genomics.

By studying variants and SNPs, scientists can explore:
- evolution
- disease
- ancestry
- biodiversity
- conservation
- adaptation

Modern genomics is essentially the study of biological variation at genome scale.
