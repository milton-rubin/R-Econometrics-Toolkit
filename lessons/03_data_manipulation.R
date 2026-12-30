# 03. Manipulation and reshaping with dplyr and tidyr
suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
})

air <- as_tibble(airquality)
air |> filter(!is.na(Ozone)) |> arrange(desc(Ozone)) |> select(Month, Day, Ozone) |> head(3)

monthly <- air |>
  mutate(temp_c = (Temp - 32) * 5 / 9) |>
  group_by(Month) |>
  summarise(mean_ozone = mean(Ozone, na.rm = TRUE), mean_temp_c = mean(temp_c),
            missing_ozone = sum(is.na(Ozone)), .groups = "drop")
monthly

# Wide to long and back
long <- monthly |> pivot_longer(-Month, names_to = "measure", values_to = "value")
head(long)
long |> pivot_wider(names_from = measure, values_from = value)

# Joins: keep every row on the left, add matching columns from the right
labels <- tibble(Month = 5:9, month_name = month.name[5:9])
monthly |> left_join(labels, by = "Month")
