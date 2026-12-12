# Course: STA215 Statistics II
# Unit 4 / Lab 6: Multiple linear regression
# Fits y = b0 + b1 x1 + b2 x2 by matrix least squares b = (X'X)^-1 X'y,
# then ANOVA F test of regression, t tests of individual coefficients,
# R^2 / adjusted R^2 and model adequacy (residual checks); compared with lm().
# Run: Rscript stat2_multiple_regression.r

# y = software development effort (person-months), x1 = KLOC, x2 = team size
y  <- c(24, 30, 18, 45, 52, 27, 36, 60, 21, 40, 33, 48)
x1 <- c(10, 14, 7, 22, 26, 12, 17, 31, 9, 20, 15, 24)
x2 <- c(3, 4, 2, 5, 6, 4, 4, 7, 3, 5, 4, 6)
n <- length(y); X <- cbind(1, x1, x2); k <- ncol(X) - 1

b <- solve(t(X) %*% X, t(X) %*% y)
cat("Coefficients by (X'X)^-1 X'y:\n"); print(round(t(b), 5))
yhat <- X %*% b; e <- y - yhat
SSE <- sum(e^2); SST <- sum((y - mean(y))^2); SSR <- SST - SSE
MSE <- SSE / (n - k - 1)
F <- (SSR / k) / MSE
cat("\nANOVA for regression:\n")
print(data.frame(Source = c("Regression", "Error", "Total"), SS = c(SSR, SSE, SST),
                 df = c(k, n - k - 1, n - 1), MS = c(SSR / k, MSE, NA),
                 F = c(F, NA, NA)), row.names = FALSE)
cat(sprintf("p-value = %.2e -> regression %s\n", 1 - pf(F, k, n - k - 1),
            if (1 - pf(F, k, n - k - 1) < .05) "is significant" else "not significant"))

se <- sqrt(diag(MSE * solve(t(X) %*% X)))
tval <- b / se
cat("\nIndividual coefficient t tests:\n")
print(data.frame(term = c("(Intercept)", "x1", "x2"), estimate = round(b, 4),
                 se = round(se, 4), t = round(tval, 3),
                 p = signif(2 * pt(-abs(tval), n - k - 1), 4)), row.names = FALSE)
R2 <- SSR / SST; adjR2 <- 1 - (1 - R2) * (n - 1) / (n - k - 1)
cat(sprintf("R^2 = %.4f, adjusted R^2 = %.4f, s = %.4f\n", R2, adjR2, sqrt(MSE)))

cat("\nModel adequacy:\n")
cat(sprintf("  Shapiro-Wilk normality of residuals p = %.4f\n", shapiro.test(e)$p.value))
cat(sprintf("  cor(residuals, fitted) = %.2e (should be 0)\n", cor(e, yhat)))
cat(sprintf("  Durbin-Watson d = %.4f (near 2 => no autocorrelation)\n",
            sum(diff(e)^2) / SSE))
r12 <- cor(x1, x2); cat(sprintf("  VIF = 1/(1-r12^2) = %.3f (multicollinearity check)\n",
                                 1 / (1 - r12^2)))
cat(sprintf("Prediction for KLOC = 18, team = 5: %.3f person-months\n",
            sum(b * c(1, 18, 5))))
cat("\nlm() summary for comparison:\n")
print(summary(lm(y ~ x1 + x2)))
