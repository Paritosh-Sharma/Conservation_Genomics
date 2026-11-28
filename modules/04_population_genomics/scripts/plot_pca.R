# PCA plots from PLINK output
# Run from the project folder:  Rscript scripts/plot_pca.R
# Reads results/pca/blackbuck.eigenvec and results/pca/blackbuck.eigenval
suppressPackageStartupMessages(library(ggplot2))
source("scripts/colours.R")

pca <- read.table("results/pca/blackbuck.eigenvec", header = FALSE, stringsAsFactors = FALSE)
colnames(pca) <- c("FID", "IID", paste0("PC", seq_len(ncol(pca) - 2)))
pca$population <- factor(add_population(pca$IID), levels = pop_order)

eigenval <- scan("results/pca/blackbuck.eigenval", quiet = TRUE)
# Share of the variance captured by the PCs that PLINK calculated (an approximation)
pve <- round(100 * eigenval / sum(eigenval), 1)

pca_plot <- function(x, y) {
  ggplot(pca, aes(.data[[x]], .data[[y]], colour = population)) +
    geom_point(size = 3, alpha = 0.85) +
    scale_colour_manual(values = pop_colours, labels = pop_labels) +
    labs(x = sprintf("%s (%.1f%%)", x, pve[as.integer(sub("PC", "", x))]),
         y = sprintf("%s (%.1f%%)", y, pve[as.integer(sub("PC", "", y))]),
         colour = "Population",
         title = "PCA of simulated blackbuck genotypes") +
    theme_bw()
}
ggsave("figures/pca_PC1_PC2.png", pca_plot("PC1", "PC2"), width = 7, height = 5, dpi = 150)
ggsave("figures/pca_PC2_PC3.png", pca_plot("PC2", "PC3"), width = 7, height = 5, dpi = 150)

scree <- data.frame(PC = seq_along(pve), pve = pve)
p <- ggplot(scree, aes(PC, pve)) +
  geom_col(fill = "grey40") +
  scale_x_continuous(breaks = scree$PC) +
  labs(title = "Scree plot", x = "Principal component", y = "% of variance (of PCs computed)") +
  theme_bw()
ggsave("figures/pca_scree.png", p, width = 6, height = 4, dpi = 150)

cat("Saved figures/pca_PC1_PC2.png, figures/pca_PC2_PC3.png and figures/pca_scree.png\n")
