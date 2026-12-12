# Course: STA169 Statistics I
# Unit 2: Descriptive Statistics - measures of dispersion (grouped data)
# Lab 2: quartile deviation, mean deviation, standard deviation (step-deviation
# method) and coefficient of variation for a frequency distribution.
# Run: Rscript stat1_dispersion_grouped.r

lower <- c(10, 20, 30, 40, 50, 60); h <- 10
f <- c(6, 14, 22, 30, 18, 10)              # packet sizes (x 100 bytes)
m <- lower + h / 2; N <- sum(f); cf <- cumsum(f)

print(data.frame(Class = paste(lower, lower + h, sep = "-"), f, Mid = m, cf),
      row.names = FALSE)

xbar <- sum(f * m) / N
A <- 45; d <- (m - A) / h
sd_step <- h * sqrt(sum(f * d^2) / N - (sum(f * d) / N)^2)
sd_direct <- sqrt(sum(f * (m - xbar)^2) / N)
cat(sprintf("\nMean = %.4f\n", xbar))
cat(sprintf("SD (step deviation) = %.4f, SD (direct) = %.4f\n", sd_step, sd_direct))
cat(sprintf("Variance = %.4f\n", sd_direct^2))
cat(sprintf("Coefficient of variation = %.2f%%\n", sd_direct / xbar * 100))

part <- function(p) {
  i <- which(cf >= N * p)[1]; prev <- if (i == 1) 0 else cf[i - 1]
  lower[i] + (N * p - prev) / f[i] * h
}
Q1 <- part(.25); Q3 <- part(.75); med <- part(.5)
cat(sprintf("Q1 = %.3f, Q3 = %.3f, QD = %.3f, coeff QD = %.4f\n",
            Q1, Q3, (Q3 - Q1) / 2, (Q3 - Q1) / (Q3 + Q1)))
md <- sum(f * abs(m - med)) / N
cat(sprintf("Mean deviation about median (%.3f) = %.4f, coeff = %.4f\n", med, md, md / med))
cat(sprintf("Range (class limits) = %d - %d = %d\n",
            max(lower) + h, min(lower), max(lower) + h - min(lower)))
