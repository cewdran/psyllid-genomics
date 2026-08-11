#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2) stop("Usage: 06_plot_small_rna_profiles.R LENGTH_COUNTS_TSV OUT_DIR")
suppressPackageStartupMessages({
  library(ggplot2)
  library(pheatmap)
})

counts <- read.delim(args[[1]], stringsAsFactors = FALSE)
out_dir <- args[[2]]
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

p <- ggplot(counts, aes(x = read_length, y = mapped_reads, color = reference_id, group = reference_id)) +
  geom_line() + geom_point() + facet_wrap(~sample_id, scales = "free_y") +
  scale_x_continuous(breaks = 15:32) + theme_bw() +
  labs(x = "Small-RNA length (nt)", y = "Mapped reads", color = "Reference")
ggsave(file.path(out_dir, "length_profiles.pdf"), p, width = 11, height = 8)

aggregate_counts <- aggregate(mapped_reads ~ sample_id + reference_id, counts, sum)
matrix_form <- xtabs(mapped_reads ~ reference_id + sample_id, aggregate_counts)
pdf(file.path(out_dir, "reference_heatmap.pdf"), width = 8, height = 7)
pheatmap(log10(matrix_form + 1), cluster_rows = TRUE, cluster_cols = TRUE)
dev.off()

