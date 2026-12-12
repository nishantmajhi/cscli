# Course: STA215 Statistics II
# Unit 3: Non-parametric one-sample test - run test for randomness
# Lab 4: counts runs in a sequence of pass/fail builds (and runs above/below
# the median for numeric data) and uses the normal approximation.
# Run: Rscript stat2_runs_test.r

runs_test <- function(s) {          # s: logical/two-category vector
  n1 <- sum(s); n2 <- sum(!s); n <- n1 + n2
  R <- 1 + sum(s[-1] != s[-n])
  mu <- 2 * n1 * n2 / n + 1
  v <- 2 * n1 * n2 * (2 * n1 * n2 - n) / (n^2 * (n - 1))
  z <- (R - mu) / sqrt(v)
  cat(sprintf("n1 = %d, n2 = %d, runs R = %d, E(R) = %.3f, Var(R) = %.3f\n", n1, n2, R, mu, v))
  cat(sprintf("Z = %.4f, two-sided p-value = %.4f -> %s\n", z, 2 * pnorm(-abs(z)),
              if (abs(z) > 1.96) "sequence is NOT random" else "randomness not rejected"))
}

builds <- strsplit("PPFFFPPPPFFPFFFFPPPPPFFPPFPPPFFF", "")[[1]]
cat("Build results:", paste(builds, collapse = ""), "\n")
runs_test(builds == "P")

cat("\nRuns above/below median of daily traffic (GB):\n")
x <- c(31, 35, 28, 40, 42, 45, 39, 30, 27, 25, 33, 38, 44, 47, 41, 29, 26, 24, 36, 43)
med <- median(x); s <- x[x != med] > med
cat("median =", med, " signs:", paste(ifelse(s, "+", "-"), collapse = ""), "\n")
runs_test(s)
