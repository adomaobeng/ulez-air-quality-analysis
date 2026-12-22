# PURPOSE: Generate all summary tables

# Load master dataset
all_sites <- readRDS("all_sites_master_dataset.rds")

# Site labels
site_labels <- data.frame(
  source = c("MY1", "WM6", "WM0", "IS2", "IS6", "BY7"),
  label = c("Marylebone Rd", "Oxford St", "Horseferry Rd", "Holloway Rd", "Arsenal", "Harwood Ave"),
  borough = c("Westminster", "Westminster", "Westminster", "Islington", "Islington", "Bromley"),
  type = c("Roadside (AURN)", "Roadside (LAQN)", "Background (LAQN)", 
           "Roadside (LAQN)", "Background (LAQN)", "Roadside (LAQN)")
)

# NO2 SUMMARY


no2_summary <- all_sites %>%
  mutate(period = ifelse(date < as.Date("2019-04-08"), "Pre-ULEZ", "Post-ULEZ")) %>%
  group_by(source, period) %>%
  summarise(
    mean_no2 = round(mean(no2, na.rm = TRUE), 1),
    sd_no2 = round(sd(no2, na.rm = TRUE), 1),
    n = n(),
    .groups = "drop"
  ) %>%
  filter(!is.na(mean_no2))

no2_changes <- no2_summary %>%
  group_by(source) %>%
  filter(n() == 2) %>%
  summarise(
    pre_no2 = mean_no2[period == "Pre-ULEZ"],
    post_no2 = mean_no2[period == "Post-ULEZ"],
    pct_change = round((post_no2 - pre_no2) / pre_no2 * 100, 1),
    .groups = "drop"
  )

write.csv(no2_summary, "no2_summary_all_sites.csv", row.names = FALSE)
write.csv(no2_changes, "no2_changes_all_sites.csv", row.names = FALSE)

cat("\nsaved\n")

# PM10 SUMMARY

pm10_summary <- all_sites %>%
  mutate(period = ifelse(date < as.Date("2019-04-08"), "Pre-ULEZ", "Post-ULEZ")) %>%
  group_by(source, period) %>%
  summarise(
    mean_pm10 = round(mean(pm10, na.rm = TRUE), 1),
    sd_pm10 = round(sd(pm10, na.rm = TRUE), 1),
    n = n(),
    .groups = "drop"
  ) %>%
  filter(!is.na(mean_pm10))

pm10_changes <- pm10_summary %>%
  group_by(source) %>%
  filter(n() == 2) %>%
  summarise(
    pre_pm10 = mean_pm10[period == "Pre-ULEZ"],
    post_pm10 = mean_pm10[period == "Post-ULEZ"],
    pct_change = round((post_pm10 - pre_pm10) / pre_pm10 * 100, 1),
    .groups = "drop"
  )

write.csv(pm10_summary, "pm10_summary_all_sites.csv", row.names = FALSE)
write.csv(pm10_changes, "pm10_changes_all_sites.csv", row.names = FALSE)

cat("\nsaved\n")


# COMBINED  TABLE

summary_table <- site_labels %>%
  left_join(
    no2_changes %>% select(source, pre_no2, post_no2, no2_pct = pct_change),
    by = "source"
  ) %>%
  left_join(
    pm10_changes %>% select(source, pre_pm10, post_pm10, pm10_pct = pct_change),
    by = "source"
  ) %>%
  mutate(
    pre_no2 = ifelse(is.na(pre_no2), "N/A", as.character(round(pre_no2, 1))),
    post_no2 = ifelse(is.na(post_no2), "N/A", as.character(round(post_no2, 1))),
    no2_pct = ifelse(is.na(no2_pct), "N/A", paste0(round(no2_pct, 1), "%")),
    pre_pm10 = ifelse(is.na(pre_pm10), "N/A", as.character(round(pre_pm10, 1))),
    post_pm10 = ifelse(is.na(post_pm10), "N/A", as.character(round(post_pm10, 1))),
    pm10_pct = ifelse(is.na(pm10_pct), "N/A", paste0(round(pm10_pct, 1), "%"))
  ) %>%
  select(Borough = borough, Site = label, Code = source, Type = type,
         Pre_NO2 = pre_no2, Post_NO2 = post_no2, NO2_Change = no2_pct,
         Pre_PM10 = pre_pm10, Post_PM10 = post_pm10, PM10_Change = pm10_pct)

write.csv(summary_table, "summary_table_all_sites.csv", row.names = FALSE)

cat("\ncomplete\n")
