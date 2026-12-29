# Build from the repository root (build context = repo root):
#   docker buildx build --platform linux/amd64 --provenance=false \
#     --output type=docker,dest=./inpred_readme.tar \
#     -t inpred_readme:latest -f container/Dockerfile .
FROM --platform=linux/amd64 rocker/verse:4.5.0

COPY ./InPreD_README.Rmd /app/InPreD_README.Rmd
COPY ./InPreD_pipeline_OUS-Ahus_README.Rmd /app/InPreD_pipeline_OUS-Ahus_README.Rmd
COPY ./renv.lock /app/renv.lock
COPY ./templates /app/templates
COPY ./checklist /app/checklist
COPY ./fig /app/fig
COPY ./fig_v2 /app/fig_v2

RUN set -ex \
    && apt-get update && apt-get install -y --no-install-recommends \
        libcurl4-openssl-dev \
        libssl-dev \
        libxml2-dev \
        libfontconfig1-dev \
        libharfbuzz-dev \
        libfribidi-dev \
    && rm -rf /var/lib/apt/lists/* \
    && Rscript -e "install.packages('renv', repos='https://cloud.r-project.org')" \
    && cd /app && Rscript -e "renv::restore(lockfile='/app/renv.lock', library='/usr/local/lib/R/library', prompt=FALSE)"

ENV PATH="/usr/local/bin:$PATH"

COPY ./container/run.sh /opt/run.sh
RUN chmod +x /opt/run.sh

ENTRYPOINT ["/opt/run.sh"]
