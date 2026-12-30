# 06. Control flow and functions

# A function validates its inputs and returns one well defined value
present_value <- function(cash_flows, rate) {
  stopifnot(is.numeric(cash_flows), length(rate) == 1, rate > -1)
  sum(cash_flows / (1 + rate)^seq_along(cash_flows))
}
present_value(c(5, 5, 105), 0.05)

# for: a known number of iterations
balance <- numeric(13)
balance[1] <- 1000
for (month in 1:12) balance[month + 1] <- balance[month] * (1 + 0.12 / 12) - 90
round(balance, 2)

# while: iterate until a condition is met (bisection for the internal rate of return)
irr <- function(price, cash_flows, low = -0.5, high = 1, tol = 1e-8) {
  while (high - low > tol) {
    mid <- (low + high) / 2
    if (present_value(cash_flows, mid) > price) low <- mid else high <- mid
  }
  mid
}
irr(100, c(5, 5, 105))

# Errors can be caught and handled
tryCatch(present_value("a", 0.1), error = function(e) conditionMessage(e))
