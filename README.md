# Signac

Analyze single-cell chromatin accessibility with Signac and save the resulting R objects and plots.

Signac is developed by the [Signac project](https://stuartlab.org/signac/). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `signac` · `1.17.1-r2`

📖 **Documentation** — Find installation instructions and package help on [TAFFISH Hub](https://taffish.github.io/en/apps/signac/1.17.1-r2/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/signac) and [GHCR](https://github.com/taffish/signac/pkgs/container/signac).

**[Installation](#installation) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

**R 4.6.0 and Bioconductor 3.23** include Signac 1.17.1. Run scripts with `Rscript` and `library(Signac)`, or choose `R` for the console. `signac-runtime-info` reports the installed versions.

| Purpose | Packages and versions |
| --- | --- |
| Core and objects | `Signac 1.17.1` · `Seurat 5.5.1` · `SeuratObject 5.4.0` · `Matrix 1.7-5` |
| Tracks and ranges | `Rsamtools 2.28.0` · `GenomicRanges 1.64.0` · `rtracklayer 1.72.0` · `biovizBase 1.60.0` · `Biostrings 2.80.1` |
| Annotations and statistics | `BSgenome 1.80.0` · `TFBSTools 1.50.0` · `motifmatchr 1.34.0` · `fgsea 1.38.0` |

Other commands include `fragtk` 1.6.0, `bgzip`, `tabix` and `macs3` 3.0.4. The name `macs2` points to `macs3`. Reference genomes and motif collections are separate. The application library supplies `MASS 7.3-66` and the system library also carries `MASS 7.3-65`.

**Other installed R packages**

- **A–C** — `abind 1.4-8`, `AnnotationDbi 1.74.0`, `AnnotationFilter 1.36.0`, `askpass 1.2.1`, `backports 1.5.1`, `base 4.6.0`, `base64enc 0.1-6`, `BH 1.90.0-1`, `Biobase 2.72.0`, `BiocGenerics 0.58.1`, `BiocIO 1.22.0`, `BiocManager 1.30.27`, `BiocParallel 1.46.0`, `BiocVersion 3.23.1`, `bit 4.6.0`, `bit64 4.8.2`, `bitops 1.1-0`, `blob 1.3.0`, `boot 1.3-32`, `bslib 0.11.0`, `cachem 1.1.0`, `caTools 1.18.4`, `checkmate 2.3.4`, `cigarillo 1.2.1`, `class 7.3-23`, `cli 3.6.6`, `cluster 2.1.8.2`, `codetools 0.2-20`, `colorspace 2.1-3`, `commonmark 2.0.0`, `compiler 4.6.0`, `cowplot 1.2.0`, `cpp11 0.5.5`, `crayon 1.5.3`, `crosstalk 1.2.2`, `curl 7.1.0`.
- **D–H** — `data.table 1.18.4`, `datasets 4.6.0`, `DBI 1.3.0`, `DelayedArray 0.38.2`, `deldir 2.0-4`, `dichromat 2.0-1`, `digest 0.6.39`, `DirichletMultinomial 1.54.0`, `dotCall64 1.2`, `dplyr 1.2.1`, `dqrng 0.4.1`, `ensembldb 2.36.1`, `evaluate 1.0.5`, `farver 2.1.2`, `fastDummies 1.7.6`, `fastmap 1.2.0`, `fastmatch 1.1-8`, `fitdistrplus 1.2-6`, `FNN 1.1.4.1`, `fontawesome 0.5.3`, `foreign 0.8-91`, `formatR 1.14`, `Formula 1.2-6`, `fs 2.1.0`, `futile.logger 1.4.9`, `futile.options 1.0.1`, `future 1.75.0`, `future.apply 1.20.2`, `generics 0.1.4`, `GenomeInfoDb 1.48.0`, `GenomicAlignments 1.48.0`, `GenomicFeatures 1.64.0`, `ggforce 0.5.0`, `ggplot2 4.0.3`, `ggrepel 0.9.8`, `ggridges 0.5.7`, `ggseqlogo 0.2.2`, `globals 0.19.1`, `glue 1.8.1`, `goftest 1.2-3`, `gplots 3.3.0`, `graphics 4.6.0`, `grDevices 4.6.0`, `grid 4.6.0`, `gridExtra 2.3.1`, `gtable 0.3.6`, `gtools 3.9.5`, `here 1.0.2`, `highr 0.12`, `Hmisc 5.2-6`, `htmlTable 2.5.0`, `htmltools 0.5.9`, `htmlwidgets 1.6.4`, `httpuv 1.6.17`, `httr 1.4.8`.
- **I–P** — `ica 1.0-3`, `igraph 2.3.3`, `IRanges 2.46.0`, `irlba 2.3.7`, `isoband 0.3.0`, `jquerylib 0.1.4`, `jsonlite 2.0.0`, `KEGGREST 1.52.2`, `KernSmooth 2.23-26`, `knitr 1.51`, `labeling 0.4.3`, `lambda.r 1.2.4`, `later 1.4.8`, `lattice 0.22-9`, `lazyeval 0.2.3`, `lifecycle 1.0.5`, `listenv 1.0.0`, `lmtest 0.9-40`, `lsa 0.73.4`, `magrittr 2.0.5`, `MASS 7.3-66`, `MatrixGenerics 1.24.0`, `matrixStats 1.5.0`, `memoise 2.0.1`, `methods 4.6.0`, `mgcv 1.9-4`, `mime 0.13`, `miniUI 0.1.2`, `nlme 3.1-169`, `nnet 7.3-20`, `openssl 2.4.2`, `otel 0.2.0`, `parallel 4.6.0`, `parallelly 1.48.0`, `patchwork 1.3.2`, `pbapply 1.7-4`, `pillar 1.11.1`, `pkgconfig 2.0.3`, `plotly 4.12.1`, `plyr 1.8.9`, `png 0.1-9`, `polyclip 1.10-7`, `progressr 1.0.0`, `promises 1.5.0`, `ProtGenerics 1.44.0`, `purrr 1.2.2`, `pwalign 1.8.0`.
- **Q–S** — `R6 2.6.1`, `RANN 2.6.2`, `rappdirs 0.3.4`, `RColorBrewer 1.1-3`, `Rcpp 1.1.2`, `RcppAnnoy 0.0.23`, `RcppArmadillo 15.4.2-1`, `RcppEigen 0.3.4.0.2`, `RcppHNSW 0.7.0`, `RcppProgress 0.4.2`, `RcppRoll 0.3.2`, `RcppTOML 0.2.3`, `RCurl 1.98-1.19`, `reshape2 1.4.5`, `restfulr 0.0.17`, `reticulate 1.46.0`, `Rhtslib 3.8.0`, `rjson 0.2.23`, `rlang 1.3.0`, `rmarkdown 2.31`, `ROCR 1.0-12`, `rpart 4.1.27`, `rprojroot 2.1.1`, `RSpectra 0.16-2`, `RSQLite 3.53.3`, `rstudioapi 0.19.0`, `Rtsne 0.17`, `S4Arrays 1.12.0`, `S4Vectors 0.50.1`, `S7 0.2.2`, `sass 0.4.10`, `scales 1.4.0`, `scattermore 1.2`, `sctransform 0.4.3`, `Seqinfo 1.2.0`, `seqLogo 1.78.0`, `shiny 1.14.0`, `sitmo 2.0.2`, `snow 0.4-4`, `SnowballC 0.7.1`, `sourcetools 0.1.7-2`, `sp 2.2-3`, `spam 2.11-4`, `SparseArray 1.12.2`, `sparseMatrixStats 1.24.0`, `spatial 7.3-18`, `spatstat.data 3.1-9`, `spatstat.explore 3.8-2`, `spatstat.geom 3.8-2`, `spatstat.random 3.5-1`, `spatstat.sparse 3.2-0`, `spatstat.univar 3.2-0`, `spatstat.utils 3.2-4`, `splines 4.6.0`, `stats 4.6.0`, `stats4 4.6.0`, `stringi 1.8.7`, `stringr 1.6.0`, `SummarizedExperiment 1.42.0`, `survival 3.8-6`, `sys 3.4.3`, `systemfonts 1.3.2`.
- **T–Z** — `tcltk 4.6.0`, `tensor 1.5.1`, `TFMPvalue 1.0.0`, `tibble 3.3.1`, `tidyr 1.3.2`, `tidyselect 1.2.1`, `tinytex 0.60`, `tools 4.6.0`, `tweenr 2.0.3`, `UCSC.utils 1.8.0`, `utf8 1.2.6`, `utils 4.6.0`, `uwot 0.2.4`, `VariantAnnotation 1.58.0`, `vctrs 0.7.3`, `viridisLite 0.4.3`, `withr 3.0.3`, `wrswoR 1.2.1`, `xfun 0.60`, `XML 3.99-0.23`, `xtable 1.8-8`, `XVector 0.52.0`, `yaml 2.3.12`, `zoo 1.9-0`.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`, `linux/arm64`.

```sh
taf update
taf install signac 1.17.1-r2
```

## Quick Start

Save the minimal R example below as `analysis.R` in a fresh writable directory. It uses the bundled `atac_small` dataset.

```sh
taf-signac-v1.17.1-r2 Rscript analysis.R
```

Open `lsi_depth_correlation.pdf` to review the depth correlations. The processed object is saved as `atac_small_signac.rds`.

## Usage

Use `Rscript` for an analysis file or `signac-runtime-info` to check the installed R and Signac versions.

Run a Signac analysis script:

```bash
taf-signac Rscript analysis.R
```

Inspect the packaged runtime:

```bash
taf-signac signac-runtime-info
```

Start an interactive R session from a real terminal:

```bash
TAFFISH_CONTAINER_BACKEND=docker \
TAFFISH_DOCKER_RUN_ARGS="-t" \
taf-signac R --vanilla
```

For Podman, use `TAFFISH_PODMAN_RUN_ARGS="-t"` instead. Scripted workflows
should use `Rscript` and do not need a TTY.

The bundled helper executables are also available through command mode:

```bash
taf-signac macs3 --version
taf-signac fragtk --version
taf-signac bgzip --help
taf-signac tabix --help
```

### Minimal R Example

```r
suppressPackageStartupMessages({
  library(Signac)
  library(Seurat)
})

data("atac_small", package = "Signac")

atac_small <- FindTopFeatures(atac_small, min.cutoff = "q10")
atac_small <- RunTFIDF(atac_small)
atac_small <- RunSVD(atac_small, n = 20)

saveRDS(atac_small, "atac_small_signac.rds")
pdf("lsi_depth_correlation.pdf")
print(DepthCor(atac_small))
dev.off()
```

For real scATAC-seq data, construct a `ChromatinAssay` with the appropriate
count matrix, genomic ranges, indexed fragment file, and genome annotation.
Follow the upstream vignettes for assay-specific workflows.

### Command Mode

The app uses the standard thin TAFFISH wrapper:

```taf
<taf-app:container:ghcr.io/taffish/signac:1.17.1-r2>
Rscript ::*ARGV*::
```

Automatic command mode makes explicit non-option-leading executables available:

```bash
taf-signac Rscript analysis.R
taf-signac R --vanilla
taf-signac signac-runtime-info
taf-signac macs3 --version
```

Do not use `taf-signac analysis.R`; an R script is not an executable inside the
container. Use `taf-signac Rscript analysis.R`.

`taf-signac -- --help` passes `--help` to the default `Rscript` command. It
does not display R package help. Use `help(package = "Signac")`, the installed
R documentation, or the upstream website for the Signac API.

### References And Optional Data

No production genome, annotation, motif database, or model is embedded in the
image. The generic `BSgenome` framework is installed, but species-specific
packages such as `BSgenome.Hsapiens.UCSC.hg38`, `EnsDb.Hsapiens.v86`, and
JASPAR data packages are not. They are large, release-specific, and must match
the genome build used for the experiment.

Provide reference FASTA/annotation files directly where supported, or make an
appropriate preinstalled R library available to the analysis. Production flows
should prepare reference packages before execution rather than install them
from the network during a run.

Ordinary analysis is offline once the script, fragment files, matrices, and
required genome/annotation/motif resources have been supplied.

### TAFFISH help

```sh
taf-signac-v1.17.1-r2 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/signac/1.17.1-r2/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

Common inputs include:

- sparse peak-by-cell or tile-by-cell count matrices
- bgzip-compressed, tabix-indexed fragment files
- Seurat objects and `ChromatinAssay` objects
- genomic annotations and gene-coordinate ranges
- motif position-frequency matrices and genome sequence packages
- R scripts containing project-specific analysis decisions

Outputs are controlled by the R script and commonly include:

- serialized Seurat/Signac objects (`.rds`)
- QC, clustering, differential-accessibility, motif, and linkage tables
- peak sets and MACS3 output files
- PDF, PNG, SVG, or interactive plots produced by R packages

The current working directory is mounted by TAFFISH, so use paths relative to
that directory or mount additional project storage through normal backend
runtime arguments.

## Technical Details

Release: [v1.17.1-r2](https://github.com/taffish/signac/tree/v1.17.1-r2) · [Package manifest](https://github.com/taffish/signac/blob/19d3b305a17308ab326b1c396b4a529f2560e524/taffish.toml) · Image: `ghcr.io/taffish/signac:1.17.1-r2`

<details>
<summary>Package overview</summary>

TAFFISH tool app for [Signac](https://stuartlab.org/signac/), an R package for
analysis and exploration of single-cell chromatin data, especially scATAC-seq.

</details>

<details>
<summary>Package Identity</summary>

- App name: `signac`
- Command: `taf-signac`
- TAFFISH version: `1.17.1-r2`
- App kind: `tool`
- Container image: `ghcr.io/taffish/signac:1.17.1-r2`
- R version: `4.6.0`
- Bioconductor version: `3.23`
- Upstream Signac version: `1.17.1`
- Upstream source: official GitHub tag `1.17.1`
- Upstream license: `MIT`
- TAFFISH app license: `Apache-2.0`

Signac `1.17.1` is pinned from its official GitHub release because the current
upstream release is newer than the last archived CRAN source package.

</details>

<details>
<summary>What This App Packages</summary>

Signac is an R package, not an upstream command-line program. This app exposes
the complete upstream R API through `Rscript` and `R`, and includes the
functional packages and external executables used by documented Signac
workflows:

- Signac `1.17.1`, Seurat, SeuratObject, and all required Imports
- motif support through TFBSTools, motifmatchr, BSgenome, Biostrings, and
  ggseqlogo
- visualization and interactive support through ggplot2, patchwork, ggforce,
  ggrepel, Shiny, and miniUI
- genomic annotation and interchange support through rtracklayer,
  biovizBase, SummarizedExperiment, and related Bioconductor packages
- MACS3 `3.0.4`, exposed as both `macs3` and the `macs2` executable name that
  Signac `CallPeaks()` searches for
- fragtk `1.6.0`, used by Signac `ATACqc()`
- `bgzip` and `tabix` for fragment-file preparation and inspection
- `signac-runtime-info` for machine-readable runtime auditing
- upstream documentation, citation, licenses, source provenance, and an
  installed R package manifest under `/opt/signac/share`

The Signac source archive is checked during the image build with SHA256:

```text
743e6994886a74ab1812992072bb99f823655f28e9741ddb0868455ee683c599
```

</details>

<details>
<summary>Scope</summary>

The packaged R API supports the upstream Signac analysis surface, including:

- creation and manipulation of chromatin assays and fragment objects
- feature quantification from indexed fragment files
- QC metrics such as TSS enrichment and nucleosome signal
- TF-IDF normalization, feature selection, LSI, and dimensional reduction
- peak calling through MACS3
- gene activity, peak-to-gene linkage, and differential accessibility
- motif matrices, motif enrichment, footprinting, and sequence-aware analysis
- integration with Seurat objects and multimodal single-cell analyses
- coverage plots, region heatmaps, peak plots, and other Signac visualizations

This app deliberately does not invent a partial `signac` pipeline CLI. Analysis
choices such as genome build, annotation, filtering thresholds, peak strategy,
motif collection, batch correction, and integration design belong in an R
script or a separately versioned taf-flow.

</details>

<details>
<summary>Platform, Resources, And Image Design</summary>

The image targets native `linux/amd64` and `linux/arm64`. Signac and its
compiled R dependencies, MACS3, and fragtk are built and checked independently
for both architectures.

The image is necessarily larger than a single native binary because it contains
a complete R/Bioconductor/Seurat analysis runtime plus a scientific Python
runtime for MACS3. Multi-stage construction removes downloaded archives,
compiler toolchains, package caches, R/Python headers, static objects, manual
pages, and other build-only material from the final scratch-based filesystem.

Large fragment files, peak matrices, motif scans, and Seurat integration can be
CPU- and memory-intensive. Set worker counts and future plans explicitly in R
scripts when resource limits matter.

</details>

<details>
<summary>Testing</summary>

Build-time checks are deliberately limited to package identity, helper
versions, the runtime manifest, and dynamic-library completeness. Independent
offline smoke tests carry the functional coverage and cover:

- exact Signac, R, and Bioconductor identity
- the machine-readable runtime manifest and bundled helper versions
- TF-IDF, feature selection, and LSI on package-bundled example data
- fragment indexing access and `FeatureMatrix()` quantification
- a tiny real `CallPeaks()` path through the bundled MACS3 executable
- a tiny real `ATACqc()` path through the bundled fragtk executable
- generation of a non-empty PDF with a Signac plotting function

The smoke suite does not establish biological correctness for a production
dataset, validate a chosen genome build, or replace assay-specific QC and
scientific review.

</details>

<details>
<summary>Boundaries</summary>

- The app exposes the complete upstream R package; it is not a predefined
  end-to-end scATAC-seq flow.
- Species-specific genome, annotation, and motif data are user supplied.
- Aligners, read preprocessing, cell calling, and report-generation flows are
  not bundled merely because they can occur before or after Signac.
- MACS3 and fragtk are included specifically because Signac invokes them as
  external executables in `CallPeaks()` and `ATACqc()`.
- Upstream development/test package `testthat` is not part of the runtime.

</details>

<details>
<summary>Upstream Resources</summary>

- Signac website: <https://stuartlab.org/signac/>
- Installation guide: <https://stuartlab.org/signac/articles/install.html>
- Tutorials and vignettes: <https://stuartlab.org/signac/articles/>
- Function reference: <https://stuartlab.org/signac/reference/>
- Source and issues: <https://github.com/stuart-lab/signac>
- Signac `1.17.1` release: <https://github.com/stuart-lab/signac/releases/tag/1.17.1>

</details>

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: MIT.

TAFFISH packaging code and documentation are distributed under `Apache-2.0`.
Upstream Signac is MIT-licensed. MACS3 is BSD-3-Clause and fragtk is MIT;
bundled R, Python, Rust, and Debian components retain their own licenses.
Upstream license files and the installed R package license manifest are kept in
the image.

Please cite:

Stuart T, Srivastava A, Madad S, Lareau CA, Satija R. Single-cell chromatin
state analysis with Signac. Nature Methods. 2021.
DOI: `10.1038/s41592-021-01282-5`; PMID: `34725479`.

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
