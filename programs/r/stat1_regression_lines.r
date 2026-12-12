# Course: STA169 Statistics I
# Unit 7: Linear Regression - fitting lines of regression by least squares
# Lab 5: regression of Y on X and X on Y via normal equations, regression
# coefficients and their relation with r, verified with lm().
# Run: Rscript stat1_regression_lines.r

x <- c(1, 2, 3, 4, 5, 6, 7, 8)                  # advertising spend (lakh)
y <- c(12, 15, 19, 22, 24, 29, 31, 36)          # app downloads (thousand)
n <- length(x)
Sx <- sum(x); Sy <- sum(y); Sxy <- sum(x * y); Sxx <- sum(x^2); Syy <- sum(y^2)

# Normal equations for y = a + b x:
#   sum y  = n a + b sum x
#   sum xy = a sum x + b sum x^2
M <- matrix(c(n, Sx, Sx, Sxx), 2); sol <- solve(M, c(Sy, Sxy))
byx <- (n * Sxy - Sx * Sy) / (n * Sxx - Sx^2)
ayx <- mean(y) - byx * mean(x)
cat(sprintf("Y on X: y = %.4f + %.4f x  (normal equations: a=%.4f, b=%.4f)\n",
            ayx, byx, sol[1], sol[2]))
bxy <- (n * Sxy - Sx * Sy) / (n * Syy - Sy^2)
axy <- mean(x) - bxy * mean(y)
cat(sprintf("X on Y: x = %.4f + %.4f y\n", axy, bxy))

r <- sign(byx) * sqrt(byx * bxy)
cat(sprintf("r = sqrt(byx * bxy) = %.4f  (cor: %.4f)\n", r, cor(x, y)))
cat(sprintf("Both lines pass through (mean x, mean y) = (%.3f, %.3f)\n", mean(x), mean(y)))
cat(sprintf("Predicted downloads for x = 10: %.3f\n", ayx + byx * 10))

cat("\nVerification with lm():\n")
print(coef(lm(y ~ x)))
print(coef(lm(x ~ y)))
fit <- lm(y ~ x)
cat(sprintf("R-squared from lm = %.4f = r^2 = %.4f\n", summary(fit)$r.squared, r^2))
