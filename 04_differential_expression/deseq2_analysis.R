# =============================================================================
# DESeq2 — Differential Expression Analysis from Salmon Quantification
# =============================================================================
# Description : Performs differential expression analysis using DESeq2, starting
#               from Salmon quant.sf files imported via tximport.
#               Includes low-expression filtering (edgeR::filterByExpr) applied
#               consistently across all tximport matrices before DESeq2 object
#               construction.
#
# Dependencies: BiocManager::install(c("tximport", "DESeq2", "edgeR"))
# Input       : Salmon quant.sf files + sample metadata
# Output      : CSV tables of up- and down-regulated transcripts
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

library(tximport)
library(DESeq2)
library(edgeR)

# ---------------------------------------------------------------------------
# USER PARAMETERS — edit these before running
# ---------------------------------------------------------------------------
dir_salmon   <- "path/to/salmon_quants"    # Directory containing sample subdirs

# List your sample names (must match Salmon output folder names)
samples <- c(
  "condition_A_rep1",
  "condition_A_rep2",
  "condition_A_rep3",
  "condition_B_rep1",
  "condition_B_rep2",
  "condition_B_rep3"
)

# Define biological condition for each sample (must match sample order above)
# "Condition_A" = treated/diseased/infected ; "Condition_B" = control/healthy
condition <- factor(c(rep("Condition_A", 3), rep("Condition_B", 3)))

# Fold-change threshold: log2FC > FC_THRESHOLD means FC > 2^FC_THRESHOLD
FC_THRESHOLD <- 2      # log2FC > 2  =>  FC > 4
PADJ_CUTOFF  <- 0.05
# ---------------------------------------------------------------------------

# --- Sample metadata ---
coldata <- data.frame(
  row.names = samples,
  condition = condition
)

# --- Import Salmon counts via tximport ---
files <- file.path(dir_salmon, samples, "quant.sf")
names(files) <- samples

# Map transcripts to genes using Trinity naming convention (TRINITY_DNx_cx_gx_ix)
tx_ids  <- read.table(files[1], header = TRUE)$Name
gene_ids <- sub("_i[0-9]+$", "", tx_ids)
tx2gene <- data.frame(TXNAME = tx_ids, GENEID = gene_ids)

txi <- tximport(
  files,
  type               = "salmon",
  tx2gene            = tx2gene,
  countsFromAbundance = "lengthScaledTPM"
)

# --- Filter low-expression transcripts (edgeR::filterByExpr) ---
# Applied to all three tximport matrices before DESeq2 construction
dge_temp <- DGEList(counts = txi$counts, group = condition)
keep <- filterByExpr(dge_temp)

txi$counts    <- txi$counts[keep, ]
txi$abundance <- txi$abundance[keep, ]
txi$length    <- txi$length[keep, ]

cat("Transcripts after low-expression filter:", sum(keep), "\n")

# --- Build DESeq2 object ---
dds <- DESeqDataSetFromTximport(txi, colData = coldata, design = ~ condition)

# --- Run DESeq2 ---
dds <- DESeq(dds)

# --- Extract results ---
# Contrast: Condition_A vs Condition_B
# Positive log2FC = higher in Condition_A
res <- results(dds, contrast = c("condition", "Condition_A", "Condition_B"))

res_up   <- subset(res, padj < PADJ_CUTOFF & log2FoldChange >  FC_THRESHOLD)
res_down <- subset(res, padj < PADJ_CUTOFF & log2FoldChange < -FC_THRESHOLD)

cat("UP in Condition_A:",   nrow(res_up),   "\n")
cat("UP in Condition_B:",   nrow(res_down), "\n")

# --- Export results ---
write.csv(as.data.frame(res_up),   file = "DESeq2_UP_Condition_A.csv")
write.csv(as.data.frame(res_down), file = "DESeq2_UP_Condition_B.csv")

cat("Results saved to DESeq2_UP_Condition_A.csv and DESeq2_UP_Condition_B.csv\n")

# --- Summary ---
summary(res)
