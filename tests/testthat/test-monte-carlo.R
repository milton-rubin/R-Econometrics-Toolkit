test_that("Monte Carlo OVB experiment approaches theoretical probability limit", {
  result <- simulate_ovb(reps = 300, n = 800, beta = 1, gamma = 1.5,
                         rho = 0.4, sigma = 1, seed = 42)
  summary <- ovb_summary(result)
  naive <- summary[summary$estimator == "naive_ols", ]
  controlled <- summary[summary$estimator == "controlled_ols", ]
  expect_equal(mean(result$naive_ols), 1.6, tolerance = 0.06)
  expect_equal(controlled$mean, 1, tolerance = 0.02)
  expect_gt(abs(naive$bias), abs(controlled$bias))
})

test_that("Monte Carlo output is reproducible", {
  a <- simulate_ovb(reps = 5, n = 50, seed = 9)
  b <- simulate_ovb(reps = 5, n = 50, seed = 9)
  expect_equal(a, b)
})
