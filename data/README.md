# data folder

Input data for `HGSOC_ecDNA_analysis.Rmd`. 

## data/raw: public datasets

| File/folder | Dataset | Source |
|---|---|---|
| `GSE32062_eset.rds` | GSE32062, 260 HGSOC (training cohort) | GEO series matrix (GEOquery) |
| `GSE140082_eset.rds` | GSE140082, ICON7 translational cohort (validation) | GEO series matrix |
| `GSE26712_eset.rds` | GSE26712, 185 tumours + 10 normal surface epithelium (validation; tumour vs normal) | GEO series matrix |
| `GSE9891_eset.rds` | GSE9891, Tothill cohort (immune profiling) | GEO series matrix |
| `TCGA_OV_rna_se.rds` | TCGA-OV RNA-seq, STAR counts (validation; copy number) | GDC, prepared with TCGAbiolinks |
| `TCGA_OV_cn_se.rds` | TCGA-OV gene-level copy number, ABSOLUTE LiftOver | GDC, prepared with TCGAbiolinks |
| `TCGA-CDR-SupplementalTableS1.xlsx` | TCGA Pan-Cancer Clinical Data Resource (survival endpoints) | GDC (Liu et al. 2018) |
| `GSE184880/GSE184880_RAW.tar` | Single-cell RNA-seq: 7 untreated HGSOC + 5 normal ovaries | GEO supplementary file |
| `GSE165897/GSE165897_UMIcounts_HGSOC.tsv.gz`, `GSE165897_cellInfo_HGSOC.tsv.gz` | Single-cell RNA-seq: 11 patients before and after neoadjuvant chemotherapy | GEO supplementary files |

The other files in `data/raw/` (`*_series_matrix.txt.gz`, `GPL*.annot.gz`, `GDCdata/`) are the original downloads
behind the `.rds` objects.

## data/reference: reference files

| File | Content | Source |
|---|---|---|
| `ecDNA_gene_master_list.csv` | All genes from the five ecDNA source lists, with their sources | compiled for this project from four published ecDNA studies (Bailey 2024, Kim 2024, Wang 2024, Lv 2025) |
| `ecDNA_gene_core_list.csv` | Core catalogue: genes found in at least two source lists (433 genes) | derived from the master list |
| `ecDNA_panel_347_genes.csv` | The 347-gene panel we used in the analysis (core genes measured in all five bulk cohorts), with each gene's sources and which subsets it belongs to: immune-related (108), non-immune (239), strict (216), tumour-vs-normal filtered (54). For reference only: the notebook rebuilds the panel from the core list in Step 04 |
| `hg38_gencode_v27.txt` | Gene positions, used to order genes for copy-number inference | Broad Institute (CTAT) |
| `h.all.v2024.1.Hs.symbols.gmt` | MSigDB Hallmark gene sets (used if the msigdbr package cannot supply them) | MSigDB 2024.1 |
| `MCPcounter_genes.txt`, `MCPcounter_probesets.txt` | MCP-counter marker tables | MCP-counter GitHub repository (Becht et al. 2016) |

## Created when the notebook runs
`data/processed/` (analysis-ready objects, including the frozen survival model), `results/` and `logs/`.
