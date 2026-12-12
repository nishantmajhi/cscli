# Course: STA215 Statistics II
# Unit 2: Tests for variance - chi-square test for one variance, F test for two
# Lab 3: chi2 = (n-1)s^2/sigma0^2 and F = s1^2/s2^2, checked with var.test().
# Run: Rscript stat2_variance_tests.r

x <- c(10.2, 9.8, 10.5, 10.9, 9.4, 10.1, 10.7, 9.6, 10.3, 11.0, 9.9, 10.4)  # latency
n <- length(x); sigma0 <- 0.4
chi <- (n - 1) * var(x) / sigma0^2
cat("H0: sigma^2 = 0.16 vs H1: sigma^2 > 0.16 (jitter has increased)\n")
cat(sprintf("s^2 = %.4f, chi-square = %.4f, df = %d, critical = %.4f, p = %.5f -> %s\n\n",
            var(x), chi, n - 1, qchisq(.95, n - 1), 1 - pchisq(chi, n - 1),
            if (chi > qchisq(.95, n - 1)) "reject H0" else "do not reject H0"))

y <- c(10.1, 10.0, 10.3, 10.2, 9.9, 10.1, 10.2, 10.0, 10.1, 10.3)
F <- var(x) / var(y)
df1 <- n - 1; df2 <- length(y) - 1
p <- 2 * min(pf(F, df1, df2), 1 - pf(F, df1, df2))
cat(sprintf("F test: s1^2 = %.4f, s2^2 = %.4f, F = %.4f (df %d, %d), p = %.5f\n",
            var(x), var(y), F, df1, df2, p))
cat(sprintf("critical values (two-sided 5%%): %.4f and %.4f\n",
            qf(.025, df1, df2), qf(.975, df1, df2)))
print(var.test(x, y))
