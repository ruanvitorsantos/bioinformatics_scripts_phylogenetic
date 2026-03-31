#!/bin/bash
# =============================================================================
# SNP Calling Pipeline — BCFtools & FreeBayes
# =============================================================================
# Description : Calls SNPs/variants from BAM alignments against a reference.
#               Includes two approaches:
#                 1. BCFtools mpileup + call — standard diploid/polyploid calling
#                 2. FreeBayes — Bayesian caller, optimal for polyploid organisms
#               Prerequisite: generate a sorted BAM file with Bowtie2 + SAMtools
#               (see bowtie2_mapping_igv.sh in 08_utils/).
#
# Dependencies:
#   conda create -n snp_env -c bioconda -c conda-forge bcftools samtools gsl
#   conda install -c bioconda freebayes
# Input       : Sorted BAM file + reference FASTA (transcriptome or genome)
# Output      : Filtered VCF files with high-confidence SNPs
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

REFERENCE_FASTA="your_reference.fasta"    # Reference used for mapping
SORTED_BAM="your_sample_sorted.bam"       # Sorted BAM from Bowtie2 + SAMtools
TARGET_TRANSCRIPT="your_transcript_id"    # e.g. TRINITY_DN12345_c0_g1_i1
PLOIDY=2                                  # Set to organism ploidy (2=diploid, 5=pentaploid)

conda activate snp_env

# --- Prepare BAM for target region ---
echo "=== Extracting target region from BAM ==="
samtools view -b "${SORTED_BAM}" "${TARGET_TRANSCRIPT}" > target.bam
samtools index target.bam
samtools faidx "${REFERENCE_FASTA}"

# ---------------------------------------------------------------------------
# SECTION 1 — BCFtools (diploid or polyploid)
# ---------------------------------------------------------------------------
echo "=== BCFtools: variant calling ==="
bcftools mpileup \
    -d 1000 \
    -f "${REFERENCE_FASTA}" \
    target.bam | \
bcftools call \
    -mv \
    -Ov \
    -o snp_bcftools_raw.vcf

echo "=== BCFtools: quality filtering (QUAL>30, depth>50) ==="
bcftools filter \
    -i 'QUAL > 30 && DP > 50' \
    snp_bcftools_raw.vcf \
    -o snp_bcftools_filtered.vcf

echo "SNPs found (BCFtools): $(grep -v '^#' snp_bcftools_filtered.vcf | wc -l)"

# ---------------------------------------------------------------------------
# SECTION 2 — FreeBayes (recommended for polyploids)
# ---------------------------------------------------------------------------
echo "=== FreeBayes: variant calling (ploidy = ${PLOIDY}) ==="
freebayes \
    -f "${REFERENCE_FASTA}" \
    -p ${PLOIDY} \
    target.bam \
    > snp_freebayes_raw.vcf

echo "=== FreeBayes: quality filtering ==="
bcftools filter \
    -i 'QUAL > 30 && INFO/DP > 50' \
    snp_freebayes_raw.vcf \
    -o snp_freebayes_filtered.vcf

echo "SNPs found (FreeBayes): $(grep -v '^#' snp_freebayes_filtered.vcf | wc -l)"
