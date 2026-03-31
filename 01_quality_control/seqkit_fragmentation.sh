#!/bin/bash
# =============================================================================
# SeqKit — Sequence Fragmentation & Assembly Purity Check
# =============================================================================
# Description : Fragments a genomic or transcriptomic FASTA into sliding windows
#               (default: 10 kb). The fragmented file can then be used for
#               contamination screening via BLAST against NCBI nt.
#
# Dependencies: conda install -c bioconda seqkit
# Input       : Assembly FASTA file (genome or transcriptome)
# Output      : Fragmented FASTA + BLAST results + NCBI accession list
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

INPUT_FASTA="your_assembly.fasta"
WINDOW_SIZE=10000         # Fragment size in bp
STEP_SIZE=10000           # Step between windows (= window = non-overlapping)
OUTPUT_FRAG="assembly_10kb_fragments.fasta"

NT_DB="/path/to/ncbi/nt/nt"           # Path to local NCBI nt BLAST database
THREADS=16

echo "=== Fragmenting sequences into ${WINDOW_SIZE} bp windows ==="
seqkit sliding -W ${WINDOW_SIZE} -s ${STEP_SIZE} "${INPUT_FASTA}" > "${OUTPUT_FRAG}"

echo "=== Running BLASTn against NCBI nt for purity check ==="
blastn \
    -query  "${OUTPUT_FRAG}" \
    -db     "${NT_DB}" \
    -outfmt 6 \
    -out    blastn_purity_check.tsv \
    -num_threads ${THREADS}

echo "=== Extracting unique NCBI accession codes ==="
cut -f2 blastn_purity_check.tsv | sort -u > accessions_ncbi.txt

echo ""
echo "Next step: upload accessions_ncbi.txt to NCBI Batch Entrez"
echo "  URL: https://www.ncbi.nlm.nih.gov/sites/batchentrez"
echo "  Database: Nucleotide"
