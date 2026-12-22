# Small standalone demo: weather normalisation of NO2 at Marylebone Road (MY1)
# Run on its own; the full pipeline is in 00_setup.R to 08_run_all.R

library(dplyr)
library(tidyr)
library(openair)
my1_data <- importAURN(site = "MY1", year = 2016:2024)

#Normalisation Function
normalise_pollutant <- function(data, pollutant) {
  pre_data <- data %>% filter(date < as.Date("2019-04-08"))
  model <- lm(no2 ~ ws + wd + air_temp, data = pre_data)
  data$predicted <- predict(model, newdata = data)
  data$normalised <- data$no2 - data$predicted + mean(data$no2)
  return(data)
}


my1_norm <- normalise_pollutant(my1_data, "no2")



library(ggplot2)

plot_data <- my1_norm %>%
  select(date, no2, normalised) %>%
  pivot_longer(cols = c(no2, normalised), names_to = "variable", values_to = "value")

ggplot(plot_data, aes(x = date, y = value, colour = variable)) +
  geom_line(size = 0.8) +
  geom_vline(xintercept = as.Date("2019-04-08"), linetype = "dashed", colour = "black") +
  labs(title = "Raw vs Weather-Normalised NO₂ at Marylebone Road",
       x = "Date", y = "NO₂ (µg/m³)") +
  scale_colour_manual(values = c("no2" = "blue", "normalised" = "red")) +
  theme_minimal()