#!/usr/bin/env bash
#
# compute-centiles.sh
#
# Compute brainchart lifespan centile estimates (with bootstrap CIs)
# for GMV, WMV, sGMV, and Ventricles from an input CSV.
#
# Usage: ./compute-centiles.sh <input.csv> [output.csv] [--cores N]
#
# Examples:
#   ./compute-centiles.sh data/brainchart-ds002785.csv
#   ./compute-centiles.sh data/input.csv data/output.csv --cores 8

set -euo pipefail

usage() {
  echo "Usage: $(basename "$0") <input.csv> [output.csv] [--cores N]"
  echo ""
  echo "Compute brainchart lifespan centile estimates for GMV, WMV, sGMV, Ventricles."
  echo ""
  echo "Arguments:"
  echo "  input.csv     Input CSV file (brainchart format)"
  echo "  output.csv    Output CSV file (default: <input>-centiles.csv)"
  echo "  --cores N     Number of cores for bootstrap (default: 4)"
  echo "  --docker IMG  Docker image to use (default: pwighton/lifespan-r:latest)"
  exit 1
}

# Parse arguments
INPUT=""
OUTPUT=""
CORES=4
DOCKER_IMAGE="pwighton/lifespan-r:latest"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --cores)
      CORES="$2"
      shift 2
      ;;
    --docker)
      DOCKER_IMAGE="$2"
      shift 2
      ;;
    -h|--help)
      usage
      ;;
    *)
      if [[ -z "$INPUT" ]]; then
        INPUT="$1"
      elif [[ -z "$OUTPUT" ]]; then
        OUTPUT="$1"
      else
        echo "Error: unexpected argument '$1'"
        usage
      fi
      shift
      ;;
  esac
done

if [[ -z "$INPUT" ]]; then
  echo "Error: input CSV file required"
  usage
fi

# Resolve to absolute path
INPUT="$(cd "$(dirname "$INPUT")" && pwd)/$(basename "$INPUT")"

if [[ ! -f "$INPUT" ]]; then
  echo "Error: input file not found: $INPUT"
  exit 1
fi

# Default output
if [[ -z "$OUTPUT" ]]; then
  OUTPUT="${INPUT%.csv}-centiles.csv"
else
  OUTPUT="$(cd "$(dirname "$OUTPUT")" && pwd)/$(basename "$OUTPUT")"
fi

# Check docker
if ! command -v docker &>/dev/null; then
  echo "Error: docker is not installed or not in PATH"
  exit 1
fi

# Resolve project root (parent of docker/)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Input file's directory for docker mount
INPUT_DIR="$(dirname "$INPUT")"
INPUT_BASENAME="$(basename "$INPUT")"
OUTPUT_BASENAME="$(basename "$OUTPUT")"
OUTPUT_DIR="$(dirname "$OUTPUT")"

# If output dir differs from input dir, we need a separate mount
# For simplicity, write output to input dir then move if needed
DOCKER_OUTPUT="/data/${OUTPUT_BASENAME}"
MOVE_OUTPUT=false
if [[ "$OUTPUT_DIR" != "$INPUT_DIR" ]]; then
  MOVE_OUTPUT=true
  DOCKER_OUTPUT="/data/${OUTPUT_BASENAME}"
fi

echo "Input:   $INPUT"
echo "Output:  $OUTPUT"
echo "Cores:   $CORES"
echo "Project: $PROJECT_DIR"
echo ""

docker run --rm \
  -v "${PROJECT_DIR}:/project" \
  -v "${INPUT_DIR}:/data" \
  "${DOCKER_IMAGE}" \
  Rscript /project/docker/compute-centiles.r \
    "/data/${INPUT_BASENAME}" \
    "${DOCKER_OUTPUT}" \
    "$CORES"

# Move output if it was written to a different location
if [[ "$MOVE_OUTPUT" = true ]]; then
  mv "${INPUT_DIR}/${OUTPUT_BASENAME}" "$OUTPUT"
fi

echo ""
echo "Done. Output written to: $OUTPUT"
