#!/usr/bin/env bash
# =============================================================================
# 05_quarto.sh — Quarto CLI
# =============================================================================
set -euo pipefail

log() { echo -e "$1"; }

QUARTO_VERSION="${QUARTO_VERSION:-1.9.38}"
ARCH="$(dpkg --print-architecture)"

case "$ARCH" in
    amd64) Q_ARCH="amd64" ;;
    arm64) Q_ARCH="arm64" ;;
    *) log "⚠  Arquitetura $ARCH não suportada pelo Quarto."; exit 1 ;;
esac

log "==> Instalando Quarto CLI $QUARTO_VERSION..."
wget -q --show-progress -O /tmp/quarto.deb \
    "https://github.com/quarto-dev/quarto-cli/releases/download/v${QUARTO_VERSION}/quarto-${QUARTO_VERSION}-linux-${Q_ARCH}.deb"
sudo apt install -y /tmp/quarto.deb
rm -f /tmp/quarto.deb

log "✔ Quarto $(quarto --version) instalado."
