#!/bin/bash

###############################################################################
# Population Genomics Pipeline (simulated blackbuck dataset)
# Author: Paritosh Sharma
# Purpose: simulate data → QC → filtering → PCA → ADMIXTURE → diversity/FST
#          → inbreeding/ROH → distance tree
#
# Usage (from inside the blackbuck_popgen/ folder):
#     bash scripts/13_complete_popgen_pipeline.sh            # seed 42
#     bash scripts/13_complete_popgen_pipeline.sh 7          # another seed
#
# Requires the popgen_workshop conda environment (scripts/environment.yml)
# and the scripts from modules/04_population_genomics/scripts/ in scripts/.
###############################################################################

set -euo pipefail

SEED=${1:-42}
THREADS=4

echo "=============================================="
echo "   Population Genomics Pipeline (seed ${SEED})"
echo "=============================================="

# Activate the conda environment
eval "$(conda shell.bash hook)"
conda activate popgen_workshop

###############################################################################
# Folders
###############################################################################

mkdir -p data figures
mkdir -p results/{stats,filtered,plink,pca,admixture,diversity,fst,roh,tree}

###############################################################################
# Step 1: Simulate the dataset
###############################################################################

echo ""
echo "Step 1: Simulating the dataset"

rm -f data/blackbuck_raw.vcf data/blackbuck_raw.vcf.gz data/blackbuck_raw.vcf.gz.tbi
python scripts/simulate_blackbuck_popgen.py --outdir data --seed "${SEED}"
bgzip data/blackbuck_raw.vcf
tabix -p vcf data/blackbuck_raw.vcf.gz

RAW=data/blackbuck_raw.vcf.gz

###############################################################################
# Step 2: Quality check of the raw data
###############################################################################

echo ""
echo "Step 2: Quality check"

bcftools stats "${RAW}" > results/stats/raw.stats
bcftools query -f '%QUAL\n' "${RAW}" > results/stats/raw_qual.txt
vcftools --gzvcf "${RAW}" --missing-indv --out results/stats/raw 2> /dev/null
vcftools --gzvcf "${RAW}" --depth        --out results/stats/raw 2> /dev/null
vcftools --gzvcf "${RAW}" --missing-site --out results/stats/raw 2> /dev/null
vcftools --gzvcf "${RAW}" --freq2        --out results/stats/raw 2> /dev/null
Rscript scripts/plot_qc.R raw

###############################################################################
# Step 3: Filtering
###############################################################################

echo ""
echo "Step 3: Filtering"

bcftools view -v snps -m2 -M2 "${RAW}" -Oz -o results/filtered/step1_snps.vcf.gz

bcftools view -i 'QUAL>30' results/filtered/step1_snps.vcf.gz \
    -Oz -o results/filtered/step2_qual30.vcf.gz

awk 'NR > 1 && $5 > 0.2 {print $1}' results/stats/raw.imiss \
    > results/filtered/samples_to_remove.txt
echo "Samples removed: $(tr '\n' ' ' < results/filtered/samples_to_remove.txt)"

bcftools view -S ^results/filtered/samples_to_remove.txt \
    results/filtered/step2_qual30.vcf.gz \
    -Oz -o results/filtered/step3_good_samples.vcf.gz

vcftools --gzvcf results/filtered/step3_good_samples.vcf.gz \
    --max-missing 0.9 --recode --recode-INFO-all --stdout 2> /dev/null \
    | bgzip -c > results/filtered/step4_missing.vcf.gz

vcftools --gzvcf results/filtered/step4_missing.vcf.gz \
    --maf 0.05 --recode --recode-INFO-all --stdout 2> /dev/null \
    | bgzip -c > results/filtered/blackbuck_filtered.vcf.gz
tabix -f -p vcf results/filtered/blackbuck_filtered.vcf.gz

FILT=results/filtered/blackbuck_filtered.vcf.gz

echo ""
echo "Variants after each step:"
for f in "${RAW}" results/filtered/step1_snps.vcf.gz results/filtered/step2_qual30.vcf.gz \
         results/filtered/step3_good_samples.vcf.gz results/filtered/step4_missing.vcf.gz "${FILT}"
do
    echo -e "  $(basename "$f")\t$(bcftools view -H "$f" | wc -l)"
done

# QC of the filtered data
bcftools query -f '%QUAL\n' "${FILT}" > results/stats/filtered_qual.txt
vcftools --gzvcf "${FILT}" --missing-indv --out results/stats/filtered 2> /dev/null
vcftools --gzvcf "${FILT}" --depth        --out results/stats/filtered 2> /dev/null
vcftools --gzvcf "${FILT}" --missing-site --out results/stats/filtered 2> /dev/null
vcftools --gzvcf "${FILT}" --freq2        --out results/stats/filtered 2> /dev/null
Rscript scripts/plot_qc.R filtered

# Sample lists per population
bcftools query -l "${FILT}" > results/filtered/samples_kept.txt
for pop in WST NTH CST COR
do
    grep "^${pop}" results/filtered/samples_kept.txt > results/filtered/pop_${pop}.txt
done

###############################################################################
# Step 4: PLINK conversion and LD pruning
###############################################################################

echo ""
echo "Step 4: PLINK conversion and LD pruning"

plink --vcf "${FILT}" --double-id --allow-extra-chr --set-missing-var-ids @:# \
    --make-bed --out results/plink/blackbuck > /dev/null

plink --bfile results/plink/blackbuck --allow-extra-chr \
    --indep-pairwise 50 10 0.2 --out results/plink/blackbuck_ld > /dev/null

plink --bfile results/plink/blackbuck --allow-extra-chr \
    --extract results/plink/blackbuck_ld.prune.in \
    --make-bed --out results/plink/blackbuck_pruned > /dev/null

echo "  SNPs after pruning: $(wc -l < results/plink/blackbuck_pruned.bim)"

###############################################################################
# Step 5: PCA
###############################################################################

echo ""
echo "Step 5: PCA"

plink --bfile results/plink/blackbuck_pruned --allow-extra-chr \
    --pca 10 --out results/pca/blackbuck > /dev/null
Rscript scripts/plot_pca.R

###############################################################################
# Step 6: ADMIXTURE
###############################################################################

echo ""
echo "Step 6: ADMIXTURE (K = 2 to 5)"

cd results/admixture
for K in 2 3 4 5
do
    admixture --cv -s 12345 -j${THREADS} ../plink/blackbuck_pruned.bed ${K} > log_K${K}.out
    grep "CV error" log_K${K}.out
done
cd ../..
Rscript scripts/plot_admixture.R

###############################################################################
# Step 7: Diversity and FST
###############################################################################

echo ""
echo "Step 7: Diversity and FST"

for pop in WST NTH CST COR
do
    vcftools --gzvcf results/filtered/step4_missing.vcf.gz \
        --keep results/filtered/pop_${pop}.txt \
        --window-pi 100000 --out results/diversity/${pop} 2> /dev/null
done

bcftools stats -s - results/filtered/step4_missing.vcf.gz \
    | grep "^PSC" > results/diversity/per_sample_counts.txt

pops=(WST NTH CST COR)
> results/fst/pairwise_fst.txt
for ((i = 0; i < ${#pops[@]}; i++))
do
    for ((j = i + 1; j < ${#pops[@]}; j++))
    do
        a=${pops[$i]}
        b=${pops[$j]}
        vcftools --gzvcf "${FILT}" \
            --weir-fst-pop results/filtered/pop_${a}.txt \
            --weir-fst-pop results/filtered/pop_${b}.txt \
            --out results/fst/${a}_vs_${b} 2> /dev/null
        fst=$(grep "weighted Fst" results/fst/${a}_vs_${b}.log | awk '{print $NF}')
        echo -e "${a}\t${b}\t${fst}" >> results/fst/pairwise_fst.txt
    done
done
column -t results/fst/pairwise_fst.txt

Rscript scripts/plot_diversity.R

###############################################################################
# Step 8: Inbreeding and ROH
###############################################################################

echo ""
echo "Step 8: Inbreeding and runs of homozygosity"

plink --bfile results/plink/blackbuck_pruned --allow-extra-chr \
    --het --out results/roh/blackbuck > /dev/null

plink --bfile results/plink/blackbuck --allow-extra-chr \
    --homozyg --homozyg-kb 500 --homozyg-snp 50 --homozyg-window-snp 50 \
    --homozyg-window-het 1 --homozyg-window-missing 5 \
    --homozyg-density 50 --homozyg-gap 1000 \
    --out results/roh/blackbuck > /dev/null

Rscript scripts/plot_roh.R

###############################################################################
# Step 9: Distance matrix and NJ tree
###############################################################################

echo ""
echo "Step 9: Genetic distances and tree"

plink --bfile results/plink/blackbuck_pruned --allow-extra-chr \
    --distance square 1-ibs --out results/tree/blackbuck > /dev/null
Rscript scripts/plot_tree.R

###############################################################################
# Done
###############################################################################

echo ""
echo "=============================================="
echo "       PIPELINE COMPLETED SUCCESSFULLY"
echo "=============================================="
echo ""
echo "Figures:  figures/"
echo "Results:  results/"
echo "Answer key: data/simulation_truth.txt"
