#!/usr/bin/env python3
"""
Prepare the simulated dung dataset for the "Diet from Dung" case study.

The reads are SIMULATED from real reference sequences downloaded from NCBI:
  - chloroplast genomes of grassland plants and crops   (the diet signal)
  - genomes of 4 ruminant gut microbes                  (most of the reads)
  - mitochondrial genomes of blackbuck and 3 look-alike ungulates
  - the potato chloroplast genome                       (a lab contaminant)

The diets, sample design and proportions below are invented for teaching.
They are not measurements of real blackbuck.

Story: 12 blackbuck dung samples, 6 from the wet season and 6 from the dry
season (3 of the dry-season samples were collected next to farmland), plus
one extraction blank. Host DNA was depleted in the lab before sequencing,
so only a little host DNA is left, mostly mitochondrial.

Usage (from the dung_diet/ project folder):
    python scripts/make_dung_diet_dataset.py --seed 7

Only the Python standard library is needed.
"""

import argparse
import csv
import glob
import os
import random
import sys

# Mean share of PLANT reads for each food plant, in percent
PLANT_PROFILES = {
    "wet": {"Cdact": 25, "Dannu": 20, "Ccili": 15, "Emino": 10, "Cbarb": 8,
            "Aadsc": 7, "Dbipi": 5, "Avagi": 6, "Njuli": 1, "Vnilo": 1,
            "Znumm": 2},
    "dry": {"Cdact": 12, "Dannu": 6, "Ccili": 4, "Emino": 3, "Cbarb": 2,
            "Aadsc": 8, "Dbipi": 8, "Avagi": 2, "Njuli": 20, "Vnilo": 12,
            "Znumm": 10, "Taest": 8, "Carie": 3, "Bjunc": 2},
}
CROPS = {"Taest", "Carie", "Bjunc"}          # only eaten next to farmland
MICROBE_PROFILE = {"Fsucc": 30, "Xrumi": 35, "Rflav": 25, "Mrumi": 10}  # % of cells
LAB_CONTAMINANT = ("Stube", 0.003)           # share of plant reads in every sample
SAMPLES = (
    [(f"W{i:02d}", "wet", "remote") for i in range(1, 7)]
    + [(f"D{i:02d}", "dry", "near_farm") for i in range(1, 4)]
    + [(f"D{i:02d}", "dry", "remote") for i in range(4, 7)]
)
READS_PER_SAMPLE = 400000                    # 200,000 read pairs
BLANK = ("BLANK", 4000, {"Stube": 0.50, "Cdact": 0.15, "Fsucc": 0.35})


def read_fasta(path):
    name, chunks = None, []
    with open(path) as fh:
        for line in fh:
            line = line.rstrip()
            if line.startswith(">"):
                if name is not None:
                    yield name, "".join(chunks)
                name, chunks = line[1:].split()[0], []
            elif line:
                chunks.append(line)
    if name is not None:
        yield name, "".join(chunks)


def write_fasta(fh, name, seq, width=80):
    fh.write(f">{name}\n")
    for i in range(0, len(seq), width):
        fh.write(seq[i:i + width] + "\n")


def source_file(ref, ncbi_dir, ref_dir):
    if ref["source"] == "genome":
        hits = glob.glob(os.path.join(ncbi_dir, ref["accession"], "*_genomic.fna"))
    else:
        hits = [os.path.join(ref_dir, ref["short"] + ".fna")]
    if not hits or not os.path.exists(hits[0]) or os.path.getsize(hits[0]) == 0:
        sys.exit(f"ERROR: no sequence file for {ref['short']} ({ref['accession']}). "
                 "Did the download step finish?")
    with open(hits[0]) as fh:
        if not fh.read(1) == ">":
            sys.exit(f"ERROR: {hits[0]} is not a FASTA file. Download it again.")
    return hits[0]


def plant_shares(season, site):
    profile = dict(PLANT_PROFILES[season])
    if site != "near_farm":
        for crop in CROPS:
            profile.pop(crop, None)
    shares = {}
    for plant, mean in profile.items():
        p_present = 0.95 if mean >= 8 else 0.7
        if random.random() < p_present:
            shares[plant] = mean * random.lognormvariate(0, 0.5)
    if not shares:
        top = max(profile, key=profile.get)
        shares[top] = 1.0
    total = sum(shares.values())
    contaminant, c_share = LAB_CONTAMINANT
    shares = {p: (1 - c_share) * v / total for p, v in shares.items()}
    shares[contaminant] = c_share
    return shares


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--references-tsv", default="scripts/dung_references.tsv")
    parser.add_argument("--ncbi-dir", default="data/ncbi_dataset/data")
    parser.add_argument("--ref-dir", default="data/references")
    parser.add_argument("--seed", type=int, default=7)
    args = parser.parse_args()

    random.seed(args.seed)
    for d in ("data/abundance", "db"):
        os.makedirs(d, exist_ok=True)

    with open(args.references_tsv) as fh:
        refs = list(csv.DictReader(fh, delimiter="\t"))
    by_short = {r["short"]: r for r in refs}

    # Reference FASTA files: all sequences, the Kraken2 library, host mitogenomes
    records, seqs, info = {}, {}, []
    with open(os.path.join(args.ref_dir, "all_references.fna"), "w") as all_fh, \
         open("db/dung_kraken_library.fna", "w") as db_fh, \
         open(os.path.join(args.ref_dir, "host_mitogenomes.fna"), "w") as host_fh:
        for r in refs:
            records[r["short"]] = []
            for rec_id, seq in read_fasta(source_file(r, args.ncbi_dir, args.ref_dir)):
                name = f"{r['short']}__{rec_id}"
                write_fasta(all_fh, name, seq)
                if r["in_database"] == "yes":
                    write_fasta(db_fh, f"{name}|kraken:taxid|{r['taxid']}", seq)
                if r["group"] == "host":
                    write_fasta(host_fh, name, seq)
                records[r["short"]].append((name, len(seq)))
                seqs[name] = seq
            length = sum(l for _, l in records[r["short"]])
            info.append([r["short"], r["species"], r["common_name"], r["taxid"],
                         r["group"], r["in_database"], length, r["accession"]])
            print(f"{r['short']:6s} {r['group']:12s} {r['species']:32s} "
                  f"{length / 1e3:9.1f} kb  in database: {r['in_database']}")

    with open("data/reference_info.tsv", "w") as fh:
        fh.write("short\tspecies\tcommon_name\ttaxid\tgroup\tin_database\tlength_bp\taccession\n")
        for row in info:
            fh.write("\t".join(map(str, row)) + "\n")
    genome_len = {row[0]: row[6] for row in info}

    def write_abundance(sample, share_of_reads):
        """share_of_reads: short name -> share of all reads in the sample.
        Writes the InSilicoSeq abundance file and a FASTA with exactly the
        sequences present in this sample."""
        with open(f"data/abundance/{sample}.txt", "w") as ab, \
             open(f"data/abundance/{sample}_genomes.fna", "w") as fa:
            for short, share in share_of_reads.items():
                total_len = genome_len[short]
                for name, length in records[short]:
                    ab.write(f"{name}\t{share * length / total_len:.8f}\n")
                    write_fasta(fa, name, seqs[name])

    with open("data/metadata.tsv", "w") as meta, \
         open("data/truth_composition.tsv", "w") as truth:
        meta.write("sample\tseason\tsite\ttype\tn_reads\n")
        truth.write("sample\tseason\tsite\tshort\tspecies\tgroup\tread_fraction\tplant_share\n")

        for sample, season, site in SAMPLES:
            plant_frac = random.uniform(0.04, 0.10)
            host_frac = random.uniform(0.01, 0.04)
            microbe_frac = 1 - plant_frac - host_frac

            plants = plant_shares(season, site)
            cells = {m: v * random.lognormvariate(0, 0.3) for m, v in MICROBE_PROFILE.items()}
            dna = {m: cells[m] * genome_len[m] for m in cells}
            total_dna = sum(dna.values())

            reads = {p: plant_frac * s for p, s in plants.items()}
            reads.update({m: microbe_frac * v / total_dna for m, v in dna.items()})
            reads["Acerv"] = host_frac
            write_abundance(sample, reads)

            meta.write(f"{sample}\t{season}\t{site}\tsample\t{READS_PER_SAMPLE}\n")
            for short, frac in reads.items():
                r = by_short[short]
                share = plants.get(short, "")
                share = f"{share:.4f}" if share != "" else "NA"
                truth.write(f"{sample}\t{season}\t{site}\t{short}\t{r['species']}\t"
                            f"{r['group']}\t{frac:.5f}\t{share}\n")

        name, n_reads, composition = BLANK
        write_abundance(name, composition)
        meta.write(f"{name}\tNA\tNA\tblank\t{n_reads}\n")
        for short, frac in composition.items():
            r = by_short[short]
            truth.write(f"{name}\tNA\tNA\t{short}\t{r['species']}\t{r['group']}\t{frac:.5f}\tNA\n")

    print()
    print("Wrote data/references/all_references.fna and host_mitogenomes.fna")
    print("Wrote db/dung_kraken_library.fna (Cenchrus ciliaris left out on purpose)")
    print("Wrote data/abundance/<sample>.txt and <sample>_genomes.fna for every sample")
    print("Wrote data/metadata.tsv and data/reference_info.tsv")
    print("Wrote data/truth_composition.tsv (the answer key)")


if __name__ == "__main__":
    main()
