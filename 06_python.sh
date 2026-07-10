#!/usr/bin/env bash
# =============================================================================
# 06_python.sh — Python + uv + venv datasci + kernel Jupyter
# =============================================================================
set -euo pipefail

log() { echo -e "$1"; }

PYTHON_VERSION="${PYTHON_VERSION:-3.12}"
VENV_DIR="${VENV_DIR:-$HOME/.venvs/datasci}"
export PATH="$HOME/.local/bin:$PATH"

log "==> Instalando Python $PYTHON_VERSION + uv..."
if [[ ! -x "$HOME/.local/bin/uv" ]]; then
    curl -LsSf https://astral.sh/uv/install.sh | sh
fi

log "==> Criando venv datasci em $VENV_DIR..."
uv venv "$VENV_DIR" --python "$PYTHON_VERSION"

log "==> Instalando pacotes Python no venv..."
uv pip install --python "$VENV_DIR/bin/python" \
    jupyter ipykernel \
    pandas numpy polars pyarrow duckdb \
    matplotlib seaborn plotly great-tables \
    scikit-learn statsmodels \
    rpy2 \
    httpx python-dotenv

log "==> Registrando kernel Jupyter 'datasci'..."
"$VENV_DIR/bin/python" -m ipykernel install \
    --user --name datasci --display-name "Python (datasci)"

log "✔ Python $(python3 --version) + uv $(uv --version) configurados."
log "  Ative o venv com: source $VENV_DIR/bin/activate"
