# Course: STA215 Statistics II
# Unit 4 / Lab 5: Partial correlation
# r12.3 = (r12 - r13 r23) / sqrt((1 - r13^2)(1 - r23^2)), computed manually,
# verified via residuals of regressions on X3 and via the inverse correlation
# matrix; t test of significance.
# Run: Rscript stat2_partial_correlation.r

# X1 = exam marks, X2 = hours of practice, X3 = IQ score
X1 <- c(72, 65, 80, 58, 90, 77, 69, 84, 62, 75, 88, 70)
X2 <- c(10, 8, 14, 6, 18, 12, 9, 15, 7, 11, 16, 10)
X3 <- c(105, 100, 112, 95, 120, 108, 102, 115, 98, 106, 118, 104)
r12 <- cor(X1, X2); r13 <- cor(X1, X3); r23 <- cor(X2, X3)
cat(sprintf("r12 = %.4f, r13 = %.4f, r23 = %.4f\n", r12, r13, r23))
p <- function(a, b, c) (a - b * c) / sqrt((1 - b^2) * (1 - c^2))
r12.3 <- p(r12, r13, r23); r13.2 <- p(r13, r12, r23); r23.1 <- p(r23, r12, r13)
cat(sprintf("r12.3 = %.4f, r13.2 = %.4f, r23.1 = %.4f\n", r12.3, r13.2, r23.1))

e1 <- resid(lm(X1 ~ X3)); e2 <- resid(lm(X2 ~ X3))
cat(sprintf("Check: cor of residuals after removing X3 = %.4f\n", cor(e1, e2)))
P <- solve(cor(cbind(X1, X2, X3)))
cat(sprintf("Check: -P12/sqrt(P11 P22) from inverse correlation matrix = %.4f\n",
            -P[1, 2] / sqrt(P[1, 1] * P[2, 2])))

n <- length(X1); k <- 1               # one variable controlled
t <- r12.3 * sqrt(n - 2 - k) / sqrt(1 - r12.3^2)
cat(sprintf("t = %.4f, df = %d, p = %.5f -> %s\n", t, n - 2 - k, 2 * pt(-abs(t), n - 3),
            if (2 * pt(-abs(t), n - 3) < .05) "significant" else "not significant"))
cat("Interpretation: partial correlation is the association between marks and\n",
    "practice after removing the linear effect of IQ.\n")
