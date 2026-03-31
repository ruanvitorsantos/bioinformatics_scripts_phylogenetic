#!/bin/bash
# =============================================================================
# BLAST — Local Database Creation & Sequence Similarity Search
# =============================================================================
# Description : Creates a local BLAST database from a reference sequence (genome,
#               transcriptome, or proteome) and runs a similarity search against it.
#               Also includes instructions for downloading and using the NCBI NR
#               database and converting it for DIAMOND.
#
# Dependencies: BLAST+ (conda install -c bioconda blast)
#               DIAMOND (conda install -c bioconda diamond)
# Input       : Query FASTA + reference FASTA (for local DB)
# Output      : BLAST results in tabular format (outfmt 6)
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

# ---------------------------------------------------------------------------
# SECTION 1 — Build a local BLAST database
# ---------------------------------------------------------------------------
REFERENCE_FASTA="your_reference.fna"   # genome (.fna), transcriptome (.fasta), or proteome (.faa)
DB_TYPE="nucl"                          # nucl (nucleotide) or prot (protein)
DB_NAME="db_reference"

makeblastdb \
    -in "${REFERENCE_FASTA}" \
    -dbtype "${DB_TYPE}" \
    -out "${DB_NAME}" \
    -parse_seqids

echo "Database created: ${DB_NAME}"

# ---------------------------------------------------------------------------
# SECTION 2 — BLASTn search (nucleotide vs nucleotide)
# NOTE: BLASTn is appropriate for DNA vs DNA or DNA vs RNA comparisons.
#       For protein-level comparisons, use BLASTp or DIAMOND.
# ---------------------------------------------------------------------------
QUERY_FASTA="your_query.fasta"
THREADS=8

blastn \
    -query   "${QUERY_FASTA}" \
    -db      "${DB_NAME}" \
    -task    blastn \
    -outfmt  6 \
    -out     blastn_results.tsv \
    -evalue  1e-10 \
    -num_threads ${THREADS}

echo "BLASTn complete. Results: blastn_results.tsv"

# ---------------------------------------------------------------------------
# SECTION 3 — Download NCBI NR database (for broad annotation)
# ---------------------------------------------------------------------------
# find / -name update_blastdb.pl 2>/dev/null   # locate the helper script
# ~/miniconda3/bin/update_blastdb.pl --decompress nr
# Use -db nr in BLAST commands after download.

# ---------------------------------------------------------------------------
# SECTION 4 — Convert NR to DIAMOND format (for faster protein searches)
# Run on a cluster (high-memory job):
# ---------------------------------------------------------------------------
# blastdbcmd -db /path/to/nr/nr -entry all -outfmt %f | \
#     diamond makedb --in - -d /path/to/nr/nr --threads 128
