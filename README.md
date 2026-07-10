# ubuntu-r-setup

Ambiente completo de ciência de dados e econometria para Ubuntu, instalado em um único comando.

## O que é instalado

| Componente | Versão |
|---|---|
| R (via CRAN) + OpenBLAS multithreading | 4.6.x |
| RStudio Desktop | 2026.05.1 |
| Positron IDE | 2026.06.1 |
| Quarto CLI | 1.9.38 |
| Python + uv + venv datasci | 3.12 |
| ~70 pacotes R (tidyverse, econometria, dados BR...) | CRAN latest |
| TinyTeX (LaTeX para PDF no Quarto) | latest |
| Ferramentas CLI (htop, btop, tmux, bat, ripgrep, fd, ncdu, git-lfs) | apt latest |

**Compatível com:** Ubuntu 22.04 (jammy), 24.04 (noble), 26.04 (resolute) — amd64 e arm64.

---

## Instalação

### Opção 1 — direto pelo terminal (sem clonar)

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/alexsandroprado/ubuntu-r-setup/main/install.sh)
```

### Opção 2 — clonando o repositório

```bash
git clone https://github.com/alexsandroprado/ubuntu-r-setup.git
cd ubuntu-r-setup
bash install.sh
```

> Tempo estimado: **40–60 minutos** (a maior parte é compilação dos pacotes R).  
> Salve o log com: `bash install.sh 2>&1 | tee install.log`

---

## Atualização

Para atualizar todos os componentes para as versões mais recentes:

```bash
# direto pelo terminal
bash <(curl -fsSL https://raw.githubusercontent.com/alexsandroprado/ubuntu-r-setup/main/update.sh)

# ou, se o repositório estiver clonado
bash update.sh
```

O script de atualização:
- Consulta a GitHub API para RStudio, Positron e Quarto e baixa o `.deb` só se houver versão nova
- Verifica se o OpenBLAS pthread continua ativo após upgrade do R e o reactiva se necessário
- Atualiza `uv` com `uv self update`
- Atualiza todos os pacotes Python no venv `datasci`
- Atualiza todos os pacotes R via `pak::pak_update()`
- Gera um log com timestamp em `~/update_r_env_YYYYMMDD_HHMMSS.log`

---

## Atualização automática semanal (cron)

```bash
crontab -e
# adicionar (toda segunda às 8h):
0 8 * * 1 bash <(curl -fsSL https://raw.githubusercontent.com/alexsandroprado/ubuntu-r-setup/main/update.sh) >> $HOME/cron_update.log 2>&1
```

---

## Estrutura do repositório

```
ubuntu-r-setup/
├── install.sh                  # entry point — instalação completa
├── update.sh                   # entry point — atualização
├── config/
│   └── versions.env            # versões centralizadas (edite aqui)
├── scripts/
│   ├── 01_system_deps.sh       # libs de sistema (apt)
│   ├── 02_r_install.sh         # R + CRAN + OpenBLAS
│   ├── 03_rstudio.sh           # RStudio Desktop
│   ├── 04_positron.sh          # Positron IDE
│   ├── 05_quarto.sh            # Quarto CLI
│   ├── 06_python.sh            # Python + uv + venv datasci
│   ├── 07_r_packages.sh        # ~70 pacotes R + TinyTeX
│   └── 08_update.sh            # rotina de atualização
└── .github/
    └── workflows/
        └── check_versions.yml  # alerta semanal de novas versões
```

---

## Pacotes R incluídos

**Tidyverse e visualização**
`tidyverse` `Cairo` `patchwork` `ggthemes` `scales` `ggrepel` `plotly` `leaflet` `tmap` `geobr`

**Tabelas e publicação**
`gt` `gtsummary` `modelsummary` `flextable` `kableExtra` `officer` `quarto` `rmarkdown` `knitr` `tinytex` `pagedown` `xaringan`

**Dados e ETL**
`data.table` `arrow` `duckdb` `dbplyr` `janitor` `vroom` `collapse` `readxl` `writexl` `haven` `pdftools` `tesseract` `magick`

**Econometria**
`fixest` `sandwich` `lmtest` `AER` `ivreg` `gmm` `plm` `systemfit` `did` `synthdid` `drdid` `staggered`

**Texto e NLP**
`tidytext` `quanteda` `stringdist`

**Paralelismo e performance**
`future` `furrr` `RhpcBLASctl`

**Pipeline reprodutível**
`targets` `tarchetypes`

**Dados brasileiros**
`basedosdados` `PNADcIBGE` `sidrar` `censobr`

**Infraestrutura**
`pak` `renv` `devtools` `usethis` `roxygen2` `testthat` `here` `conflicted` `logger`

---

## Pacotes Python incluídos (venv `datasci`)

`jupyter` `ipykernel` `pandas` `numpy` `polars` `pyarrow` `duckdb` `matplotlib` `seaborn` `plotly` `great-tables` `scikit-learn` `statsmodels` `rpy2` `httpx` `python-dotenv`

---

## Verificação pós-instalação

```r
# No R — confirmar OpenBLAS
sessionInfo()
# BLAS deve mostrar: openblas-pthread/libblas.so.3
```

```bash
# No terminal
quarto check install
```

---

## Atualizando versões manualmente

Edite `config/versions.env` e faça commit:

```bash
RSTUDIO_VERSION="2026.05.1-225"
POSITRON_VERSION="2026.06.1-6"
QUARTO_VERSION="1.9.38"
```

O GitHub Actions verifica automaticamente toda segunda-feira se há versões novas e abre uma issue caso haja.

---

## Autor

**Alexsandro Prado**  
Professor Adjunto — Ciências Contábeis — UFERSA  
[github.com/alexsandroprado](https://github.com/alexsandroprado)
