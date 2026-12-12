# Course: STA215 Statistics II
# Unit 2: Testing of hypothesis - one sample t test (sigma unknown)
# Lab 3: manual t statistic, critical value, p-value and checking with t.test().
# Run: Rscript stat2_t_test_one_sample.r

x <- c(2.9, 3.4, 3.1, 2.7, 3.6, 3.8, 3.2, 3.0, 3.5, 3.3)   # battery hours
mu0 <- 3; n <- length(x); alpha <- 0.05
t <- (mean(x) - mu0) / (sd(x) / sqrt(n))
cat(sprintf("H0: mu = %g, H1: mu > %g (new battery lasts longer than 3 h)\n",
            mu0, mu0))
cat(sprintf("mean = %.4f, s = %.4f, t = %.4f, df = %d\n", mean(x), sd(x), t, n - 1))
cat(sprintf("critical t(0.05, %d) = %.4f\n", n - 1, qt(1 - alpha, n - 1)))
cat(sprintf("p-value = %.5f -> %s\n", 1 - pt(t, n - 1),
            if (t > qt(1 - alpha, n - 1)) "reject H0" else "do not reject H0"))
cat("\nCheck with t.test():\n")
print(t.test(x, mu = mu0, alternative = "greater"))
