# =============================================================================
# limma-voom — Differential Expression Analysis from Salmon Quantification
# =============================================================================
# Description : Performs differential expression analysis using limma-voom as
#               an alternative/complement to DESeq2. Uses the same Salmon input
#               and the same filterByExpr filter, ensuring comparable results.
#               Recommended for datasets with small sample sizes or when
#               comparing limma and DESeq2 results.
#
# Dependencies: BiocManager::install(c("tximport", "edgeR", "limma"))
# Input       : Salmon quant.sf files (same as DESeq2 script)
# Output      : CSV tables of differentially expressed transcripts
# Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
# =============================================================================

library(tximport)
library(edgeR)
library(limma)

# ---------------------------------------------------------------------------
# USER PARAMETERS — keep consistent with deseq2_analysis.R
# ---------------------------------------------------------------------------
dir_salmon <- "path/to/salmon_quants"

samples <- c(
  "condition_A_rep1",
  "condition_A_rep2",
  "condition_A_rep3",
  "condition_B_rep1",
  "condition_B_rep2",
  "condition_B_rep3"
)

condition    <- factor(c(rep("Condition_A", 3), rep("Condition_B", 3)))
FC_THRESHOLD <- 2
PADJ_CUTOFF  <- 0.05
# ---------------------------------------------------------------------------

# --- Import Salmon data ---
files <- file.path(dir_salmon, samples, "quant.sf")
names(files) <- samples

txi <- tximport(files, type = "salmon", txOut = TRUE, dropInfReps = TRUE)

# --- Apply the same filter as DESeq2 (critical for comparability) ---
dge_temp <- DGEList(counts = txi$counts, group = condition)
keep <- filterByExpr(dge_temp)

txi$counts    <- txi$counts[keep, ]
txi$abundance <- txi$abundance[keep, ]
txi$length    <- txi$length[keep, ]

# Build DGEList from filtered data + TMM normalisation
dge <- DGEList(counts = txi$counts, group = condition)
dge <- calcNormFactors(dge)

cat("Transcripts after filter:", nrow(dge), "\n")

# --- Design matrix (no intercept — explicit group columns) ---
design <- model.matrix(~ 0 + condition)
colnames(design) <- levels(condition)   # "Condition_A", "Condition_B"

# --- voom transformation ---
v <- voom(dge, design, plot = TRUE)

# --- Fit linear model and contrasts ---
fit  <- lmFit(v, design)

cont.matrix <- makeContrasts(
  A_vs_B = Condition_A - Condition_B,
  levels = design
)

fit2 <- contrasts.fit(fit, cont.matrix)
fit2 <- eBayes(fit2)

# --- Extract results ---
res_limma <- topTable(fit2, coef = "A_vs_B", number = Inf, sort.by = "P")

res_up   <- subset(res_limma, adj.P.Val < PADJ_CUTOFF & logFC >  FC_THRESHOLD)
res_down <- subset(res_limma, adj.P.Val < PADJ_CUTOFF & logFC < -FC_THRESHOLD)

cat("UP in Condition_A:",   nrow(res_up),   "\n")
cat("UP in Condition_B:",   nrow(res_down), "\n")

# --- Export ---
write.csv(res_up,   file = "limma_UP_Condition_A.csv")
write.csv(res_down, file = "limma_UP_Condition_B.csv")

cat("Results saved to limma_UP_Condition_A.csv and limma_UP_Condition_B.csv\n")
