root <- normalizePath(file.path("..", ".."))

test_that("OLS matches lm and sandwich", {
  ours <- ols_fit(mpg ~ wt + hp, mtcars)
  ref <- lm(mpg ~ wt + hp, mtcars)
  expect_equal(ours$coefficients, coef(ref))
  expect_equal(ours$vcov, sandwich::vcovHC(ref, type = "HC1"))
  expect_equal(ols_fit(mpg ~ wt + hp, mtcars, robust = FALSE)$vcov, vcov(ref))
})

test_that("2SLS equals the manual two stages and removes the bias", {
  d <- sim_schooling(20000)
  iv <- tsls_fit(log_wage ~ schooling, ~ distance, d)
  d$fitted <- fitted(lm(schooling ~ distance, d))
  expect_equal(iv$coefficients[["schooling"]], coef(lm(log_wage ~ fitted, d))[["fitted"]])
  expect_equal(iv$coefficients[["schooling"]], 0.08, tolerance = 0.08)
  expect_gt(ols_fit(log_wage ~ schooling, d)$coefficients[["schooling"]], 0.12)
})

test_that("fixed effects match the dummy variable regression", {
  d <- sim_panel(40, 6)
  one <- within_fit(d, "output", "investment", id = "firm")
  two <- within_fit(d, "output", "investment", id = "firm", time = "year")
  expect_equal(one$coefficients[["investment"]],
               coef(lm(output ~ investment + factor(firm), d))[["investment"]])
  expect_equal(two$coefficients[["investment"]],
               coef(lm(output ~ investment + factor(firm) + factor(year), d))[["investment"]])
})

test_that("cluster-robust errors match sandwich on demeaned data", {
  d <- sim_panel(40, 6)
  d$y <- d$output - ave(d$output, d$firm)
  d$x <- d$investment - ave(d$investment, d$firm)
  ref <- sandwich::vcovCL(lm(y ~ x - 1, d), cluster = d$firm, type = "HC1")
  expect_equal(within_fit(d, "output", "investment", "firm")$vcov[1, 1], ref[1, 1])
})

test_that("invalid designs are rejected", {
  d <- data.frame(y = 1:10, a = 1:10, b = 2 * (1:10))
  expect_error(ols_fit(y ~ a + b, d), "rank deficient")
  expect_error(tsls_fit(y ~ a + b, ~ a, d), "under-identified")
})

test_that("LaTeX export escapes names and reports observations", {
  tex <- latex_table(list(A_1 = ols_fit(mpg ~ wt, mtcars)))
  expect_true(any(grepl("A\\_1", tex, fixed = TRUE)))
  expect_true(any(grepl("Observations & 32", tex, fixed = TRUE)))
  expect_error(latex_table(list(1)), "named")
})

test_that("every lesson and solution runs from a clean environment", {
  old <- setwd(root)
  on.exit(setwd(old))
  for (f in c(list.files("lessons", "\\.R$", full.names = TRUE), "exercises/solutions.R")) {
    expect_no_error(capture.output(source(f, local = new.env())))
  }
})
