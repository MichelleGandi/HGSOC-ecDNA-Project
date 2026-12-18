# ============================================================
# download_data.R
# Downloads every public dataset used in the HGSOC ecDNA analysis into data/raw/
# (and the public reference files into data/reference/)
# How to run: Set the working directory to the project
# folder and run
# ============================================================

options(timeout = 7200) 
dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)
dir.create("data/reference", recursive = TRUE, showWarnings = FALSE)

# Loading packages needed for downloading
if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager")
for (p in c("GEOquery", "Biobase", "TCGAbiolinks", "SummarizedExperiment"))
  if (!requireNamespace(p, quietly = TRUE)) BiocManager::install(p, update = FALSE, ask = FALSE)
suppressPackageStartupMessages({ library(GEOquery); library(TCGAbiolinks); library(SummarizedExperiment) })

# Downloads to a temporary name first, so an interrupted download never leaves a
# half-written file behind; retries up to 5 times if the connection drops.
get_file <- function(url, dest, tries = 5) {
  if (file.exists(dest)) { message("already present: ", dest); return(invisible()) }
  tmp <- paste0(dest, ".part")
  for (i in seq_len(tries)) {
    message("downloading ", basename(dest), " (attempt ", i, ") ...")
    ok <- tryCatch({ download.file(url, tmp, mode = "wb"); TRUE }, error = function(e) FALSE)
    if (ok) { file.rename(tmp, dest); return(invisible()) }
    unlink(tmp); Sys.sleep(30)
  }
  stop("could not download ", basename(dest), " after ", tries, " attempts - run the script again")
}

# ---- 1. Bulk microarray cohorts from GEO ---------------------------
for (gse in c("GSE32062", "GSE140082", "GSE26712", "GSE9891")) {
  rds <- file.path("data/raw", paste0(gse, "_eset.rds"))
  if (file.exists(rds)) { message("already present: ", rds); next }
  message("downloading ", gse, " from GEO ...")
  gl <- getGEO(gse, GSEMatrix = TRUE, AnnotGPL = TRUE, destdir = "data/raw")
  saveRDS(gl, rds)
}

# ---- 2. TCGA-OV from the GDC ---------------------------------------------------
gdc_dir <- "data/raw/GDCdata"

gdc_get <- function(q, chunk = 5, tries = 10) {
  for (i in seq_len(tries)) {
    ok <- tryCatch({ GDCdownload(q, directory = gdc_dir, files.per.chunk = chunk); TRUE },
                   error = function(e) { message("GDC download attempt ", i, " failed: ", conditionMessage(e)); FALSE })
    if (ok) return(invisible(TRUE))
    Sys.sleep(30)
  }
  stop("GDC download still failing after ", tries, " attempts - check your connection and run the script again")
}

# RNA-seq (STAR counts)
rna_rds <- "data/raw/TCGA_OV_rna_se.rds"
if (!file.exists(rna_rds)) {
  q <- GDCquery(project = "TCGA-OV", data.category = "Transcriptome Profiling",
                data.type = "Gene Expression Quantification", workflow.type = "STAR - Counts")
  gdc_get(q)
  saveRDS(GDCprepare(q, directory = gdc_dir), rna_rds)
} else message("already present: ", rna_rds)

# Gene-level copy number (ABSOLUTE LiftOver, the workflow used in the analysis),
# saved as the prepared object the analysis reads
cn_rds <- "data/raw/TCGA_OV_cn_se.rds"
if (!file.exists(cn_rds)) {
  q_cn <- GDCquery(project = "TCGA-OV", data.category = "Copy Number Variation",
                   data.type = "Gene Level Copy Number", workflow.type = "ABSOLUTE LiftOver")
  gdc_get(q_cn)
  se_cn <- GDCprepare(q_cn, directory = gdc_dir); attr(se_cn, "workflow") <- "ABSOLUTE LiftOver"
  saveRDS(se_cn, cn_rds)
} else message("already present: ", cn_rds)

# Curated survival endpoints (TCGA Pan-Cancer Clinical Data Resource, Liu et al. 2018)
get_file("https://api.gdc.cancer.gov/data/1b5f413e-a8d1-4d10-92eb-7c4ae739ed81",
         "data/raw/TCGA-CDR-SupplementalTableS1.xlsx")

# ---- 3. Single-cell atlases from GEO -------------------------------------------
dir.create("data/raw/GSE184880", showWarnings = FALSE)
get_file("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE184nnn/GSE184880/suppl/GSE184880_RAW.tar",
         "data/raw/GSE184880/GSE184880_RAW.tar")

dir.create("data/raw/GSE165897", showWarnings = FALSE)
for (f in c("GSE165897_UMIcounts_HGSOC.tsv.gz", "GSE165897_cellInfo_HGSOC.tsv.gz"))
  get_file(paste0("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE165nnn/GSE165897/suppl/", f),
           file.path("data/raw/GSE165897", f))

# ---- 4. Reference files ----------------------------------------------------------
get_file("https://data.broadinstitute.org/Trinity/CTAT/cnv/hg38_gencode_v27.txt",
         "data/reference/hg38_gencode_v27.txt")                       # gene positions for inferCNV
get_file("https://data.broadinstitute.org/gsea-msigdb/msigdb/release/2024.1.Hs/h.all.v2024.1.Hs.symbols.gmt",
         "data/reference/h.all.v2024.1.Hs.symbols.gmt")               # Hallmark gene sets (fallback)
get_file("https://raw.githubusercontent.com/ebecht/MCPcounter/master/Signatures/genes.txt",
         "data/reference/MCPcounter_genes.txt")                       # MCP-counter marker genes
get_file("https://raw.githubusercontent.com/ebecht/MCPcounter/master/Signatures/probesets.txt",
         "data/reference/MCPcounter_probesets.txt")                   # MCP-counter marker probesets

message("\nDone. Files in data/raw:")
print(list.files("data/raw", recursive = FALSE))
message("Still needed from your project zip (not public downloads): data/reference/ecDNA_gene_core_list.csv and ecDNA_gene_master_list.csv")
