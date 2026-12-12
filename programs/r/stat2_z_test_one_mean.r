# Course: STA215 Statistics II
# Unit 2: Testing of hypothesis - one sample z test for mean (sigma known)
# Lab 3: steps of testing (H0, H1, level, statistic, critical value, p-value,
# decision) for two-tailed and one-tailed tests, and the CI link.
# Run: Rscript stat2_z_test_one_mean.r

x <- c(498, 502, 505, 497, 510, 503, 499, 507, 504, 501, 506, 500,
       508, 502, 505, 498, 503, 509, 504, 502)   # packet sizes (bytes)
mu0 <- 500; sigma <- 4; alpha <- 0.05; n <- length(x)
z <- (mean(x) - mu0) / (sigma / sqrt(n))
cat(sprintf("n = %d, mean = %.3f, sigma = %g\n", n, mean(x), sigma))
cat("Step 1: H0: mu = 500   H1: mu != 500 (two-tailed)\n")
cat(sprintf("Step 2: level of significance alpha = %.2f\n", alpha))
cat(sprintf("Step 3: Z = (xbar - mu0)/(sigma/sqrt(n)) = %.4f\n", z))
zc <- qnorm(1 - alpha / 2)
cat(sprintf("Step 4: critical value |Z| = %.3f\n", zc))
p <- 2 * (1 - pnorm(abs(z)))
cat(sprintf("Step 5: p-value = %.6f\n", p))
cat("Step 6: decision:", if (abs(z) > zc) "reject H0" else "do not reject H0", "\n")

ci <- mean(x) + c(-1, 1) * zc * sigma / sqrt(n)
cat(sprintf("\n95%% CI (%.3f, %.3f): mu0 = 500 %s the interval -> same decision\n",
            ci[1], ci[2], if (mu0 >= ci[1] && mu0 <= ci[2]) "lies in" else "lies outside"))

cat("\nRight-tailed H1: mu > 500\n")
cat(sprintf("critical z = %.3f, p-value = %.6f -> %s\n", qnorm(1 - alpha),
            1 - pnorm(z), if (z > qnorm(1 - alpha)) "reject H0" else "do not reject H0"))
