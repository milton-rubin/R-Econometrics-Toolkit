source("R/load_all.R")

# 1
drawdown <- function(prices) prices / cummax(prices) - 1
min(drawdown(c(100, 120, 90, 110, 130)))

# 2
loan_share_over30 <- function(loans) {
  late <- ifelse(loans$dpd > 30, loans$amount, 0)
  tapply(late, loans$product, sum) / tapply(loans$amount, loans$product, sum)
}
loan_share_over30(data.frame(amount = c(10, 30, 20), dpd = c(45, 0, 90),
                             product = c("card", "card", "auto")))

# 3
missing_by_month <- tapply(is.na(airquality$Ozone), airquality$Month, sum)
worst_month <- month.name[as.integer(names(which.max(missing_by_month)))]
worst_month

# 4
classical <- ols_fit(mpg ~ wt, mtcars, robust = FALSE)
robust <- ols_fit(mpg ~ wt, mtcars)
cbind(classical = classical$table$std_error, robust = robust$table$std_error)

# 5
wages <- sim_schooling()
ratio <- coef(lm(log_wage ~ distance, wages))[[2]] / coef(lm(schooling ~ distance, wages))[[2]]
iv <- tsls_fit(log_wage ~ schooling, ~ distance, wages)$coefficients[["schooling"]]
c(ratio = ratio, two_stage = iv)

# 6
did <- sim_did()
m <- with(did, tapply(y, list(treated, post), mean))
by_means <- (m["1", "1"] - m["1", "0"]) - (m["0", "1"] - m["0", "0"])
by_regression <- ols_fit(y ~ treated * post, did)$coefficients[["treated:post"]]
c(by_means = by_means, by_regression = by_regression)
