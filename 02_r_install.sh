#!/usr/bin/env bash
# =============================================================================
# 02_r_install.sh — Repositório CRAN + R + OpenBLAS multithreading
# =============================================================================
set -euo pipefail

log() { echo -e "$1"; }

CODENAME="$(lsb_release -cs)"
MULTIARCH="$(dpkg-architecture -qDEB_HOST_MULTIARCH)"

log "==> Configurando repositório CRAN para Ubuntu '$CODENAME'..."
if [[ "$CODENAME" =~ ^(jammy|noble|resolute)$ ]]; then
    wget -qO- https://cloud.r-project.org/bin/linux/ubuntu/marutter_pubkey.asc | \
        sudo gpg --dearmor -o /usr/share/keyrings/cran-archive-keyring.gpg
    echo "deb [signed-by=/usr/share/keyrings/cran-archive-keyring.gpg] \
https://cloud.r-project.org/bin/linux/ubuntu ${CODENAME}-cran40/" | \
        sudo tee /etc/apt/sources.list.d/cran.list
    sudo apt update
else
    log "⚠  Codinome '$CODENAME' sem repositório CRAN dedicado — usando r-base padrão do Ubuntu."
fi

log "==> Instalando r-base + r-base-dev..."
sudo apt install -y r-base r-base-dev

log "==> Ativando OpenBLAS pthread (multithreading em álgebra linear)..."
sudo update-alternatives --set "libblas.so.3-${MULTIARCH}" \
    "/usr/lib/${MULTIARCH}/openblas-pthread/libblas.so.3"
sudo update-alternatives --set "liblapack.so.3-${MULTIARCH}" \
    "/usr/lib/${MULTIARCH}/openblas-pthread/liblapack.so.3"

log "✔ R $(R --version | head -n1 | grep -oP '\d+\.\d+\.\d+') instalado com OpenBLAS pthread."
log "  Confirme no R com: sessionInfo()"
