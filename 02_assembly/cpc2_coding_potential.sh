#!/bin/bash
# =============================================================================
# CPC2 — Coding Potential Calculator
# =============================================================================
# Description : Predicts whether transcript sequences are coding (mRNA) or
#               non-coding (lncRNA) using a support vector machine model.
#               Useful for filtering transcriptomes prior to ORF prediction.
#
# Installation:
#   wget https://github.com/gao-lab/CPC2_standalone/archive/refs/heads/master.zip
#   unzip master.zip && cd CPC2_standalone-master
#   conda install biopython
#
# Input       : Transcriptome FASTA
# Output      : Tab-separated table with coding/non-coding classification
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

INPUT_FASTA="your_transcriptome.fasta"
OUTPUT_TABLE="cpc2_coding_potential_results.txt"

python bin/CPC2.py \
    -i "${INPUT_FASTA}" \
    -o "${OUTPUT_TABLE}"

echo "CPC2 results saved to: ${OUTPUT_TABLE}"
