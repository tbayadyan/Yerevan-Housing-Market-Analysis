library(readxl)
library(dplyr)
library(tidyr)
library(sf)

read_cba_sheet <- function(path, sheet, new_names) {
  raw <- read_excel(path, sheet = sheet, skip = 1)
  names(raw) <- c("date", new_names)
  raw %>%
    mutate(date = as.Date(date)) %>%
    filter(!is.na(date)) %>%
    mutate(across(-date, as.numeric))
}

index_names <- c("Armenia (all housing)", "Apartments, Armenia", "Yerevan",
                 "Center", "East", "North", "South", "West",
                 "Outside Yerevan", "Individual houses")

count_names <- c("All housing, Armenia", "Apartments, Armenia",
                 "Center", "East", "North", "South", "West",
                 "Outside Yerevan", "Individual houses",
                 "Value: all housing", "Value: apartments", "Value: houses",
                 "Value: Center", "Value: East", "Value: North",
                 "Value: South", "Value: West", "Value: Outside Yerevan")

zone_levels <- c("Center", "North", "East", "West", "South")

cba_file <- "data/cba_rppi_export.xlsx"

price_index <- read_cba_sheet(cba_file, 3, index_names) %>%
  pivot_longer(-date, names_to = "series", values_to = "index")

price_yoy <- read_cba_sheet(cba_file, 1, index_names) %>%
  pivot_longer(-date, names_to = "series", values_to = "yoy_growth")

price_qoq <- read_cba_sheet(cba_file, 2, index_names) %>%
  pivot_longer(-date, names_to = "series", values_to = "qoq_growth")

prices <- price_index %>%
  left_join(price_yoy, by = c("date", "series")) %>%
  left_join(price_qoq, by = c("date", "series")) %>%
  mutate(year = as.integer(format(date, "%Y")),
         quarter = (as.integer(format(date, "%m")) + 2) %/% 3,
         period = ifelse(date < as.Date("2022-01-01"),
                         "Before 2022 (2018-2021)",
                         "From 2022 (2022-2026)"))

transactions <- read_cba_sheet(cba_file, 5, count_names) %>%
  select(date, all_of(zone_levels)) %>%
  pivot_longer(-date, names_to = "zone", values_to = "sales") %>%
  mutate(zone = factor(zone, levels = zone_levels),
         year = as.integer(format(date, "%Y")))

yerevan_sales <- transactions %>%
  group_by(date) %>%
  summarise(sales = sum(sales)) %>%
  mutate(sales_yoy = 100 * (sales / lag(sales, 4) - 1))

yerevan_prices <- prices %>%
  filter(series == "Yerevan")

zone_prices <- prices %>%
  filter(series %in% zone_levels) %>%
  rename(zone = series) %>%
  mutate(zone = factor(zone, levels = zone_levels))

zone_change <- zone_prices %>%
  filter(year %in% c(2021, 2025)) %>%
  group_by(zone, year) %>%
  summarise(avg_index = mean(index), .groups = "drop") %>%
  pivot_wider(names_from = year, values_from = avg_index,
              names_prefix = "y") %>%
  mutate(pct_change = 100 * (y2025 / y2021 - 1))

district_zones <- read.csv("data/district_zones.csv")

yerevan_map <- st_read("data/yerevan_districts/Yerevan-Districts.shp",
                       quiet = TRUE) %>%
  select(district = Name_en) %>%
  left_join(district_zones, by = "district") %>%
  left_join(zone_change, by = "zone") %>%
  mutate(zone = factor(zone, levels = zone_levels))
