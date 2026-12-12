# Course: STA215 Statistics II
# Unit 3: Non-parametric one-sample test - Kolmogorov-Smirnov test
# Lab 4: tests whether inter-arrival times follow Exponential(mean 2) by the
# maximum distance D between empirical and theoretical CDFs; ks.test() check.
# Run: Rscript stat2_ks_test_one_sample.r

x <- c(0.3, 1.9, 0.7, 4.2, 2.6, 0.1, 1.1, 3.3, 0.9, 2.2, 5.1, 0.5, 1.4, 2.9, 0.8)
s <- sort(x); n <- length(s)
F0 <- pexp(s, rate = 1 / 2)
Dplus <- max((1:n) / n - F0); Dminus <- max(F0 - (0:(n - 1)) / n)
D <- max(Dplus, Dminus)
print(data.frame(x = s, Fn = round((1:n) / n, 4), F0 = round(F0, 4),
                 diff_up = round((1:n) / n - F0, 4), diff_lo = round(F0 - (0:(n - 1)) / n, 4)),
      row.names = FALSE)
cat(sprintf("\nD+ = %.4f, D- = %.4f, D = %.4f\n", Dplus, Dminus, D))
cat(sprintf("Approx. critical value at 5%% = 1.36/sqrt(n) = %.4f (exact table n=15: 0.338)\n",
            1.36 / sqrt(n)))
cat("Decision:", if (D > 0.338) "reject H0" else "exponential(mean 2) fits", "\n")
print(ks.test(x, "pexp", 1 / 2))
