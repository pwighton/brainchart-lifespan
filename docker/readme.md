# Lifespan R Docker Container

Docker container for running the lifespan brain growth curve R scripts with support for both batch execution and interactive Jupyter notebooks.

## Prerequisites

- Docker installed on your system
- Project R scripts
- Data files (csv)

## Building the Image

From the `docker/` directory:

```bash
docker build -t pwighton/brainchart-lifespan-r .
```

Or from the project root:

```bash
docker build -t pwighton/brainchart-lifespan-r -f docker/Dockerfile docker/
```

## Usage

The container supports three main modes of operation:

### 1. Jupyter Notebook (Interactive Development)

```bash
docker run -p 8888:8888 \
  -v /path/to/project:/project \
  -v /path/to/data:/data \
  pwighton/brainchart-lifespan-r
```

Then open http://localhost:8888 in your browser. Create new R notebooks or open existing `.r` files.

### 2. Run R Scripts Directly

```bash
docker run \
  -v /path/to/project:/project \
  -v /path/to/data:/data \
  pwighton/brainchart-lifespan-r Rscript 310.fitting.r
```

### 3. Interactive R Session

```bash
docker run -it \
  -v /path/to/project:/project \
  -v /path/to/data:/data \
  pwighton/brainchart-lifespan-r R
```

### 4. Interactive Bash Shell

```bash
docker run -it \
  -v /path/to/project:/project \
  -v /path/to/data:/data \
  pwighton/brainchart-lifespan-r bash
```

### Show Help

```bash
docker run pwighton/brainchart-lifespan-r help
```

## Mount Points

| Path | Purpose |
|------|---------|
| `/project` | R scripts (this is the working directory) |
| `/data` | Data files (CSV inputs, RDS outputs) |

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `JUPYTER_TOKEN` | Jupyter authentication token | empty (no auth) |
| `R_LIBS_USER` | Additional R library path | not set |

### Example with Jupyter Token

```bash
docker run -p 8888:8888 \
  -e JUPYTER_TOKEN=mysecrettoken \
  -v /path/to/project:/project \
  -v /path/to/data:/data \
  pwighton/brainchart-lifespan-r jupyter
```

## Installed R Packages

- `gamlss` - Generalized Additive Models for Location Scale and Shape
- `doSNOW` - Parallel processing backend
- `foreach` - Parallel iteration

## Parallel Processing

The scripts use `doSNOW` for parallel bootstrapping. The number of workers is configured in `300.variables.r`:

```r
BOOT.OPT <- list(
  Number.Cluster=6,  # Adjust based on available CPU cores
  ...
)
```

When running in Docker, you may want to limit CPU usage:

```bash
docker run --cpus=4 \
  -v /path/to/project:/project \
  -v /path/to/data:/data \
  pwighton/brainchart-lifespan-r Rscript 310.fitting.r
```

## Troubleshooting

### Permission Issues

If you encounter permission issues with mounted volumes, you can run as your user:

```bash
docker run --user $(id -u):$(id -g) \
  -v /path/to/project:/project \
  -v /path/to/data:/data \
  pwighton/brainchart-lifespan-r Rscript 310.fitting.r
```

### Memory Issues

For large datasets or many bootstrap replicates, increase Docker memory:

```bash
docker run --memory=8g \
  -v /path/to/project:/project \
  -v /path/to/data:/data \
  pwighton/brainchart-lifespan-r Rscript 310.fitting.r
```
