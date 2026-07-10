#!/usr/bin/env bash
# =============================================================================
# 04_positron.sh — Positron IDE
# =============================================================================
set -euo pipefail

log() { echo -e "$1"; }

POSITRON_VERSION="${POSITRON_VERSION:-2026.06.1-6}"
ARCH="$(dpkg --print-architecture)"

case "$ARCH" in
    amd64) URL="https://cdn.posit.co/positron/releases/deb/x86_64/Positron-${POSITRON_VERSION}-x64.deb" ;;
    arm64) URL="https://cdn.posit.co/positron/releases/deb/arm64/Positron-${POSITRON_VERSION}-arm64.deb" ;;
    *) log "⚠  Arquitetura $ARCH não suportada pelo Positron."; exit 1 ;;
esac

log "==> Instalando Positron IDE $POSITRON_VERSION..."
wget -q --show-progress -O /tmp/positron.deb "$URL"
sudo apt install -y /tmp/positron.deb
rm -f /tmp/positron.deb

log "✔ Positron $(dpkg-query -W -f='${Version}' positron) instalado."
