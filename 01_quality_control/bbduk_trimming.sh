#!/bin/bash
# =============================================================================
# BBDUK — Adapter Trimming & Quality Filtering
# =============================================================================
# Description : Removes sequencing adapters and low-quality bases from paired-end
#               FASTQ reads using BBDuk (BBMap suite).
#               Modes: adapter trimming only, quality filtering only, or combined.
#
# Dependencies: conda install -c bioconda bbmap
# Input       : Paired-end FASTQ files (R1/R2, gzipped)
# Output      : Cleaned FASTQ files for downstream analysis
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

SAMPLE="your_sample_name"
R1_IN="${SAMPLE}_R1.fastq.gz"
R2_IN="${SAMPLE}_R2.fastq.gz"
R1_CLEAN="${SAMPLE}_R1_clean.fastq.gz"
R2_CLEAN="${SAMPLE}_R2_clean.fastq.gz"
PHRED_SCORE=30

echo "=== Adapter Removal + Quality Filtering (combined) ==="
bbduk.sh \
    in1="${R1_IN}" in2="${R2_IN}" \
    out1="${R1_CLEAN}" out2="${R2_CLEAN}" \
    ref=adapters ktrim=r k=23 mink=11 hdist=1 tpe tbo \
    qtrim=rl trimq=${PHRED_SCORE}

echo "Done. Clean reads: ${R1_CLEAN} | ${R2_CLEAN}"
