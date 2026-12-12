# Course: STA215 Statistics II
# Unit 3: Rank correlation - Spearman's rho and Kendall's tau with tests
# Lab 4: concordant/discordant pair counting for tau, rho from ranks, and
# cor.test() for both.
# Run: Rscript stat2_spearman_kendall.r

x <- c(86, 72, 95, 60, 78, 88, 69, 91, 75, 82)  # coding test score
y <- c(80, 70, 92, 65, 71, 85, 62, 89, 79, 84)  # interview score
n <- length(x)
rho <- 1 - 6 * sum((rank(x) - rank(y))^2) / (n * (n^2 - 1))
cat(sprintf("Spearman rho = %.4f\n", rho))
C <- 0; D <- 0
for (i in 1:(n - 1)) for (j in (i + 1):n) {
  s <- sign(x[i] - x[j]) * sign(y[i] - y[j])
  if (s > 0) C <- C + 1 else if (s < 0) D <- D + 1
}
tau <- (C - D) / (n * (n - 1) / 2)
cat(sprintf("Concordant = %d, discordant = %d, Kendall tau = %.4f\n", C, D, tau))
z <- 3 * tau * sqrt(n * (n - 1)) / sqrt(2 * (2 * n + 5))
cat(sprintf("Normal approx for tau: z = %.4f, p = %.5f\n", z, 2 * pnorm(-abs(z))))
print(cor.test(x, y, method = "spearman"))
print(cor.test(x, y, method = "kendall"))
