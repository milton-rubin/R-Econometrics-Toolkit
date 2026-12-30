# Simulated data with known parameters, so every estimator can be checked.

# Returns to schooling with unobserved ability; `distance` is a valid instrument.
sim_schooling <- function(n = 3000, seed = 1) {
  set.seed(seed)
  ability <- rnorm(n)
  distance <- rexp(n, 0.2)
  schooling <- 11 + 1.2 * ability - 0.25 * distance + rnorm(n)
  log_wage <- 1.5 + 0.08 * schooling + 0.25 * ability + rnorm(n, 0, 0.3)
  data.frame(log_wage, schooling, distance)
}

# Firm panel where the regressor is correlated with the firm effect (true slope 0.5).
sim_panel <- function(firms = 150, years = 8, seed = 2) {
  set.seed(seed)
  d <- expand.grid(year = seq_len(years), firm = seq_len(firms))
  effect <- rnorm(firms)[d$firm]
  d$investment <- effect + rnorm(nrow(d))
  d$output <- 0.5 * d$investment + 2 * effect + 0.1 * d$year + rnorm(nrow(d))
  d
}

# Two groups, two periods; true treatment effect 2.
sim_did <- function(n = 2000, seed = 3) {
  set.seed(seed)
  d <- data.frame(unit = rep(seq_len(n / 2), each = 2), post = rep(0:1, n / 2))
  d$treated <- as.integer(d$unit <= n / 4)
  d$y <- 10 + 1.5 * d$treated + 0.8 * d$post + 2 * d$treated * d$post + rnorm(n)
  d
}
