#!/bin/bash
# =============================================================================
# CD-HIT-EST — Transcript Redundancy Removal
# =============================================================================
# Description : Clusters and removes highly similar/redundant transcript
#               sequences from a transcriptome assembly, reducing complexity
#               before downstream analyses (quantification, annotation).
#
# Dependencies: conda install -c bioconda cd-hit
# Input       : Transcriptome FASTA (e.g., Trinity.fasta)
# Output      : Non-redundant transcript FASTA
# Reference   : https://home.cc.umanitoba.ca/~psgendb/doc/cd-hit/cdhit-user-guide.pdf
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

INPUT_FASTA="your_transcriptome.fasta"
OUTPUT_FASTA="transcriptome_nonredundant.fasta"
IDENTITY=0.95       # Sequence identity threshold (0.95 = 95% similarity)
WORD_SIZE=10        # k-mer word size (recommended: 10 for identity >= 0.90)
THREADS=20

cd-hit-est \
    -i "${INPUT_FASTA}" \
    -o "${OUTPUT_FASTA}" \
    -c ${IDENTITY} \
    -n ${WORD_SIZE} \
    -d 0 \
    -M 0 \
    -T ${THREADS}

echo "Non-redundant transcriptome saved to: ${OUTPUT_FASTA}"
