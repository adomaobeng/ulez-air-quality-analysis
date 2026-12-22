# PROJECT: Exploring the Impact of ULEZ on Local Air Quality
# AUTHOR: Ama Obeng
# DATE: September 2026
# PURPOSE: Load required packages and define global settings


# Load required packages
library(openair)
library(tidyverse)
library(ggplot2)
library(dplyr)
library(tidyr)
library(knitr)
library(kableExtra)

# Define global settings
options(stringsAsFactors = FALSE)
options(scipen = 999)

# Define date of ULEZ implementation
ULEZ_DATE <- as.Date("2019-04-08")

cat("Setup complete. Packages loaded.\n")
cat("ULEZ implementation date:", as.character(ULEZ_DATE), "\n")