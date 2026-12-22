# PURPOSE: Combine all six sites into master dataset

# Load original combined data and extract initial sites
combined_data <- readRDS("ulez_all_sites_data.rds")

my1_data <- combined_data %>% filter(code == "MY1")
is2_data <- combined_data %>% filter(code == "IS2")
by7_data <- combined_data %>% filter(code == "BY7")

# Save individual files
saveRDS(my1_data, "my1_data.rds")
saveRDS(is2_data, "is2_data.rds")
saveRDS(by7_data, "by7_data.rds")

# Load all datasets
my1 <- readRDS("my1_data.rds")
wm6 <- readRDS("wm6_data.rds")
wm0 <- readRDS("wm0_data.rds")
is2 <- readRDS("is2_data.rds")
is6 <- readRDS("is6_data.rds")
by7 <- readRDS("by7_data.rds")

# Combine all sites
all_sites <- bind_rows(
  my1 %>% mutate(source = "MY1"),
  wm6 %>% mutate(source = "WM6"),
  wm0 %>% mutate(source = "WM0"),
  is2 %>% mutate(source = "IS2"),
  is6 %>% mutate(source = "IS6"),
  by7 %>% mutate(source = "BY7")
)

# Save 
saveRDS(all_sites, "all_sites_master_dataset.rds")
write.csv(all_sites, "all_sites_master_dataset.csv", row.names = FALSE)

cat("Total rows:", nrow(all_sites), "\n")