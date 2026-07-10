#!/usr/bin/env bash
# =============================================================================
# 03_rstudio.sh — RStudio Desktop
# =============================================================================
set -euo pipefail

log() { echo -e "$1"; }

# Carrega versão do config central ou usa a passada como argumento
RSTUDIO_VERSION="${RSTUDIO_VERSION:-2026.05.1-225}"
ARCH="$(dpkg --print-architecture)"

if [[ "$ARCH" != "amd64" ]]; then
    log "⚠  RStudio Desktop estável sem .deb para $ARCH — pulando."
    log "   Builds experimentais: https://dailies.rstudio.com/"
    exit 0
fi

log "==> Instalando RStudio Desktop $RSTUDIO_VERSION..."
wget -q --show-progress -O /tmp/rstudio.deb \
    "https://download1.rstudio.org/electron/jammy/amd64/rstudio-${RSTUDIO_VERSION}-amd64.deb"
sudo apt install -y /tmp/rstudio.deb
rm -f /tmp/rstudio.deb

log "✔ RStudio Desktop $(dpkg-query -W -f='${Version}' rstudio) instalado."
