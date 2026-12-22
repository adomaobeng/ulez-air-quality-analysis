# Did London's ULEZ improve air quality?

An evaluation of the effect of London's Ultra Low Emission Zone (ULEZ, introduced 8 April 2019) on roadside and background air pollution, using hourly monitoring data from 2016 to 2024. Written in R as part of my MSc Data Science dissertation at the University of Greenwich (2026).

## What I did

- Pulled hourly NO₂, PM10 and weather data for six monitoring sites across Westminster, Islington and Bromley from the London Air Quality Network (LAQN) and the national AURN network, using the `openair` package.
- Cleaned and combined the sites into one master dataset.
- Compared average concentrations before and after 8 April 2019 at each site.
- Built a simple weather-normalisation model (linear regression on wind speed, wind direction and temperature, fitted on pre-ULEZ data) to check how much of the change could be down to the weather.
- Produced summary tables and charts, with every step in a numbered script so the analysis can be re-run from scratch.

## Sites

| Code | Site | Borough | Type |
|---|---|---|---|
| MY1 | Marylebone Road | Westminster | Roadside (AURN) |
| WM6 | Oxford Street | Westminster | Roadside (LAQN) |
| WM0 | Horseferry Road | Westminster | Background (LAQN) |
| IS2 | Holloway Road | Islington | Roadside (LAQN) |
| IS6 | Arsenal | Islington | Background (LAQN) |
| BY7 | Harwood Avenue | Bromley | Roadside (LAQN) |

## Headline results: NO₂ (mean concentration, µg/m³)

| Site | Before ULEZ | After ULEZ | Change |
|---|---|---|---|
| Oxford Street | 73.4 | 35.7 | -51.4% |
| Marylebone Road | 84.7 | 44.0 | -48.1% |
| Holloway Road | 51.5 | 28.4 | -44.9% |
| Arsenal | 30.4 | 18.6 | -38.8% |
| Horseferry Road | 34.5 | 24.8 | -28.1% |
| Harwood Avenue (Bromley) | n/a | 20.6 | n/a |

NO₂ fell at every site with data on both sides of the start date, with the biggest drops at busy roadside locations. PM10 fell by less (roughly 12% to 25% at the sites with before-and-after data), which fits its mix of sources: a large share comes from brake, tyre and road wear rather than exhaust pipes.

## Limitations

- **Before and after is not proof of cause.** Traffic, fleet turnover, other policies and the COVID-19 lockdowns (2020 to 2021) all overlap with the post-ULEZ period. A before-and-after comparison cannot separate these out.
- **Weather data covered only some sites.** Weather normalisation could only be done where co-located weather measurements existed (mainly Marylebone Road).
- **Harwood Avenue (Bromley) started monitoring in 2019,** so it has no pre-ULEZ baseline.
- **The normalisation method is simple.** It is a linear model and treats wind direction as a plain number, which is a rough fit for a circular variable. Machine-learning approaches such as the `deweather` package (Grange and Carslaw, 2019) would be a stronger next step.
- **A note on the normalised percentage.** The scripts rescale the weather-adjusted series around the average of the whole period. That makes percentage changes on the adjusted series larger than the raw ones without changing the size of the drop in µg/m³ (about 41 µg/m³ at Marylebone Road either way). For that reason the table above quotes the raw changes, which are easier to interpret.

## How to run it

1. Install a recent version of R, plus RStudio.
2. Install the packages:
   ```r
   install.packages(c("openair", "tidyverse", "ggplot2", "dplyr",
                      "tidyr", "knitr", "kableExtra"))
   ```
3. Open the `scripts/` folder as your working directory (in RStudio: Session > Set Working Directory > Choose Directory).
4. Run `08_run_all.R` to execute everything in order, or run the scripts one at a time in numeric order. An internet connection is needed because the data are downloaded from LAQN and AURN.

The scripts create `.rds` and `.csv` data files, summary tables and `.png` charts in the same folder. These are not tracked in the repository.

## Scripts

| Script | What it does |
|---|---|
| `00_setup.R` | Loads packages and sets the ULEZ start date |
| `01_data_import_initial.R` | Imports MY1, BY7 and IS2 |
| `02_data_cleaning.R` | Selects variables and builds the NO₂ analysis dataset |
| `03_w_normalisation.R` | Applies the weather-normalisation model |
| `04_additional_sites.R` | Imports WM6, WM0 and IS6 |
| `05_master_dataset.R` | Combines all six sites |
| `06_summary_tables.R` | Builds the summary tables |
| `07_figures.R` | Draws the charts |
| `08_run_all.R` | Runs all of the above in order |
| `demo_marylebone_normalisation.R` | Small standalone demo of the normalisation step |

## Data sources

- [London Air Quality Network (LAQN)](https://www.londonair.org.uk/)
- [Automatic Urban and Rural Network (AURN)](https://uk-air.defra.gov.uk/networks/network-info?view=aurn)

## Tools

R, openair, tidyverse (dplyr, tidyr, ggplot2), knitr, kableExtra.

## Reference

Grange, S. K. and Carslaw, D. C. (2019). Using meteorological normalisation to detect interventions in air quality time series. *Science of the Total Environment*, 653, 578-588.
