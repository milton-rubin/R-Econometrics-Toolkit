# 02. Matrices, lists and data frames

X <- matrix(1:6, nrow = 3, dimnames = list(NULL, c("a", "b")))
t(X) %*% X                        # matrix product; * would be element-wise
solve(t(X) %*% X)                 # inverse

portfolio <- list(name = "Demo", weights = c(equity = 0.6, debt = 0.4), dates = Sys.Date())
portfolio$weights[["equity"]]
str(portfolio, max.level = 1)

loans <- data.frame(id = 1:5, amount = c(10, 25, 8, 40, 15),
                    dpd = c(0, 35, 0, 95, 10), product = c("auto", "card", "card", "auto", "card"))
loans[loans$dpd > 30, c("id", "amount")]
loans$status <- ifelse(loans$dpd >= 90, "non-performing", "performing")
aggregate(amount ~ product, data = loans, FUN = sum)

# apply family: the same operation over many pieces
sapply(split(loans$amount, loans$product), mean)
vapply(loans[, c("amount", "dpd")], max, numeric(1))
