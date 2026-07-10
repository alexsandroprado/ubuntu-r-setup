#!/usr/bin/env bash
# =============================================================================
# 07_r_packages.sh — Pacotes R essenciais via pak
# =============================================================================
set -euo pipefail

log() { echo -e "$1"; }

log "==> Configurando Java para rJava..."
sudo R CMD javareconf

log "==> Instalando pacotes R — núcleo (tidyverse + visualização + publicação)..."
Rscript - <<'RSCRIPT'
if (!requireNamespace("pak", quietly = TRUE))
  install.packages("pak", repos = "https://cloud.r-project.org")

pak::pak(c(
  # --- tidyverse ---
  "tidyverse",

  # --- visualização ---
  "Cairo", "patchwork", "ggthemes", "scales", "ggrepel",
  "plotly", "leaflet", "tmap", "geobr",

  # --- tabelas publicáveis ---
  "gt", "gtsummary", "modelsummary", "flextable",
  "kableExtra", "officer",

  # --- publicação / Quarto ---
  "quarto", "rmarkdown", "knitr", "tinytex",
  "pagedown", "xaringan",

  # --- infraestrutura ---
  "pak", "renv", "devtools", "usethis",
  "roxygen2", "testthat", "here", "conflicted", "logger"
), ask = FALSE)
RSCRIPT

log "==> Instalando pacotes R — dados, econometria e paralelismo..."
Rscript - <<'RSCRIPT'
pak::pak(c(
  # --- dados e ETL ---
  "data.table", "arrow", "duckdb", "dbplyr",
  "janitor", "vroom", "collapse",
  "readxl", "writexl", "haven",
  "pdftools", "tesseract", "magick",

  # --- econometria ---
  "fixest", "sandwich", "lmtest",
  "AER", "ivreg", "gmm",
  "plm", "systemfit",
  "did", "synthdid", "drdid", "staggered",

  # --- texto e NLP ---
  "tidytext", "quanteda", "stringdist",

  # --- paralelismo e performance ---
  "future", "furrr", "RhpcBLASctl",

  # --- pipeline reprodutível ---
  "targets", "tarchetypes",

  # --- dados brasileiros ---
  "basedosdados", "PNADcIBGE", "sidrar", "censobr"
), ask = FALSE)

cat("==> Instalando TinyTeX...\n")
tinytex::install_tinytex()
RSCRIPT

log "✔ Pacotes R instalados."
