# Course: STA169 Statistics I
# Unit 6: Probability Distributions - fitting a binomial distribution
# Lab 9: estimates p from observed data (mean = np), computes expected
# frequencies N * P(X = x) and compares with observed (chi-square measure).
# Run: Rscript stat1_fit_binomial.r

# 100 batches of 5 chips each; X = number of defective chips in a batch
x <- 0:5
obs <- c(38, 40, 16, 5, 1, 0)
n <- 5; N <- sum(obs)
xbar <- sum(x * obs) / N
p_hat <- xbar / n
cat(sprintf("N = %d, mean = %.3f, estimated p = mean/n = %.4f\n", N, xbar, p_hat))

prob <- dbinom(x, n, p_hat)
# Recurrence used in textbooks: P(x+1) = (n-x)/(x+1) * p/q * P(x)
rec <- numeric(n + 1); rec[1] <- (1 - p_hat)^n
for (i in 1:n) rec[i + 1] <- (n - x[i]) / (x[i] + 1) * p_hat / (1 - p_hat) * rec[i]
expct <- N * prob
print(data.frame(x, Observed = obs, P = round(prob, 5), Recurrence = round(rec, 5),
                 Expected = round(expct, 2), Rounded = round(expct)), row.names = FALSE)
cat(sprintf("Sum of expected = %.2f\n", sum(expct)))
cat(sprintf("Observed variance = %.4f, binomial npq = %.4f\n",
            sum(obs * (x - xbar)^2) / N, n * p_hat * (1 - p_hat)))

# Goodness of fit: pool classes with expected < 5
grp <- c(1, 2, 3, 3, 3, 3)
O <- tapply(obs, grp, sum); E <- tapply(expct, grp, sum)
chi <- sum((O - E)^2 / E); df <- length(O) - 1 - 1   # one parameter estimated
cat(sprintf("Chi-square = %.4f, df = %d, p-value = %.4f -> %s\n", chi, df,
            1 - pchisq(chi, df), if (1 - pchisq(chi, df) > 0.05) "binomial fits well"
            else "binomial does not fit"))
