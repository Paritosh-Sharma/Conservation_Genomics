#!/usr/bin/env python3
"""
Simulate the teaching dataset for the Population Genomics module.

The data are SIMULATED. They are inspired by blackbuck (Antilope cervicapra),
an Indian antelope, but the population names, sizes and history below are
invented for teaching. They are not estimates for any real blackbuck population.

Story (times are in generations before the present):

    ANC (ancestral, Ne 10,000)
     ├── 3000 gen ago ─ CST  "Coastal sanctuary": isolated, Ne 2,000,
     │                        crashed to Ne 50 about 80 generations ago
     └── WN_ANC (Ne 8,000)
          ├── 1000 gen ago ─ WST "Western grasslands": large, Ne 8,000
          └──                NTH "Northern plains":    medium, Ne 4,000
                             (WST and NTH still exchange a few migrants)

    COR "Corridor": formed 10 generations ago by mixing
                    60% WST + 40% NTH, Ne 500

Sampling: 15 WST, 15 NTH, 15 CST and 5 COR diploid individuals.
Genome:   4 chromosomes, 36 Mb in total.

To make the data behave like real sequencing data, the script also adds:
    - per-genotype read depth (FORMAT/DP) and a QUAL score for every site
    - about 4% false "artefact" SNPs with low QUAL and lots of missing data
    - a small amount of random missing data
    - one poor-quality sample (NTH07) sequenced at very low depth

Output (in --outdir, default "data"):
    blackbuck_raw.vcf      the raw multi-sample VCF
    popmap.txt             sample -> population table
    simulation_truth.txt   the "answer key": the true model behind the data

Usage:
    python scripts/simulate_blackbuck_popgen.py --outdir data --seed 42
"""

import argparse
import os
import sys

import numpy as np

try:
    import msprime
except ImportError:
    sys.exit(
        "ERROR: msprime is not installed.\n"
        "Activate the workshop environment first:  conda activate popgen_workshop"
    )


CHROMOSOMES = [
    ("chr1", 12_000_000),
    ("chr2", 10_000_000),
    ("chr3", 8_000_000),
    ("chr4", 6_000_000),
]
SAMPLES = {"WST": 15, "NTH": 15, "CST": 15, "COR": 5}
MUTATION_RATE = 1e-8        # per base per generation
RECOMBINATION_RATE = 1e-8   # per base per generation (about 1 cM per Mb)
BAD_SAMPLE = "NTH07"        # low-coverage sample that students should detect
ARTEFACT_FRACTION = 0.04    # false SNPs added, as a fraction of real SNPs
MIN_DEPTH_FOR_CALL = 3      # genotypes with fewer reads are set to missing
BASES = "ACGT"
GT_STRINGS = np.array(["0/0", "0/1", "1/1"])


def build_demography():
    dem = msprime.Demography()
    dem.add_population(name="WST", initial_size=8000,
                       description="Western grasslands: large, connected")
    dem.add_population(name="NTH", initial_size=4000,
                       description="Northern plains: medium-sized")
    dem.add_population(name="CST", initial_size=50,
                       description="Coastal sanctuary: small, isolated, bottlenecked")
    dem.add_population(name="COR", initial_size=500,
                       description="Corridor: recent mix of WST and NTH")
    dem.add_population(name="WN_ANC", initial_size=8000, initially_active=False,
                       description="Ancestor of WST and NTH")
    dem.add_population(name="ANC", initial_size=10000, initially_active=False,
                       description="Ancestor of all populations")

    # A few migrants per generation between WST and NTH.
    dem.set_symmetric_migration_rate(["WST", "NTH"], 5e-5)

    # 10 generations ago: the corridor population was founded by WST + NTH.
    dem.add_admixture(time=10, derived="COR", ancestral=["WST", "NTH"],
                      proportions=[0.6, 0.4])

    # 80 generations ago: CST was still large (bottleneck happened after this).
    dem.add_population_parameters_change(time=80, initial_size=2000,
                                         population="CST")

    # 1000 generations ago: WST and NTH were one population.
    dem.add_migration_rate_change(time=1000, rate=0, source="WST", dest="NTH")
    dem.add_migration_rate_change(time=1000, rate=0, source="NTH", dest="WST")
    dem.add_population_split(time=1000, derived=["WST", "NTH"],
                             ancestral="WN_ANC")

    # 3000 generations ago: CST split from the rest.
    dem.add_population_split(time=3000, derived=["WN_ANC", "CST"],
                             ancestral="ANC")

    dem.sort_events()
    return dem


def describe_individuals(ts):
    """Return sample names, their populations, and the two node indices of each."""
    sample_index = {node: i for i, node in enumerate(ts.samples())}
    counts, names, pops, pairs = {}, [], [], []
    for ind in ts.individuals():
        pop_id = ts.node(ind.nodes[0]).population
        pop = ts.population(pop_id).metadata["name"]
        counts[pop] = counts.get(pop, 0) + 1
        names.append(f"{pop}{counts[pop]:02d}")
        pops.append(pop)
        pairs.append([sample_index[node] for node in ind.nodes])
    return names, pops, np.array(pairs)


def genotype_columns(dosage, depth, missing):
    gts = np.where(missing, "./.", GT_STRINGS[dosage])
    return "\t".join(f"{g}:{d}" for g, d in zip(gts, depth))


def vcf_line(chrom, pos, ref, alt, qual, dosage, depth, missing):
    return (f"{chrom}\t{pos}\t.\t{ref}\t{alt}\t{qual:.1f}\t.\tDP={int(depth.sum())}"
            f"\tGT:DP\t{genotype_columns(dosage, depth, missing)}\n")


def simulate_chromosome(chrom, length, seed, demography, rng, mean_depth, names):
    ts = msprime.sim_ancestry(
        samples=SAMPLES,
        demography=demography,
        sequence_length=length,
        recombination_rate=RECOMBINATION_RATE,
        random_seed=seed,
    )
    ts = msprime.sim_mutations(ts, rate=MUTATION_RATE, random_seed=seed + 1)

    ts_names, _, pairs = describe_individuals(ts)
    if ts_names != names:
        sys.exit("ERROR: unexpected sample order in the simulation output.")
    n = len(pairs)

    records = []
    used_positions = set()

    # Real SNPs from the simulation
    for var in ts.variants():
        if len(var.alleles) != 2 or var.alleles[1] is None:
            continue  # keep the example simple: biallelic sites only
        g = var.genotypes
        dosage = g[pairs[:, 0]] + g[pairs[:, 1]]
        if dosage.sum() == 0 or dosage.sum() == 2 * n:
            continue
        pos = int(var.site.position) + 1  # VCF positions start at 1
        depth = rng.poisson(mean_depth)
        missing = (depth < MIN_DEPTH_FOR_CALL) | (rng.random(n) < 0.01)
        qual = rng.uniform(40, 225)
        records.append((pos, vcf_line(chrom, pos, var.alleles[0], var.alleles[1],
                                      qual, dosage, depth, missing)))
        used_positions.add(pos)
    n_real = len(records)

    # Artefact SNPs: random genotypes, low quality, lots of missing data
    n_artefacts = int(ARTEFACT_FRACTION * n_real)
    added = 0
    while added < n_artefacts:
        pos = int(rng.integers(1, length + 1))
        if pos in used_positions:
            continue
        used_positions.add(pos)
        ref_i = int(rng.integers(4))
        alt_i = (ref_i + int(rng.integers(1, 4))) % 4
        dosage = rng.binomial(2, rng.uniform(0.02, 0.3), n)
        if dosage.sum() == 0:
            dosage[rng.integers(n)] = 1
        depth = rng.poisson(mean_depth * 0.5)
        missing = (depth < MIN_DEPTH_FOR_CALL) | (rng.random(n) < 0.25)
        qual = rng.uniform(3, 29.9)
        records.append((pos, vcf_line(chrom, pos, BASES[ref_i], BASES[alt_i],
                                      qual, dosage, depth, missing)))
        added += 1

    records.sort(key=lambda r: r[0])
    return records, n_real, n_artefacts


def write_truth(path):
    text = """SIMULATION TRUTH (the answer key)
==================================

These data are simulated with msprime. Population names and parameters are
invented for teaching; they are NOT estimates for real blackbuck.

Population  Samples  Effective size (Ne)        History
----------  -------  -------------------------  ---------------------------------------------
WST         15       8,000                      Large population; split from NTH 1000 generations ago
NTH         15       4,000                      Medium population; exchanges a few migrants with WST
CST         15       50 now (2,000 before)      Isolated for 3000 generations; crashed 80 generations ago
COR          5       500                        Founded 10 generations ago: 60% WST + 40% NTH ancestry

Migration:  WST <-> NTH at 5e-5 per generation (both directions). CST receives no migrants.
Genome:     4 chromosomes (12 + 10 + 8 + 6 = 36 Mb)
Rates:      mutation 1e-8 and recombination 1e-8 per base per generation

Planted data problems (to be found during QC):
  - about 4% artefact SNPs with QUAL < 30 and high missingness
  - sample NTH07 sequenced at about 3x depth, so many of its genotypes are missing
  - about 1% random missing genotypes everywhere

What a correct analysis should find:
  - PCA: CST separates strongly; WST and NTH separate on a later PC; COR sits between WST and NTH, closer to WST
  - ADMIXTURE: K = 3 fits best; COR individuals are about 60% WST-like and 40% NTH-like
  - FST: highest for any pair that includes CST, lowest for WST vs COR
  - Diversity: WST > NTH > CST
  - Inbreeding / ROH: CST has many long runs of homozygosity and the highest F_ROH
"""
    with open(path, "w") as fh:
        fh.write(text)


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--outdir", default="data", help="output folder (default: data)")
    parser.add_argument("--seed", type=int, default=42, help="random seed (default: 42)")
    args = parser.parse_args()

    os.makedirs(args.outdir, exist_ok=True)
    rng = np.random.default_rng(args.seed)
    demography = build_demography()

    # msprime creates individuals in the order of the SAMPLES dictionary.
    names = [f"{pop}{k:02d}" for pop, n in SAMPLES.items() for k in range(1, n + 1)]
    pops = [pop for pop, n in SAMPLES.items() for _ in range(n)]

    # Each sample gets its own average sequencing depth; one sample is very poor.
    mean_depth = rng.uniform(12, 20, len(names))
    mean_depth[names.index(BAD_SAMPLE)] = 3.0

    vcf_path = os.path.join(args.outdir, "blackbuck_raw.vcf")
    total_real = total_art = 0
    with open(vcf_path, "w") as out:
        out.write("##fileformat=VCFv4.2\n")
        out.write("##source=simulate_blackbuck_popgen.py (msprime); SIMULATED teaching data\n")
        for chrom, length in CHROMOSOMES:
            out.write(f"##contig=<ID={chrom},length={length}>\n")
        out.write('##INFO=<ID=DP,Number=1,Type=Integer,Description="Total read depth (simulated)">\n')
        out.write('##FORMAT=<ID=GT,Number=1,Type=String,Description="Genotype">\n')
        out.write('##FORMAT=<ID=DP,Number=1,Type=Integer,Description="Read depth (simulated)">\n')
        out.write("#CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO\tFORMAT\t"
                  + "\t".join(names) + "\n")

        for i, (chrom, length) in enumerate(CHROMOSOMES):
            print(f"Simulating {chrom} ({length / 1e6:.0f} Mb)...", flush=True)
            seed = args.seed * 1000 + 10 * i + 1
            records, n_real, n_art = simulate_chromosome(
                chrom, length, seed, demography, rng, mean_depth, names)
            for _, line in records:
                out.write(line)
            total_real += n_real
            total_art += n_art
            print(f"  {n_real:,} real SNPs + {n_art:,} artefact SNPs", flush=True)

    with open(os.path.join(args.outdir, "popmap.txt"), "w") as fh:
        fh.write("sample\tpopulation\n")
        for name, pop in zip(names, pops):
            fh.write(f"{name}\t{pop}\n")

    write_truth(os.path.join(args.outdir, "simulation_truth.txt"))

    print()
    print(f"Wrote {vcf_path}: {len(names)} samples, {total_real + total_art:,} variants")
    print(f"Wrote {os.path.join(args.outdir, 'popmap.txt')}")
    print(f"Wrote {os.path.join(args.outdir, 'simulation_truth.txt')}")


if __name__ == "__main__":
    main()
