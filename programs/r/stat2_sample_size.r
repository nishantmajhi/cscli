# Course: STA215 Statistics II
# Unit 1: Determination of sample size; relationship with desired level of error
# Sample size for estimating a mean (n = (z sigma / e)^2) and a proportion
# (n = z^2 PQ / e^2), with finite population correction, and a table showing
# how n grows as the margin of error shrinks.
# Run: Rscript stat2_sample_size.r

z <- function(conf) qnorm(1 - (1 - conf) / 2)

size_mean <- function(sigma, e, conf = 0.95) ceiling((z(conf) * sigma / e)^2)
size_prop <- function(P, e, conf = 0.95) ceiling(z(conf)^2 * P * (1 - P) / e^2)
fpc_adjust <- function(n0, N) ceiling(n0 / (1 + (n0 - 1) / N))

cat("Estimating mean download time, sigma = 12 s, error e = 2 s, 95%:\n")
n0 <- size_mean(12, 2)
cat(sprintf("  n0 = (%.3f * 12 / 2)^2 = %d\n", z(.95), n0))
cat(sprintf("  for a finite population N = 500: n = %d\n\n", fpc_adjust(n0, 500)))

cat("Estimating proportion of students using Linux, guess P = 0.3, e = 0.05:\n")
cat(sprintf("  95%%: n = %d, 99%%: n = %d\n", size_prop(.3, .05), size_prop(.3, .05, .99)))
cat(sprintf("  no prior guess (P = 0.5, most conservative): n = %d\n\n", size_prop(.5, .05)))

cat("Margin of error vs required sample size (proportion, P = 0.5, 95%):\n")
for (e in c(0.10, 0.05, 0.03, 0.02, 0.01))
  cat(sprintf("  e = %.2f -> n = %5d\n", e, size_prop(.5, e)))
cat("Halving the error quadruples the sample size.\n")
