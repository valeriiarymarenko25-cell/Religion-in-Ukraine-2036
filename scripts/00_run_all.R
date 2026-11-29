# Religion in Europe, 2036: Ukraine
# Master script for reproducing the analysis

required_packages <- c(
  "tidyverse",
  "haven",
  "foreign",
  "readxl",
  "janitor",
  "survey",
  "broom"
)

missing_packages <- required_packages[
  !vapply(
    required_packages,
    requireNamespace,
    logical(1),
    quietly = TRUE
  )
]

if (length(missing_packages) > 0) {
  install.packages(
    missing_packages,
    repos = "https://cloud.r-project.org"
  )
}

dir.create(
  "data processed",
  showWarnings = FALSE
)

dir.create(
  "results",
  showWarnings = FALSE
)

scripts <- c(
  "scripts/01_data_preparation.R",
  "scripts/02_operationalization.R",
  "scripts/03_descriptive_analysis.R",
  "scripts/04_backcasting.R",
  "scripts/05_forecasting.R"
)

for (script in scripts) {
  message("Running: ", script)
  source(script)
}

writeLines(
  capture.output(sessionInfo()),
  "results/session_info.txt"
)

message("Analysis completed successfully.")