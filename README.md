# Bioinformatics_Scripts

A collection of bioinformatics pipelines and scripts developed during MSc research
in Bioinformatics at the Federal University of Minas Gerais (UFMG), Brazil.
These workflows were applied to genomic and transcriptomic analyses of
plant-fungal interactions.

All scripts have been generalised for reuse — project-specific file names and
paths have been replaced with descriptive placeholders (e.g. `your_sample.fasta`).

---

## Repository Structure

```
Bioinformatics_Scripts/
│
├── 01_quality_control/
│   ├── bbduk_trimming.sh                  # Adapter removal & quality filtering
│   ├── bbduk_filter_reference.sh          # K-mer filtering against a reference
│   ├── busco_genome_completeness.sh       # Genome completeness assessment
│   └── seqkit_fragmentation.sh            # Sequence fragmentation + purity check
│
├── 02_assembly/
│   ├── trinity_transcriptome_assembly.sh  # De novo transcriptome assembly
│   ├── transdecoder_orf_prediction.sh     # ORF prediction from transcriptome
│   ├── cdhit_redundancy_removal.sh        # Transcript redundancy removal
│   └── cpc2_coding_potential.sh           # Coding vs non-coding classification
│
├── 03_quantification/
│   └── salmon_indexing_quantification.sh  # Transcript quantification (all samples)
│
├── 04_differential_expression/
│   ├── deseq2_analysis.R                  # DESeq2 differential expression
│   └── limma_voom_analysis.R              # limma-voom differential expression
│
├── 05_genomics_annotation/
│   └── blast_database_search.sh           # Local BLAST DB creation & search
│
├── 06_phylogenetics/
│   ├── 01_orthofinder_orthogroups.sh      # Orthogroup inference
│   ├── 02_iqtree_phylogenetic_inference.sh # ML phylogenetic tree
│   └── 03_ani_analysis.sh                 # ANI: Mash + PyANI + FastANI
│
├── 07_variant_calling/
│   └── snp_calling_pipeline.sh            # SNP calling: BCFtools & FreeBayes
│
└── 08_utils/
    ├── bowtie2_mapping_igv.sh             # Read mapping + BAM for IGV
    └── blast_mismatch_tolerance_analysis.py  # BLAST identity/mismatch statistics
```

---

## Pipelines Overview

### 01 — Quality Control
| Script | Tool | Description |
|--------|------|-------------|
| `bbduk_trimming.sh` | BBDuk | Remove adapters and low-quality bases from paired-end reads |
| `bbduk_filter_reference.sh` | BBDuk | Separate reads by k-mer match to a reference (e.g. remove host reads) |
| `busco_genome_completeness.sh` | BUSCO | Assess genome assembly completeness against lineage databases |
| `seqkit_fragmentation.sh` | SeqKit + BLASTn | Fragment assembly and check for contamination against NCBI nt |

### 02 — Assembly & ORF Prediction
| Script | Tool | Description |
|--------|------|-------------|
| `trinity_transcriptome_assembly.sh` | Trinity | De novo transcriptome assembly from RNA-seq reads |
| `transdecoder_orf_prediction.sh` | TransDecoder | Predict ORFs and protein sequences from transcriptome |
| `cdhit_redundancy_removal.sh` | CD-HIT-EST | Cluster and remove redundant transcripts (≥95% identity) |
| `cpc2_coding_potential.sh` | CPC2 | Classify transcripts as coding or non-coding |

### 03 — Quantification
| Script | Tool | Description |
|--------|------|-------------|
| `salmon_indexing_quantification.sh` | Salmon | Index transcriptome and quantify expression per sample |

### 04 — Differential Expression
| Script | Tool | Description |
|--------|------|-------------|
| `deseq2_analysis.R` | DESeq2 | Differential expression with negative binomial model |
| `limma_voom_analysis.R` | limma-voom | Differential expression with precision weights |

> Both scripts use `filterByExpr` (edgeR) applied consistently across all tximport
> matrices, ensuring comparable results between the two methods.

### 05 — Genomic Annotation
| Script | Tool | Description |
|--------|------|-------------|
| `blast_database_search.sh` | BLAST+ | Build local DB and run BLASTn/BLASTp searches |

### 06 — Phylogenetics
| Script | Tool | Description |
|--------|------|-------------|
| `01_orthofinder_orthogroups.sh` | OrthoFinder | Infer orthogroups from protein FASTAs |
| `02_iqtree_phylogenetic_inference.sh` | IQ-TREE | Maximum likelihood tree with ModelFinder + UFBoot2 |
| `03_ani_analysis.sh` | Mash / PyANI / FastANI | Pairwise Average Nucleotide Identity |

### 07 — Variant Calling
| Script | Tool | Description |
|--------|------|-------------|
| `snp_calling_pipeline.sh` | BCFtools + FreeBayes | SNP calling for diploid and polyploid organisms |

### 08 — Utilities
| Script | Tool | Description |
|--------|------|-------------|
| `bowtie2_mapping_igv.sh` | Bowtie2 + SAMtools | Map reads, generate sorted BAM + coverage table for IGV |
| `blast_mismatch_tolerance_analysis.py` | Python | Parse BLAST outfmt 6 and report identity/mismatch statistics |

---

## Dependencies

All tools are installable via [Conda](https://docs.conda.io/) / [Mamba](https://mamba.readthedocs.io/).

```bash
conda install -c bioconda bbmap busco seqkit blast trinity transdecoder cd-hit
conda install -c bioconda salmon bowtie2 samtools bcftools freebayes fastani iqtree
conda install -c bioconda orthofinder mash
pip install pyani

# R packages (inside R):
BiocManager::install(c("tximport", "DESeq2", "edgeR", "limma"))
```

---

## Usage

Each script contains a **USER PARAMETERS** section at the top.
Edit the file paths and sample names before running:

```bash
# Example
bash 01_quality_control/bbduk_trimming.sh

Rscript 04_differential_expression/deseq2_analysis.R
```

---

## Author

**Ruan Vitor Santos Silva**
MSc in Bioinformatics — Federal University of Minas Gerais (UFMG)
ORCID: [0009-0006-7380-313X](https://orcid.org/0009-0006-7380-313X)
Email: ruanvitor.victor@gmail.com

---

## License

MIT License — free to use and adapt with attribution.
