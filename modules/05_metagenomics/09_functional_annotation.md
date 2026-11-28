---
title: Functional Annotation
parent: Metagenomics
nav_order: 10
---

# Functional Annotation

> **Environment:** `conda activate meta_assembly`

## From Sequence to Function

A MAG is just a long string of A, C, G and T.
**Annotation** finds the genes in it and predicts what they do.

```text
contig:  ...ATGAAACGCATTAGC...........TAA...
              └─── gene (CDS) ──────────┘
                     ↓  compare with known proteins
              "beta-galactosidase (EC 3.2.1.23)"
```

We use **Prokka**, which:

1. finds protein-coding genes (with Prodigal)
2. finds rRNA and tRNA genes
3. compares the proteins with databases of known proteins
4. writes the results in standard formats

---

# Step 1: Annotate One Bin

```bash
prokka \
  --outdir results/prokka/bin.1 \
  --prefix bin.1 \
  --kingdom Bacteria \
  --metagenome \
  --cpus 4 \
  --force \
  results/binning/bins/bin.1.fa
```

| Option | Meaning |
|---|---|
| `--outdir`, `--prefix` | where to write, and the file name prefix |
| `--kingdom Bacteria` | use bacterial gene models |
| `--metagenome` | improves gene finding on fragmented assemblies |
| `--force` | overwrite the folder if it exists |

This takes a few minutes per bin.

---

# Step 2: Annotate All Bins

```bash
for f in results/binning/bins/*.fa
do
  b=$(basename $f .fa)
  echo "Annotating ${b}..."
  prokka --outdir results/prokka/${b} --prefix ${b} \
    --kingdom Bacteria --metagenome --cpus 4 --force --quiet $f
done
```

Expect about 5 minutes per bin, so up to an hour in total. Start it before lunch.

> **If Prokka stops with an error about `tbl2asn`:** this is a known problem with an old helper program.
> The files we use (`.tsv`, `.faa`, `.gff`) are written **before** that step, so check whether they exist and continue.

---

# Step 3: Prokka Output Files

```bash
ls results/prokka/bin.1/
```

| File | Contents |
|---|---|
| `.txt` | summary: number of genes, rRNAs, tRNAs |
| `.tsv` | one line per gene: gene name, EC number, COG, product |
| `.faa` | protein sequences |
| `.ffn` | gene (nucleotide) sequences |
| `.gff` | gene positions (can be viewed in IGV) |

```bash
cat results/prokka/bin.1/bin.1.txt
head results/prokka/bin.1/bin.1.tsv
```

Columns of the `.tsv`: `locus_tag`, `ftype`, `length_bp`, `gene`, `EC_number`, `COG`, `product`.

> Many genes are annotated as **hypothetical protein**: their function is unknown.
> Even in well-studied bacteria this is often 20% to 40% of genes.

---

# Step 4: Compare Bins by Function

Let us count some interesting gene groups in every bin:

| Gene group | How we find it | Why it matters |
|---|---|---|
| all protein-coding genes | `ftype` is `CDS` | genome size |
| **glycoside hydrolases** | EC number starts with `3.2.1.` | enzymes that break down complex carbohydrates (dietary fibre) |
| beta-lactamases | product contains "beta-lactamase" | destroy penicillin-type antibiotics |
| hypothetical proteins | product is "hypothetical protein" | unknown function |

```bash
SUMMARY=results/binning/bin_summary.tsv
echo -e "bin\tspecies\tCDS\tglycoside_hydrolases\tbeta_lactamases\thypothetical" \
  > results/prokka/function_summary.tsv

for d in results/prokka/bin.*
do
  b=$(basename $d)
  t=$d/${b}.tsv
  species=$(awk -F'\t' -v b=$b '$1 == b {print $6}' $SUMMARY)
  cds=$(awk -F'\t' '$2 == "CDS"' $t | wc -l)
  gh=$(awk -F'\t' '$5 ~ /^3\.2\.1\./' $t | wc -l)
  bla=$(grep -ic "beta-lactamase" $t)
  hyp=$(grep -c "hypothetical protein" $t)
  echo -e "${b}\t${species}\t${cds}\t${gh}\t${bla}\t${hyp}" >> results/prokka/function_summary.tsv
done

column -t -s$'\t' results/prokka/function_summary.tsv
```

What the script does:

| Command | Meaning |
|---|---|
| `awk -F'\t' -v b=$b '$1 == b {print $6}'` | look up the bin's species in the bin summary from Lesson 8 |
| `awk -F'\t' '$2 == "CDS"'` | keep gene lines whose type is CDS |
| `awk -F'\t' '$5 ~ /^3\.2\.1\./'` | keep genes whose EC number starts with 3.2.1 |
| `grep -ic` | count matching lines, ignoring upper/lower case |

---

# Interpreting the Function Table

Compare **glycoside hydrolases** between bins.

You should see that the *Bacteroides* bins carry **far more** glycoside hydrolases than the opportunists (*Klebsiella*, *Enterococcus*, *Staphylococcus*).

Biologically:

- *Bacteroides* are specialists at breaking down plant fibre that human enzymes cannot digest
- this produces short-chain fatty acids that feed our gut cells
- when antibiotics reduce *Bacteroides*, the community loses this **function**

This is a key insight of metagenomics:

> A change in **who is there** is also a change in **what the community can do**.

---

# Practice Questions

1. What is a CDS?
2. Why might a large share of genes be "hypothetical protein"?
3. Why are glycoside hydrolases important for a healthy gut?
4. A bin is only 60% complete. How does that affect the gene counts?

---

# What Happens Next?

We found a few beta-lactamases. Next we screen properly for **antibiotic resistance genes** across the whole assembly.
