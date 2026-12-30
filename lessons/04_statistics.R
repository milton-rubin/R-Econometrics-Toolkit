# 04. Descriptive statistics and hypothesis tests

summary(mtcars$mpg)
quantile(mtcars$mpg, c(0.05, 0.5, 0.95))
round(cor(mtcars[, c("mpg", "wt", "hp")]), 3)

# Do manual and automatic cars differ in fuel economy? (Welch test)
t.test(mpg ~ am, data = mtcars)

# Association between two categorical variables with small counts
fisher.test(table(mtcars$am, mtcars$vs))

# Bootstrap confidence interval for a median
set.seed(1)
boot <- replicate(2000, median(sample(mtcars$mpg, replace = TRUE)))
quantile(boot, c(0.025, 0.975))

# What a p-value threshold means: rejections when the null is true
set.seed(2)
mean(replicate(2000, t.test(rnorm(30), rnorm(30))$p.value) < 0.05)
