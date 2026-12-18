# Snakemake workflow for the HGSOC ecDNA analysis.
#
# Steps:
#   1. r_packages    install the exact R package versions recorded in renv.lock
#   2. download_data download all public input data into data/
#   3. analysis      knit HGSOC_ecDNA_analysis.Rmd, which writes results/ and the HTML report
#
# Run everything:    pixi run reproduce
# See the plan only: pixi run dry-run

rule all:
    input:
        "logs/.analysis_complete"


rule r_packages:
    input:
        "renv.lock"
    output:
        touch("logs/.r_packages_restored")
    log:
        "logs/r_packages.log"
    shell:
        """
        Rscript -e 'if (!requireNamespace("renv", quietly = TRUE)) install.packages("renv", repos = "https://cloud.r-project.org"); renv::restore(lockfile = "renv.lock", library = .libPaths()[1], prompt = FALSE)' > {log} 2>&1
        """


rule download_data:
    input:
        script="download_data.R",
        packages="logs/.r_packages_restored",
    output:
        touch("data/raw/.download_complete")
    log:
        "logs/download_data.log"
    shell:
        "Rscript {input.script} > {log} 2>&1"


rule analysis:
    input:
        notebook="HGSOC_ecDNA_analysis.Rmd",
        data="data/raw/.download_complete",
        packages="logs/.r_packages_restored",
    output:
        touch("logs/.analysis_complete")
    log:
        "logs/analysis.log"
    shell:
        """
        Rscript -e 'rmarkdown::render("{input.notebook}")' > {log} 2>&1
        """
