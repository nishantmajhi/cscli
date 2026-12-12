# Course: STA215 Statistics II
# Unit 1: Central Limit Theorem
# Draws sample means from a strongly skewed (exponential) population and shows
# that their distribution approaches N(mu, sigma^2/n) as n grows.
# Run: Rscript stat2_central_limit_theorem.r

set.seed(99)
mu <- 2; sigma <- 2                    # Exponential(rate = 0.5)
skew <- function(v) mean((v - mean(v))^3) / sd(v)^3
cat(sprintf("Population: exponential, mean %g, sd %g, skewness 2\n\n", mu, sigma))
cat("   n   mean(xbar)  sd(xbar)  sigma/sqrt(n)  skewness  P(|Z|<1.96)\n")
for (n in c(1, 2, 5, 10, 30, 100)) {
  xbar <- colMeans(matrix(rexp(n * 10000, 1 / mu), nrow = n))
  z <- (xbar - mu) / (sigma / sqrt(n))
  cat(sprintf("%4d   %8.4f   %8.4f   %10.4f   %8.4f   %8.4f\n",
              n, mean(xbar), sd(xbar), sigma / sqrt(n), skew(xbar), mean(abs(z) < 1.96)))
}
cat("\nAs n increases skewness -> 0 and coverage -> 0.95: xbar is approximately normal.\n")

cat("\nText histogram of standardized means for n = 30:\n")
xbar <- colMeans(matrix(rexp(30 * 5000, 1 / mu), nrow = 30))
z <- (xbar - mu) / (sigma / sqrt(30))
h <- table(cut(z, seq(-4, 4, 0.5)))
for (i in seq_along(h)) cat(sprintf("%-10s %s\n", names(h)[i], strrep("#", h[i] %/% 25)))
