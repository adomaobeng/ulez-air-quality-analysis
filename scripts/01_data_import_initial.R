# PURPOSE: Import data for initial three sites (MY1, BY7, IS2)


# Source setup script
source("00_setup.R")

# Define sites and years
my_sites <- c("MY1", "BY7", "IS2")
years <- 2016:2024

#Import first 3 sites

#empty list to store data
all_data <- list()

# Import data for each site
for (site in my_sites) {
  
  cat("\nProcessing site:", site, "\n")
  
  # Choose correct import function based on site
  if (site == "MY1") {
    for (year in years) {
      tryCatch({
        temp <- importAURN(site = site, year = year)
        all_data[[paste(site, year, sep = "_")]] <- temp
        cat("  ✓ Imported:", site, year, "(", nrow(temp), "rows)\n")
      }, error = function(e) {
        cat("  ✗ Failed:", site, year, "-", e$message, "\n")
      })
    }
  } else {
    for (year in years) {
      tryCatch({
        temp <- importImperial(site = site, year = year)
        all_data[[paste(site, year, sep = "_")]] <- temp
        cat("  ✓ Imported:", site, year, "(", nrow(temp), "rows)\n")
      }, error = function(e) {
        cat("  ✗ Failed:", site, year, "-", e$message, "\n")
      })
    }
  }
}

# Combine all data into one data frame
combined_data <- bind_rows(all_data, .id = "source")


saveRDS(combined_data, file = "ulez_all_sites_data.rds")
write.csv(combined_data, file = "ulez_all_sites_data.csv", row.names = FALSE)

cat("Total rows:", nrow(combined_data), "\n")
cat("Sites imported:", paste(unique(combined_data$code), collapse = ", "), "\n")