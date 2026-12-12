# Course: STA215 Statistics II
# Unit 3: Two independent sample test - Kolmogorov-Smirnov two-sample test
# Lab 4: compares response time distributions of two data centres via the
# maximum difference between their empirical CDFs; ks.test() check.
# Run: Rscript stat2_ks_test_two_sample.r

a <- c(12.1, 14.3, 11.8, 15.2, 13.4, 12.9, 16.1, 13.8, 12.4, 14.9)
b <- c(15.8, 17.2, 14.6, 18.3, 16.4, 15.1, 19.0, 16.9, 17.7, 15.5, 16.2)
grid <- sort(c(a, b))
Fa <- ecdf(a)(grid); Fb <- ecdf(b)(grid)
D <- max(abs(Fa - Fb))
print(data.frame(value = grid, F_a = round(Fa, 3), F_b = round(Fb, 3),
                 diff = round(abs(Fa - Fb), 3)), row.names = FALSE)
n1 <- length(a); n2 <- length(b)
crit <- 1.36 * sqrt((n1 + n2) / (n1 * n2))
cat(sprintf("\nD = %.4f, approx critical (5%%) = %.4f -> %s\n", D, crit,
            if (D > crit) "distributions differ" else "no evidence of difference"))
print(ks.test(a, b))
