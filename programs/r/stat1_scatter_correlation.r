# Course: STA169 Statistics I
# Unit 7: Correlation - scatter diagram and Karl Pearson's correlation coefficient
# Lab 4: computes r manually (sums table) and checks with cor(); tests its
# significance, gives probable error and interpretation, and a text scatter plot.
# Run: Rscript stat1_scatter_correlation.r

x <- c(2, 4, 5, 6, 8, 9, 11, 12, 14, 15)       # hours of study
y <- c(45, 52, 55, 58, 66, 70, 74, 80, 84, 90) # marks in programming
n <- length(x)
print(data.frame(x, y, x2 = x^2, y2 = y^2, xy = x * y), row.names = FALSE)
Sx <- sum(x); Sy <- sum(y); Sxx <- sum(x^2); Syy <- sum(y^2); Sxy <- sum(x * y)
cat(sprintf("\nsum x=%g sum y=%g sum x2=%g sum y2=%g sum xy=%g\n", Sx, Sy, Sxx, Syy, Sxy))

r <- (n * Sxy - Sx * Sy) / sqrt((n * Sxx - Sx^2) * (n * Syy - Sy^2))
cat(sprintf("Manual r = %.6f\n", r))
cat(sprintf("cor(x, y) = %.6f\n", cor(x, y)))
cat(sprintf("Covariance = %.4f\n", Sxy / n - (Sx / n) * (Sy / n)))
cat(sprintf("Coefficient of determination r^2 = %.4f\n", r^2))
PE <- 0.6745 * (1 - r^2) / sqrt(n)
cat(sprintf("Probable error = %.5f; |r| > 6 PE ? %s\n", PE, abs(r) > 6 * PE))
t <- r * sqrt(n - 2) / sqrt(1 - r^2)
cat(sprintf("t = r sqrt(n-2)/sqrt(1-r^2) = %.4f, p-value = %.2e\n", t,
            2 * pt(-abs(t), n - 2)))
print(cor.test(x, y))

strength <- if (abs(r) >= 0.9) "very high" else if (abs(r) >= 0.7) "high" else
  if (abs(r) >= 0.5) "moderate" else "low"
cat("Interpretation:", strength, if (r > 0) "positive" else "negative", "correlation\n")

cat("\nScatter diagram (text):\n")
rows <- 12; cols <- 40
grid <- matrix(" ", rows, cols)
ci <- round((x - min(x)) / diff(range(x)) * (cols - 1)) + 1
ri <- rows - round((y - min(y)) / diff(range(y)) * (rows - 1))
grid[cbind(ri, ci)] <- "*"
for (i in 1:rows) cat("|", paste(grid[i, ], collapse = ""), "\n", sep = "")
cat("+", strrep("-", cols), "\n", sep = "")
