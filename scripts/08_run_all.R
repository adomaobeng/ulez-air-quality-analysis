# PURPOSE: Run all scripts in order

cat("RUNNING ALL SCRIPTS\n")


#scripts in order
scripts <- c(
  "00_setup.R",
  "01_data_import_initial.R",
  "02_data_cleaning.R",
  "03_w_normalisation.R",
  "04_additional_sites.R",
  "05_master_dataset.R",
  "06_summary_tables.R",
  "07_figures.R"
)

# Run each script
for (script in scripts) {
  if (file.exists(script)) {
    cat("Running:", script, "\n")
    source(script, echo = TRUE)
  } else {
    cat("\nScript not found:", script, "\n")
  }
}
cat("\ncomplete")