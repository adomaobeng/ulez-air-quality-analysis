# PURPOSE: Import additional sites (WM6, WM0, IS6)

# Import Oxford Street
wm6_data <- importImperial(site = "WM6", year = 2016:2024)
saveRDS(wm6_data, "wm6_data.rds")
cat(" WM6 imported:", nrow(wm6_data), "rows\n")

# Import Arsenal
is6_data <- importImperial(site = "IS6", year = 2016:2024)
saveRDS(is6_data, "is6_data.rds")
cat(" IS6 imported:", nrow(is6_data), "rows\n")

# Import Horseferry Road
wm0_data <- importImperial(site = "WM0", year = 2016:2024)
saveRDS(wm0_data, "horseferry_road_data.rds")
cat(" WM0 imported:", nrow(wm0_data), "rows\n")

# Rename file
file.rename("horseferry_road_data.rds", "wm0_data.rds")

cat("\ncomplete\n")