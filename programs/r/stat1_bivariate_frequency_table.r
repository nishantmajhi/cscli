# Course: STA169 Statistics I
# Unit 7: Correlation - bivariate data and bivariate frequency distribution
# Builds a two-way frequency table from raw (age, salary) pairs and computes
# the correlation coefficient from the grouped table, compared with raw data r.
# Run: Rscript stat1_bivariate_frequency_table.r

set.seed(11)
age <- round(runif(60, 20, 50))
salary <- round(15 + 0.9 * age + rnorm(60, 0, 6))   # thousand rupees
ab <- seq(20, 50, 10); sb <- seq(20, 80, 20)
A <- cut(age, ab, include.lowest = TRUE, right = FALSE)
S <- cut(salary, c(-Inf, 40, 60, Inf), labels = c("<40", "40-60", ">=60"))
tab <- table(Age = A, Salary = S)
cat("Bivariate frequency table:\n"); print(addmargins(tab))

xm <- head(ab, -1) + 5                 # mid-values of age classes
ym <- c(30, 50, 70)                    # representative salary values
f <- unclass(tab); N <- sum(f)
fx <- rowSums(f); fy <- colSums(f)
Sx <- sum(fx * xm); Sy <- sum(fy * ym)
Sxy <- sum(outer(xm, ym) * f)
r <- (N * Sxy - Sx * Sy) /
  sqrt((N * sum(fx * xm^2) - Sx^2) * (N * sum(fy * ym^2) - Sy^2))
cat(sprintf("\nr from grouped table = %.4f\n", r))
cat(sprintf("r from raw data      = %.4f\n", cor(age, salary)))
cat("(grouping loses some information, so the two differ slightly)\n")
cat("\nMarginal distribution of age:\n"); print(fx)
cat("Conditional distribution of salary for age 40-50:\n"); print(f[3, ])
