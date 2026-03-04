#!/usr/bin/env Rscript
#
# compute-centiles.r
#
# Compute brainchart lifespan centile estimates (with bootstrap CIs)
# for GMV, WMV, sGMV, and Ventricles.
#
# Runs inside the pwighton/lifespan-r docker container.
# Called by compute-centiles.sh
#
# Usage: Rscript /project/docker/compute-centiles.r <input.csv> <output.csv> [cores]

# Load the Calc.Novel function first (it calls rm(list=ls()))
source("/project/920.calc-novel-wo-subset-function.r")

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2) {
  stop("Usage: Rscript compute-centiles.r <input.csv> <output.csv> [cores]")
}

input_file  <- args[1]
output_file <- args[2]
n_cores     <- if (length(args) >= 3) as.integer(args[3]) else 4L

cat("Input: ", input_file, "\n")
cat("Output:", output_file, "\n")
cat("Cores: ", n_cores, "\n\n")

# Read input data
INPUT <- read.csv(input_file)
cat("Loaded", nrow(INPUT), "rows from input\n\n")

# Measurements to process
measurements <- c("GMV", "WMV", "sGMV", "Ventricles")

# Factor setup constants
fs_version_levels <- c("Custom", "Custom_T1T2", "FS53", "FS6_T1", "FS6_T1T2", "FSInfant")

# Collect centile columns
centile_cols <- list()

for (meas in measurements) {
  cat("=== Processing:", meas, "===\n")

  # Load models
  fit_file  <- sprintf("/project/Share/RefittedModels/FIT_%s.rds", meas)
  boot_file <- sprintf("/project/Share/RefittedModels/BOOT_%s.rds", meas)
  cat("Loading", fit_file, "\n")
  Fit     <- readRDS(fit_file)
  cat("Loading", boot_file, "\n")
  BootFit <- readRDS(boot_file)

  # Fresh copy of input data for each measurement
  NewData <- INPUT

  # Set factor levels (required before Calc.Novel)
  NewData$fs_version <- factor(NewData$fs_version, levels = fs_version_levels)
  contrasts(NewData$fs_version) <- "contr.sum"
  NewData$sex <- factor(NewData$sex, levels = c("Female", "Male"))

  # Set condition baseline (required; without it Calc.Novel fails)
  # Only set the dx element, preserving the model's stored levels for other factors
  attr(Fit$param, "levels")$dx <- "CN"

  # Run Calc.Novel (transformations are applied automatically from model metadata)
  Result <- Calc.Novel(
    NewData     = NewData,
    Fit         = Fit,
    BootFit     = BootFit,
    Apply       = TRUE,
    NumberCores = n_cores
  )

  # Extract centile columns
  transformed_name <- paste0(meas, "Transformed")
  centile_col   <- paste0(transformed_name, ".q.wre")
  ci_lower_col  <- paste0(transformed_name, ".q.wre.bootl")
  ci_upper_col  <- paste0(transformed_name, ".q.wre.bootu")

  centile_cols[[paste0(meas, "_centile")]]           <- Result$data[[centile_col]]
  centile_cols[[paste0(meas, "_centile_ci95_lower")]] <- Result$data[[ci_lower_col]]
  centile_cols[[paste0(meas, "_centile_ci95_upper")]] <- Result$data[[ci_upper_col]]

  cat("Done:", meas, "\n\n")
}

# Append centile columns to original input
OUTPUT <- cbind(INPUT, as.data.frame(centile_cols, check.names = FALSE))

# Write output
write.csv(OUTPUT, output_file, row.names = FALSE)
cat("Wrote output to:", output_file, "\n")
