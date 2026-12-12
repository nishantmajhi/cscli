# Course: STA215 Statistics II
# Unit 3: Paired-sample test - Wilcoxon signed rank test
# Lab 4: ranks absolute differences, sums positive/negative ranks, T = min,
# normal approximation; compares with wilcox.test(paired = TRUE).
# Run: Rscript stat2_wilcoxon_signed_rank.r

old <- c(125, 132, 118, 141, 136, 129, 150, 122, 138, 131, 127, 144)  # ms
new <- c(119, 128, 120, 130, 131, 125, 139, 121, 130, 127, 122, 135)
d <- old - new; d <- d[d != 0]; n <- length(d)
r <- rank(abs(d))
Tp <- sum(r[d > 0]); Tm <- sum(r[d < 0]); T <- min(Tp, Tm)
print(data.frame(d, abs_d = abs(d), rank = r, signed = ifelse(d > 0, r, -r)), row.names = FALSE)
cat(sprintf("\nT+ = %g, T- = %g, T = %g\n", Tp, Tm, T))
mu <- n * (n + 1) / 4; s <- sqrt(n * (n + 1) * (2 * n + 1) / 24)
z <- (T - mu) / s
cat(sprintf("E(T) = %g, SD(T) = %.4f, Z = %.4f, p = %.5f\n", mu, s, z, 2 * pnorm(-abs(z))))
cat("Critical T (n = 12, 5% two-sided, table) = 13 ->",
    if (T <= 13) "reject H0: the new version is faster" else "do not reject H0", "\n")
print(suppressWarnings(wilcox.test(old, new, paired = TRUE)))
