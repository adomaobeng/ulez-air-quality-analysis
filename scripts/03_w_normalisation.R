# PURPOSE: Apply manual weather normalisation to MY1


data <- readRDS("ulez_all_sites_data.rds")

# Prepare data for normalisation
norm_data <- data %>%
  select(date, code, site, no2, ws, wd, air_temp) %>%
  filter(code %in% c("MY1", "IS2")) %>%
  filter(!is.na(ws), !is.na(wd), !is.na(air_temp), !is.na(no2))

cat("Data prepared:", nrow(norm_data), "rows\n")

# Normalisation function
normalise_pollutant <- function(data, pollutant, weather_vars = c("ws", "wd", "air_temp")) {
  
  formula <- as.formula(paste(pollutant, "~", paste(weather_vars, collapse = " + ")))
  
  # Fit model to pre ULEZ data
  pre_data <- data %>% filter(date < as.Date("2019-04-08"))
  
  if (nrow(pre_data) < 30) {
    # Not enough pre-data - use all data
    model <- lm(formula, data = data, na.action = na.omit)
  } else {
    model <- lm(formula, data = pre_data, na.action = na.omit)
  }
  
  # Predict pollution based on weather
  data$predicted <- predict(model, newdata = data)
  
  # Calculate residual and normalised value
  mean_pollutant <- mean(data[[pollutant]], na.rm = TRUE)
  data$normalised <- data[[pollutant]] - data$predicted + mean_pollutant
  
  # Store model for later
  attr(data, "model") <- model
  
  return(data)
}

# Apply normalisation
norm_results <- norm_data %>%
  group_by(code) %>%
  group_modify(~ normalise_pollutant(.x, "no2")) %>%
  ungroup()


saveRDS(norm_results, "normalised_no2_results.rds")

cat("\nomplete\n")