# Course: STA169 Statistics I
# Unit 7: Linear Regression - residuals, mean residual sum of squares, R^2
# Lab 6: fits y on x, computes fitted values, residuals, residual sum of
# squares, mean residual SS (s^2 = RSS/(n-2)), standard error of estimate,
# coefficient of determination, correlation, and a text residual plot.
# Run: Rscript stat1_regression_residuals.r

x <- c(10, 15, 20, 25, 30, 35, 40, 45, 50, 55)   # concurrent users (x10)
y <- c(1.2, 1.5, 1.9, 2.1, 2.8, 3.0, 3.6, 3.9, 4.6, 4.8)  # response time (s)
n <- length(x)
b <- sum((x - mean(x)) * (y - mean(y))) / sum((x - mean(x))^2)
a <- mean(y) - b * mean(x)
yhat <- a + b * x; e <- y - yhat
cat(sprintf("Fitted line: y = %.4f + %.5f x\n\n", a, b))
print(data.frame(x, y, fitted = round(yhat, 4), residual = round(e, 4)), row.names = FALSE)

RSS <- sum(e^2); TSS <- sum((y - mean(y))^2); RegSS <- TSS - RSS
MRSS <- RSS / (n - 2)
cat(sprintf("\nSum of residuals = %.2e (always ~ 0)\n", sum(e)))
cat(sprintf("Residual SS = %.5f, Mean residual SS = RSS/(n-2) = %.5f\n", RSS, MRSS))
cat(sprintf("Standard error of estimate = %.5f\n", sqrt(MRSS)))
cat(sprintf("R^2 = 1 - RSS/TSS = %.5f, r = %.5f\n", 1 - RSS / TSS, cor(x, y)))

fit <- lm(y ~ x)
cat(sprintf("lm(): sigma^2 = %.5f, residuals match: %s\n",
            summary(fit)$sigma^2, isTRUE(all.equal(unname(resid(fit)), e))))
cat("\nANOVA for regression:\n"); print(anova(fit))

cat("\nResidual plot (residual vs x, '0' axis in the middle):\n")
scale <- max(abs(e))
for (i in 1:n) {
  k <- round(e[i] / scale * 20)
  bar <- if (k < 0) paste0(strrep(" ", 20 + k), strrep("*", -k), "|") else
    paste0(strrep(" ", 20), "|", strrep("*", k))
  cat(sprintf("x=%2g %s\n", x[i], bar))
}
cat("A patternless band around 0 supports the linear model.\n")
