#!/bin/bash
# =============================================================================
# OrthoFinder — Orthogroup Inference for Phylogenomics
# =============================================================================
# Description : Infers orthogroups and species-level orthologs from a set of
#               protein FASTA files (one per species or gene family).
#               Uses DIAMOND for all-vs-all search and multiple sequence
#               alignment (MSA) mode for tree inference.
#               Output feeds directly into IQ-TREE for phylogenetic analysis.
#
# Dependencies: micromamba activate your_env  (OrthoFinder, DIAMOND, MAFFT)
# Input       : Directory containing .faa or .fasta protein files (one per species)
# Output      : OrthoFinder results directory with orthogroups, alignments, trees
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

INPUT_DIR="path/to/protein_fastas"    # Directory with one .faa file per species
THREADS=8
ALIGNMENT_THREADS=4

echo "=== Running OrthoFinder ==="
orthofinder \
    -f "${INPUT_DIR}" \
    -t ${THREADS} \
    -a ${ALIGNMENT_THREADS} \
    -M msa \
    -S diamond

echo "OrthoFinder complete. Proceed to IQ-TREE for phylogenetic inference."
