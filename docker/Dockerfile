ARG R_BASE_IMAGE=docker.io/library/r-base:4.6.0@sha256:0ec3cb35c54eb903295bd83b8c20a4e2f1e848e24de967e5077209783b830ce7
ARG PYTHON_BASE_IMAGE=docker.io/library/python:3.10-slim-bookworm@sha256:9643927a6fc74bd81b0f1bbb5cce3cb4a491f46b4c5dbee770f28e575f180015
ARG RUST_BASE_IMAGE=docker.io/library/rust:1.88-slim-bookworm@sha256:38bc5a86d998772d4aec2348656ed21438d20fcdce2795b56ca434cf21430d89

FROM ${PYTHON_BASE_IMAGE} AS macs-builder

ARG MACS3_VERSION=3.0.4
ARG MACS3_SDIST_URL=https://files.pythonhosted.org/packages/d5/fc/7c5e99b12260372918521d52e3749b14ffc277b092a959bbe04550425e49/macs3-3.0.4.tar.gz
ARG MACS3_SDIST_SHA256=1c2c9cc219d136b026b5e517dcbc518c3f76b9c864b8b52f00c7902f11070aef

ENV DEBIAN_FRONTEND=noninteractive
ENV PIP_DISABLE_PIP_VERSION_CHECK=1
ENV PIP_NO_CACHE_DIR=1
ENV PIP_DEFAULT_TIMEOUT=120
ENV PIP_RETRIES=5
ENV PYTHONNOUSERSITE=1

RUN set -eux; \
    for attempt in 1 2 3 4 5; do \
      if apt-get -o Acquire::Retries=5 update \
       && apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
            bash \
            build-essential \
            ca-certificates \
            curl \
            libc-bin \
            libgomp1 \
            zlib1g-dev; then \
        break; \
      fi; \
      if [ "${attempt}" = "5" ]; then exit 1; fi; \
      apt-get clean; \
      rm -rf /var/lib/apt/lists/*; \
      sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    python -m venv /opt/macs3/venv

ENV PATH=/opt/macs3/venv/bin:${PATH}
ENV LD_LIBRARY_PATH=/opt/macs3/venv/lib/python3.10/site-packages/numpy.libs:/opt/macs3/venv/lib/python3.10/site-packages/scipy.libs:/opt/macs3/venv/lib/python3.10/site-packages/scikit_learn.libs

WORKDIR /tmp/macs3-build

RUN set -eux; \
    python -m pip install --upgrade \
      "pip==26.1.1" \
      "setuptools==82.0.1" \
      "wheel==0.47.0"; \
    python -m pip install \
      "Cython==3.0.12" \
      "numpy==1.26.4" \
      "scipy==1.13.1" \
      "scikit-learn==1.5.2" \
      "hmmlearn==0.3.3" \
      "cykhash==2.0.1"; \
    curl --retry 5 --retry-delay 2 --retry-all-errors -fsSL \
      "${MACS3_SDIST_URL}" -o macs3.tar.gz; \
    echo "${MACS3_SDIST_SHA256}  macs3.tar.gz" | sha256sum -c -; \
    mkdir source; \
    tar -xzf macs3.tar.gz -C source --strip-components=1; \
    python -m pip install --no-build-isolation --no-deps ./source; \
    python -m pip check; \
    mkdir -p /opt/macs3/share/doc/macs3 /opt/macs3/share/licenses/macs3; \
    cp -a source/README.md source/ChangeLog source/pyproject.toml \
      /opt/macs3/share/doc/macs3/; \
    cp -a source/LICENSE /opt/macs3/share/licenses/macs3/LICENSE; \
    python -m pip freeze --all | sort > /opt/macs3/share/doc/macs3/python-packages.txt; \
    { \
      printf 'name=MACS3\n'; \
      printf 'version=%s\n' "${MACS3_VERSION}"; \
      printf 'source=%s\n' "${MACS3_SDIST_URL}"; \
      printf 'source_sha256=%s\n' "${MACS3_SDIST_SHA256}"; \
      printf 'repo=https://github.com/macs3-project/MACS\n'; \
    } > /opt/macs3/share/doc/macs3/source.txt; \
    ln -s macs3 /opt/macs3/venv/bin/macs2; \
    macs3 --version 2>&1 | grep -F "${MACS3_VERSION}" >/dev/null; \
    macs2 --help 2>&1 | grep -F 'callpeak' >/dev/null; \
    python -c 'import importlib.metadata as md; import MACS3, numpy, scipy, sklearn, hmmlearn, cykhash; assert md.version("MACS3") == "3.0.4"'; \
    find /opt/macs3/venv -type f -name '*.so' -print0 | xargs -0 -r ldd > /tmp/macs3-ldd.txt; \
    if grep -F 'not found' /tmp/macs3-ldd.txt; then exit 1; fi; \
    rm -rf /tmp/macs3-build /root/.cache; \
    find /opt/macs3/venv -type d -name '__pycache__' -prune -exec rm -rf '{}' +; \
    find /opt/macs3/venv -type f \( -name '*.pyc' -o -name '*.a' -o -name '*.o' \) -delete; \
    find /opt/macs3/venv -type d \( -name include -o -name headers \) -prune -exec rm -rf '{}' +

FROM ${RUST_BASE_IMAGE} AS fragtk-builder

ARG FRAGTK_VERSION=1.6.0
ARG FRAGTK_URL=https://static.crates.io/crates/fragtk/fragtk-1.6.0.crate
ARG FRAGTK_SHA256=93e2ee8c55391402cdb82f3a04768f7a2e7342d59590d2adfea4e079079cb3a2

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      build-essential \
      ca-certificates \
      cmake \
      curl; \
    rm -rf /var/lib/apt/lists/*; \
    curl --retry 5 --retry-delay 2 --retry-all-errors -fsSL \
      "${FRAGTK_URL}" -o /tmp/fragtk.crate; \
    echo "${FRAGTK_SHA256}  /tmp/fragtk.crate" | sha256sum -c -; \
    mkdir -p /tmp/fragtk-source /opt/fragtk/bin /opt/fragtk/share/doc/fragtk /opt/fragtk/share/licenses/fragtk; \
    tar -xzf /tmp/fragtk.crate -C /tmp/fragtk-source --strip-components=1; \
    cargo build --locked --release --manifest-path /tmp/fragtk-source/Cargo.toml; \
    install -m 0755 /tmp/fragtk-source/target/release/fragtk /opt/fragtk/bin/fragtk; \
    install -m 0644 /tmp/fragtk-source/README.md /tmp/fragtk-source/CHANGELOG.md \
      /opt/fragtk/share/doc/fragtk/; \
    install -m 0644 /tmp/fragtk-source/LICENSE /opt/fragtk/share/licenses/fragtk/LICENSE; \
    { \
      printf 'name=fragtk\n'; \
      printf 'version=%s\n' "${FRAGTK_VERSION}"; \
      printf 'source=%s\n' "${FRAGTK_URL}"; \
      printf 'source_sha256=%s\n' "${FRAGTK_SHA256}"; \
      printf 'repo=https://github.com/stuart-lab/fragtk\n'; \
    } > /opt/fragtk/share/doc/fragtk/source.txt; \
    /opt/fragtk/bin/fragtk --version 2>&1 | grep -F "${FRAGTK_VERSION}" >/dev/null; \
    rm -rf /tmp/fragtk.crate /tmp/fragtk-source /usr/local/cargo/registry /usr/local/cargo/git

FROM ${R_BASE_IMAGE} AS r-builder

ARG BIOCONDUCTOR_VERSION=3.23
ARG R_VERSION=4.6.0
ARG SIGNAC_VERSION=1.17.1
ARG SIGNAC_TAG=1.17.1
ARG SIGNAC_COMMIT=12d1ff82774890b08e55b3101f36fab83e674b88
ARG SIGNAC_URL=https://github.com/stuart-lab/signac/archive/refs/tags/1.17.1.tar.gz
ARG SIGNAC_SHA256=743e6994886a74ab1812992072bb99f823655f28e9741ddb0868455ee683c599

LABEL maintainer="taffish@163.com"

ENV DEBIAN_FRONTEND=noninteractive
ENV BIOCONDUCTOR_VERSION=${BIOCONDUCTOR_VERSION}
ENV R_VERSION=${R_VERSION}
ENV SIGNAC_VERSION=${SIGNAC_VERSION}
ENV R_LIBS_SITE=/opt/signac/R/library
ENV MAKEFLAGS=-j2

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN set -eux; \
    for attempt in 1 2 3 4 5; do \
      if apt-get -o Acquire::Retries=5 update \
       && apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
            ca-certificates \
            curl \
            file \
            libcurl4-openssl-dev \
            libfontconfig1-dev \
            libfreetype-dev \
            libglpk-dev \
            libgsl-dev \
            libhdf5-dev \
            libpng-dev \
            libssl-dev \
            libuv1-dev \
            libxml2-dev \
            libxt-dev \
            tabix; then \
        break; \
      fi; \
      if [ "${attempt}" = "5" ]; then exit 1; fi; \
      apt-get clean; \
      rm -rf /var/lib/apt/lists/*; \
      sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/*; \
    mkdir -p "${R_LIBS_SITE}"

RUN Rscript -e 'options(timeout = 1200, repos = c(CRAN = "https://cloud.r-project.org")); install.packages("BiocManager", lib = Sys.getenv("R_LIBS_SITE"), quiet = TRUE); BiocManager::install(version = Sys.getenv("BIOCONDUCTOR_VERSION"), ask = FALSE, update = FALSE); stopifnot(as.character(BiocManager::version()) == Sys.getenv("BIOCONDUCTOR_VERSION"))'

RUN Rscript -e 'options(timeout = 1200); repos <- BiocManager::repositories(version = Sys.getenv("BIOCONDUCTOR_VERSION")); options(repos = repos); pkgs <- c("GenomeInfoDb","GenomicRanges","IRanges","Rsamtools","S4Vectors","SeuratObject","data.table","dplyr","future","future.apply","ggplot2","rlang","pbapply","tidyr","patchwork","BiocGenerics","stringi","fastmatch","RcppRoll","scales","Rcpp","tidyselect","vctrs","lifecycle","sparseMatrixStats","RSpectra","Seurat","ggforce","ggrepel","ggseqlogo","SummarizedExperiment","TFBSTools","motifmatchr","BSgenome","shiny","miniUI","rtracklayer","biovizBase","Biostrings","lsa","MASS","wrswoR","fgsea"); BiocManager::install(pkgs, version = Sys.getenv("BIOCONDUCTOR_VERSION"), ask = FALSE, update = FALSE, dependencies = c("Depends","Imports","LinkingTo"), Ncpus = 2); missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]; if (length(missing)) stop("missing functional dependencies: ", paste(missing, collapse = ","))'

RUN set -eux; \
    curl --retry 5 --retry-delay 2 --retry-all-errors -fsSL \
      "${SIGNAC_URL}" -o /tmp/signac.tar.gz; \
    echo "${SIGNAC_SHA256}  /tmp/signac.tar.gz" | sha256sum -c -; \
    mkdir -p /tmp/signac-source /opt/signac/share/doc/signac/vignettes \
      /opt/signac/share/licenses/signac /opt/signac/share/testdata /opt/signac/bin; \
    tar -xzf /tmp/signac.tar.gz -C /tmp/signac-source --strip-components=1; \
    R CMD INSTALL --library="${R_LIBS_SITE}" /tmp/signac-source; \
    install -m 0644 /tmp/signac-source/README.md /tmp/signac-source/NEWS.md \
      /tmp/signac-source/DESCRIPTION /tmp/signac-source/inst/CITATION \
      /opt/signac/share/doc/signac/; \
    cp -a /tmp/signac-source/vignettes/. /opt/signac/share/doc/signac/vignettes/; \
    install -m 0644 /tmp/signac-source/LICENSE /tmp/signac-source/LICENSE.md \
      /opt/signac/share/licenses/signac/; \
    { \
      printf 'name=Signac\n'; \
      printf 'version=%s\n' "${SIGNAC_VERSION}"; \
      printf 'tag=%s\n' "${SIGNAC_TAG}"; \
      printf 'commit=%s\n' "${SIGNAC_COMMIT}"; \
      printf 'source=%s\n' "${SIGNAC_URL}"; \
      printf 'source_sha256=%s\n' "${SIGNAC_SHA256}"; \
      printf 'repo=https://github.com/stuart-lab/signac\n'; \
      printf 'r_version=%s\n' "${R_VERSION}"; \
      printf 'bioconductor_version=%s\n' "${BIOCONDUCTOR_VERSION}"; \
    } > /opt/signac/share/doc/signac/source.txt; \
    Rscript -e 'ip <- installed.packages(); out <- data.frame(package = rownames(ip), version = ip[, "Version"], license = ip[, "License"], stringsAsFactors = FALSE); out <- out[order(out$package), , drop = FALSE]; write.table(out, "/opt/signac/share/doc/signac/installed-packages.tsv", sep = "\t", row.names = FALSE, quote = FALSE, na = "")'; \
    Rscript -e "stopifnot(as.character(BiocManager::version()) == '${BIOCONDUCTOR_VERSION}'); stopifnot(as.character(packageVersion('Signac')) == '${SIGNAC_VERSION}')"; \
    rm -rf /tmp/signac-source /tmp/signac.tar.gz /tmp/Rtmp* /root/.cache

COPY docker/bin/signac-runtime-info /opt/signac/bin/signac-runtime-info
COPY docker/R/signac-smoke.R /opt/signac/share/testdata/signac-smoke.R

RUN set -eux; \
    chmod 0755 /opt/signac/bin/signac-runtime-info; \
    chmod 0644 /opt/signac/share/testdata/signac-smoke.R

FROM r-builder AS runtime

ARG BIOCONDUCTOR_VERSION=3.23
ARG R_VERSION=4.6.0
ARG SIGNAC_VERSION=1.17.1
ARG MACS3_VERSION=3.0.4
ARG FRAGTK_VERSION=1.6.0

COPY --from=macs-builder /usr/local/ /usr/local/
COPY --from=macs-builder /opt/macs3/ /opt/macs3/
COPY --from=fragtk-builder /opt/fragtk/ /opt/fragtk/

RUN set -eux; \
    for attempt in 1 2 3 4 5; do \
      if apt-get -o Acquire::Retries=5 update \
       && apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
            libnsl2 \
            libsqlite3-0; then \
        break; \
      fi; \
      if [ "${attempt}" = "5" ]; then exit 1; fi; \
      apt-get clean; \
      rm -rf /var/lib/apt/lists/*; \
      sleep 5; \
    done

ENV PATH=/opt/signac/bin:/opt/macs3/venv/bin:/opt/fragtk/bin:${PATH}
ENV LD_LIBRARY_PATH=/opt/macs3/venv/lib/python3.10/site-packages/numpy.libs:/opt/macs3/venv/lib/python3.10/site-packages/scipy.libs:/opt/macs3/venv/lib/python3.10/site-packages/scikit_learn.libs
ENV PYTHONNOUSERSITE=1
ENV OPENBLAS_NUM_THREADS=1
ENV OMP_NUM_THREADS=1

RUN set -eux; \
    command -v R >/dev/null; \
    command -v Rscript >/dev/null; \
    command -v macs2 >/dev/null; \
    command -v macs3 >/dev/null; \
    command -v fragtk >/dev/null; \
    command -v bgzip >/dev/null; \
    command -v tabix >/dev/null; \
    command -v python >/dev/null; \
    Rscript --version 2>&1 | grep -F "Rscript (R) version ${R_VERSION}" >/dev/null; \
    Rscript -e "stopifnot(as.character(BiocManager::version()) == '${BIOCONDUCTOR_VERSION}'); stopifnot(as.character(packageVersion('Signac')) == '${SIGNAC_VERSION}')"; \
    macs3 --version 2>&1 | grep -F "${MACS3_VERSION}" >/dev/null; \
    fragtk --version 2>&1 | grep -F "${FRAGTK_VERSION}" >/dev/null; \
    signac-runtime-info > /opt/signac/runtime-versions.tsv; \
    grep -F "$(printf 'Signac\t%s' "${SIGNAC_VERSION}")" /opt/signac/runtime-versions.tsv >/dev/null; \
    Rscript /opt/signac/share/testdata/signac-smoke.R buildtime | grep -Fx 'signac_buildtime_ok' >/dev/null

RUN set -eux; \
    find /opt/signac/R/library -type d \( -name include -o -name headers \) -prune -exec rm -rf '{}' +; \
    find /opt/signac/R/library /opt/macs3/venv/lib/python3.10/site-packages \
      -type d \( -name test -o -name tests -o -name tinytest \) -prune -exec rm -rf '{}' +; \
    find /opt/signac/R/library -type f \( -name '*.a' -o -name '*.o' \) -delete; \
    find /opt/macs3/venv /usr/local/lib/python3.10 -type d -name '__pycache__' -prune -exec rm -rf '{}' +; \
    find /opt/macs3/venv /usr/local/lib/python3.10 -type f \( -name '*.pyc' -o -name '*.a' -o -name '*.o' \) -delete; \
    rm -rf \
      /opt/macs3/venv/lib/python3.10/site-packages/Cython \
      /opt/macs3/venv/lib/python3.10/site-packages/Cython-*.dist-info \
      /opt/macs3/venv/lib/python3.10/site-packages/cython.py \
      /opt/macs3/venv/lib/python3.10/site-packages/pyximport \
      /opt/macs3/venv/lib/python3.10/site-packages/pip \
      /opt/macs3/venv/lib/python3.10/site-packages/pip-*.dist-info \
      /opt/macs3/venv/lib/python3.10/site-packages/setuptools \
      /opt/macs3/venv/lib/python3.10/site-packages/setuptools-*.dist-info \
      /opt/macs3/venv/lib/python3.10/site-packages/wheel \
      /opt/macs3/venv/lib/python3.10/site-packages/wheel-*.dist-info \
      /opt/macs3/venv/lib/python3.10/site-packages/_distutils_hack \
      /opt/macs3/venv/lib/python3.10/site-packages/distutils-precedence.pth \
      /opt/macs3/venv/bin/cygdb \
      /opt/macs3/venv/bin/cython \
      /opt/macs3/venv/bin/cythonize \
      /opt/macs3/venv/bin/pip \
      /opt/macs3/venv/bin/pip3 \
      /opt/macs3/venv/bin/pip3.10 \
      /opt/macs3/venv/bin/wheel; \
    { \
      find /opt/signac/R/library /usr/lib/R/library -type f -name '*.so' -print0 | xargs -0 -r ldd; \
      find /opt/macs3/venv /usr/local/lib/python3.10 -type f -name '*.so' -print0 | xargs -0 -r ldd; \
      ldd /usr/lib/R/bin/exec/R; \
      ldd "$(command -v python)"; \
      ldd "$(command -v fragtk)"; \
    } > /tmp/signac-ldd.txt; \
    if grep -F 'not found' /tmp/signac-ldd.txt; then exit 1; fi; \
    awk '/=> \/|^\// { if ($1 ~ /^\//) print $1; else print $3 }' /tmp/signac-ldd.txt | sort -u > /tmp/signac-runtime-libs.txt; \
    : > /tmp/signac-runtime-packages.txt; \
    while IFS= read -r lib; do \
      real="$(readlink -f "$lib")"; \
      dpkg-query -S "$real" 2>/dev/null | sed -n '1{s/: \/.*//;p;}' >> /tmp/signac-runtime-packages.txt || true; \
    done < /tmp/signac-runtime-libs.txt; \
    sort -u /tmp/signac-runtime-packages.txt -o /tmp/signac-runtime-packages.txt; \
    apt-mark auto '.*' >/dev/null; \
    apt-mark manual \
      bash \
      ca-certificates \
      coreutils \
      findutils \
      fontconfig \
      fontconfig-config \
      fonts-texgyre \
      grep \
      gzip \
      libc-bin \
      locales \
      r-base-core \
      r-recommended \
      sed \
      tabix \
      tar \
      tzdata >/dev/null; \
    if [ -s /tmp/signac-runtime-packages.txt ]; then \
      xargs -r apt-mark manual < /tmp/signac-runtime-packages.txt >/dev/null; \
    fi; \
    apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false; \
    apt-get clean; \
    find /usr/share/doc -type f ! -name copyright -delete; \
    find /usr/share/doc -type l -delete; \
    find /usr/share/doc -depth -type d -empty -delete; \
    rm -rf /usr/share/man/* /usr/share/info/* /usr/share/vim/*; \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/* /tmp/* /root/.cache; \
    mkdir -p /tmp /data; \
    chmod 1777 /tmp; \
    Rscript --version 2>&1 | grep -F "Rscript (R) version ${R_VERSION}" >/dev/null; \
    Rscript -e "stopifnot(as.character(BiocManager::version()) == '${BIOCONDUCTOR_VERSION}'); stopifnot(as.character(packageVersion('Signac')) == '${SIGNAC_VERSION}')"; \
    macs3 --version 2>&1 | grep -F "${MACS3_VERSION}" >/dev/null; \
    fragtk --version 2>&1 | grep -F "${FRAGTK_VERSION}" >/dev/null; \
    Rscript /opt/signac/share/testdata/signac-smoke.R buildtime | grep -Fx 'signac_buildtime_ok' >/dev/null

FROM scratch

ARG BIOCONDUCTOR_VERSION=3.23
ARG R_VERSION=4.6.0
ARG SIGNAC_VERSION=1.17.1
ARG MACS3_VERSION=3.0.4
ARG FRAGTK_VERSION=1.6.0

LABEL maintainer="taffish@163.com"

COPY --from=runtime / /

ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8
ENV BIOCONDUCTOR_VERSION=${BIOCONDUCTOR_VERSION}
ENV R_VERSION=${R_VERSION}
ENV SIGNAC_VERSION=${SIGNAC_VERSION}
ENV R_LIBS_SITE=/opt/signac/R/library
ENV PATH=/opt/signac/bin:/opt/macs3/venv/bin:/opt/fragtk/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
ENV LD_LIBRARY_PATH=/opt/macs3/venv/lib/python3.10/site-packages/numpy.libs:/opt/macs3/venv/lib/python3.10/site-packages/scipy.libs:/opt/macs3/venv/lib/python3.10/site-packages/scikit_learn.libs
ENV PYTHONNOUSERSITE=1
ENV OPENBLAS_NUM_THREADS=1
ENV OMP_NUM_THREADS=1

WORKDIR /data

RUN set -eux; \
    Rscript -e "stopifnot(as.character(BiocManager::version()) == '${BIOCONDUCTOR_VERSION}'); stopifnot(as.character(packageVersion('Signac')) == '${SIGNAC_VERSION}')"; \
    macs3 --version 2>&1 | grep -F "${MACS3_VERSION}" >/dev/null; \
    fragtk --version 2>&1 | grep -F "${FRAGTK_VERSION}" >/dev/null; \
    Rscript /opt/signac/share/testdata/signac-smoke.R buildtime | grep -Fx 'signac_buildtime_ok' >/dev/null

RUN set -eux; \
    Rscript --version 2>&1 | grep -F "Rscript (R) version ${R_VERSION}" >/dev/null; \
    Rscript -e "stopifnot(as.character(BiocManager::version()) == '${BIOCONDUCTOR_VERSION}'); stopifnot(as.character(packageVersion('Signac')) == '${SIGNAC_VERSION}')"; \
    signac-runtime-info > /opt/signac/runtime-versions.tsv; \
    grep -F "$(printf 'Signac\t%s' "${SIGNAC_VERSION}")" /opt/signac/runtime-versions.tsv >/dev/null; \
    macs2 --help 2>&1 | grep -F 'callpeak' >/dev/null; \
    macs3 --version 2>&1 | grep -F "${MACS3_VERSION}" >/dev/null; \
    fragtk --version 2>&1 | grep -F "${FRAGTK_VERSION}" >/dev/null; \
    Rscript /opt/signac/share/testdata/signac-smoke.R buildtime | grep -Fx 'signac_buildtime_ok' >/dev/null; \
    find /opt/signac/R/library /usr/lib/R/library /opt/macs3/venv /usr/local/lib/python3.10 \
      -type f -name '*.so' -print0 | xargs -0 -r ldd > /tmp/signac-final-ldd.txt; \
    if grep -F 'not found' /tmp/signac-final-ldd.txt; then exit 1; fi; \
    rm -rf /tmp/* /root/.cache

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=signac
