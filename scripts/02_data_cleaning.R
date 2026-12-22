#DATA CLEANING AND PREPARATION

data <- readRDS("ulez_all_sites_data.rds")

# Check what columns exist
cat("\nColumn names:\n")
print(names(data))

# Create focused dataset with correct column names
focused_data <- data %>%
  select(date, code, site, 
         no2, pm10, pm25, 
         ws, wd, air_temp)

# Check if 'rh' exists - if not, skip it
if ("rh" %in% names(data)) {
  focused_data <- focused_data %>%
    mutate(rh = data$rh)
}


saveRDS(focused_data, file = "ulez_focused_data.rds")
write.csv(focused_data, file = "ulez_focused_data.csv", row.names = FALSE)

# Create NO2-focused dataset with pre/post ULEZ indicator
no2_data <- data %>%
  select(date, code, site, 
         no2,           # Main pollutant
         ws, wd, air_temp) %>%  # Weather variables for normalisation
  mutate(
    year = as.numeric(format(date, "%Y")),
    month = as.numeric(format(date, "%m")),
    quarter = as.numeric(format(date, "%q")),
    ulez_period = case_when(
      date < as.Date("2019-04-08") ~ "Pre-ULEZ",
      date >= as.Date("2019-04-08") ~ "Post-ULEZ"
    )
  )

# Save NO2-focused dataset
saveRDS(no2_data, file = "no2_analysis_data.rds")
write.csv(no2_data, file = "no2_analysis_data.csv", row.names = FALSE)

# Data quality summary
cat("DATA QUALITY SUMMARY\n")

# Check which pollutants each site measures
data %>%
  group_by(code) %>%
  summarise(
    has_pm25 = sum(!is.na(pm25)) > 0,
    pm25_count = sum(!is.na(pm25)),
    pm10_count = sum(!is.na(pm10)),
    no2_count = sum(!is.na(no2)),
    total_rows = n()
  ) %>%
  print()

cat("\ncomplete\n")