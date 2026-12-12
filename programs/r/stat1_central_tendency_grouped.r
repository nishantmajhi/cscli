# Course: STA169 Statistics I
# Unit 2: Descriptive Statistics - measures of central tendency (grouped data)
# Lab 1: mean (direct and step-deviation), median and mode by interpolation
# formulas for a continuous frequency distribution.
# Run: Rscript stat1_central_tendency_grouped.r

# Download time (seconds) of 100 files
lower <- c(0, 10, 20, 30, 40, 50)
upper <- c(10, 20, 30, 40, 50, 60)
f     <- c(5, 12, 30, 28, 17, 8)
h     <- upper[1] - lower[1]
N     <- sum(f)
m     <- (lower + upper) / 2
cf    <- cumsum(f)

print(data.frame(Class = paste(lower, upper, sep = "-"), f = f, Mid = m, cf = cf),
      row.names = FALSE)

# Mean - direct method
mean_direct <- sum(f * m) / N
# Mean - step deviation method with assumed mean A
A <- 25; d <- (m - A) / h
mean_step <- A + h * sum(f * d) / N
cat(sprintf("\nMean (direct)         = %.4f\n", mean_direct))
cat(sprintf("Mean (step deviation) = A + h*sum(fd)/N = %d + %d*%d/%d = %.4f\n",
            A, h, sum(f * d), N, mean_step))

# Median: L + (N/2 - cf_prev) / f * h
i <- which(cf >= N / 2)[1]
cf_prev <- if (i == 1) 0 else cf[i - 1]
med <- lower[i] + (N / 2 - cf_prev) / f[i] * h
cat(sprintf("Median class = %d-%d, Median = %.4f\n", lower[i], upper[i], med))

# Mode: L + (f1 - f0) / (2 f1 - f0 - f2) * h
j <- which.max(f)
f0 <- if (j == 1) 0 else f[j - 1]
f2 <- if (j == length(f)) 0 else f[j + 1]
mo <- lower[j] + (f[j] - f0) / (2 * f[j] - f0 - f2) * h
cat(sprintf("Modal class  = %d-%d, Mode = %.4f\n", lower[j], upper[j], mo))

cat(sprintf("\nEmpirical relation: Mode ~ 3 Median - 2 Mean = %.4f\n",
            3 * med - 2 * mean_direct))
