# PURPOSE: Generate all figures for  report

# Load master dataset
all_sites <- readRDS("all_sites_master_dataset.rds")

# Site labels
site_labels <- data.frame(
  source = c("MY1", "WM6", "WM0", "IS2", "IS6", "BY7"),
  label = c("Marylebone Rd", "Oxford St", "Horseferry Rd", "Holloway Rd", "Arsenal", "Harwood Ave")
)

# FIGURE 1: NO2 REDUCTIONS BAR CHART


no2_data <- all_sites %>%
  mutate(period = ifelse(date < as.Date("2019-04-08"), "Pre", "Post")) %>%
  group_by(source, period) %>%
  summarise(mean_no2 = mean(no2, na.rm = TRUE), .groups = "drop") %>%
  filter(!is.na(mean_no2)) %>%
  left_join(site_labels, by = "source")

no2_data$label <- factor(no2_data$label, 
                         levels = c("Marylebone Rd", "Oxford St", "Horseferry Rd", 
                                    "Holloway Rd", "Arsenal", "Harwood Ave"))

ggplot(no2_data, aes(x = label, y = mean_no2, fill = period)) +
  geom_bar(stat = "identity", position = position_dodge(0.8), width = 0.7) +
  labs(title = "NO₂ Reductions After ULEZ",
       x = "Site", y = "NO₂ (µg/m³)", fill = "Period") +
  scale_fill_manual(values = c("Pre" = "#E74C3C", "Post" = "#2ECC71")) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave("no2_reductions.png", width = 9, height = 5, dpi = 300)


# FIGURE 2: PM10 REDUCTIONS BAR CHART


pm10_data <- all_sites %>%
  mutate(period = ifelse(date < as.Date("2019-04-08"), "Pre", "Post")) %>%
  group_by(source, period) %>%
  summarise(mean_pm10 = mean(pm10, na.rm = TRUE), .groups = "drop") %>%
  filter(!is.na(mean_pm10)) %>%
  left_join(site_labels, by = "source")

pm10_data$label <- factor(pm10_data$label, 
                          levels = c("Marylebone Rd", "Oxford St", "Horseferry Rd", 
                                     "Holloway Rd", "Arsenal", "Harwood Ave"))

ggplot(pm10_data, aes(x = label, y = mean_pm10, fill = period)) +
  geom_bar(stat = "identity", position = position_dodge(0.8), width = 0.7) +
  labs(title = "PM10 Reductions After ULEZ",
       x = "Site", y = "PM10 (µg/m³)", fill = "Period") +
  scale_fill_manual(values = c("Pre" = "#E74C3C", "Post" = "#2ECC71")) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave("pm10_reductions.png", width = 9, height = 5, dpi = 300)


# FIGURE 3: NO2 PERCENTAGE CHANGE


no2_pct <- all_sites %>%
  mutate(period = ifelse(date < as.Date("2019-04-08"), "Pre", "Post")) %>%
  group_by(source, period) %>%
  summarise(mean_no2 = mean(no2, na.rm = TRUE), .groups = "drop") %>%
  filter(!is.na(mean_no2)) %>%
  group_by(source) %>%
  filter(n() == 2) %>%
  summarise(
    pct_change = round((mean_no2[period == "Post"] - mean_no2[period == "Pre"]) / 
                         mean_no2[period == "Pre"] * 100, 1),
    .groups = "drop"
  ) %>%
  left_join(site_labels, by = "source") %>%
  mutate(pct_positive = -pct_change)

no2_pct$label <- factor(no2_pct$label, 
                        levels = no2_pct$label[order(no2_pct$pct_positive)])

ggplot(no2_pct, aes(x = label, y = pct_positive, fill = pct_positive)) +
  geom_bar(stat = "identity") +
  geom_text(aes(label = paste0(pct_change, "%")), hjust = -0.2, size = 4) +
  coord_flip() +
  labs(title = "NO₂ Percentage Reduction",
       x = "Site", y = "Reduction (%)") +
  scale_fill_gradient(low = "lightblue", high = "#2ECC71") +
  theme_minimal() +
  theme(legend.position = "none")

ggsave("no2_pct_reduction.png", width = 8, height = 4.5, dpi = 300)

# FIGURE 4: PM10 PERCENTAGE CHANGE

pm10_pct <- all_sites %>%
  mutate(period = ifelse(date < as.Date("2019-04-08"), "Pre", "Post")) %>%
  group_by(source, period) %>%
  summarise(mean_pm10 = mean(pm10, na.rm = TRUE), .groups = "drop") %>%
  filter(!is.na(mean_pm10)) %>%
  group_by(source) %>%
  filter(n() == 2) %>%
  summarise(
    pct_change = round((mean_pm10[period == "Post"] - mean_pm10[period == "Pre"]) / 
                         mean_pm10[period == "Pre"] * 100, 1),
    .groups = "drop"
  ) %>%
  left_join(site_labels, by = "source") %>%
  mutate(pct_positive = -pct_change)

pm10_pct$label <- factor(pm10_pct$label, 
                         levels = pm10_pct$label[order(pm10_pct$pct_positive)])

ggplot(pm10_pct, aes(x = label, y = pct_positive, fill = pct_positive)) +
  geom_bar(stat = "identity") +
  geom_text(aes(label = paste0(pct_change, "%")), hjust = -0.2, size = 4) +
  coord_flip() +
  labs(title = "PM10 Percentage Reduction",
       x = "Site", y = "Reduction (%)") +
  scale_fill_gradient(low = "lightblue", high = "#3498DB") +
  theme_minimal() +
  theme(legend.position = "none")

ggsave("pm10_pct_reduction.png", width = 8, height = 4.5, dpi = 300)

# FIGURE 5: RAW VS NORMALISED NO2 
if (file.exists("normalised_no2_results.rds")) {
  
  norm_results <- readRDS("normalised_no2_results.rds")
  
  # Reshape data for plotting
  plot_data <- norm_results %>%
    select(date, code, no2, normalised) %>%
    pivot_longer(cols = c(no2, normalised),
                 names_to = "type",
                 values_to = "value") %>%
    mutate(type = ifelse(type == "no2", "Raw (Observed)", "Weather-Normalised"))
  
  ggplot(plot_data, aes(x = date, y = value, colour = type)) +
    geom_line(size = 0.8, alpha = 0.8) +
    facet_wrap(~code, scales = "free_y", ncol = 1) +
    geom_vline(xintercept = as.Date("2019-04-08"), 
               linetype = "dashed", colour = "red", size = 1) +
    annotate("text", x = as.Date("2019-04-08") + 30, 
             y = Inf, label = "ULEZ starts", hjust = 0, vjust = 2, colour = "red") +
    labs(title = "Raw vs Weather-Normalised NO₂ at London Sites",
         x = "Date", y = "NO₂ (µg/m³)") +
    theme_minimal() +
    theme(legend.position = "bottom")
  
  ggsave("raw_vs_normalised_no2.png", width = 10, height = 8, dpi = 300)
}

# FIGURE 6: IS2 RAW TREND

is2_raw_data <- all_sites %>%
  filter(source == "IS2") %>%
  mutate(period = ifelse(date < as.Date("2019-04-08"), "Pre-ULEZ", "Post-ULEZ"))

ggplot(is2_raw_data, aes(x = date, y = no2)) +
  geom_line(colour = "blue", alpha = 0.5) +
  geom_smooth(method = "loess", colour = "red", se = FALSE) +
  geom_vline(xintercept = as.Date("2019-04-08"), 
             linetype = "dashed", colour = "black", size = 1) +
  annotate("text", x = as.Date("2019-04-08") + 30, y = 80, 
           label = "ULEZ starts", colour = "black") +
  labs(title = "Raw NO₂ Trend at Islington Holloway Road",
       x = "Date", y = "NO₂ (µg/m³)") +
  theme_minimal()

ggsave("is2_raw_trend.png", width = 10, height = 6, dpi = 300)
