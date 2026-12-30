# 09. Time series: decomposition, stationarity and out-of-sample forecasting

y <- log(AirPassengers)
parts <- stl(y, s.window = "periodic")
round(head(parts$time.series), 4)

PP.test(y)                                   # unit root test in levels
PP.test(diff(diff(y, lag = 12)))             # after seasonal and first differences

train <- window(y, end = c(1958, 12))
test <- window(y, start = c(1959, 1))
model <- arima(train, order = c(0, 1, 1), seasonal = list(order = c(0, 1, 1), period = 12))
forecast <- predict(model, n.ahead = length(test))$pred

rmse <- function(a, b) sqrt(mean((exp(a) - exp(b))^2))
naive <- ts(rep(tail(train, 12), length.out = length(test)), start = c(1959, 1), frequency = 12)
c(arima = rmse(test, forecast), seasonal_naive = rmse(test, naive))
Box.test(resid(model), lag = 24, type = "Ljung-Box", fitdf = 2)
