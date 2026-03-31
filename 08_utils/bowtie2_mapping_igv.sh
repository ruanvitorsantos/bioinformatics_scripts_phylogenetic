#!/bin/bash
# =============================================================================
# Bowtie2 + SAMtools — Read Mapping & IGV Visualisation
# =============================================================================
# Description : Maps paired-end reads to a reference (transcriptome or genome)
#               using Bowtie2, then sorts and indexes the resulting BAM for
#               visualisation in IGV and downstream coverage/SNP analyses.
#               Also generates a coverage statistics table per transcript.
#
# Dependencies:
#   conda install -c bioconda bowtie2 samtools seqtk
# Input       : Reference FASTA + paired FASTQ reads
# Output      : sorted.bam + .bai index + coverage table
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

REFERENCE_FASTA="your_reference.fasta"     # Transcriptome or genome FASTA
R1_READS="your_sample_R1.fastq.gz"
R2_READS="your_sample_R2.fastq.gz"
SAMPLE_NAME="your_sample_name"
THREADS=8
INDEX_DIR="bowtie2_index"

# Optional: subsample N random sequences for quick visual inspection in IGV
N_SUBSAMPLE=100
SEED=42
SUBSAMPLE_OUT="subsample_${N_SUBSAMPLE}.fasta"

mkdir -p "${INDEX_DIR}"

# --- Optional subsampling (for IGV preview) ---
echo "=== Subsampling ${N_SUBSAMPLE} random sequences ==="
seqtk sample -s${SEED} "${REFERENCE_FASTA}" ${N_SUBSAMPLE} > "${SUBSAMPLE_OUT}"

# --- Build Bowtie2 index ---
echo "=== Building Bowtie2 index ==="
bowtie2-build "${REFERENCE_FASTA}" "${INDEX_DIR}/index"

# --- Align reads ---
echo "=== Aligning reads ==="
bowtie2 \
    -x "${INDEX_DIR}/index" \
    -1 "${R1_READS}" \
    -2 "${R2_READS}" \
    -S "${SAMPLE_NAME}.sam" \
    -p ${THREADS}

# --- Sort BAM ---
echo "=== Converting SAM to sorted BAM ==="
samtools sort \
    -@ ${THREADS} \
    "${SAMPLE_NAME}.sam" \
    -o "${SAMPLE_NAME}_sorted.bam"

rm "${SAMPLE_NAME}.sam"   # remove intermediate SAM

# --- Index BAM (required for IGV and BCFtools) ---
echo "=== Indexing BAM ==="
samtools index "${SAMPLE_NAME}_sorted.bam"

# --- Coverage statistics ---
echo "=== Computing coverage statistics ==="
samtools coverage \
    "${SAMPLE_NAME}_sorted.bam" \
    -o "${SAMPLE_NAME}_coverage.tsv"

echo ""
echo "Files for IGV visualisation:"
echo "  ${SAMPLE_NAME}_sorted.bam"
echo "  ${SAMPLE_NAME}_sorted.bam.bai"
echo "  ${SUBSAMPLE_OUT}  (load as reference in IGV)"
