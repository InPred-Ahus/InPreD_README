# Container recipes: build and run the InPreD README SIF

This folder holds the recipes used to build `inpred_readme.sif`, the Singularity/Apptainer
image that create the InPreD README html for each run directly on the TSD.

## Files

| File | Role |
|------|------|
| `inpred_readme.def` | Singularity definition file. Builds the SIF directly, on a Linux machine **with internet access**. |
| `Dockerfile` | Docker equivalent of the def file. Used on macOS (Docker Desktop) to produce an amd64 image tar that is then converted to SIF on the TSD. |
| `run.sh` | Runscript logic, set as the Docker `ENTRYPOINT` so it is preserved as the SIF runscript when building from a Docker image. |

Run every build command below from the **repository root** (the folder containing
`InPreD_README.Rmd`): the `COPY` / `%files` paths are relative to it.

## Build the SIF

### Option 1 — macOS -> tar -> build the SIF on the TSD

On the Mac, from the repo root, with Docker Desktop running:

```bash
docker buildx build \
  --platform linux/amd64 \
  --provenance=false \
  --output type=docker,dest=./inpred_readme.tar \
  -t inpred_readme:latest \
  -f container/Dockerfile .
```

Copy `inpred_readme.tar` to the TSD, then on the TSD:

```bash
apptainer build /data/InPreD/inpred_readme.sif docker-archive:///path/to/inpred_readme.tar
```

- No network is needed on the server: `docker-archive` reads the local tar.
- The SIF runscript comes from `run.sh` (Docker `ENTRYPOINT`).


### Option 2 — build directly from the def file (Linux with internet only)

```bash
singularity build inpred_readme.sif container/inpred_readme.def
```

This pulls `rocker/verse:4.5.0` from Docker Hub, so it requires internet: not possible on the
offline server, and Singularity does not run natively on macOS.

## Run the SIF on the TSD

```bash
# Run from the folder containing the .sif; bind the folder holding the repo files to /app
singularity run --bind /path/to/InPreD_README:/app inpred_readme.sif InPreD_README.Rmd RUN_ID
singularity run --bind /path/to/InPreD_README:/app inpred_readme.sif InPreD_pipeline_OUS-Ahus_README.Rmd 250606_AAAAAAAA_BBBB_CCCCCCCCCC
```

Example as used on the TSD (repo downloaded as a zip next to the `.sif`):

```bash
singularity run --bind $(pwd)/InPreD_README-main:/app inpred_readme.sif InPreD_pipeline_OUS-Ahus_README.Rmd 250606_AAAAAAA_BBBB_CCCCCCCCCC
```

- Both arguments are expected by the runscript (`run.sh`): the Rmd file and the `RUN_ID`.
- `--bind <host folder>:/app` maps a folder on the server to `/app` inside the container. This
  **overrides** the copies of the Rmd/templates baked into the image at build time, so the
  render uses the current repo files on the server, and the html output is written back to
  that same folder. It is named after the date prefix of `RUN_ID`, e.g.
  `InPreD_pipeline_OUS-Ahus_README_250606.html`, with permissions 666.
- To see the runscript embedded in the image:
  `singularity inspect --runscript inpred_readme.sif`.

## Notes

- Option 1 and Option 2 give equivalent SIFs (same content, not byte-identical files).
  `run.sh` holds the runscript logic and is required by both options: the def copies and
  execs it, the Dockerfile COPYs it as `ENTRYPOINT` — so edit `run.sh` only.
- The image contents (files, packages) are still defined twice (`%files`/`%post` in the def
  vs `COPY`/`RUN` in the Dockerfile); keep those in sync when you change them.