# Compare Bracken estimates with the true composition of the simulated samples
# Run from the project folder:  Rscript scripts/compare_to_truth.R
source("scripts/common.R")

tax   <- read_bracken()
truth <- read.delim("data/truth_abundance.tsv", stringsAsFactors = FALSE)

truth$estimated <- 0
key_t <- paste(truth$sample, truth$species)
key_b <- paste(tax$sample, tax$species)
hit <- match(key_t, key_b)
truth$estimated[!is.na(hit)] <- tax$fraction[hit[!is.na(hit)]]

long <- rbind(
  data.frame(truth[, c("sample", "group", "species", "estimated")],
             true = truth$read_fraction, measure = "True share of READS"),
  data.frame(truth[, c("sample", "group", "species", "estimated")],
             true = truth$cell_fraction, measure = "True share of CELLS")
)

p <- ggplot(long, aes(100 * true, 100 * estimated, colour = species)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey50") +
  geom_point(size = 2.5) +
  facet_wrap(~ measure) +
  scale_colour_brewer(palette = "Paired") +
  labs(title = "Bracken estimate vs truth",
       subtitle = "Dashed line: perfect agreement",
       x = "True abundance (%)", y = "Bracken estimate (%)", colour = "Species") +
  theme_bw() +
  theme(legend.text = element_text(face = "italic"))
ggsave("figures/bracken_vs_truth.png", p, width = 10, height = 5, dpi = 150)

summary_tab <- aggregate(cbind(true_reads = read_fraction, true_cells = cell_fraction,
                               estimated) ~ species, data = truth, FUN = mean)
summary_tab[, -1] <- round(100 * summary_tab[, -1], 2)
print(summary_tab[order(-summary_tab$true_cells), ], row.names = FALSE)

cat("Saved figures/bracken_vs_truth.png\n")
