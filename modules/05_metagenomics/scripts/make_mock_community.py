#!/usr/bin/env python3
"""
Prepare the mock gut community for the Metagenomics module.

The reads in this module are SIMULATED from 10 real bacterial reference
genomes downloaded from NCBI. The community compositions below are invented
for teaching: they mimic a common pattern (a healthy gut vs. a gut after
antibiotic treatment) but are not measurements from real people.

What this script does:
  1. reads the downloaded genomes (NCBI datasets layout)
  2. writes one FASTA per genome and one combined FASTA, with short,
     readable sequence names such as  Ecoli__NC_000913.3
  3. writes the FASTA used to build our small Kraken2 database, with the
     species taxid attached to every sequence (Akkermansia is left OUT on
     purpose: it plays the role of an organism missing from the database)
  4. draws a community composition for each of 6 samples
     (H1-H3 healthy, A1-A3 antibiotic-treated) and writes one abundance file
     per sample in the format InSilicoSeq expects
  5. writes the answer key (true composition of every sample)

Usage (from the project folder):
    python scripts/make_mock_community.py \\
        --genomes-tsv scripts/genomes.tsv \\
        --ncbi-dir data/ncbi_dataset/data \\
        --seed 42

Only the Python standard library is needed.
"""

import argparse
import csv
import glob
import os
import random
import sys

# Mean share of CELLS (not reads) of each species, in percent.
GROUP_PROFILES = {
    "healthy": {
        "Btheta": 24, "Bfrag": 15, "Blong": 14, "Akk": 12, "Lplan": 9,
        "Ecoli": 10, "Saur": 6, "Efaec": 5, "Kpneu": 4, "Cdiff": 1,
    },
    "antibiotic": {
        "Btheta": 4, "Bfrag": 3, "Blong": 2, "Akk": 1, "Lplan": 3,
        "Ecoli": 18, "Saur": 5, "Efaec": 24, "Kpneu": 26, "Cdiff": 14,
    },
}
SAMPLES = [
    ("H1", "healthy"), ("H2", "healthy"), ("H3", "healthy"),
    ("A1", "antibiotic"), ("A2", "antibiotic"), ("A3", "antibiotic"),
]
NOISE_SD = 0.35   # sample-to-sample variation (log scale)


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


def find_genome_fasta(ncbi_dir, accession):
    hits = glob.glob(os.path.join(ncbi_dir, accession, "*_genomic.fna"))
    if not hits:
        sys.exit(f"ERROR: no genome FASTA found for {accession} in {ncbi_dir}/{accession}/\n"
                 "Did the download and unzip step finish?")
    return hits[0]


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--genomes-tsv", default="scripts/genomes.tsv")
    parser.add_argument("--ncbi-dir", default="data/ncbi_dataset/data")
    parser.add_argument("--seed", type=int, default=42)
    args = parser.parse_args()

    random.seed(args.seed)
    for d in ("data/genomes", "data/abundance", "db"):
        os.makedirs(d, exist_ok=True)

    with open(args.genomes_tsv) as fh:
        genomes = list(csv.DictReader(fh, delimiter="\t"))

    # 1-3: genome FASTA files
    records = {}   # short -> list of (record_name, length)
    info_rows = []
    with open("data/genomes/all_genomes.fna", "w") as all_fh, \
         open("db/kraken_library.fna", "w") as db_fh:
        for g in genomes:
            short = g["short"]
            path = find_genome_fasta(args.ncbi_dir, g["accession"])
            records[short] = []
            with open(f"data/genomes/{short}.fna", "w") as one_fh:
                for rec_id, seq in read_fasta(path):
                    name = f"{short}__{rec_id}"
                    write_fasta(one_fh, name, seq)
                    write_fasta(all_fh, name, seq)
                    if g["in_database"] == "yes":
                        write_fasta(db_fh, f"{name}|kraken:taxid|{g['taxid']}", seq)
                    records[short].append((name, len(seq)))
            length = sum(l for _, l in records[short])
            info_rows.append([short, g["species"], g["taxid"], g["accession"],
                              length, len(records[short]), g["in_database"]])
            print(f"{short:7s} {g['species']:32s} {length / 1e6:5.2f} Mb  "
                  f"{len(records[short])} sequence(s)  in database: {g['in_database']}")

    with open("data/genome_info.tsv", "w") as fh:
        fh.write("short\tspecies\ttaxid\taccession\tlength_bp\tn_sequences\tin_database\n")
        for row in info_rows:
            fh.write("\t".join(map(str, row)) + "\n")

    genome_len = {r[0]: r[4] for r in info_rows}
    species = {r[0]: r[1] for r in info_rows}

    # 4-5: per-sample composition, InSilicoSeq abundance files, answer key
    with open("data/metadata.tsv", "w") as meta, \
         open("data/truth_abundance.tsv", "w") as truth:
        meta.write("sample\tgroup\n")
        truth.write("sample\tgroup\tshort\tspecies\tcell_fraction\tread_fraction\n")
        for sample, group in SAMPLES:
            meta.write(f"{sample}\t{group}\n")
            profile = GROUP_PROFILES[group]
            cells = {s: profile[s] * random.lognormvariate(0, NOISE_SD) for s in profile}
            total_cells = sum(cells.values())
            cells = {s: v / total_cells for s, v in cells.items()}

            # Bigger genomes give more reads per cell
            dna = {s: cells[s] * genome_len[s] for s in cells}
            total_dna = sum(dna.values())

            with open(f"data/abundance/{sample}.txt", "w") as ab:
                for s in cells:
                    for name, length in records[s]:
                        ab.write(f"{name}\t{cells[s] * length / total_dna:.8f}\n")

            for s in cells:
                truth.write(f"{sample}\t{group}\t{s}\t{species[s]}\t"
                            f"{cells[s]:.4f}\t{dna[s] / total_dna:.4f}\n")

    print()
    print("Wrote data/genomes/  (one FASTA per genome + all_genomes.fna)")
    print("Wrote db/kraken_library.fna  (9 genomes; Akkermansia left out on purpose)")
    print("Wrote data/abundance/<sample>.txt for", ", ".join(s for s, _ in SAMPLES))
    print("Wrote data/metadata.tsv, data/genome_info.tsv, data/truth_abundance.tsv")


if __name__ == "__main__":
    main()
