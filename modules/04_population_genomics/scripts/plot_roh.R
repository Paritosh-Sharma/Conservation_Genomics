# Inbreeding and runs of homozygosity (ROH)
# Run from the project folder:  Rscript scripts/plot_roh.R
# Reads results/roh/blackbuck.hom.indiv and results/roh/blackbuck.het
suppressPackageStartupMessages(library(ggplot2))
source("scripts/colours.R")

GENOME_KB <- 36000   # 12 + 10 + 8 + 6 Mb

roh <- read.table("results/roh/blackbuck.hom.indiv", header = TRUE, stringsAsFactors = FALSE)
roh$F_ROH      <- roh$KB / GENOME_KB
roh$population <- factor(add_population(roh$IID), levels = pop_order)

het <- read.table("results/roh/blackbuck.het", header = TRUE, stringsAsFactors = FALSE)
roh$F_het <- het$F[match(roh$IID, het$IID)]

print(aggregate(cbind(NSEG, KB, F_ROH, F_het) ~ population, data = roh, FUN = mean))
write.table(roh, "results/roh/froh_per_individual.txt", sep = "\t", quote = FALSE, row.names = FALSE)

p <- ggplot(roh, aes(population, F_ROH, colour = population)) +
  geom_jitter(width = 0.15, size = 2.5) +
  scale_colour_manual(values = pop_colours, guide = "none") +
  labs(title = "Genomic inbreeding (F_ROH)", x = NULL,
       y = "Fraction of genome in ROH") +
  theme_bw()
ggsave("figures/roh_froh.png", p, width = 6, height = 4, dpi = 150)

p <- ggplot(roh, aes(KB / 1000, NSEG, colour = population)) +
  geom_point(size = 2.5) +
  scale_colour_manual(values = pop_colours, labels = pop_labels) +
  labs(title = "Number of ROH vs total length of ROH",
       x = "Total length of ROH (Mb)", y = "Number of ROH", colour = "Population") +
  theme_bw()
ggsave("figures/roh_nseg_vs_length.png", p, width = 7, height = 5, dpi = 150)

p <- ggplot(roh, aes(F_het, F_ROH, colour = population)) +
  geom_point(size = 2.5) +
  scale_colour_manual(values = pop_colours, labels = pop_labels) +
  labs(title = "Two ways to measure inbreeding",
       x = "F from PLINK --het", y = "F_ROH", colour = "Population") +
  theme_bw()
ggsave("figures/roh_F_comparison.png", p, width = 7, height = 5, dpi = 150)

cat("Saved ROH figures to figures/\n")
