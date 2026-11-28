# Neighbour-joining tree from a PLINK distance matrix
# Run from the project folder:  Rscript scripts/plot_tree.R
# Reads results/tree/blackbuck.mdist and results/tree/blackbuck.mdist.id
suppressPackageStartupMessages(library(ape))
source("scripts/colours.R")

d   <- as.matrix(read.table("results/tree/blackbuck.mdist", header = FALSE))
ids <- read.table("results/tree/blackbuck.mdist.id", header = FALSE, stringsAsFactors = FALSE)
rownames(d) <- colnames(d) <- ids$V2

tree <- nj(as.dist(d))
write.tree(tree, "results/tree/blackbuck_nj.nwk")

tip_colours <- pop_colours[add_population(tree$tip.label)]

png("figures/nj_tree.png", width = 1800, height = 1800, res = 200)
plot(tree, type = "unrooted", tip.color = tip_colours, cex = 0.6, lab4ut = "axial",
     no.margin = TRUE)
legend("topleft", legend = pop_labels[pop_order], text.col = pop_colours[pop_order],
       bty = "n", cex = 0.8)
dev.off()

cat("Saved figures/nj_tree.png and results/tree/blackbuck_nj.nwk\n")
