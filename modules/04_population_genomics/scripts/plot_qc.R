# Quality-control plots for a VCF
# Run from the project folder:  Rscript scripts/plot_qc.R raw
#                          or:  Rscript scripts/plot_qc.R filtered
# Reads results/stats/<prefix>_qual.txt, <prefix>.imiss, <prefix>.idepth,
#       <prefix>.lmiss and <prefix>.frq
suppressPackageStartupMessages(library(ggplot2))
source("scripts/colours.R")

args   <- commandArgs(trailingOnly = TRUE)
prefix <- if (length(args) > 0) args[1] else "raw"
stats  <- file.path("results", "stats", prefix)

# 1. Variant quality (QUAL)
qual <- data.frame(QUAL = scan(paste0(stats, "_qual.txt"), quiet = TRUE))
p <- ggplot(qual, aes(QUAL)) +
  geom_histogram(bins = 60, fill = "grey40") +
  geom_vline(xintercept = 30, colour = "red", linetype = "dashed") +
  labs(title = paste("Variant quality:", prefix),
       subtitle = "Dashed line: QUAL = 30", x = "QUAL", y = "Number of variants") +
  theme_bw()
ggsave(paste0("figures/", prefix, "_qual.png"), p, width = 6, height = 4, dpi = 150)

# 2. Missing data per sample
imiss <- read.table(paste0(stats, ".imiss"), header = TRUE, stringsAsFactors = FALSE)
imiss$population <- add_population(imiss$INDV)
p <- ggplot(imiss, aes(reorder(INDV, F_MISS), F_MISS, fill = population)) +
  geom_col() +
  geom_hline(yintercept = 0.2, colour = "red", linetype = "dashed") +
  scale_fill_manual(values = pop_colours) +
  coord_flip() +
  labs(title = paste("Missing genotypes per sample:", prefix),
       x = NULL, y = "Fraction of genotypes missing") +
  theme_bw() + theme(axis.text.y = element_text(size = 6))
ggsave(paste0("figures/", prefix, "_missing_per_sample.png"), p, width = 6, height = 8, dpi = 150)

# 3. Mean depth per sample
idepth <- read.table(paste0(stats, ".idepth"), header = TRUE, stringsAsFactors = FALSE)
idepth$population <- add_population(idepth$INDV)
p <- ggplot(idepth, aes(reorder(INDV, MEAN_DEPTH), MEAN_DEPTH, fill = population)) +
  geom_col() +
  scale_fill_manual(values = pop_colours) +
  coord_flip() +
  labs(title = paste("Mean read depth per sample:", prefix), x = NULL, y = "Mean depth") +
  theme_bw() + theme(axis.text.y = element_text(size = 6))
ggsave(paste0("figures/", prefix, "_depth_per_sample.png"), p, width = 6, height = 8, dpi = 150)

# 4. Missing data per site
lmiss <- read.table(paste0(stats, ".lmiss"), header = TRUE, stringsAsFactors = FALSE)
p <- ggplot(lmiss, aes(F_MISS)) +
  geom_histogram(bins = 50, fill = "grey40") +
  geom_vline(xintercept = 0.1, colour = "red", linetype = "dashed") +
  labs(title = paste("Missing genotypes per site:", prefix),
       subtitle = "Dashed line: 10% missing", x = "Fraction missing", y = "Number of sites") +
  theme_bw()
ggsave(paste0("figures/", prefix, "_missing_per_site.png"), p, width = 6, height = 4, dpi = 150)

# 5. Minor allele frequency (vcftools --freq2: last two columns are the two allele frequencies)
frq <- read.table(paste0(stats, ".frq"), header = FALSE, skip = 1, fill = TRUE)
frq$MAF <- pmin(frq$V5, frq$V6)
p <- ggplot(frq, aes(MAF)) +
  geom_histogram(bins = 50, fill = "steelblue") +
  geom_vline(xintercept = 0.05, colour = "red", linetype = "dashed") +
  labs(title = paste("Minor allele frequency:", prefix),
       subtitle = "Dashed line: MAF = 0.05", x = "MAF", y = "Number of sites") +
  theme_bw()
ggsave(paste0("figures/", prefix, "_maf.png"), p, width = 6, height = 4, dpi = 150)

cat("Saved QC plots to figures/ with prefix", prefix, "\n")
