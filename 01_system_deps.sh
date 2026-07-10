#!/usr/bin/env bash
# =============================================================================
# 01_system_deps.sh — Dependências de sistema (apt)
# =============================================================================
set -euo pipefail

log() { echo -e "$1"; }

log "==> Instalando dependências de sistema..."
sudo apt update
sudo apt install -y --no-install-recommends \
    software-properties-common dirmngr wget curl ca-certificates gnupg \
    \
    build-essential gfortran cmake pkg-config \
    \
    libcurl4-openssl-dev libssl-dev libxml2-dev libuv1-dev \
    libfontconfig1-dev libcairo2-dev libpng-dev libtiff5-dev libjpeg-dev \
    libfreetype6-dev libharfbuzz-dev libfribidi-dev \
    libgit2-dev libssh2-1-dev libsodium-dev \
    libudunits2-dev libgdal-dev libgeos-dev libproj-dev \
    \
    libopenblas-dev \
    libv8-dev \
    libmagick++-dev \
    libpoppler-cpp-dev \
    tesseract-ocr tesseract-ocr-por \
    libgsl-dev \
    libsqlite3-dev \
    libxt-dev \
    pandoc \
    default-jdk \
    \
    python3 python3-dev python3-pip python3-venv \
    \
    htop btop \
    ncdu \
    tmux \
    bat \
    fd-find \
    ripgrep \
    git-lfs

log "✔ Dependências de sistema instaladas."
