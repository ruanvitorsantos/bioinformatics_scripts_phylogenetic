#!/bin/bash
# =============================================================================
# Trinity — De Novo Transcriptome Assembly
# =============================================================================
# Description : Assembles a de novo transcriptome from paired-end RNA-seq reads.
#               Includes Conda environment setup instructions.
#
# Dependencies: conda install -c bioconda trinity=2.15.1
# Input       : Clean paired-end FASTQ reads (after BBDUK trimming)
# Output      : Trinity assembly FASTA
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

# --- Environment setup (run once) ---
# conda create -n trinity_env
# conda activate trinity_env
# conda config --env --add channels defaults
# conda config --env --add channels bioconda
# conda config --env --add channels conda-forge
# conda config --env --set channel_priority strict
# conda install -c bioconda trinity=2.15.1 -y

R1_READS="your_sample_R1_clean.fastq.gz"
R2_READS="your_sample_R2_clean.fastq.gz"
MAX_MEM="50G"
THREADS=12
OUTPUT_DIR="trinity_assembly"

Trinity \
    --seqType fq \
    --left  "${R1_READS}" \
    --right "${R2_READS}" \
    --max_memory "${MAX_MEM}" \
    --CPU ${THREADS} \
    --output "${OUTPUT_DIR}"

echo "Assembly complete. Output: ${OUTPUT_DIR}/Trinity.fasta"
