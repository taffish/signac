#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
mode <- if (length(args)) args[[1]] else "all"
valid_modes <- c("identity", "runtime", "core", "fragments", "peaks", "qc", "plot", "buildtime", "all")
if (!(mode %in% valid_modes)) {
  stop("unknown smoke mode: ", mode)
}

suppressPackageStartupMessages({
  library(Signac)
  library(Seurat)
  library(GenomicRanges)
})

check_packages <- function() {
  expected <- c(Signac = "1.17.1")
  stopifnot(as.character(packageVersion("Signac")) == expected[["Signac"]])
  stopifnot(as.character(BiocManager::version()) == "3.23")
  packages <- c(
    "Seurat", "SeuratObject", "GenomeInfoDb", "GenomicRanges", "IRanges",
    "Rsamtools", "S4Vectors", "data.table", "dplyr", "future",
    "future.apply", "ggplot2", "patchwork", "sparseMatrixStats", "RSpectra",
    "ggforce", "ggrepel", "ggseqlogo", "SummarizedExperiment", "TFBSTools",
    "motifmatchr", "BSgenome", "shiny", "miniUI", "rtracklayer",
    "biovizBase", "Biostrings", "lsa", "MASS", "wrswoR", "fgsea"
  )
  missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
  if (length(missing)) {
    stop("missing R packages: ", paste(missing, collapse = ","))
  }
  functions <- c(
    "CreateChromatinAssay", "CreateFragmentObject", "FeatureMatrix", "ATACqc",
    "CallPeaks", "RunTFIDF", "RunSVD", "FindTopFeatures", "TSSEnrichment",
    "NucleosomeSignal", "CreateMotifMatrix", "AddMotifs", "Footprint",
    "LinkPeaks", "CoveragePlot", "RegionHeatmap", "GeneActivity"
  )
  missing_functions <- functions[
    !vapply(functions, exists, logical(1), where = asNamespace("Signac"), inherits = FALSE)
  ]
  if (length(missing_functions)) {
    stop("missing Signac functions: ", paste(missing_functions, collapse = ","))
  }
  commands <- c("macs2", "macs3", "fragtk", "bgzip", "tabix")
  if (any(Sys.which(commands) == "")) {
    stop("missing commands: ", paste(commands[Sys.which(commands) == ""], collapse = ","))
  }
}

load_example <- function() {
  example_env <- new.env(parent = emptyenv())
  data("atac_small", package = "Signac", envir = example_env)
  example_env$atac_small
}

run_identity <- function() {
  check_packages()
  macs_version <- system2("macs3", "--version", stdout = TRUE, stderr = TRUE)
  fragtk_version <- system2("fragtk", "--version", stdout = TRUE, stderr = TRUE)
  stopifnot(any(grepl("3.0.4", macs_version, fixed = TRUE)))
  stopifnot(any(grepl("1.6.0", fragtk_version, fixed = TRUE)))
  cat("signac_identity_ok\n")
}

run_runtime <- function() {
  info <- system2("signac-runtime-info", stdout = TRUE, stderr = TRUE)
  stopifnot(all(c(
    "R\t4.6.0",
    "Bioconductor\t3.23",
    "Signac\t1.17.1"
  ) %in% info))
  macs_version <- info[startsWith(info, "MACS3\t")]
  fragtk_version <- info[startsWith(info, "fragtk\t")]
  stopifnot(length(macs_version) == 1L, grepl("3.0.4", macs_version, fixed = TRUE))
  stopifnot(length(fragtk_version) == 1L, grepl("1.6.0", fragtk_version, fixed = TRUE))
  cat("signac_runtime_ok\n")
}

run_core <- function() {
  object <- load_example()
  stopifnot(inherits(object, "Seurat"), nrow(object) > 100, ncol(object) > 20)
  object <- FindTopFeatures(object, min.cutoff = "q10", verbose = FALSE)
  object <- RunTFIDF(object, verbose = FALSE)
  object <- RunSVD(object, n = 5, verbose = FALSE)
  stopifnot("lsi" %in% names(object@reductions))
  stopifnot(ncol(SeuratObject::Embeddings(object, reduction = "lsi")) == 5)
  cat("signac_core_ok\n")
}

run_fragments <- function() {
  object <- load_example()
  fragment_path <- system.file("extdata", "fragments.tsv.gz", package = "Signac")
  stopifnot(file.exists(fragment_path), file.exists(paste0(fragment_path, ".tbi")))
  fragments <- CreateFragmentObject(
    path = fragment_path,
    cells = head(colnames(object), 12),
    tolerance = 0.5,
    verbose = FALSE
  )
  matrix <- FeatureMatrix(
    fragments = fragments,
    features = head(granges(object), 24),
    cells = head(colnames(object), 12),
    process_n = 8,
    verbose = FALSE
  )
  stopifnot(nrow(matrix) == 24, ncol(matrix) == 12, sum(matrix) > 0)
  cat("signac_fragments_ok\n")
}

run_peaks <- function() {
  root <- tempfile("taf-signac-peaks-")
  dir.create(root)
  on.exit(unlink(root, recursive = TRUE, force = TRUE), add = TRUE)
  reads <- file.path(root, "reads.bed")
  con <- file(reads, open = "wt")
  for (i in 0:79) {
    start <- 100 + (i %% 20)
    writeLines(sprintf("chr1\t%d\t%d\tpeak_plus_%d\t255\t+", start, start + 36, i), con)
    writeLines(sprintf("chr1\t%d\t%d\tpeak_minus_%d\t255\t-", start + 8, start + 44, i), con)
  }
  for (i in 0:7) {
    start <- 650 + i * 20
    writeLines(sprintf("chr1\t%d\t%d\tbackground_%d\t255\t+", start, start + 36, i), con)
  }
  close(con)
  peaks <- CallPeaks(
    object = reads,
    macs2.path = Sys.which("macs2"),
    outdir = root,
    effective.genome.size = 1000,
    extsize = 50,
    shift = 0,
    additional.args = "--keep-dup all -B --nolambda -p 0.99",
    name = "smoke",
    cleanup = FALSE,
    verbose = FALSE
  )
  stopifnot(inherits(peaks, "GRanges"), length(peaks) > 0)
  stopifnot(file.exists(file.path(root, "smoke_peaks.narrowPeak")))
  cat("signac_peaks_ok\n")
}

run_qc <- function() {
  fragment_path <- system.file("extdata", "fragments.tsv.gz", package = "Signac")
  annotation <- GRanges(
    seqnames = "chr1",
    ranges = IRanges(start = 713900, end = 714100),
    strand = "+",
    gene_id = "smoke_gene",
    gene_name = "smoke_gene",
    gene_biotype = "protein_coding"
  )
  qc <- suppressWarnings(ATACqc(
    object = fragment_path,
    annotations = annotation,
    fragtk.path = Sys.which("fragtk"),
    verbose = FALSE
  ))
  stopifnot(is.data.frame(qc), nrow(qc) > 0)
  stopifnot(all(c("TSS_enrichment", "Nucleosome_signal", "total_fragments") %in% colnames(qc)))
  cat("signac_qc_ok\n")
}

run_plot <- function() {
  root <- tempfile("taf-signac-plot-")
  dir.create(root)
  on.exit(unlink(root, recursive = TRUE, force = TRUE), add = TRUE)
  object <- load_example()
  plot <- PeakPlot(object, region = "chr1-710000-715000")
  outfile <- file.path(root, "peak_plot.pdf")
  ggplot2::ggsave(outfile, plot = plot, width = 6, height = 3, units = "in")
  stopifnot(file.exists(outfile), file.info(outfile)$size > 1000)
  cat("signac_plot_ok\n")
}

if (mode == "identity") run_identity()
if (mode == "runtime") run_runtime()
if (mode == "core") run_core()
if (mode == "fragments") run_fragments()
if (mode == "peaks") run_peaks()
if (mode == "qc") run_qc()
if (mode == "plot") run_plot()
if (mode == "buildtime") {
  check_packages()
  run_core()
  cat("signac_buildtime_ok\n")
}
if (mode == "all") {
  run_identity()
  run_runtime()
  run_core()
  run_fragments()
  run_peaks()
  run_qc()
  run_plot()
  cat("signac_all_ok\n")
}
