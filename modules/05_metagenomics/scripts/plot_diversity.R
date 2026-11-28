# Alpha and beta diversity from Bracken species counts
# Run from the project folder:  Rscript scripts/plot_diversity.R
source("scripts/common.R")
suppressPackageStartupMessages(library(vegan))

tax <- read_bracken()

# Sample x species count matrix
counts <- xtabs(reads ~ sample + species, data = tax)
counts <- as.matrix(unclass(counts))[sample_order, , drop = FALSE]

# ---- Alpha diversity: diversity inside each sample ----
alpha <- data.frame(
  sample   = rownames(counts),
  group    = metadata$group[match(rownames(counts), metadata$sample)],
  richness = rowSums(counts > 0),
  shannon  = diversity(counts, index = "shannon"),
  simpson  = diversity(counts, index = "simpson")
)
print(alpha, row.names = FALSE)
write.table(alpha, "results/diversity/alpha_diversity.tsv", sep = "\t",
            quote = FALSE, row.names = FALSE)

alpha$group <- factor(alpha$group, levels = names(group_colours))
p <- ggplot(alpha, aes(group, shannon, colour = group)) +
  geom_point(size = 4) +
  scale_colour_manual(values = group_colours, guide = "none") +
  labs(title = "Alpha diversity", x = NULL, y = "Shannon index") +
  theme_bw()
ggsave("figures/alpha_diversity.png", p, width = 5, height = 4, dpi = 150)

# ---- Beta diversity: differences between samples ----
rel <- counts / rowSums(counts)
bray <- vegdist(rel, method = "bray")
print(round(as.matrix(bray), 3))
write.table(round(as.matrix(bray), 4), "results/diversity/bray_curtis.tsv",
            sep = "\t", quote = FALSE)

pcoa <- cmdscale(bray, k = 2, eig = TRUE)
var_pct <- round(100 * pcoa$eig[1:2] / sum(pcoa$eig[pcoa$eig > 0]), 1)
coords <- data.frame(sample = rownames(pcoa$points),
                     PCo1 = pcoa$points[, 1], PCo2 = pcoa$points[, 2])
coords$group <- factor(metadata$group[match(coords$sample, metadata$sample)],
                       levels = names(group_colours))

p <- ggplot(coords, aes(PCo1, PCo2, colour = group, label = sample)) +
  geom_point(size = 4) +
  geom_text(nudge_y = 0.03, show.legend = FALSE) +
  scale_colour_manual(values = group_colours) +
  labs(title = "Beta diversity (Bray-Curtis PCoA)",
       x = paste0("PCo1 (", var_pct[1], "%)"),
       y = paste0("PCo2 (", var_pct[2], "%)"), colour = "Group") +
  theme_bw()
ggsave("figures/beta_diversity_pcoa.png", p, width = 6, height = 5, dpi = 150)

# ---- PERMANOVA: do the groups differ in composition? ----
meta <- metadata[match(rownames(counts), metadata$sample), ]
set.seed(1)
print(adonis2(bray ~ group, data = meta, permutations = 999))

cat("Saved figures/alpha_diversity.png and figures/beta_diversity_pcoa.png\n")
