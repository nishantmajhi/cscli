# Course: STA215 Statistics II
# Unit 1: Sampling distribution of the mean
# Enumerates all samples of size n from a small population (with and without
# replacement), builds the sampling distribution of the mean and verifies
# E(xbar) = mu and SE = sigma/sqrt(n) (with finite population correction).
# Run: Rscript stat2_sampling_distribution_mean.r

pop <- c(2, 4, 6, 8, 10)          # e.g. defects found by 5 testers
N <- length(pop); n <- 2
mu <- mean(pop); sigma2 <- mean((pop - mu)^2)
cat(sprintf("Population: %s, mu = %g, sigma^2 = %g\n\n",
            paste(pop, collapse = " "), mu, sigma2))

# With replacement: N^n ordered samples
wr <- as.matrix(expand.grid(rep(list(pop), n)))
m_wr <- rowMeans(wr)
cat("WITH replacement:", nrow(wr), "samples\n")
print(table(m_wr) / length(m_wr))
cat(sprintf("E(xbar) = %.4f, Var(xbar) = %.4f, sigma^2/n = %.4f\n\n",
            mean(m_wr), mean((m_wr - mean(m_wr))^2), sigma2 / n))

# Without replacement: choose(N, n) samples
wor <- t(combn(pop, n)); m_wor <- rowMeans(wor)
cat("WITHOUT replacement:", nrow(wor), "samples\n")
print(data.frame(sample = apply(wor, 1, paste, collapse = ","), mean = m_wor))
fpc <- (N - n) / (N - 1)
cat(sprintf("E(xbar) = %.4f, Var(xbar) = %.4f, (sigma^2/n)(N-n)/(N-1) = %.4f\n",
            mean(m_wor), mean((m_wor - mean(m_wor))^2), sigma2 / n * fpc))
cat(sprintf("Standard error = %.4f\n", sqrt(sigma2 / n * fpc)))
