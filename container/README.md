# Container recipes: build and run the InPreD README SIF

This folder holds the recipes used to build `inpred_readme.sif`, the Singularity/Apptainer
image that renders the InPreD README html files on the offline Linux server (Singularity only,
no Docker on the server).

## Files

| File | Role |
|------|------|
| `inpred_readme.def` | Singularity definition file. Builds the SIF directly, on a Linux machine **with internet access**. Copies `run.sh` in via `%files` and delegates `%runscript` to it. |
| `Dockerfile` | Docker equivalent of the def file. Used on macOS (Docker Desktop) to produce an amd64 image tar that is then converted to SIF. COPYs `run.sh` and sets it as `ENTRYPOINT`. |
| `run.sh` | **Single source of the runscript logic**, used by both build routes (see Notes). Edit this file to change run behavior. |

Run every build command below from the **repository root** (the folder containing
`InPreD_README.Rmd`): the `COPY` / `%files` paths are relative to it.

## Build the SIF

### Option 1 — macOS -> tar -> build the SIF on the server (recommended, server stays offline)

On the Mac, from the repo root, with Docker Desktop running:

```bash
docker buildx build \
  --platform linux/amd64 \
  --provenance=false \
  --output type=docker,dest=./inpred_readme.tar \
  -t inpred_readme:latest \
  -f container/Dockerfile .
```

Copy `inpred_readme.tar` to the server, then on the server:

```bash
singularity build /data/InPreD/inpred_readme.sif docker-archive:///path/to/inpred_readme.tar
```

- No network is needed on the server: `docker-archive` reads the local tar.
- The SIF runscript comes from `run.sh` (Docker `ENTRYPOINT`).
- First build takes ~20-40 min (`renv::restore`); rebuilds reuse the buildx cache.
- The tar is ~1-2 GB: delete it once the SIF is built. Make sure the server has enough free
  space in `TMPDIR` (the image is unpacked there during the build), and remove the old `.sif`
  first (or add `--force`) when rebuilding.

### Option 2 — build directly from the def file (Linux with internet only)

```bash
singularity build inpred_readme.sif container/inpred_readme.def
```

This pulls `rocker/verse:4.5.0` from Docker Hub, so it requires internet: not possible on the
offline server, and Singularity does not run natively on macOS.

## Run the SIF on the server

```bash
# Run from the folder containing the .sif; bind the folder holding the repo files to /app
singularity run --bind /path/to/InPreD_README:/app inpred_readme.sif InPreD_README.Rmd RUN_ID
singularity run --bind /path/to/InPreD_README:/app inpred_readme.sif InPreD_pipeline_OUS-Ahus_README.Rmd 250606_AAAAAAAA_BBBB_CCCCCCCCCC
```

Example as used on the server (repo downloaded as a zip next to the `.sif`):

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

- Built artifacts are not committed: `*.sif` and `*.tar` are listed in `.gitignore`.
- Option 1 and Option 2 give equivalent SIFs (same content, not byte-identical files).
  `run.sh` holds the runscript logic and is required by both options: the def copies and
  execs it, the Dockerfile COPYs it as `ENTRYPOINT` — so edit `run.sh` only.
- The image contents (files, packages) are still defined twice (`%files`/`%post` in the def
  vs `COPY`/`RUN` in the Dockerfile); keep those in sync when you change them.
