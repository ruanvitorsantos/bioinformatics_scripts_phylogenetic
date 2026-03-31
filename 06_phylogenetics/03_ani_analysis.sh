#!/bin/bash
# =============================================================================
# ANI Analysis — Average Nucleotide Identity (Mash + PyANI + FastANI)
# =============================================================================
# Description : Calculates pairwise Average Nucleotide Identity (ANI) between
#               genomes using three complementary approaches:
#                 1. Mash  — fast MinHash-based distance estimation
#                 2. PyANI — accurate ANI using NUCmer (ANIm) or BLAST (ANIb)
#                 3. FastANI — fast and accurate ANI for large datasets
#
# Dependencies:
#   micromamba create -n mash_env -c bioconda mash
#   conda create -n pyani_env -c bioconda -c conda-forge pyani python=3.10
#   conda install -c bioconda fastani
# Input       : Genome FASTA files (*.fna or *.fasta) in working directory
# Output      : ANI distance matrices and high-ANI pairs
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

GENOME_DIR="path/to/genomes"    # Directory with genome FASTA files
THREADS=12

# ---------------------------------------------------------------------------
# SECTION 1 — Mash (fast pairwise distance estimation)
# ---------------------------------------------------------------------------
echo "=== Mash: sketching genomes ==="
conda activate mash_env
mash sketch -k 31 -s 100000 -o genomes_sketch ${GENOME_DIR}/*.fna

echo "=== Mash: computing pairwise distances ==="
mash dist genomes_sketch.msh genomes_sketch.msh > mash_distances.tsv

echo "=== Converting Mash distance to ANI% ==="
awk '{print $1 "\t" $2 "\t" (1-$3)*100}' mash_distances.tsv > ANI_from_mash.tsv

echo "=== Filtering pairs with ANI > 90% ==="
awk '$3 > 90 {print}' ANI_from_mash.tsv > high_ANI_pairs.tsv

# ---------------------------------------------------------------------------
# SECTION 2 — PyANI (accurate ANI via NUCmer)
# ---------------------------------------------------------------------------
echo "=== PyANI: running ANIm (NUCmer-based) ==="
conda activate pyani_env
average_nucleotide_identity.py \
    -i "${GENOME_DIR}" \
    -o ANI_pyani_results \
    -m ANIm \
    -f \
    --workers ${THREADS}

# ---------------------------------------------------------------------------
# SECTION 3 — FastANI (all-vs-all fast comparison)
# ---------------------------------------------------------------------------
echo "=== FastANI: all-vs-all comparison ==="
ls ${GENOME_DIR}/*.fasta > genome_list.txt

fastANI \
    --ql genome_list.txt \
    --rl genome_list.txt \
    -o fastani_results.txt

echo "ANI analysis complete."
