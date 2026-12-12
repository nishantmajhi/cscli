# Course: STA169 Statistics I
# Unit 2: Descriptive Statistics - moments
# Computes raw moments about an arbitrary origin, converts them to central
# moments with the standard relations, and checks against direct computation.
# Run: Rscript stat1_moments.r

x <- c(2, 3, 3, 4, 5, 5, 6, 8, 10, 14)   # ungrouped sample (e.g. jobs per hour)
A <- 5                                   # arbitrary origin
cat("Data:", x, " A =", A, "\n\n")

mu_raw <- sapply(1:4, function(r) mean((x - A)^r))  # mu'_r about A
cat("Raw moments about A:\n"); print(round(setNames(mu_raw, paste0("mu'", 1:4)), 4))

m1 <- mu_raw[1]
mu2 <- mu_raw[2] - m1^2
mu3 <- mu_raw[3] - 3 * mu_raw[2] * m1 + 2 * m1^3
mu4 <- mu_raw[4] - 4 * mu_raw[3] * m1 + 6 * mu_raw[2] * m1^2 - 3 * m1^4
cat("\nCentral moments from relations:\n")
cat(sprintf("mu1 = 0, mu2 = %.4f, mu3 = %.4f, mu4 = %.4f\n", mu2, mu3, mu4))

direct <- sapply(2:4, function(r) mean((x - mean(x))^r))
cat("Central moments computed directly:\n")
cat(sprintf("mu2 = %.4f, mu3 = %.4f, mu4 = %.4f\n", direct[1], direct[2], direct[3]))
cat(sprintf("\nMean = A + mu'1 = %.4f\n", A + m1))
cat(sprintf("beta1 = mu3^2/mu2^3 = %.4f, beta2 = mu4/mu2^2 = %.4f\n",
            mu3^2 / mu2^3, mu4 / mu2^2))
