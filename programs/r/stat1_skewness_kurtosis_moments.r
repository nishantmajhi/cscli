# Course: STA169 Statistics I
# Unit 2: Descriptive Statistics - skewness and kurtosis by method of moments
# Lab 3: beta1, beta2, gamma1, gamma2 for ungrouped and grouped data, with
# interpretation (symmetric / positively / negatively skewed; meso/lepto/platy).
# Run: Rscript stat1_skewness_kurtosis_moments.r

moment_stats <- function(m, f = rep(1, length(m))) {
  N <- sum(f); xbar <- sum(f * m) / N
  mu <- sapply(2:4, function(r) sum(f * (m - xbar)^r) / N)
  b1 <- mu[2]^2 / mu[1]^3; b2 <- mu[3] / mu[1]^2
  g1 <- mu[2] / mu[1]^1.5; g2 <- b2 - 3
  list(mean = xbar, mu2 = mu[1], mu3 = mu[2], mu4 = mu[3],
       beta1 = b1, beta2 = b2, gamma1 = g1, gamma2 = g2)
}
describe <- function(s) {
  for (k in names(s)) cat(sprintf("  %-7s = %.4f\n", k, s[[k]]))
  sk <- if (abs(s$gamma1) < 0.05) "approximately symmetric"
        else if (s$gamma1 > 0) "positively skewed" else "negatively skewed"
  ku <- if (abs(s$gamma2) < 0.05) "mesokurtic"
        else if (s$gamma2 > 0) "leptokurtic" else "platykurtic"
  cat("  =>", sk, "and", ku, "\n")
}

cat("Ungrouped data: file sizes (MB)\n")
x <- c(1.2, 1.5, 1.7, 2.0, 2.1, 2.3, 2.8, 3.5, 4.9, 7.6)
describe(moment_stats(x))

cat("\nGrouped data: marks of students in a programming test\n")
lower <- seq(0, 80, 20); f <- c(5, 18, 42, 27, 8); m <- lower + 10
print(data.frame(Class = paste(lower, lower + 20, sep = "-"), f), row.names = FALSE)
describe(moment_stats(m, f))
