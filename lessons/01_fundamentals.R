# 01. Fundamentals: objects, vectors and vectorised arithmetic

price <- 100                      # numeric
ticker <- "ABC"                   # character
is_listed <- TRUE                 # logical
str(list(price = price, ticker = ticker, is_listed = is_listed))

# Vectors are the basic unit: operations apply element by element
rates <- c(0.09, 0.095, 0.101, 0.104)
terms <- c(1, 2, 3, 5)
discount <- 1 / (1 + rates)^terms
round(discount, 4)

# Indexing by position, condition and name
names(rates) <- paste0(terms, "y")
rates[2:3]
rates[rates > 0.10]
rates["5y"]

# Missing values propagate unless handled explicitly
x <- c(4, NA, 7)
mean(x)
mean(x, na.rm = TRUE)

# Factors store categories with an explicit order
grade <- factor(c("B", "A", "C", "A"), levels = c("A", "B", "C"), ordered = TRUE)
table(grade)
grade < "C"
