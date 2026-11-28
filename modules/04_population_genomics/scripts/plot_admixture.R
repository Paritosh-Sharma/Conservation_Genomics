# ADMIXTURE bar plots and cross-validation error
# Run from the project folder:  Rscript scripts/plot_admixture.R
# Reads results/plink/blackbuck_pruned.fam,
#       results/admixture/blackbuck_pruned.K.Q and results/admixture/log_K*.out
suppressPackageStartupMessages(library(ggplot2))
source("scripts/colours.R")

fam <- read.table("results/plink/blackbuck_pruned.fam", header = FALSE, stringsAsFactors = FALSE)
samples    <- fam$V2
population <- add_population(samples)
Ks <- 2:5

# Cross-validation error: lower is better
cv <- do.call(rbind, lapply(Ks, function(K) {
  f <- sprintf("results/admixture/log_K%d.out", K)
  if (!file.exists(f)) return(NULL)
  line <- grep("CV error", readLines(f), value = TRUE)
  data.frame(K = K, cv_error = as.numeric(sub(".*: ", "", line)))
}))
print(cv)
p <- ggplot(cv, aes(K, cv_error)) +
  geom_line() + geom_point(size = 3) +
  labs(title = "ADMIXTURE cross-validation error", x = "K (number of clusters)", y = "CV error") +
  theme_bw()
ggsave("figures/admixture_cv_error.png", p, width = 5, height = 4, dpi = 150)

# Ancestry bar plots
long <- do.call(rbind, lapply(Ks, function(K) {
  f <- sprintf("results/admixture/blackbuck_pruned.%d.Q", K)
  if (!file.exists(f)) return(NULL)
  q <- read.table(f, header = FALSE)
  data.frame(sample     = rep(samples, K),
             population = rep(population, K),
             cluster    = rep(paste0("Cluster ", seq_len(K)), each = nrow(q)),
             proportion = unlist(q, use.names = FALSE),
             K          = paste0("K = ", K))
}))
sample_order    <- samples[order(factor(population, levels = pop_order), samples)]
long$sample     <- factor(long$sample, levels = sample_order)
long$population <- factor(long$population, levels = pop_order)

p <- ggplot(long, aes(sample, proportion, fill = cluster)) +
  geom_col(width = 1) +
  facet_grid(K ~ population, scales = "free_x", space = "free_x") +
  scale_fill_brewer(palette = "Set2") +
  labs(title = "ADMIXTURE ancestry proportions", x = NULL, y = "Ancestry proportion", fill = NULL) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 90, size = 6, vjust = 0.5),
        panel.spacing.x = unit(0.15, "lines"),
        legend.position = "bottom")
ggsave("figures/admixture_barplot.png", p, width = 10, height = 7, dpi = 150)

cat("Saved figures/admixture_cv_error.png and figures/admixture_barplot.png\n")
