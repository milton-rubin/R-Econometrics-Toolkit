# Econometric estimators written with matrix algebra, to show what packages do.

design_matrix <- function(formula, data) {
  frame <- model.frame(formula, data, na.action = na.omit)
  list(X = model.matrix(formula, frame), y = model.response(frame), frame = frame)
}

solve_cross <- function(X) {
  qr_x <- qr(X)
  if (qr_x$rank < ncol(X)) stop("design matrix is rank deficient")
  chol2inv(qr.R(qr_x))
}

report <- function(beta, V, df, extra = list()) {
  se <- sqrt(diag(V))
  table <- data.frame(term = names(beta), estimate = unname(beta), std_error = unname(se),
                      t_value = unname(beta / se),
                      p_value = unname(2 * pt(abs(beta / se), df, lower.tail = FALSE)))
  c(list(coefficients = beta, vcov = V, table = table, df = df), extra)
}

#' OLS with classical or heteroskedasticity-robust (HC1) standard errors.
ols_fit <- function(formula, data, robust = TRUE) {
  d <- design_matrix(formula, data)
  X <- d$X; n <- nrow(X); k <- ncol(X)
  bread <- solve_cross(X)
  beta <- drop(bread %*% crossprod(X, d$y))
  names(beta) <- colnames(X)
  e <- drop(d$y - X %*% beta)
  V <- if (robust) {
    n / (n - k) * bread %*% crossprod(X * e) %*% bread
  } else {
    sum(e^2) / (n - k) * bread
  }
  dimnames(V) <- list(colnames(X), colnames(X))
  report(beta, V, n - k, list(residuals = e, n = n,
                              r_squared = 1 - sum(e^2) / sum((d$y - mean(d$y))^2)))
}

#' Two-stage least squares with HC1 standard errors.
#' `formula` is the structural equation; `instruments` a one-sided formula that
#' lists every exogenous regressor plus the excluded instruments.
tsls_fit <- function(formula, instruments, data) {
  needed <- unique(c(all.vars(formula), all.vars(instruments)))
  data <- na.omit(data[, needed, drop = FALSE])
  d <- design_matrix(formula, data)
  X <- d$X
  Z <- model.matrix(instruments, data)
  if (ncol(Z) < ncol(X)) stop("under-identified: not enough instruments")
  X_hat <- Z %*% (solve_cross(Z) %*% crossprod(Z, X))
  bread <- solve_cross(X_hat)
  beta <- drop(bread %*% crossprod(X_hat, d$y))
  names(beta) <- colnames(X)
  e <- drop(d$y - X %*% beta)          # residuals use the observed regressors
  n <- nrow(X); k <- ncol(X)
  V <- n / (n - k) * bread %*% crossprod(X_hat * e) %*% bread
  dimnames(V) <- list(colnames(X), colnames(X))
  report(beta, V, n - k, list(residuals = e, n = n))
}

#' Within (fixed effects) estimator with cluster-robust standard errors.
within_fit <- function(data, y, x, id, time = NULL) {
  data <- na.omit(data[, c(y, x, id, time), drop = FALSE])
  groups <- list(data[[id]])
  if (!is.null(time)) groups <- c(groups, list(data[[time]]))
  demean <- function(v) {
    for (iteration in 1:200) {            # alternating projections
      before <- v
      for (g in groups) v <- v - ave(v, g)
      if (length(groups) == 1 || max(abs(v - before)) < 1e-10) break
    }
    v
  }
  X <- sapply(data[x], demean)
  X <- matrix(X, ncol = length(x), dimnames = list(NULL, x))
  yd <- demean(data[[y]])
  bread <- solve_cross(X)
  beta <- drop(bread %*% crossprod(X, yd))
  names(beta) <- x
  e <- drop(yd - X %*% beta)
  scores <- rowsum(X * e, data[[id]])
  G <- nrow(scores); n <- nrow(X); k <- ncol(X)
  V <- G / (G - 1) * (n - 1) / (n - k) * bread %*% crossprod(scores) %*% bread
  dimnames(V) <- list(x, x)
  report(beta, V, G - 1, list(n = n, clusters = G))
}
