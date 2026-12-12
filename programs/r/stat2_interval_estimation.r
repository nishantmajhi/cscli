# Course: STA215 Statistics II
# Unit 1 / Lab 2: Interval estimation
# Confidence intervals for a mean (sigma known: z; unknown: t), a proportion,
# difference of means and a variance, plus a coverage simulation.
# Run: Rscript stat2_interval_estimation.r

x <- c(12.1, 11.8, 12.6, 13.0, 12.4, 11.9, 12.8, 12.2, 12.5, 13.1, 12.0, 12.7)
n <- length(x); xb <- mean(x); s <- sd(x); conf <- 0.95; a <- 1 - conf
cat(sprintf("Sample of compile times: n=%d, mean=%.4f, s=%.4f\n\n", n, xb, s))

sigma <- 0.4
zc <- qnorm(1 - a / 2)
cat(sprintf("95%% CI for mu (sigma = %.1f known):  %.4f +- %.4f = (%.4f, %.4f)\n",
            sigma, xb, zc * sigma / sqrt(n), xb - zc * sigma / sqrt(n), xb + zc * sigma / sqrt(n)))
tc <- qt(1 - a / 2, n - 1)
cat(sprintf("95%% CI for mu (sigma unknown, t=%.3f): (%.4f, %.4f)\n",
            tc, xb - tc * s / sqrt(n), xb + tc * s / sqrt(n)))
cat("t.test() CI:", round(t.test(x)$conf.int, 4), "\n")

ci_var <- (n - 1) * s^2 / qchisq(c(1 - a / 2, a / 2), n - 1)
cat(sprintf("95%% CI for sigma^2: (%.5f, %.5f)\n", ci_var[1], ci_var[2]))

k <- 46; m <- 200; p <- k / m; se <- sqrt(p * (1 - p) / m)
cat(sprintf("\n95%% CI for proportion (%d of %d users churned): (%.4f, %.4f)\n",
            k, m, p - zc * se, p + zc * se))

y <- c(13.0, 12.9, 13.4, 13.8, 13.2, 12.7, 13.5, 13.6, 13.1, 13.3)
sp <- sqrt(((n - 1) * var(x) + (length(y) - 1) * var(y)) / (n + length(y) - 2))
d <- mean(y) - mean(x); df <- n + length(y) - 2
h <- qt(.975, df) * sp * sqrt(1 / n + 1 / length(y))
cat(sprintf("95%% CI for mu_y - mu_x (pooled t): (%.4f, %.4f)\n", d - h, d + h))

set.seed(5)
cover <- replicate(5000, { s1 <- rnorm(12, 10, 2); ci <- t.test(s1)$conf.int
                           ci[1] < 10 && 10 < ci[2] })
cat(sprintf("\nCoverage of 95%% t-intervals in 5000 simulated samples: %.4f\n", mean(cover)))
