# Signac

Analyze single-cell chromatin accessibility with Signac and save the resulting R objects and plots.

> If you use TAFFISH in your research, please [cite the TAFFISH paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `signac` · `1.17.1-r2` · [Upstream](https://stuartlab.org/signac/) · [TAFFISH Hub](https://taffish.github.io/en/apps/signac/1.17.1-r2/)

**[Installation](#installation) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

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
