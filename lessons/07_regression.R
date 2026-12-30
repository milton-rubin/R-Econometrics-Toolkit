# 07. Linear and logistic regression
source("R/load_all.R")

# The same OLS estimates by hand and with lm()
ours <- ols_fit(mpg ~ wt + hp, mtcars)
ours$table
coef(lm(mpg ~ wt + hp, data = mtcars))

# Residual checks: curvature or a fan shape signal a misspecified model
fit <- lm(mpg ~ wt + hp, data = mtcars)
cor(fitted(fit), resid(fit))
shapiro.test(resid(fit))

# Logistic regression: coefficients are changes in log-odds
logit <- glm(am ~ wt + hp, data = mtcars, family = binomial())
round(summary(logit)$coefficients, 4)
exp(coef(logit))                        # odds ratios
predict(logit, data.frame(wt = 2.8, hp = 120), type = "response")
