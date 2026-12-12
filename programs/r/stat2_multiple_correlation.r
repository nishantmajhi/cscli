# Course: STA215 Statistics II
# Unit 4: Multiple correlation coefficient
# R1.23 = sqrt((r12^2 + r13^2 - 2 r12 r13 r23)/(1 - r23^2)), equals the
# correlation between X1 and its fitted value from regression on X2, X3;
# F test of significance of R.
# Run: Rscript stat2_multiple_correlation.r

X1 <- c(25, 30, 22, 35, 40, 28, 33, 38, 26, 31)  # throughput (Mbps)
X2 <- c(4, 6, 3, 7, 9, 5, 6, 8, 4, 6)            # CPU cores
X3 <- c(8, 12, 8, 16, 16, 8, 12, 16, 8, 12)      # RAM (GB)
r12 <- cor(X1, X2); r13 <- cor(X1, X3); r23 <- cor(X2, X3)
R <- sqrt((r12^2 + r13^2 - 2 * r12 * r13 * r23) / (1 - r23^2))
cat(sprintf("r12 = %.4f, r13 = %.4f, r23 = %.4f\n", r12, r13, r23))
cat(sprintf("Multiple correlation R1.23 = %.4f, R^2 = %.4f\n", R, R^2))
fit <- lm(X1 ~ X2 + X3)
cat(sprintf("cor(X1, fitted) = %.4f, lm R^2 = %.4f\n", cor(X1, fitted(fit)),
            summary(fit)$r.squared))
n <- length(X1); k <- 2
F <- (R^2 / k) / ((1 - R^2) / (n - k - 1))
cat(sprintf("F = %.4f (df %d, %d), p = %.6f\n", F, k, n - k - 1, 1 - pf(F, k, n - k - 1)))
cat(sprintf("Note R1.23 >= |r12| and |r13|: %s\n", R >= max(abs(r12), abs(r13))))
