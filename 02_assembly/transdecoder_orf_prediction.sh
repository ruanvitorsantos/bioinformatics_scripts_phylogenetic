#!/bin/bash
# =============================================================================
# TransDecoder — ORF Prediction from Transcriptome Assembly
# =============================================================================
# Description : Identifies candidate coding regions (ORFs) from transcript
#               sequences. Uses a log-likelihood model to distinguish real ORFs
#               from noise.
#
# Key output files:
#   *.transdecoder.pep  — Predicted protein sequences (use for BlastP)
#   *.transdecoder.cds  — Coding nucleotide sequences
#   *.transdecoder.gff3 — Genome coordinate annotations
#
# Dependencies: conda install -c bioconda transdecoder
# Input       : Transcriptome FASTA (e.g., Trinity.fasta)
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

TRANSCRIPTOME="your_transcriptome.fasta"

echo "=== Step 1: Extract long ORFs ==="
TransDecoder.LongOrfs -t "${TRANSCRIPTOME}"

echo "=== Step 2: Predict coding regions ==="
TransDecoder.Predict -t "${TRANSCRIPTOME}"

echo "Output: ${TRANSCRIPTOME}.transdecoder.pep  <-- use this for BlastP"

# Optional: download UniProt SwissProt for BlastP annotation
# wget ftp://ftp.uniprot.org/pub/databases/uniprot/current_release/knowledgebase/complete/uniprot_sprot.fasta.gz
