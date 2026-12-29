#!/bin/sh
# Usage: singularity run [--bind ...] inpred.sif [InPreD_README.Rmd] RUN_ID
# Example: singularity run --bind $(pwd):/app inpred.sif InPreD_pipeline_OUS-Ahus_README.Rmd 250606_AAAAAAAA_BBBB_CCCCCCCCCC

TARGET="${1:-InPreD_README.Rmd}"
RUN_ID="${2}"

if [ -z "$RUN_ID" ]; then
    echo "Error: RUN_ID is required"
    echo "Usage: singularity run inpred.sif [Rmd_file] RUN_ID"
    exit 1
fi

# Extract date from RUN_ID (first part before underscore)
RUN_ID_DATE="${RUN_ID%%_*}"

# Determine output filename
if [ "$TARGET" = "InPreD_README.Rmd" ]; then
    OUTPUT_FILE="InPreD_README_${RUN_ID_DATE}.html"
else
    OUTPUT_FILE="${TARGET%.Rmd}_${RUN_ID_DATE}.html"
fi

# Ensure output files are readable/writable by group and others (666)
umask 0002

cd /app
Rscript -e "rmarkdown::render(input = '${TARGET}', output_file = '${OUTPUT_FILE}', params = list(args = '${RUN_ID}'))"
chmod 666 "${OUTPUT_FILE}"
