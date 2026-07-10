#!/usr/bin/env bash
###############################################################################
# ubuntu-r-setup — Atualização do ambiente R/Python
#
# Uso direto (sem clonar):
#   bash <(curl -fsSL https://raw.githubusercontent.com/alexsandroprado/ubuntu-r-setup/main/update.sh)
#
# Ou clonando o repositório:
#   cd ubuntu-r-setup && bash update.sh
###############################################################################
set -euo pipefail

REPO="https://raw.githubusercontent.com/alexsandroprado/ubuntu-r-setup/main"

if [[ -f "$(dirname "$0")/scripts/08_update.sh" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
    source "$SCRIPT_DIR/config/versions.env"
    export RSTUDIO_VERSION POSITRON_VERSION QUARTO_VERSION PYTHON_VERSION VENV_DIR
    bash "$SCRIPT_DIR/scripts/08_update.sh"
else
    source <(curl -fsSL "$REPO/config/versions.env")
    export RSTUDIO_VERSION POSITRON_VERSION QUARTO_VERSION PYTHON_VERSION VENV_DIR
    curl -fsSL "$REPO/scripts/08_update.sh" | bash
fi
