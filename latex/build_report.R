# Writes latex/table.tex from fitted models. Then compile latex/report.tex.
source("R/load_all.R")
wages <- sim_schooling()
models <- list(OLS = ols_fit(log_wage ~ schooling, wages),
               "2SLS" = tsls_fit(log_wage ~ schooling, ~ distance, wages))
writeLines(latex_table(models, "Return to schooling (simulated data)", "tab:schooling"),
           "latex/table.tex")
