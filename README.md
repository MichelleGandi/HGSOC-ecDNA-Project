# ecDNA-associated gene expression in high-grade serous ovarian carcinoma

Code and outputs for the project *ecDNA-associated gene expression in high-grade serous ovarian carcinoma: a locked, patient-level re-evaluation* (Michelle Gandidzanwa, Isshaan Singh).

Run the whole analysis with one command: `pixi run reproduce` (see [Reproduce the results](#reproduce-the-results)).

The project tests whether the expression of 347 genes catalogued on extrachromosomal DNA (ecDNA) predicts survival or marks immune-cold tumours in high-grade serous ovarian carcinoma (HGSOC), and which cells express these genes. A survival model is trained in one cohort, frozen and tested once in three independent cohorts. Copy number, bulk immune estimates and two single-cell atlases show where the signal comes from, and T-cell and stromal signatures serve as positive controls.

## Repository contents

| Path | Content |
|---|---|
| `HGSOC_ecDNA_analysis.Rmd` | The complete analysis in one R Markdown notebook, from the input data to every table and figure |
| `HGSOC_ecDNA_analysis.html` | The knitted notebook from the run behind the report |
| `download_data.R` | Downloads all public input data into `data/` |
| `Snakefile` | Snakemake workflow: installs the R packages, downloads the data, then runs the notebook |
| `pixi.toml`, `pixi.lock` | pixi environment with the workflow tools (Snakemake, pandoc), with exact versions locked |
| `renv.lock` | Exact versions of every R and Bioconductor package used in the run behind the report |
| `LICENSE`, `CITATION.cff` | MIT licence, and how to cite this work |
| `data/README.md` | Every input file, what it is and where it comes from |
| `data/reference/` | Reference files: ecDNA gene lists, gene positions, Hallmark gene sets, MCP-counter markers |
| `results/` | All outputs of the run behind the report (tables as CSV, figures as PNG) |
| `logs/` | Installed package versions (`00_package_status.csv`) and `sessionInfo()` of that run |

The raw and processed data (about 6.5 GB) are not stored in the repository. `download_data.R` recreates `data/raw/`, and the notebook creates `data/processed/`.

## Data sources

All data are public.

| Dataset | Content | Source |
|---|---|---|
| GSE32062 | 260 HGSOC, Agilent array (training cohort) | [GEO](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE32062) |
| TCGA-OV | RNA-seq (STAR counts), gene-level copy number (ABSOLUTE LiftOver) and curated survival (TCGA-CDR) | [GDC](https://portal.gdc.cancer.gov/projects/TCGA-OV) |
| GSE140082 | ICON7 translational cohort, Illumina DASL (validation) | [GEO](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE140082) |
| GSE26712 | 185 tumours and 10 normal ovarian surface epithelium, Affymetrix (validation; tumour vs normal) | [GEO](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE26712) |
| GSE9891 | Tothill cohort, Affymetrix (immune profiling) | [GEO](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE9891) |
| GSE184880 | Single-cell RNA-seq of 7 untreated HGSOC and 5 normal ovaries | [GEO](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE184880) |
| GSE165897 | Single-cell RNA-seq of 11 patients before and after neoadjuvant chemotherapy | [GEO](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE165897) |

The ecDNA gene lists in `data/reference/` were compiled from Bailey et al. 2024 (Nature), Kim et al. 2024 (Nat Genet), Wang et al. 2024 (Nat Commun) and Lv et al. 2025 (Cancer Discov). Full references are in the report.

## Dependencies

- **R 4.6.1** with Bioconductor 3.23, installed from [CRAN](https://cran.r-project.org/). The run behind the report used macOS (Apple silicon).
- **R packages:** `renv.lock` records the exact version of every R and Bioconductor package used. The main ones are data.table 1.18.6.1, ggplot2 4.0.5, survival 3.8-13, glmnet 5.2, randomForestSRC 3.10.0, Seurat 6.0.1, harmony 2.0.5, scDblFinder 1.26.9, UCell 2.16.0, limma 3.68.5, edgeR 4.10.7, GSVA 2.6.15, GEOquery 2.80.0, TCGAbiolinks 2.40.0, tidyestimate 1.1.1, msigdbr 26.2.0, MCPcounter 1.2.0 and EPIC 1.1.7. `logs/00_sessionInfo.txt` records the full session.
- **Workflow tools:** [pixi](https://pixi.sh) installs Snakemake 9 and pandoc from conda-forge and bioconda, with exact versions locked in `pixi.lock`. R and its packages are not installed through pixi, because several packages used here (randomForestSRC, tidyestimate, Seurat 6) are not available on conda at the versions used.
- **Hardware:** at least 8 GB of RAM (16 GB recommended) and about 10 GB of free disk.

The random survival forest and the single-cell clustering depend on package versions. With the versions in `renv.lock`, a re-run should reproduce the numbers in the report. With other versions some locked-model and single-cell estimates can shift slightly, although the conclusions do not change.

## Reproduce the results

Requirements: [Pixi](https://pixi.sh), [R 4.6.1](https://cran.r-project.org/) and an internet connection, on macOS or Linux. A full run needs about 10 GB of free disk and at least 8 GB of RAM (16 GB recommended).

```bash
git clone https://github.com/MichelleGandi/HGSOC-ecDNA-Project.git
cd HGSOC-ecDNA-Project
pixi run reproduce
```

`pixi run reproduce` does four things:
1. It installs the exact workflow tool versions in `pixi.lock` (Snakemake and pandoc).
2. It installs the exact R and Bioconductor package versions in `renv.lock`.
3. It downloads all public data into `data/raw/` (about 5 GB, 30–60 minutes).
4. It runs the Snakemake workflow in `Snakefile`, which knits `HGSOC_ecDNA_analysis.Rmd`.

The notebook writes every table and figure to `results/` and the report to `HGSOC_ecDNA_analysis.html`. The analysis itself downloads nothing and reads only from `data/`. A full run takes about 1.5–2 hours after the download, and each step's log is written to `logs/`.

Other entry points:
- `pixi run check` checks that Snakemake, pandoc and R are found.
- `pixi run dry-run` shows which steps Snakemake would run.
- `pixi run r-packages` installs only the R packages.
- `pixi run download` only downloads the data.
- `pixi task list` lists every task.

**Without pixi.** In R, from the project folder:
```r
install.packages("renv")
renv::restore(lockfile = "renv.lock", library = .libPaths()[1])
source("download_data.R")
rmarkdown::render("HGSOC_ecDNA_analysis.Rmd")
```

## Where each report figure and table comes from

| Report | File in `results/` |
|---|---|
| Table 1 | `02_cohorts/cohort_table_geo.csv`, `03_tcga/tcga_audit.csv` |
| Table 2 | `06_model/sensitivity_panels_oofC.csv` |
| Table 3 | `07_validation/external_performance.csv`, `07_validation/pooled_HR.csv` |
| Table 4 | `09_cnv/panel_amplification_top.csv` |
| Figure 1 | `06_model/outer_cv_cindex.png` |
| Figure 2 | `06_model/random_panel_null.png` |
| Figure 3 | `07_validation/KM_TCGA_OV_rsf.png` |
| Figure 4 | `05_de/volcano.png` |
| Figure 5 | `09_cnv/dosage_coupling_density.png` |
| Figure 6 | `12_programmes/umap_cell_state.png` |
| Figure 7 | `11_infercnv/cnv_heatmap.png` |
| Figure 8 | `12_programmes/GSE184880_programme_by_compartment.png` |
| Figure 9 | `08_immune/association_heatmap.png` |
| Figure 10 | `14_patient_level/untreated_patient_scatter.png` |
| Figure 11 | `14_patient_level/paired_changes.png` |
| Figure 12 | `16_positive_controls/positive_control_forest.png` |
