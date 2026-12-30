# 05. Graphics with ggplot2
suppressPackageStartupMessages(library(ggplot2))
dir.create("outputs", showWarnings = FALSE)

scatter <- ggplot(mtcars, aes(wt, mpg, colour = factor(cyl))) +
  geom_point(size = 2.2) +
  geom_smooth(aes(group = 1), method = "lm", formula = y ~ x, colour = "#1f3a5f") +
  labs(title = "Weight and fuel economy", x = "Weight (1,000 lb)", y = "Miles per gallon",
       colour = "Cylinders") +
  theme_minimal()
ggsave("outputs/scatter.png", scatter, width = 7, height = 4, dpi = 130, bg = "white")

passengers <- data.frame(
  date = seq(as.Date("1949-01-01"), by = "month", length.out = length(AirPassengers)),
  value = as.numeric(AirPassengers))
series <- ggplot(passengers, aes(date, value)) +
  geom_line(colour = "#1f3a5f") +
  labs(title = "Monthly international airline passengers", x = NULL, y = "Thousands") +
  theme_minimal()
ggsave("outputs/series.png", series, width = 7, height = 3.5, dpi = 130, bg = "white")
