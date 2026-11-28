#!/usr/bin/env python3
"""
Summarise metagenome bins (MAGs): size, contigs, N50, identity and quality.

For each bin it uses Kraken2's per-contig output to find which species most of
the bin's DNA belongs to, and then estimates:

    purity        = % of the bin's classified DNA that belongs to that species
    completeness  ~ DNA assigned to that species / that species' genome size

Bins where less than half of the DNA is assigned to a species in our
database are reported as "unknown (not in database)". Those are worth a
closer look!

Real projects estimate completeness and contamination with marker genes
(for example CheckM2). We can use the true genome sizes only because our
community is simulated from known genomes.

Usage (from the project folder):
    python scripts/summarise_bins.py \\
        --bins results/binning/bins \\
        --kraken results/binning/kraken \\
        --genome-info data/genome_info.tsv \\
        --out results/binning/bin_summary.tsv
"""

import argparse
import csv
import glob
import os


def contig_lengths(fasta):
    lengths, name = {}, None
    with open(fasta) as fh:
        for line in fh:
            if line.startswith(">"):
                name = line[1:].split()[0]
                lengths[name] = 0
            else:
                lengths[name] += len(line.strip())
    return lengths


def n50(values):
    values = sorted(values, reverse=True)
    half, running = sum(values) / 2, 0
    for v in values:
        running += v
        if running >= half:
            return v
    return 0


def main():
    p = argparse.ArgumentParser(description=__doc__,
                                formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--bins", default="results/binning/bins")
    p.add_argument("--kraken", default="results/binning/kraken")
    p.add_argument("--genome-info", default="data/genome_info.tsv")
    p.add_argument("--out", default="results/binning/bin_summary.tsv")
    args = p.parse_args()

    with open(args.genome_info) as fh:
        info = {row["taxid"]: row for row in csv.DictReader(fh, delimiter="\t")}

    rows = []
    bin_files = sorted(glob.glob(os.path.join(args.bins, "*.fa")),
                       key=lambda f: int(os.path.basename(f).split(".")[1]))
    for fasta in bin_files:
        name = os.path.basename(fasta)[:-3]
        lengths = contig_lengths(fasta)
        size = sum(lengths.values())

        bp_by_taxid, unclassified = {}, 0
        with open(os.path.join(args.kraken, name + ".kraken")) as fh:
            for line in fh:
                status, contig, taxid = line.split("\t")[:3]
                bp = lengths.get(contig, 0)
                if status == "U":
                    unclassified += bp
                else:
                    bp_by_taxid[taxid] = bp_by_taxid.get(taxid, 0) + bp

        classified = size - unclassified
        species_bp = {t: bp for t, bp in bp_by_taxid.items() if t in info}
        if sum(species_bp.values()) < size / 2:
            identity, purity, completeness = "unknown (not in database)", "NA", "NA"
        else:
            top = max(species_bp, key=species_bp.get)
            identity = info[top]["species"]
            purity = f"{100 * species_bp[top] / classified:.1f}"
            completeness = f"{100 * species_bp[top] / int(info[top]['length_bp']):.1f}"

        rows.append([name, len(lengths), f"{size / 1e6:.2f}", n50(lengths.values()),
                     f"{100 * unclassified / size:.1f}", identity, purity, completeness])

    header = ["bin", "contigs", "size_Mb", "N50_bp", "unclassified_pct",
              "main_species", "purity_pct", "completeness_pct"]
    with open(args.out, "w") as fh:
        fh.write("\t".join(header) + "\n")
        for r in rows:
            fh.write("\t".join(map(str, r)) + "\n")

    widths = [8, 8, 8, 9, 17, 34, 11, 16]
    print("".join(h.ljust(w) for h, w in zip(header, widths)))
    for r in rows:
        print("".join(str(v).ljust(w) for v, w in zip(r, widths)))
    print(f"\nWrote {args.out}")


if __name__ == "__main__":
    main()
