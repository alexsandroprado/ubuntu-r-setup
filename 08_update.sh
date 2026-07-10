#!/usr/bin/env bash
# =============================================================================
# 08_update.sh — Atualização de todos os componentes
# =============================================================================
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"
VENV_DIR="${VENV_DIR:-$HOME/.venvs/datasci}"
ARCH="$(dpkg --print-architecture)"
MULTIARCH="$(dpkg-architecture -qDEB_HOST_MULTIARCH)"
LOG="$HOME/update_r_env_$(date +%Y%m%d_%H%M%S).log"

OK="\e[32m✔\e[0m"; INFO="\e[34mℹ\e[0m"; WARN="\e[33m⚠\e[0m"
log() { echo -e "$1" | tee -a "$LOG"; }

log "\n=========================================================="
log " Iniciando atualização — $(date)"
log " Log: $LOG"
log "=========================================================="

# --- 1. Sistema ---
log "\n==> [1/7] Sistema (apt)"
sudo apt update | tee -a "$LOG"
sudo apt upgrade -y | tee -a "$LOG"
sudo apt autoremove -y | tee -a "$LOG"
log "$OK Sistema atualizado."

# --- 2. R ---
log "\n==> [2/7] R"
R_ANTES=$(R --version | head -n1 | grep -oP '\d+\.\d+\.\d+')
sudo apt install -y --only-upgrade r-base r-base-dev | tee -a "$LOG"
R_DEPOIS=$(R --version | head -n1 | grep -oP '\d+\.\d+\.\d+')
[[ "$R_ANTES" != "$R_DEPOIS" ]] && log "$OK R: $R_ANTES → $R_DEPOIS" || log "$INFO R já na versão mais recente ($R_ANTES)."

BLAS_ATIVO=$(update-alternatives --query "libblas.so.3-${MULTIARCH}" 2>/dev/null | grep "^Value:" | awk '{print $2}' || echo "")
if [[ "$BLAS_ATIVO" != *"openblas-pthread"* ]]; then
    log "$WARN OpenBLAS perdido após upgrade — reativando..."
    sudo update-alternatives --set "libblas.so.3-${MULTIARCH}" "/usr/lib/${MULTIARCH}/openblas-pthread/libblas.so.3"
    sudo update-alternatives --set "liblapack.so.3-${MULTIARCH}" "/usr/lib/${MULTIARCH}/openblas-pthread/liblapack.so.3"
    log "$OK OpenBLAS pthread reativado."
else
    log "$INFO OpenBLAS pthread já está ativo."
fi

# --- 3. RStudio ---
log "\n==> [3/7] RStudio Desktop"
if [[ "$ARCH" == "amd64" ]]; then
    INST=$(dpkg-query -W -f='${Version}' rstudio 2>/dev/null || echo "não instalado")
    LATEST=$(curl -fsSL "https://api.github.com/repos/rstudio/rstudio/releases/latest" \
        | grep '"tag_name"' | grep -oP 'v[\d.+-]+' | head -n1 | sed 's/^v//')
    log "$INFO Instalado: $INST | Disponível: ${LATEST:-desconhecido}"
    if [[ -n "$LATEST" ]] && { [[ "$INST" == "não instalado" ]] || \
        dpkg --compare-versions "$INST" lt "$LATEST" 2>/dev/null; }; then
        wget -q --show-progress -O /tmp/rstudio.deb \
            "https://download1.rstudio.org/electron/jammy/amd64/rstudio-${LATEST}-amd64.deb"
        sudo apt install -y /tmp/rstudio.deb | tee -a "$LOG"
        rm -f /tmp/rstudio.deb
        log "$OK RStudio atualizado para $LATEST."
    else
        log "$INFO RStudio já na versão mais recente."
    fi
else
    log "$WARN RStudio sem .deb estável para $ARCH — pulando."
fi

# --- 4. Positron ---
log "\n==> [4/7] Positron IDE"
INST=$(dpkg-query -W -f='${Version}' positron 2>/dev/null || echo "não instalado")
LATEST=$(curl -fsSL "https://api.github.com/repos/posit-dev/positron/releases/latest" \
    | grep '"tag_name"' | grep -oP '[\d.]+-[\d]+' | head -n1)
log "$INFO Instalado: $INST | Disponível: ${LATEST:-desconhecido}"
if [[ -n "$LATEST" ]] && [[ "$INST" != *"$LATEST"* ]]; then
    case "$ARCH" in
        amd64) URL="https://cdn.posit.co/positron/releases/deb/x86_64/Positron-${LATEST}-x64.deb" ;;
        arm64) URL="https://cdn.posit.co/positron/releases/deb/arm64/Positron-${LATEST}-arm64.deb" ;;
        *)     URL="" ;;
    esac
    if [[ -n "$URL" ]]; then
        wget -q --show-progress -O /tmp/positron.deb "$URL"
        sudo apt install -y /tmp/positron.deb | tee -a "$LOG"
        rm -f /tmp/positron.deb
        log "$OK Positron atualizado para $LATEST."
    fi
else
    log "$INFO Positron já na versão mais recente."
fi

# --- 5. Quarto ---
log "\n==> [5/7] Quarto CLI"
INST=$(quarto --version 2>/dev/null || echo "não instalado")
LATEST=$(curl -fsSL "https://api.github.com/repos/quarto-dev/quarto-cli/releases/latest" \
    | grep '"tag_name"' | grep -oP '\d+\.\d+\.\d+' | head -n1)
log "$INFO Instalado: $INST | Disponível: ${LATEST:-desconhecido}"
if [[ -n "$LATEST" ]] && [[ "$INST" != "$LATEST" ]]; then
    case "$ARCH" in amd64) Q_ARCH="amd64" ;; arm64) Q_ARCH="arm64" ;; esac
    wget -q --show-progress -O /tmp/quarto.deb \
        "https://github.com/quarto-dev/quarto-cli/releases/download/v${LATEST}/quarto-${LATEST}-linux-${Q_ARCH}.deb"
    sudo apt install -y /tmp/quarto.deb | tee -a "$LOG"
    rm -f /tmp/quarto.deb
    log "$OK Quarto atualizado para $LATEST."
else
    log "$INFO Quarto já na versão mais recente."
fi

# --- 6. Python / uv ---
log "\n==> [6/7] Python + uv + venv datasci"
if command -v uv &>/dev/null; then
    UV_ANTES=$(uv --version | grep -oP '\d+\.\d+\.\d+')
    uv self update | tee -a "$LOG"
    UV_DEPOIS=$(uv --version | grep -oP '\d+\.\d+\.\d+')
    [[ "$UV_ANTES" != "$UV_DEPOIS" ]] && log "$OK uv: $UV_ANTES → $UV_DEPOIS" || log "$INFO uv já na versão mais recente."
else
    curl -LsSf https://astral.sh/uv/install.sh | sh
    log "$OK uv instalado."
fi
if [[ -d "$VENV_DIR" ]]; then
    uv pip install --python "$VENV_DIR/bin/python" --upgrade \
        jupyter ipykernel pandas numpy polars pyarrow duckdb \
        matplotlib seaborn plotly great-tables \
        scikit-learn statsmodels rpy2 httpx python-dotenv | tee -a "$LOG"
    log "$OK Pacotes Python atualizados."
else
    log "$WARN Venv $VENV_DIR não encontrado — rode install.sh primeiro."
fi

# --- 7. Pacotes R ---
log "\n==> [7/7] Pacotes R + TinyTeX"
Rscript - <<'RSCRIPT'
if (!requireNamespace("pak", quietly = TRUE))
  install.packages("pak", repos = "https://cloud.r-project.org")
pak::pak_update(ask = FALSE)
if (requireNamespace("tinytex", quietly = TRUE)) tinytex::tlmgr_update()
cat("Pacotes R e TinyTeX atualizados.\n")
RSCRIPT

# --- Resumo ---
log "\n=========================================================="
log " Atualização concluída — $(date)"
log "=========================================================="
log " $(R --version | head -n1)"
log " RStudio:  $(dpkg-query -W -f='${Version}' rstudio  2>/dev/null || echo 'não instalado')"
log " Positron: $(dpkg-query -W -f='${Version}' positron 2>/dev/null || echo 'não instalado')"
log " Quarto:   $(quarto --version 2>/dev/null || echo 'não instalado')"
log " Python:   $(python3 --version)"
log " uv:       $(uv --version 2>/dev/null || echo 'não instalado')"
log " Log:      $LOG"
log "=========================================================="
