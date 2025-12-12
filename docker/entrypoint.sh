#!/bin/bash
set -e

show_help() {
    cat << EOF
Brainchart Lifespan R Docker Container

Usage:
  docker run [docker-options] <image> <command> [args...]

Commands:
  jupyter     Start Jupyter Notebook server (accessible on port 8888)
  Rscript     Run an R script (e.g., Rscript 310.fitting.r)
  R           Start interactive R session
  bash        Start interactive bash shell
  help        Show this help message

Examples:
  # Start Jupyter Notebook
  docker run -p 8888:8888 -v \$(pwd):/project -v /path/to/data:/data <image> jupyter

  # Run an R script
  docker run -v \$(pwd):/project -v /path/to/data:/data <image> Rscript 310.fitting.r

  # Interactive R session
  docker run -it -v \$(pwd):/project -v /path/to/data:/data <image> R

  # Interactive bash shell
  docker run -it -v \$(pwd):/project -v /path/to/data:/data <image> bash

Mount Points:
  /project    Mount your R scripts here (working directory)
  /data       Mount your data files here (CSV, RDS, etc.)

Environment Variables:
  JUPYTER_TOKEN    Set Jupyter authentication token (default: empty for no auth)
  R_LIBS_USER      Additional R library path

EOF
}

case "$1" in
    jupyter)
        shift
        echo "Starting Jupyter Notebook server..."
        echo "Access at: http://localhost:8888"
        exec jupyter notebook \
            --ip=0.0.0.0 \
            --port=8888 \
            --no-browser \
            --allow-root \
            --NotebookApp.token="${JUPYTER_TOKEN:-}" \
            --NotebookApp.notebook_dir=/project \
            "$@"
        ;;
    Rscript)
        shift
        exec Rscript "$@"
        ;;
    R)
        shift
        exec R "$@"
        ;;
    bash)
        shift
        exec /bin/bash "$@"
        ;;
    help|--help|-h)
        show_help
        exit 0
        ;;
    "")
        show_help
        exit 0
        ;;
    *)
        # Pass through any other command
        exec "$@"
        ;;
esac
