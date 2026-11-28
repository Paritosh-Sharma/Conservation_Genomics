# Shared colours and population order, used by every plotting script
pop_order   <- c("WST", "COR", "NTH", "CST")
pop_colours <- c(WST = "#1b9e77", COR = "#e7298a", NTH = "#d95f02", CST = "#7570b3")
pop_labels  <- c(WST = "WST - Western grasslands",
                 COR = "COR - Corridor",
                 NTH = "NTH - Northern plains",
                 CST = "CST - Coastal sanctuary")

popmap <- read.table("data/popmap.txt", header = TRUE, stringsAsFactors = FALSE)
add_population <- function(ids) popmap$population[match(ids, popmap$sample)]

dir.create("figures", showWarnings = FALSE)
