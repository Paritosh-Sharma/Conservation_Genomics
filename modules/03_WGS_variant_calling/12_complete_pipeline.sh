#!/bin/bash

###############################################################################
# WGS Variant Calling Pipeline
# Author: Paritosh Sharma
# Purpose: FASTQ → VCF pipeline for small WGS datasets
###############################################################################

set -e

echo "You must have installed all the tools inside conda environment"

echo "=============================================="
echo "   WGS Variant Calling Pipeline Starting"
echo "=============================================="

# Activate conda environment
source ~/miniconda3/etc/profile.d/conda.sh
conda activate wgs_workshop

###############################################################################
# Create Folder Structure
###############################################################################

echo ""
echo "Creating project folders..."

mkdir -p results/fastqc
mkdir -p results/multiqc
mkdir -p results/alignment
mkdir -p results/bam
mkdir -p results/sorted_bam
mkdir -p results/variants
mkdir -p logs

###############################################################################
# Step 1: Quality Control (FastQC)
###############################################################################

echo ""
echo "=============================================="
echo "Step 1: Running FastQC"
echo "=============================================="

fastqc data/*.fastq.gz \
-o results/fastqc

echo "FastQC completed."

###############################################################################
# Step 2: MultiQC Summary
###############################################################################

echo ""
echo "=============================================="
echo "Step 2: Running MultiQC"
echo "=============================================="

multiqc results/fastqc \
-o results/multiqc

echo "MultiQC report generated."

###############################################################################
# Step 3: Reference Genome Indexing
###############################################################################

echo ""
echo "=============================================="
echo "Step 3: Preparing Reference Genome"
echo "=============================================="

bwa index reference/ecoli_reference.fa

samtools faidx reference/ecoli_reference.fa

echo "Reference indexing completed."

###############################################################################
# Step 4: Read Alignment
###############################################################################

echo ""
echo "=============================================="
echo "Step 4: Aligning Reads"
echo "=============================================="

for sample in sample1 sample2 sample3 sample4
do
    echo "Aligning ${sample}..."

    bwa mem \
    reference/ecoli_reference.fa \
    data/${sample}_R1.fastq.gz \
    data/${sample}_R2.fastq.gz \
    > results/alignment/${sample}.sam

done

echo "Alignment completed."

###############################################################################
# Step 5: SAM → BAM Conversion
###############################################################################

echo ""
echo "=============================================="
echo "Step 5: Converting SAM to BAM"
echo "=============================================="

for sample in sample1 sample2 sample3 sample4
do
    echo "Converting ${sample}..."

    samtools view \
    -bS results/alignment/${sample}.sam \
    > results/bam/${sample}.bam

done

echo "BAM conversion completed."

###############################################################################
# Step 6: Sorting BAM Files
###############################################################################

echo ""
echo "=============================================="
echo "Step 6: Sorting BAM Files"
echo "=============================================="

for sample in sample1 sample2 sample3 sample4
do
    echo "Sorting ${sample}..."

    samtools sort \
    results/bam/${sample}.bam \
    -o results/sorted_bam/${sample}.sorted.bam

done

echo "Sorting completed."

###############################################################################
# Step 7: Index BAM Files
###############################################################################

echo ""
echo "=============================================="
echo "Step 7: Indexing BAM Files"
echo "=============================================="

for sample in sample1 sample2 sample3 sample4
do
    echo "Indexing ${sample}..."

    samtools index \
    results/sorted_bam/${sample}.sorted.bam

done

echo "BAM indexing completed."

###############################################################################
# Step 8: Variant Calling (Individual Samples)
###############################################################################

echo ""
echo "=============================================="
echo "Step 8: Variant Calling"
echo "=============================================="

for sample in sample1 sample2 sample3 sample4
do
    echo "Calling variants for ${sample}..."

    bcftools mpileup \
    -Ou \
    -f reference/ecoli_reference.fa \
    results/sorted_bam/${sample}.sorted.bam \
    | bcftools call \
    -mv \
    -Ov \
    -o results/variants/${sample}.vcf

done

echo "Individual variant calling completed."

###############################################################################
# Step 9: Multi-Sample Variant Calling
###############################################################################

echo ""
echo "=============================================="
echo "Step 9: Multi-Sample Variant Calling"
echo "=============================================="

bcftools mpileup \
-Ou \
-f reference/ecoli_reference.fa \
results/sorted_bam/*.sorted.bam \
| bcftools call \
-mv \
-Ov \
-o results/variants/ecoli_population.vcf

echo "Population VCF generated."

###############################################################################
# Step 10: Basic Variant Statistics
###############################################################################

echo ""
echo "=============================================="
echo "Step 10: Variant Statistics"
echo "=============================================="

for sample in sample1 sample2 sample3 sample4
do
    count=$(grep -v "^#" results/variants/${sample}.vcf | wc -l)

    echo "${sample}: ${count} variants"
done

population_count=$(grep -v "^#" \
results/variants/ecoli_population.vcf | wc -l)

echo ""
echo "Population VCF variants: ${population_count}"

###############################################################################
# Pipeline Complete
###############################################################################

echo ""
echo "=============================================="
echo "       PIPELINE COMPLETED SUCCESSFULLY"
echo "=============================================="

echo ""
echo "Generated files:"

echo "FastQC reports:"
echo "results/fastqc/"

echo ""
echo "MultiQC summary:"
echo "results/multiqc/"

echo ""
echo "Sorted BAM files:"
echo "results/sorted_bam/"

echo ""
echo "VCF files:"
echo "results/variants/"

echo ""
echo "You are now ready for:"
echo "→ IGV visualization"
echo "→ Population genomics module"
echo ""
