# Shared settings for all plotting scripts in the Metagenomics module
suppressPackageStartupMessages(library(ggplot2))

metadata <- read.delim("data/metadata.tsv", stringsAsFactors = FALSE)
sample_order  <- metadata$sample
group_colours <- c(healthy = "#1b9e77", antibiotic = "#d95f02")

dir.create("figures", showWarnings = FALSE)

# Read all Bracken species tables into one long data frame
read_bracken <- function(dir = "results/bracken") {
  do.call(rbind, lapply(sample_order, function(s) {
    f <- file.path(dir, paste0(s, ".bracken"))
    if (!file.exists(f)) stop("Missing file: ", f)
    d <- read.delim(f, stringsAsFactors = FALSE)
    data.frame(sample   = s,
               species  = d$name,
               reads    = d$new_est_reads,
               fraction = d$fraction_total_reads,
               stringsAsFactors = FALSE)
  }))
}
