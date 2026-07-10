#!/usr/bin/env bash
###############################################################################
# ubuntu-r-setup — Instalação completa do ambiente R/Python para Ubuntu
#
# Uso direto (sem clonar):
#   bash <(curl -fsSL https://raw.githubusercontent.com/alexsandroprado/ubuntu-r-setup/main/install.sh)
#
# Ou clonando o repositório:
#   git clone https://github.com/alexsandroprado/ubuntu-r-setup.git
#   cd ubuntu-r-setup && bash install.sh
#
# Componentes instalados:
#   R (CRAN) + OpenBLAS multithreading
#   RStudio Desktop
#   Positron IDE
#   Quarto CLI
#   Python 3.12 + uv + venv datasci + kernel Jupyter
#   ~70 pacotes R essenciais (tidyverse, econometria, dados BR, etc.)
#   TinyTeX (LaTeX p/ PDF no Quarto)
#   Ferramentas CLI: htop, btop, tmux, bat, ripgrep, fd, ncdu, git-lfs
###############################################################################
set -euo pipefail

REPO="https://raw.githubusercontent.com/alexsandroprado/ubuntu-r-setup/main"
TOTAL=7
LOG="$HOME/install_r_env_$(date +%Y%m%d_%H%M%S).log"

step() { echo -e "\n\e[1;36m==> [$1/$TOTAL] $2\e[0m" | tee -a "$LOG"; }
ok()   { echo -e "\e[32m✔ $1\e[0m" | tee -a "$LOG"; }

echo "=========================================================="
echo " ubuntu-r-setup — Ambiente R/Python completo para Ubuntu"
echo " Log: $LOG"
echo "=========================================================="

# Detecta se está rodando do repositório clonado ou via curl
if [[ -f "$(dirname "$0")/config/versions.env" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
    source "$SCRIPT_DIR/config/versions.env"
    run() { bash "$SCRIPT_DIR/scripts/$1"; }
else
    # Modo curl: baixa e executa cada módulo diretamente do GitHub
    source <(curl -fsSL "$REPO/config/versions.env")
    run() {
        local script="$1"
        curl -fsSL "$REPO/scripts/$script" | bash
    }
fi

export RSTUDIO_VERSION POSITRON_VERSION QUARTO_VERSION PYTHON_VERSION VENV_DIR

step 1 "Dependências de sistema (apt)";  run 01_system_deps.sh; ok "Sistema OK"
step 2 "R + CRAN + OpenBLAS";            run 02_r_install.sh;   ok "R OK"
step 3 "RStudio Desktop";                run 03_rstudio.sh;     ok "RStudio OK"
step 4 "Positron IDE";                   run 04_positron.sh;    ok "Positron OK"
step 5 "Quarto CLI";                     run 05_quarto.sh;      ok "Quarto OK"
step 6 "Python + uv + venv datasci";     run 06_python.sh;      ok "Python OK"
step 7 "Pacotes R (~70 pkgs + TinyTeX)"; run 07_r_packages.sh;  ok "Pacotes R OK"

echo ""
echo "=========================================================="
echo " Instalação concluída!"
echo "=========================================================="
echo " $(R --version | head -n1)"
echo " RStudio:  $(dpkg-query -W -f='${Version}' rstudio  2>/dev/null || echo '-')"
echo " Positron: $(dpkg-query -W -f='${Version}' positron 2>/dev/null || echo '-')"
echo " Quarto:   $(quarto --version 2>/dev/null || echo '-')"
echo " Python:   $(python3 --version)"
echo " uv:       $("$HOME/.local/bin/uv" --version 2>/dev/null || echo '-')"
echo ""
echo " Próximos passos:"
echo "   sessionInfo()          → confirmar OpenBLAS no R"
echo "   quarto check install   → validar integração R+Python+Quarto"
echo "   source $VENV_DIR/bin/activate → ativar venv Python"
echo " Log completo: $LOG"
echo "=========================================================="
