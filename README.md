# The Rise of Housing Prices in Yerevan After 2022

DS 116 Data Visualization, Final project.
Group 15. Authors: Tamara Bayadyan, Irina Ghahramanyan

## Contents

| Path | What it is |
|---|---|
| `report.Rmd` | Source of the report (no visible code, numbered figures) |
| `report.pdf` | The knitted report |
| `R/prepare_data.R` | Reads and cleans the CBA data; used by the report |
| `data/cba_rppi_export.xlsx` | Central Bank of Armenia RPPI "export all data" file, downloaded 4 Dec 2026 from https://www.cba.am/en/statistics/residential-property-price-index/277 |
| `data/district_zones.csv` | Which of Yerevan's 12 districts belongs to which CBA sub-district (from the CBA RPPI methodology, Appendix A) |
| `data/yerevan_districts/` | Yerevan district shapefile (from the course's spatial lecture) |

## How to reproduce

1. Open the project folder in RStudio, with the working directory set to this folder.
2. Install the packages if needed:
   `install.packages(c("readxl", "dplyr", "tidyr", "ggplot2", "scales", "sf", "patchwork", "ggrepel", "knitr", "kableExtra"))`
3. **Report:** open `report.Rmd` and click **Knit**. This produces `report.pdf`.

Nothing is downloaded at run time, so every run gives exactly the same output.
