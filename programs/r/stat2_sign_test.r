# Course: STA215 Statistics II
# Unit 3: Sign test (one sample median and paired samples)
# Lab 4: counts + and - signs, exact binomial p-value and normal approximation.
# Run: Rscript stat2_sign_test.r

sign_test <- function(d, label) {
  d <- d[d != 0]; n <- length(d); pos <- sum(d > 0)
  k <- min(pos, n - pos)
  p <- min(1, 2 * pbinom(k, n, 0.5))
  cat(sprintf("%s: n = %d (zeros dropped), + = %d, - = %d\n", label, n, pos, n - pos))
  cat(sprintf("  exact two-sided p = %.5f", p))
  z <- (k + 0.5 - n / 2) / sqrt(n / 4)
  cat(sprintf(", normal approx z = %.4f, p = %.5f -> %s\n", z, 2 * pnorm(z),
              if (p < .05) "reject H0" else "do not reject H0"))
}
# One sample: is the median download speed 20 Mbps?
speed <- c(18.2, 21.5, 17.9, 19.4, 16.8, 20.0, 18.7, 15.9, 19.9, 17.4, 22.3, 18.1, 16.5, 19.0)
sign_test(speed - 20, "Median speed = 20")
# Paired: user rating before and after an update
before <- c(3, 4, 2, 3, 5, 3, 2, 4, 3, 2, 3, 4)
after  <- c(4, 5, 3, 3, 5, 4, 4, 5, 2, 3, 4, 5)
sign_test(after - before, "Ratings after vs before")
print(binom.test(sum(after > before), sum(after != before)))
