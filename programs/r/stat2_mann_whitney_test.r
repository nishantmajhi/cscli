# Course: STA215 Statistics II
# Unit 3: Two independent sample test - Wilcoxon Mann-Whitney U test
# Lab 4: ranks the combined sample, computes U1, U2 and the normal
# approximation; compares with wilcox.test().
# Run: Rscript stat2_mann_whitney_test.r

x <- c(14, 18, 11, 21, 16, 25, 13, 19)     # bugs found by tool X
y <- c(22, 27, 20, 30, 24, 26, 29, 23, 28) # tool Y
n1 <- length(x); n2 <- length(y)
r <- rank(c(x, y)); R1 <- sum(r[1:n1]); R2 <- sum(r[-(1:n1)])
U1 <- n1 * n2 + n1 * (n1 + 1) / 2 - R1
U2 <- n1 * n2 - U1
U <- min(U1, U2)
cat(sprintf("R1 = %g, R2 = %g, U1 = %g, U2 = %g, U = %g\n", R1, R2, U1, U2, U))
mu <- n1 * n2 / 2; s <- sqrt(n1 * n2 * (n1 + n2 + 1) / 12)
z <- (U - mu) / s
cat(sprintf("E(U) = %g, SD(U) = %.4f, Z = %.4f, p = %.5f\n", mu, s, z, 2 * pnorm(-abs(z))))
cat("Decision:", if (abs(z) > 1.96) "the two tools differ" else "no difference", "\n")
cat("\nwilcox.test() (its W equals R1 - n1(n1+1)/2 =", R1 - n1 * (n1 + 1) / 2, "):\n")
print(wilcox.test(x, y))
