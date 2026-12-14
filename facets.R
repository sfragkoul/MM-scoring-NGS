library(facets)

OUT <- "results/galaxy_training"

# Load SNP pileup
rcmat <- readSnpMatrix(
  file.path(OUT, "facets.snp_pileup.csv.gz")
)

# Sample preprocessing and initial segmentation
pre <- preProcSample(
  rcmat,
  gbuild = "hg19",
  cval = 50
)

# Segmentation
proc <- procSample(
  pre,
  cval = 500
)

# Allele-specific copy number model fitting
fit <- emcncf(proc)

# Extract purity and ploidy
summary <- data.frame(
  Purity = fit$purity,
  Ploidy = fit$ploidy
)

write.table(
  summary,
  file.path(OUT, "facets.summary.txt"),
  sep = "\t",
  row.names = FALSE,
  quote = FALSE
)

# Export copy number segments
write.table(
  fit$cncf,
  file.path(OUT, "facets.segments.tsv"),
  sep = "\t",
  row.names = FALSE,
  quote = FALSE
)

# Save intermediate and final R objects
saveRDS(pre, file.path(OUT, "facets.preprocessed.rds"))
saveRDS(proc, file.path(OUT, "facets.segmented.rds"))
saveRDS(fit, file.path(OUT, "facets.fit.rds"))