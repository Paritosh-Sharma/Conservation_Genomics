# Stacked bar plot of species composition (Bracken estimates)
# Run from the project folder:  Rscript scripts/plot_taxonomy.R
source("scripts/common.R")

tax <- read_bracken()
tax$sample <- factor(tax$sample, levels = sample_order)
tax$group  <- metadata$group[match(tax$sample, metadata$sample)]

# Order species by their mean abundance so the legend is easy to read
species_order <- names(sort(tapply(tax$fraction, tax$species, mean), decreasing = TRUE))
tax$species   <- factor(tax$species, levels = species_order)

# Wide table: one row per species, one column per sample (percent)
wide <- reshape(tax[, c("sample", "species", "fraction")], idvar = "species",
                timevar = "sample", direction = "wide")
names(wide) <- sub("fraction.", "", names(wide), fixed = TRUE)
wide[is.na(wide)] <- 0
wide[, -1] <- round(100 * wide[, -1], 2)
write.table(wide, "results/bracken/species_percent_table.tsv", sep = "\t",
            quote = FALSE, row.names = FALSE)
print(wide, row.names = FALSE)

p <- ggplot(tax, aes(sample, fraction, fill = species)) +
  geom_col(width = 0.8) +
  facet_grid(. ~ group, scales = "free_x", space = "free_x") +
  scale_y_continuous(labels = function(x) paste0(100 * x, "%")) +
  scale_fill_brewer(palette = "Paired") +
  labs(title = "Species composition (Bracken)", x = NULL,
       y = "Share of classified reads", fill = "Species") +
  theme_bw() +
  theme(legend.text = element_text(face = "italic"))
ggsave("figures/taxonomy_barplot.png", p, width = 8, height = 5, dpi = 150)

cat("Saved figures/taxonomy_barplot.png and results/bracken/species_percent_table.tsv\n")
