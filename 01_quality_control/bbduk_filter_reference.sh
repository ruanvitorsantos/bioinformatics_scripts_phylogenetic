#!/bin/bash
# =============================================================================
# BBDUK — K-mer Based Read Filtering Against a Reference
# =============================================================================
# Description : Separates reads that match (or do not match) a reference FASTA
#               using k-mer comparison. Useful for removing host/contaminant
#               reads (e.g., plant reads from a fungal dataset).
#
# Dependencies: conda install -c bioconda bbmap
# Input       : Paired FASTQ reads + reference FASTA
# Output      : Matched reads (target) and unmatched reads (clean)
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

R1_IN="your_sample_R1.fastq"
R2_IN="your_sample_R2.fastq"
REFERENCE="your_reference.fasta"      # e.g. host genome or contaminant
OUTPUT_DIR="bbduk_filter_output"

mkdir -p "${OUTPUT_DIR}"

bbduk.sh \
    in1="${R1_IN}" in2="${R2_IN}" \
    ref="${REFERENCE}" \
    outm="${OUTPUT_DIR}/reads_matched_reference.fastq" \
    out="${OUTPUT_DIR}/reads_unmatched_clean.fastq" \
    k=31 \
    stats="${OUTPUT_DIR}/stats_bbduk.txt"

echo "=== Generating summary table ==="
echo -e "Sample\tTotal_Reads\tMatched\t(%)\tUnmatched\t(%)" > "${OUTPUT_DIR}/bbduk_summary.tsv"

for stats in ${OUTPUT_DIR}/*_stats.txt; do
    name=$(basename "$stats" _stats.txt)
    total=$(grep -w "Input:"         "$stats" | awk '{print $2}')
    matched=$(grep "Total Removed:"  "$stats" | awk '{print $3}')
    pct_m=$(grep  "Total Removed:"   "$stats" | awk '{print $5}' | tr -d '()')
    unmatched=$(grep -w "Result:"    "$stats" | awk '{print $2}')
    pct_u=$(grep -w "Result:"        "$stats" | awk '{print $4}' | tr -d '()')
    echo -e "${name}\t${total}\t${matched}\t${pct_m}\t${unmatched}\t${pct_u}" >> "${OUTPUT_DIR}/bbduk_summary.tsv"
done

column -t -s $'\t' "${OUTPUT_DIR}/bbduk_summary.tsv"
