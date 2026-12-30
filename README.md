# R & Econometrics Toolkit

![tests](https://github.com/milton-rubin/R-Econometrics-Toolkit/actions/workflows/tests.yml/badge.svg)
![R](https://img.shields.io/badge/R-4.1%2B-276DC3)
![LaTeX](https://img.shields.io/badge/LaTeX-report-1f3a5f)
![License](https://img.shields.io/badge/License-MIT-2a9d8f)

> **Resumen (ES).** Ruta de aprendizaje práctica de R aplicada a economía: fundamentos,
> manipulación de datos, estadística, regresión, econometría causal, series de tiempo, LaTeX y Git.
> Incluye estimadores propios verificados contra paquetes de referencia.

## Learning path

| # | Lesson | Topics |
|---|---|---|
| 01 | [Fundamentals](lessons/01_fundamentals.R) | Types, vectors, indexing, missing values, factors |
| 02 | [Data structures](lessons/02_data_structures.R) | Matrices, lists, data frames, apply family |
| 03 | [Data manipulation](lessons/03_data_manipulation.R) | dplyr, tidyr, reshaping, joins |
| 04 | [Statistics](lessons/04_statistics.R) | Descriptives, tests, bootstrap |
| 05 | [Visualisation](lessons/05_visualization.R) | ggplot2 |
| 06 | [Programming](lessons/06_programming.R) | Functions, loops, error handling |
| 07 | [Regression](lessons/07_regression.R) | OLS, diagnostics, logit |
| 08 | [Causal econometrics](lessons/08_causal_econometrics.R) | 2SLS, fixed effects, difference in differences |
| 09 | [Time series](lessons/09_time_series.R) | Decomposition, unit roots, seasonal ARIMA |

Then: [exercises with solutions](exercises/README.md) · [LaTeX report](latex/report.pdf) ·
[Git guide](docs/git_and_github.md). The additional `monte_carlo.R` module demonstrates omitted-variable
bias across repeated samples.

## Own estimators

[`R/estimators.R`](R/estimators.R) implements OLS (classical and HC1), two-stage least squares and
the within estimator with clustered errors using matrix algebra. Tests compare them with `lm`,
`sandwich` and the dummy-variable regression.

```r
source("R/load_all.R")
d <- sim_schooling()
ols_fit(log_wage ~ schooling, d)$table                  # biased upwards
tsls_fit(log_wage ~ schooling, ~ distance, d)$table     # close to the true 0.08
```

## Monte Carlo: omitted-variable bias

`simulate_ovb()` generates data where an omitted variable is correlated with the included regressor.
It returns naive and controlled OLS estimates across replications; `ovb_summary()` reports bias,
standard deviation and RMSE. Under the documented data-generating process, the naive slope has
probability limit `beta + gamma * rho`.

```r
source("R/load_all.R")
mc <- simulate_ovb(reps = 500, n = 500, beta = 1, gamma = 1.5, rho = 0.4)
ovb_summary(mc)
```

This is a controlled simulation, not empirical evidence about a real dataset.

## Quick start

```r
install.packages(c("dplyr", "tidyr", "ggplot2", "sandwich", "testthat"))
```

```bash
git clone https://github.com/milton-rubin/R-Econometrics-Toolkit.git
cd R-Econometrics-Toolkit
Rscript tests/run_tests.R
Rscript lessons/08_causal_econometrics.R
Rscript latex/build_report.R && (cd latex && latexmk -pdf report.tex)
```

Run scripts from the repository root.

![Example chart](outputs/scatter.png)

## Scope and limitations

- Teaching code: for research use established packages such as `fixest` or `AER`.
- Causal examples use simulated data where the identifying assumptions hold by construction.
  With real data they have to be argued, and cannot be fully tested.
- Datasets are those shipped with R or simulated here.

## Author

Milton Rubin Sánchez · Economist (El Colegio de México)
