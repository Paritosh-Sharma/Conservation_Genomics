#!/bin/bash

###############################################################################
# Metagenomics Pipeline (simulated mock gut community)
# Author: Paritosh Sharma
# Purpose: genomes → simulated reads → QC → Kraken2/Bracken → diversity
#          → assembly → binning → Prokka → resistance genes
#
# Usage (from inside the gut_metagenomics/ folder):
#     bash scripts/13_complete_metagenomics_pipeline.sh
#
# Optional settings (environment variables):
#     N_READS=400000 THREADS=2 bash scripts/13_complete_metagenomics_pipeline.sh
#
# Requires the conda environments meta_taxonomy and meta_assembly
# (scripts/environment_taxonomy.yml and scripts/environment_assembly.yml).
# Runs on a laptop: expect a few hours in total.
###############################################################################

# (no "set -u": some conda activation scripts use unset variables)
set -eo pipefail

N_READS=${N_READS:-1000000}
THREADS=${THREADS:-4}
SAMPLES="H1 H2 H3 A1 A2 A3"
DB=db/mock_kraken

eval "$(conda shell.bash hook)"

step () {
    echo ""
    echo "=============================================="
    echo "$1"
    echo "=============================================="
}

mkdir -p data db figures
mkdir -p results/{qc,clean,kraken,bracken,krona,diversity,assembly,mapping,binning,prokka,amr}

###############################################################################
conda activate meta_taxonomy
###############################################################################

step "Step 1: Download genomes"
if [ ! -d data/ncbi_dataset/data ]; then
    cut -f2 scripts/genomes.tsv | tail -n +2 > data/accessions.txt
    datasets download genome accession --inputfile data/accessions.txt \
        --include genome --filename data/genomes.zip
    python -m zipfile -e data/genomes.zip data/
else
    echo "Genomes already downloaded."
fi

step "Step 2: Build the mock community and simulate reads"
python scripts/make_mock_community.py --genomes-tsv scripts/genomes.tsv \
    --ncbi-dir data/ncbi_dataset/data --seed 42

mkdir -p data/reads
i=0
for s in ${SAMPLES}; do
    i=$((i + 1))
    echo "Simulating ${s}..."
    iss generate --genomes data/genomes/all_genomes.fna \
        --abundance_file data/abundance/${s}.txt \
        --model novaseq --n_reads ${N_READS} --seed ${i} \
        --cpus ${THREADS} --compress --output data/reads/${s}
done

step "Step 3: Read quality control"
for s in ${SAMPLES}; do
    fastp -i data/reads/${s}_R1.fastq.gz -I data/reads/${s}_R2.fastq.gz \
        -o results/clean/${s}_R1.fastq.gz -O results/clean/${s}_R2.fastq.gz \
        --detect_adapter_for_pe --cut_right --cut_right_mean_quality 20 \
        --length_required 50 --thread ${THREADS} \
        --html results/qc/${s}.fastp.html --json results/qc/${s}.fastp.json \
        2> results/qc/${s}.fastp.log
done
multiqc -f results/qc -o results/qc/multiqc
seqkit stats -T data/reads/*_R1.fastq.gz results/clean/*_R1.fastq.gz | column -t

step "Step 4: Kraken2 database and classification"
if [ ! -f ${DB}/taxonomy/nodes.dmp ]; then
    kraken2-build --download-taxonomy --skip-maps --db ${DB}
else
    echo "Taxonomy already downloaded; rebuilding the database from the new library."
fi
# Remove any earlier library and database files, but keep the taxonomy
rm -rf ${DB}/library ${DB}/*.k2d ${DB}/seqid2taxid.map ${DB}/database*
kraken2-build --add-to-library db/kraken_library.fna --db ${DB} --no-masking
kraken2-build --build --db ${DB} --threads ${THREADS}

for s in ${SAMPLES}; do
    kraken2 --db ${DB} --threads ${THREADS} --paired --gzip-compressed \
        --report results/kraken/${s}.kreport --output results/kraken/${s}.kraken \
        results/clean/${s}_R1.fastq.gz results/clean/${s}_R2.fastq.gz \
        2> results/kraken/${s}.log
done
grep -H "unclassified" results/kraken/*.log

step "Step 5: Bracken, Krona and plots"
bracken-build -d ${DB} -t ${THREADS} -k 35 -l 150
krona_args=""
for s in ${SAMPLES}; do
    bracken -d ${DB} -i results/kraken/${s}.kreport -o results/bracken/${s}.bracken \
        -w results/bracken/${s}.breport -r 150 -l S -t 10
    kreport2krona.py -r results/bracken/${s}.breport -o results/krona/${s}.krona.txt
    krona_args="${krona_args} results/krona/${s}.krona.txt,${s}"
done
ktImportText ${krona_args} -o results/krona/all_samples.krona.html

Rscript scripts/plot_taxonomy.R
Rscript scripts/compare_to_truth.R

step "Step 6: Diversity"
Rscript scripts/plot_diversity.R

###############################################################################
conda activate meta_assembly
###############################################################################

step "Step 7: Co-assembly with MEGAHIT"
R1=$(ls results/clean/*_R1.fastq.gz | paste -sd, -)
R2=$(ls results/clean/*_R2.fastq.gz | paste -sd, -)
rm -rf results/assembly/megahit
megahit -1 ${R1} -2 ${R2} --min-contig-len 1000 -t ${THREADS} -o results/assembly/megahit
cp results/assembly/megahit/final.contigs.fa results/assembly/contigs.fa

quast.py results/assembly/contigs.fa -o results/assembly/quast -t ${THREADS}
REFS=$(ls data/genomes/*.fna | grep -v all_genomes | paste -sd, -)
metaquast.py results/assembly/contigs.fa -r ${REFS} -o results/assembly/metaquast -t ${THREADS}
cat results/assembly/metaquast/summary/TXT/Genome_fraction.txt

step "Step 8: Mapping and binning"
bowtie2-build --threads ${THREADS} results/assembly/contigs.fa results/mapping/contigs > /dev/null
for s in ${SAMPLES}; do
    echo "Mapping ${s}..."
    bowtie2 -x results/mapping/contigs \
        -1 results/clean/${s}_R1.fastq.gz -2 results/clean/${s}_R2.fastq.gz \
        -p ${THREADS} 2> results/mapping/${s}.bowtie2.log \
      | samtools sort -@ 2 -o results/mapping/${s}.sorted.bam
    samtools index results/mapping/${s}.sorted.bam
done
grep -H "overall alignment rate" results/mapping/*.bowtie2.log

jgi_summarize_bam_contig_depths --outputDepth results/binning/depth.txt \
    results/mapping/*.sorted.bam
rm -rf results/binning/bins
mkdir -p results/binning/bins
metabat2 -i results/assembly/contigs.fa -a results/binning/depth.txt \
    -o results/binning/bins/bin -m 1500 -t ${THREADS} --seed 1

###############################################################################
conda activate meta_taxonomy
###############################################################################

step "Step 9: Identify the bins"
rm -rf results/binning/kraken
mkdir -p results/binning/kraken
for f in results/binning/bins/*.fa; do
    b=$(basename ${f} .fa)
    kraken2 --db ${DB} --threads ${THREADS} \
        --output results/binning/kraken/${b}.kraken \
        --report results/binning/kraken/${b}.kreport ${f} 2> /dev/null
done
python scripts/summarise_bins.py

###############################################################################
conda activate meta_assembly
###############################################################################

step "Step 10: Functional annotation with Prokka"
for f in results/binning/bins/*.fa; do
    b=$(basename ${f} .fa)
    echo "Annotating ${b}..."
    prokka --outdir results/prokka/${b} --prefix ${b} --kingdom Bacteria \
        --metagenome --cpus ${THREADS} --force --quiet ${f} \
        || echo "  Prokka reported an error for ${b} (often tbl2asn); continuing"
done

echo -e "bin\tspecies\tCDS\tglycoside_hydrolases\tbeta_lactamases\thypothetical" \
    > results/prokka/function_summary.tsv
for d in results/prokka/bin.*; do
    b=$(basename ${d})
    t=${d}/${b}.tsv
    [ -f "${t}" ] || continue
    species=$(awk -F'\t' -v b=${b} '$1 == b {print $6}' results/binning/bin_summary.tsv)
    cds=$(awk -F'\t' '$2 == "CDS"' ${t} | wc -l)
    gh=$(awk -F'\t' '$5 ~ /^3\.2\.1\./' ${t} | wc -l)
    bla=$(grep -ic "beta-lactamase" ${t} || true)
    hyp=$(grep -c "hypothetical protein" ${t} || true)
    echo -e "${b}\t${species}\t${cds}\t${gh}\t${bla}\t${hyp}" >> results/prokka/function_summary.tsv
done
column -t -s$'\t' results/prokka/function_summary.tsv

step "Step 11: Antibiotic resistance genes"
abricate --db card --threads ${THREADS} results/assembly/contigs.fa > results/amr/contigs_card.tsv
abricate --db card --threads ${THREADS} results/binning/bins/*.fa > results/amr/bins_card.tsv
abricate --summary results/amr/bins_card.tsv > results/amr/bins_card_summary.tsv
echo "Resistance genes in assembly: $(tail -n +2 results/amr/contigs_card.tsv | wc -l)"

###############################################################################
conda activate meta_taxonomy
###############################################################################

Rscript scripts/plot_amr.R

step "PIPELINE COMPLETED SUCCESSFULLY"
echo "Figures:    figures/"
echo "Krona:      results/krona/all_samples.krona.html"
echo "Bins:       results/binning/bin_summary.tsv"
echo "Answer key: data/truth_abundance.tsv"
