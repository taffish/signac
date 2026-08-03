signac 1.17.1-r2

Purpose:
  Run the complete Signac R package for single-cell chromatin and scATAC-seq
  analysis in a pinned R 4.6.0 / Bioconductor 3.23 runtime.

Usage:
  taf-signac Rscript analysis.R
  taf-signac signac-runtime-info
  TAFFISH_CONTAINER_BACKEND=docker TAFFISH_DOCKER_RUN_ARGS="-t" \
    taf-signac R --vanilla

Common R capabilities:
  CreateChromatinAssay  Create a chromatin assay from counts and ranges.
  FeatureMatrix         Quantify fragments over genomic features.
  FindTopFeatures       Select informative chromatin features.
  RunTFIDF / RunSVD     Normalize and compute latent semantic indexing.
  TSSEnrichment         Calculate transcription start site enrichment.
  NucleosomeSignal      Calculate per-cell nucleosome signal.
  ATACqc                Run fragtk QC on an indexed fragment file.
  CallPeaks             Call accessible peaks through bundled MACS3.
  AddMotifs             Add motif occurrences to a chromatin assay.
  Footprint             Compute transcription-factor footprinting profiles.
  LinkPeaks             Link peaks with gene expression.
  CoveragePlot          Plot regional chromatin accessibility coverage.

Packaged commands:
  R                     Run R; interactive use needs a backend TTY.
  Rscript               Run scripts using the complete upstream Signac API.
  signac-runtime-info   Print R, Bioconductor, Signac, and helper versions.
  macs2 / macs3         MACS3 3.0.4; macs2 is the name Signac searches for.
  fragtk                fragtk 1.6.0 for Signac ATACqc.
  bgzip / tabix         Compress and index fragment or genomic files.

Typical script start:
  suppressPackageStartupMessages({
    library(Signac)
    library(Seurat)
  })

Command-mode note:
  Signac has no upstream executable. Use an explicit runtime command:
    taf-signac Rscript analysis.R
  Do not use "taf-signac analysis.R"; the script is not an executable.
  Use "taf-signac signac-runtime-info" for exact installed versions.

Common inputs:
  count matrix          Sparse feature-by-cell counts.
  fragments.tsv.gz     bgzip-compressed, tabix-indexed fragment records.
  Seurat/R objects      Existing single-cell and chromatin assay objects.
  annotation/ranges     Gene and genomic coordinates for the chosen build.
  motifs/genome data    Build-matched user-provided sequence resources.

Common outputs:
  RDS objects           Serialized Seurat/Signac analysis state.
  tables                QC, peaks, differential accessibility, motifs, links.
  plots                 PDF, PNG, SVG, or interactive R visualizations.
  peak files            MACS3 outputs when CallPeaks is used.

References and databases:
  No production genome, annotation, motif collection, or model is embedded.
  Generic BSgenome support is installed, but species packages such as hg38,
  EnsDb, and JASPAR data must match the project and be supplied separately.
  Prepare those resources before a flow run; ordinary analysis is then offline.

Platform and resources:
  Native linux/amd64 and linux/arm64 are supported. Large fragment matrices,
  motif scans, and multimodal integration may require substantial RAM and CPU.
  Set future workers and other parallel settings explicitly in the R script.

Boundaries:
  This is a stable R analysis runtime, not a predefined scATAC-seq pipeline.
  Genome-build choices, QC thresholds, cell filtering, peak strategy, batch
  correction, annotation, and reporting remain explicit workflow decisions.
  MACS3 and fragtk are bundled because Signac calls them as external programs.

Documentation:
  https://stuartlab.org/signac/
  https://stuartlab.org/signac/articles/
  https://stuartlab.org/signac/reference/
  https://github.com/taffish/signac

Wrapper options:
  --help / --version    Show TAFFISH help or wrapper version.
  --compile             Print generated wrapper shell code.
  -- --help             Pass --help to the default Rscript command.

Notes:
  Smoke tests are offline and cover real TF-IDF/LSI, fragment quantification,
  MACS3 peak calling, fragtk QC, and plotting paths on tiny bundled data.
