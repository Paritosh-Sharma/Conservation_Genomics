# Diversity and FST plots
# Run from the project folder:  Rscript scripts/plot_diversity.R
# Reads results/diversity/<POP>.windowed.pi, results/diversity/per_sample_counts.txt
#       and results/fst/pairwise_fst.txt
suppressPackageStartupMessages(library(ggplot2))
source("scripts/colours.R")

GENOME_KB <- 36000   # 12 + 10 + 8 + 6 Mb

# 1. Nucleotide diversity (pi) in 100-kb windows, per population
pi <- do.call(rbind, lapply(pop_order, function(pop) {
  f <- sprintf("results/diversity/%s.windowed.pi", pop)
  if (!file.exists(f)) return(NULL)
  d <- read.table(f, header = TRUE)
  d$population <- pop
  d
}))
pi$population <- factor(pi$population, levels = pop_order)
print(aggregate(PI ~ population, data = pi, FUN = mean))
p <- ggplot(pi, aes(population, PI, fill = population)) +
  geom_boxplot(outlier.size = 0.5) +
  scale_fill_manual(values = pop_colours, guide = "none") +
  labs(title = "Nucleotide diversity in 100-kb windows",
       x = NULL, y = expression("Nucleotide diversity (" * pi * ")")) +
  theme_bw()
ggsave("figures/diversity_pi.png", p, width = 6, height = 4, dpi = 150)

# 2. Heterozygous sites per kb, per individual (from bcftools stats PSC lines)
psc <- read.table("results/diversity/per_sample_counts.txt", header = FALSE, stringsAsFactors = FALSE)
het <- data.frame(sample = psc$V3, n_het = psc$V6)
het$het_per_kb <- het$n_het / GENOME_KB
het$population <- factor(add_population(het$sample), levels = pop_order)
p <- ggplot(het, aes(population, het_per_kb, colour = population)) +
  geom_jitter(width = 0.15, size = 2.5) +
  scale_colour_manual(values = pop_colours, guide = "none") +
  labs(title = "Individual heterozygosity", x = NULL, y = "Heterozygous sites per kb") +
  theme_bw()
ggsave("figures/diversity_heterozygosity.png", p, width = 6, height = 4, dpi = 150)

# 3. Pairwise FST heatmap
if (file.exists("results/fst/pairwise_fst.txt")) {
  fst <- read.table("results/fst/pairwise_fst.txt", header = FALSE,
                    col.names = c("pop1", "pop2", "fst"))
  both <- rbind(fst, data.frame(pop1 = fst$pop2, pop2 = fst$pop1, fst = fst$fst))
  both$pop1 <- factor(both$pop1, levels = pop_order)
  both$pop2 <- factor(both$pop2, levels = pop_order)
  p <- ggplot(both, aes(pop1, pop2, fill = fst)) +
    geom_tile(colour = "white") +
    geom_text(aes(label = sprintf("%.3f", fst)), size = 4) +
    scale_fill_gradient(low = "#fff7ec", high = "#b30000") +
    labs(title = "Pairwise FST (Weir & Cockerham)", x = NULL, y = NULL, fill = "FST") +
    theme_bw()
  ggsave("figures/fst_heatmap.png", p, width = 5.5, height = 4.5, dpi = 150)
}

cat("Saved diversity and FST figures to figures/\n")
