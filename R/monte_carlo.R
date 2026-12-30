# Monte Carlo experiment: omitted-variable bias in a simple OLS regression.
# The data-generating process is y = beta*x + gamma*z + error, while the
# estimated regression intentionally omits z. x and z are standard normal
# with correlation rho, so the probability limit of the naive slope is
# beta + gamma*rho (under the stated DGP).

#' Simulate omitted-variable bias across repeated samples.
simulate_ovb <- function(reps = 500, n = 500, beta = 1, gamma = 1,
                         rho = 0.5, sigma = 1, seed = 123) {
  stopifnot(length(reps) == 1, reps >= 1, reps == as.integer(reps),
            length(n) == 1, n > 2, n == as.integer(n),
            abs(rho) < 1, sigma > 0)
  set.seed(seed)
  results <- lapply(seq_len(reps), function(r) {
    z <- rnorm(n)
    u <- rnorm(n)
    x <- rho * z + sqrt(1 - rho^2) * u
    y <- beta * x + gamma * z + rnorm(n, sd = sigma)
    naive <- coef(lm(y ~ x))["x"]
    full <- coef(lm(y ~ x + z))["x"]
    data.frame(replication = r, naive_ols = unname(naive),
               controlled_ols = unname(full))
  })
  out <- do.call(rbind, results)
  attr(out, "theoretical_naive_probability_limit") <- beta + gamma * rho
  attr(out, "true_beta") <- beta
  out
}

#' Summarise Monte Carlo bias, dispersion and RMSE against the true slope.
ovb_summary <- function(results, beta = attr(results, "true_beta")) {
  if (!all(c("naive_ols", "controlled_ols") %in% names(results))) {
    stop("results must come from simulate_ovb() or contain both estimator columns")
  }
  if (is.null(beta) || length(beta) != 1 || !is.finite(beta)) {
    stop("provide the true beta or retain the simulate_ovb() attribute")
  }
  estimators <- c("naive_ols", "controlled_ols")
  do.call(rbind, lapply(estimators, function(name) {
    x <- results[[name]]
    data.frame(estimator = name, mean = mean(x), bias = mean(x) - beta,
               standard_deviation = sd(x), rmse = sqrt(mean((x - beta)^2)))
  }))
}
