# Heatmap of antibiotic resistance genes: how much of each gene is in each sample
# Run from the project folder:  Rscript scripts/plot_amr.R
# Reads results/amr/contigs_card.tsv  (ABRicate output on the assembly)
#       results/binning/depth.txt     (contig depth per sample)
#       results/binning/bins/*.fa and results/binning/bin_summary.tsv
source("scripts/common.R")

amr <- read.delim("results/amr/contigs_card.tsv", check.names = FALSE, stringsAsFactors = FALSE)
names(amr)[1] <- "FILE"
if (nrow(amr) == 0) stop("No resistance genes found in results/amr/contigs_card.tsv")

depth <- read.delim("results/binning/depth.txt", check.names = FALSE, stringsAsFactors = FALSE)
bam_cols <- grep("\\.bam$", names(depth), value = TRUE)
sample_of <- sub("\\.sorted\\.bam$", "", basename(bam_cols))

# Which bin (and species) is each contig in?
contig_bin <- do.call(rbind, lapply(Sys.glob("results/binning/bins/*.fa"), function(f) {
  headers <- grep("^>", readLines(f), value = TRUE)
  data.frame(contig = sub("^>(\\S+).*", "\\1", headers),
             bin = sub("\\.fa$", "", basename(f)), stringsAsFactors = FALSE)
}))
bins <- read.delim("results/binning/bin_summary.tsv", stringsAsFactors = FALSE)
amr$bin <- contig_bin$bin[match(amr$SEQUENCE, contig_bin$contig)]
amr$bin_species <- bins$main_species[match(amr$bin, bins$bin)]
amr$label <- ifelse(is.na(amr$bin),
                    paste0(amr$GENE, "  [", amr$SEQUENCE, ", not binned]"),
                    paste0(amr$GENE, "  [", amr$bin, ": ", amr$bin_species, "]"))
amr$label <- make.unique(amr$label, sep = " #")

# Depth of the contig carrying each gene, in each sample
long <- do.call(rbind, lapply(seq_along(bam_cols), function(i) {
  data.frame(label = amr$label, resistance = amr$RESISTANCE, sample = sample_of[i],
             depth = depth[[bam_cols[i]]][match(amr$SEQUENCE, depth$contigName)])
}))
long$sample <- factor(long$sample, levels = sample_order)
long$group  <- metadata$group[match(long$sample, metadata$sample)]

write.table(amr[, c("SEQUENCE", "GENE", "%IDENTITY", "%COVERAGE", "RESISTANCE", "bin", "bin_species")],
            "results/amr/amr_genes_with_bins.tsv", sep = "\t", quote = FALSE, row.names = FALSE)

p <- ggplot(long, aes(sample, label, fill = depth)) +
  geom_tile(colour = "white") +
  facet_grid(. ~ group, scales = "free_x", space = "free_x") +
  scale_fill_gradient(low = "#fff7ec", high = "#b30000", trans = "log1p",
                      breaks = c(0, 1, 5, 10, 25, 50)) +
  labs(title = "Antibiotic resistance genes (CARD)",
       subtitle = "Colour: read depth of the contig carrying the gene",
       x = NULL, y = NULL, fill = "Depth") +
  theme_bw() +
  theme(axis.text.y = element_text(size = 7))
ggsave("figures/amr_heatmap.png", p, width = 10, height = max(4, 0.25 * nrow(amr) + 2),
       dpi = 150, limitsize = FALSE)

cat("Saved figures/amr_heatmap.png and results/amr/amr_genes_with_bins.tsv\n")
