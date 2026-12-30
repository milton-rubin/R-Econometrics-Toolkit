# 08. Endogeneity: instruments, fixed effects and difference in differences
source("R/load_all.R")

# Omitted ability biases OLS upwards; true return to schooling is 0.08
wages <- sim_schooling()
ols <- ols_fit(log_wage ~ schooling, wages)
iv <- tsls_fit(log_wage ~ schooling, ~ distance, wages)
rbind(ols = ols$table[2, -1], two_stage = iv$table[2, -1])
summary(lm(schooling ~ distance, wages))$fstatistic[1]      # instrument strength

# Panel: pooled OLS mixes the firm effect with investment; true slope is 0.5
panel <- sim_panel()
pooled <- ols_fit(output ~ investment, panel)
fixed <- within_fit(panel, "output", "investment", id = "firm", time = "year")
c(pooled = pooled$coefficients[["investment"]], fixed_effects = fixed$coefficients[["investment"]])
fixed$table

# Difference in differences; true effect is 2 and rests on parallel trends
did <- sim_did()
ols_fit(y ~ treated * post, did)$table
