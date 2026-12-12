# Course: STA215 Statistics II
# Unit 2: Test for difference between two means
# Lab 3: large-sample z test, pooled two-sample t test (equal variances) and
# Welch's t test, manual vs t.test().
# Run: Rscript stat2_two_sample_mean_tests.r

# Large samples: z test with summary statistics
n1 <- 120; m1 <- 68.4; s1 <- 9.2      # exam scores, section A
n2 <- 100; m2 <- 65.1; s2 <- 10.5     # section B
z <- (m1 - m2) / sqrt(s1^2 / n1 + s2^2 / n2)
cat(sprintf("Large sample z = %.4f, p = %.5f -> %s at 5%%\n\n", z, 2 * (1 - pnorm(abs(z))),
            if (abs(z) > 1.96) "significant difference" else "no significant difference"))

# Small samples: run times (ms) of two sorting implementations
a <- c(42, 45, 39, 47, 44, 41, 43, 46)
b <- c(48, 50, 46, 52, 47, 49, 51)
na <- length(a); nb <- length(b)
sp2 <- ((na - 1) * var(a) + (nb - 1) * var(b)) / (na + nb - 2)
t <- (mean(a) - mean(b)) / sqrt(sp2 * (1 / na + 1 / nb))
df <- na + nb - 2
cat(sprintf("Pooled t: sp^2 = %.4f, t = %.4f, df = %d, p = %.6f\n", sp2, t, df,
            2 * pt(-abs(t), df)))
print(t.test(a, b, var.equal = TRUE)$statistic)

se2 <- var(a) / na + var(b) / nb
tw <- (mean(a) - mean(b)) / sqrt(se2)
dfw <- se2^2 / ((var(a) / na)^2 / (na - 1) + (var(b) / nb)^2 / (nb - 1))
cat(sprintf("\nWelch t = %.4f, df = %.3f, p = %.6f\n", tw, dfw, 2 * pt(-abs(tw), dfw)))
print(t.test(a, b))
