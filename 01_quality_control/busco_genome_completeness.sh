#!/bin/bash
# =============================================================================
# BUSCO — Genome Completeness Assessment
# =============================================================================
# Description : Evaluates genome assembly completeness by searching for
#               conserved single-copy orthologs from a specified lineage database.
#               Processes all .fna files in the current directory in batch,
#               extracts single-copy BUSCO proteins, and summarises results
#               into a CSV table.
#
# Dependencies: conda install -c bioconda busco
# Input       : Genome FASTA files (*.fna) in the working directory
#               + BUSCO lineage database (e.g., fungi_odb12, hypocreales_odb12)
# Output      : Per-genome BUSCO result directories + busco_summary.csv
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

# ---------------------------------------------------------------------------
# USER PARAMETERS
# ---------------------------------------------------------------------------
LINEAGE_DB="/path/to/your/lineage_odb12"   # e.g. ~/databases/fungi_odb12
THREADS=8
# ---------------------------------------------------------------------------

echo "=== Running BUSCO on all .fna files ==="
for genome in *.fna; do
    SAMPLE=$(echo "${genome}" | sed "s/\.fna//")
    echo "Processing: ${SAMPLE}"

    busco -i "${SAMPLE}.fna" \
          -l "${LINEAGE_DB}" \
          -o "${SAMPLE}" \
          -m genome \
          -c ${THREADS} \
          -f

    # Concatenate single-copy BUSCO proteins and label with genome name
    cat "${SAMPLE}"/run_*/busco_sequences/single_copy_busco_sequences/*.faa \
        > "${SAMPLE}.faa"
    sed -i "s,>,>${SAMPLE}_," "${SAMPLE}.faa"
done

echo "=== Extracting BUSCO summary to CSV ==="
echo "Genome,Complete(%),Single(%),Duplicated(%),Fragmented(%),Missing(%)" \
    > busco_summary.csv

LINEAGE_NAME=$(basename "${LINEAGE_DB}")

for dir in */; do
    genome_name=$(basename "$dir")
    summary_file="${dir}short_summary.specific.${LINEAGE_NAME}.${genome_name}.txt"

    if [[ -f "$summary_file" ]]; then
        complete=$(grep  -oP 'C:\K[0-9.]+%'  "$summary_file" | head -1)
        single=$(grep    -oP 'S:\K[0-9.]+%'  "$summary_file" | head -1)
        duplicated=$(grep -oP 'D:\K[0-9.]+%' "$summary_file" | head -1)
        fragmented=$(grep -oP 'F:\K[0-9.]+%' "$summary_file" | head -1)
        missing=$(grep   -oP 'M:\K[0-9.]+%'  "$summary_file" | head -1)
        echo "${genome_name},${complete},${single},${duplicated},${fragmented},${missing}" \
            >> busco_summary.csv
    else
        echo "${genome_name},,,,,," >> busco_summary.csv
    fi
done

echo "Summary saved to busco_summary.csv"
