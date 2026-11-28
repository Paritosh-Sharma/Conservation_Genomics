# Diet from dung: lysate composition, plant diet, FOO/RRA, seasons, truth check
# Run from the dung_diet/ project folder:  Rscript scripts/diet_profile.R
# Reads data/metadata.tsv, data/reference_info.tsv,
#       results/kraken/<sample>.kreport and results/bracken/<sample>.bracken
suppressPackageStartupMessages({
  library(ggplot2)
  library(vegan)
})

meta <- read.delim("data/metadata.tsv", stringsAsFactors = FALSE)
ref  <- read.delim("data/reference_info.tsv", stringsAsFactors = FALSE)
dir.create("figures", showWarnings = FALSE)
dir.create("results/diet", showWarnings = FALSE, recursive = TRUE)

samples   <- meta$sample[meta$type == "sample"]
blank     <- meta$sample[meta$type == "blank"]
MIN_SHARE <- 0.01   # a food is "present" if it makes up at least 1% of plant reads

# ---------------------------------------------------------------------------
# 1. What is in a dung lysate? (from the Kraken2 reports)
# ---------------------------------------------------------------------------
read_kreport <- function(s) {
  k <- read.delim(file.path("results/kraken", paste0(s, ".kreport")), header = FALSE,
                  quote = "", strip.white = TRUE, stringsAsFactors = FALSE)
  names(k)[1:6] <- c("pct", "clade_reads", "direct_reads", "rank", "taxid", "name")
  k
}
groups <- c(Plants = 33090, Bacteria = 2, Archaea = 2157, Mammals = 40674)

lysate <- do.call(rbind, lapply(c(samples, blank), function(s) {
  k <- read_kreport(s)
  total <- sum(k$clade_reads[k$taxid %in% c(0, 1)])
  n <- sapply(groups, function(t) sum(k$clade_reads[k$taxid == t]))
  data.frame(sample = s, group = c(names(groups), "Unclassified", "Other"),
             reads = c(n, sum(k$clade_reads[k$taxid == 0]),
                       total - sum(n) - sum(k$clade_reads[k$taxid == 0])),
             total = total)
}))
lysate$percent <- round(100 * lysate$reads / lysate$total, 2)
wide <- reshape(lysate[, c("sample", "group", "percent")], idvar = "sample",
                timevar = "group", direction = "wide")
names(wide) <- sub("percent.", "", names(wide), fixed = TRUE)
cat("\n== What is in each dung lysate (% of read pairs, after host removal) ==\n")
print(wide, row.names = FALSE)
write.table(wide, "results/diet/lysate_composition.tsv", sep = "\t", quote = FALSE, row.names = FALSE)

lysate$sample <- factor(lysate$sample, levels = c(samples, blank))
p <- ggplot(lysate, aes(sample, percent, fill = group)) +
  geom_col() +
  scale_fill_brewer(palette = "Set2") +
  labs(title = "What is in a dung lysate?", x = NULL, y = "% of read pairs", fill = NULL) +
  theme_bw() + theme(axis.text.x = element_text(angle = 90, vjust = 0.5))
ggsave("figures/dung_lysate_composition.png", p, width = 8, height = 4.5, dpi = 150)

# ---------------------------------------------------------------------------
# 2. Plant reads per sample (from Bracken species estimates)
# ---------------------------------------------------------------------------
plant_taxids <- ref$taxid[ref$group %in% c("plant", "contaminant")]
read_plants <- function(s) {
  d <- read.delim(file.path("results/bracken", paste0(s, ".bracken")), stringsAsFactors = FALSE)
  d <- d[d$taxonomy_id %in% plant_taxids, ]
  setNames(d$new_est_reads, d$name)
}
plant_list <- lapply(c(samples, blank), read_plants)
names(plant_list) <- c(samples, blank)
all_plants <- sort(unique(unlist(lapply(plant_list, names))))
counts <- t(sapply(plant_list, function(x) {
  v <- setNames(rep(0, length(all_plants)), all_plants)
  v[names(x)] <- x
  v
}))

# ---------------------------------------------------------------------------
# 3. Remove contamination using the extraction blank
# ---------------------------------------------------------------------------
cat("\n== Plant reads in the extraction blank ==\n")
print(counts[blank, counts[blank, ] > 0, drop = FALSE])

clean <- counts[samples, , drop = FALSE]
for (s in samples) clean[s, ] <- pmax(clean[s, ] - counts[blank, ], 0)  # subtract the blank
prop <- clean / rowSums(clean)
prop[prop < MIN_SHARE] <- 0                                              # drop traces
prop <- prop[, colSums(prop) > 0, drop = FALSE]
prop <- prop / rowSums(prop)

removed <- setdiff(all_plants, colnames(prop))
cat("\nRemoved as contamination or traces:", if (length(removed)) paste(removed, collapse = ", ") else "none", "\n")
write.table(round(100 * prop, 2), "results/diet/diet_species_percent.tsv", sep = "\t", quote = FALSE)

# ---------------------------------------------------------------------------
# 4. FOO and RRA, per season, at species and genus level
# ---------------------------------------------------------------------------
season <- meta$season[match(samples, meta$sample)]
foo_rra <- function(pr) {
  do.call(rbind, lapply(unique(season), function(se) {
    x <- pr[season == se, , drop = FALSE]
    data.frame(season = se, taxon = colnames(x),
               FOO = round(100 * colMeans(x > 0), 1),
               RRA = round(100 * colMeans(x), 1))
  }))
}
genus_prop <- t(rowsum(t(prop), sub(" .*", "", colnames(prop))))

sp <- foo_rra(prop)
sp$common_name <- ref$common_name[match(sp$taxon, ref$species)]
ge <- foo_rra(genus_prop)
sp <- sp[order(sp$season, -sp$RRA), ]
ge <- ge[order(ge$season, -ge$RRA), ]
cat("\n== Diet by species: FOO (% of samples) and RRA (% of plant reads) ==\n")
print(sp[sp$FOO > 0, ], row.names = FALSE)
cat("\n== Diet by genus ==\n")
print(ge[ge$FOO > 0, ], row.names = FALSE)
write.table(sp, "results/diet/foo_rra_species.tsv", sep = "\t", quote = FALSE, row.names = FALSE)
write.table(ge, "results/diet/foo_rra_genus.tsv", sep = "\t", quote = FALSE, row.names = FALSE)

# Diet bar plot
long <- data.frame(sample = rep(rownames(prop), ncol(prop)),
                   plant  = rep(colnames(prop), each = nrow(prop)),
                   share  = as.vector(prop))
long$season <- meta$season[match(long$sample, meta$sample)]
long$site   <- meta$site[match(long$sample, meta$sample)]
long$panel  <- paste(long$season, long$site, sep = " / ")
p <- ggplot(long[long$share > 0, ], aes(sample, share, fill = plant)) +
  geom_col(width = 0.85) +
  facet_grid(. ~ panel, scales = "free_x", space = "free_x") +
  scale_y_continuous(labels = function(x) paste0(100 * x, "%")) +
  labs(title = "Blackbuck diet from dung (simulated)", x = NULL,
       y = "Share of plant reads", fill = "Plant") +
  theme_bw() + theme(legend.text = element_text(face = "italic"))
ggsave("figures/dung_diet_barplot.png", p, width = 11, height = 5.5, dpi = 150)

# ---------------------------------------------------------------------------
# 5. Does diet differ between seasons?
# ---------------------------------------------------------------------------
bray <- vegdist(prop, method = "bray")
pcoa <- cmdscale(bray, k = 2, eig = TRUE)
var_pct <- round(100 * pcoa$eig[1:2] / sum(pcoa$eig[pcoa$eig > 0]), 1)
pts <- data.frame(sample = rownames(prop), PCo1 = pcoa$points[, 1], PCo2 = pcoa$points[, 2],
                  season = season, site = meta$site[match(rownames(prop), meta$sample)])
p <- ggplot(pts, aes(PCo1, PCo2, colour = season, shape = site, label = sample)) +
  geom_point(size = 4) + geom_text(nudge_y = 0.03, show.legend = FALSE) +
  labs(title = "Diet composition (Bray-Curtis PCoA)",
       x = paste0("PCo1 (", var_pct[1], "%)"), y = paste0("PCo2 (", var_pct[2], "%)")) +
  theme_bw()
ggsave("figures/dung_diet_pcoa.png", p, width = 6.5, height = 5, dpi = 150)

set.seed(1)
cat("\n== PERMANOVA: diet ~ season ==\n")
print(adonis2(bray ~ season, data = data.frame(season = season), permutations = 999))

# ---------------------------------------------------------------------------
# 6. Compare with the truth (only possible because the data are simulated)
# ---------------------------------------------------------------------------
if (file.exists("data/truth_composition.tsv")) {
  truth <- read.delim("data/truth_composition.tsv", stringsAsFactors = FALSE)
  truth <- truth[truth$group == "plant" & truth$sample %in% samples, ]
  truth$plant_share <- as.numeric(truth$plant_share)
  grid <- expand.grid(sample = samples,
                      species = union(unique(truth$species), colnames(prop)),
                      stringsAsFactors = FALSE)
  grid$true <- truth$plant_share[match(paste(grid$sample, grid$species),
                                       paste(truth$sample, truth$species))]
  grid$true[is.na(grid$true)] <- 0
  grid$estimated <- mapply(function(s, sp) if (sp %in% colnames(prop)) prop[s, sp] else 0,
                           grid$sample, grid$species)
  grid <- grid[grid$true > 0 | grid$estimated > 0, ]
  p <- ggplot(grid, aes(100 * true, 100 * estimated, colour = species)) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey50") +
    geom_point(size = 2.5) +
    labs(title = "Estimated vs true diet", subtitle = "Dashed line: perfect agreement",
         x = "True share of plant reads (%)", y = "Estimated share (%)", colour = "Plant") +
    theme_bw() + theme(legend.text = element_text(face = "italic"))
  ggsave("figures/dung_diet_vs_truth.png", p, width = 8, height = 5.5, dpi = 150)
}

cat("\nSaved tables to results/diet/ and figures to figures/dung_*.png\n")
