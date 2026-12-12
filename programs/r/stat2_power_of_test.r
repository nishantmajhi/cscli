# Course: STA215 Statistics II
# Unit 2: Types of error and power of the test
# Computes type I / type II error and power of a one-sided z test for a range
# of true means and sample sizes, checks one case by simulation and
# with power.t.test().
# Run: Rscript stat2_power_of_test.r

mu0 <- 100; sigma <- 15; alpha <- 0.05
power_z <- function(mu1, n) {
  crit <- mu0 + qnorm(1 - alpha) * sigma / sqrt(n)    # reject if xbar > crit
  1 - pnorm((crit - mu1) / (sigma / sqrt(n)))
}
cat("H0: mu = 100 vs H1: mu > 100, sigma = 15, alpha = 0.05\n")
cat("Power table (rows: true mu, columns: n)\n")
ns <- c(10, 25, 50, 100); mus <- c(100, 103, 106, 110)
tab <- outer(mus, ns, Vectorize(power_z))
dimnames(tab) <- list(paste0("mu=", mus), paste0("n=", ns)); print(round(tab, 4))
cat("At mu = 100 the 'power' equals alpha (type I error).\n")
cat(sprintf("Type II error beta at mu = 106, n = 25: %.4f\n", 1 - power_z(106, 25)))

set.seed(1)
rej <- replicate(10000, { x <- rnorm(25, 106, sigma)
  (mean(x) - mu0) / (sigma / 5) > qnorm(.95) })
cat(sprintf("Simulated power at mu = 106, n = 25: %.4f\n", mean(rej)))
print(power.t.test(n = 25, delta = 6, sd = 15, type = "one.sample", alternative = "one.sided"))
