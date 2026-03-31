#!/bin/bash
# =============================================================================
# IQ-TREE — Maximum Likelihood Phylogenetic Inference
# =============================================================================
# Description : Infers a maximum likelihood phylogenetic tree from a multiple
#               sequence alignment (MSA). Uses ModelFinder (MFP) to
#               automatically select the best-fit substitution model and
#               UFBoot2 for ultrafast bootstrap support values.
#
# Dependencies: conda install -c bioconda iqtree
# Input       : Multiple sequence alignment file (FASTA or PHYLIP format)
# Output      : .treefile (ML tree), .iqtree (full log), bootstrap trees
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

ALIGNMENT="your_alignment.fa"    # MSA output from OrthoFinder or MAFFT
THREADS=12
BOOTSTRAP=1000
MEM="50G"

echo "=== Running IQ-TREE with ModelFinder + UFBoot2 ==="

# Standard run
iqtree \
    -s "${ALIGNMENT}" \
    -m MFP \
    -bb ${BOOTSTRAP} \
    -nt ${THREADS}

# Resource-controlled run (recommended on shared clusters)
# nice -n 19 ionice -c3 taskset -c 0-11 \
# iqtree -s "${ALIGNMENT}" -m MFP -bb ${BOOTSTRAP} -nt ${THREADS} -mem ${MEM}

echo "IQ-TREE complete. Tree file: ${ALIGNMENT}.treefile"
