# Course: STA169 Statistics I
# Unit 6: Probability Distributions - fitting a normal distribution
# Lab 9: fits N(mean, sd) to grouped data (area method): expected frequency
# of each class = N * [Phi(z_upper) - Phi(z_lower)], then chi-square.
# Run: Rscript stat1_fit_normal.r

lower <- seq(30, 90, by = 10); upper <- lower + 10
obs <- c(4, 14, 32, 48, 34, 13, 5)      # marks of 150 students
N <- sum(obs); m <- (lower + upper) / 2
mu <- sum(obs * m) / N
s <- sqrt(sum(obs * (m - mu)^2) / N)
cat(sprintf("N = %d, mean = %.4f, SD = %.4f\n", N, mu, s))

zl <- (lower - mu) / s; zu <- (upper - mu) / s
zl[1] <- -Inf; zu[length(zu)] <- Inf     # open-ended tails
area <- pnorm(zu) - pnorm(zl)
E <- N * area
print(data.frame(Class = paste(lower, upper, sep = "-"), Observed = obs,
                 z_lower = round((lower - mu) / s, 3), z_upper = round((upper - mu) / s, 3),
                 Area = round(area, 5), Expected = round(E, 2)), row.names = FALSE)
cat(sprintf("Sum of expected = %.2f\n", sum(E)))

grp <- c(1, 1, 2, 3, 4, 5, 5)
O <- tapply(obs, grp, sum); Eg <- tapply(E, grp, sum)
chi <- sum((O - Eg)^2 / Eg); df <- length(O) - 1 - 2   # mean and sd estimated
cat(sprintf("Chi-square = %.4f, df = %d, p-value = %.4f -> %s\n", chi, df,
            1 - pchisq(chi, df),
            if (1 - pchisq(chi, df) > 0.05) "normal fits well" else "poor fit"))
