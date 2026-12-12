# Course: STA215 Statistics II
# Unit 2: Paired sample t test
# Lab 3: page load time of 10 websites before and after enabling caching;
# t = dbar / (s_d / sqrt(n)), checked with t.test(paired = TRUE).
# Run: Rscript stat2_paired_t_test.r

before <- c(3.2, 2.8, 4.1, 3.6, 2.9, 3.8, 4.4, 3.1, 3.5, 4.0)
after  <- c(2.7, 2.6, 3.4, 3.3, 2.8, 3.1, 3.9, 2.9, 3.0, 3.6)
d <- before - after; n <- length(d)
t <- mean(d) / (sd(d) / sqrt(n))
cat("Differences:", d, "\n")
cat(sprintf("dbar = %.4f, s_d = %.4f, t = %.4f, df = %d\n", mean(d), sd(d), t, n - 1))
cat("H0: mu_d = 0, H1: mu_d > 0 (caching reduces load time)\n")
cat(sprintf("critical t = %.4f, p-value = %.6f -> %s\n", qt(.95, n - 1), 1 - pt(t, n - 1),
            if (t > qt(.95, n - 1)) "reject H0: caching helps" else "do not reject H0"))
print(t.test(before, after, paired = TRUE, alternative = "greater"))
