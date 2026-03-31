#!/bin/bash
# =============================================================================
# Salmon — Transcript Indexing & Quantification
# =============================================================================
# Description : Quantifies transcript expression from RNA-seq paired-end reads
#               using Salmon (quasi-mapping). Produces quant.sf files for each
#               sample, which are used as input for DESeq2 or limma via tximport.
#
# Dependencies: conda create -n salmon_env -c conda-forge -c bioconda salmon=1.10.3
# Input       : Transcriptome FASTA + paired FASTQ reads per sample
# Output      : salmon_quants/<sample>/quant.sf for each sample
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

TRANSCRIPTOME="your_transcriptome.fasta"   # Non-redundant transcriptome (CD-HIT output)
SALMON_INDEX="salmon_index"
READS_DIR="path/to/clean_reads"            # Directory containing *_R1.fastq.gz and *_R2.fastq.gz
OUTPUT_DIR="salmon_quants"
THREADS=8

echo "=== Step 1: Build Salmon index ==="
salmon index \
    -t "${TRANSCRIPTOME}" \
    -i "${SALMON_INDEX}"

echo "=== Step 2: Quantify each sample ==="
mkdir -p "${OUTPUT_DIR}"

for R1 in ${READS_DIR}/*_R1.fastq.gz; do
    R2="${R1/_R1.fastq.gz/_R2.fastq.gz}"
    SAMPLE=$(basename "${R1}" | sed 's/_R1\.fastq\.gz//')

    echo "  Quantifying: ${SAMPLE}"
    salmon quant \
        -i "${SALMON_INDEX}" \
        -l A \
        -1 "${R1}" \
        -2 "${R2}" \
        --validateMappings \
        -p ${THREADS} \
        -o "${OUTPUT_DIR}/${SAMPLE}"
done

echo "Quantification complete. Results in: ${OUTPUT_DIR}/"
