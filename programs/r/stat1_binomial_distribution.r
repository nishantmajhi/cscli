# Course: STA169 Statistics I
# Unit 6: Probability Distributions - Bernoulli trials and binomial distribution
# Lab 8: pmf table, cdf, mean = np, variance = npq, skewness and kurtosis of
# B(n, p), computed from the formula and checked with dbinom()/pbinom().
# Run: Rscript stat1_binomial_distribution.r

n <- 10; p <- 0.2; q <- 1 - p     # 10 packets sent, each lost with prob. 0.2
x <- 0:n
pmf <- choose(n, x) * p^x * q^(n - x)
cat(sprintf("X ~ B(n = %d, p = %.2f): number of lost packets\n\n", n, p))
print(data.frame(x = x, formula = round(pmf, 6), dbinom = round(dbinom(x, n, p), 6),
                 cdf = round(pbinom(x, n, p), 6)), row.names = FALSE)

cat(sprintf("\nP(X = 2)  = %.4f\n", dbinom(2, n, p)))
cat(sprintf("P(X <= 2) = %.4f\n", pbinom(2, n, p)))
cat(sprintf("P(X >= 3) = %.4f\n", 1 - pbinom(2, n, p)))

mean_th <- n * p; var_th <- n * p * q
cat(sprintf("\nMean = np = %.3f (from pmf: %.3f)\n", mean_th, sum(x * pmf)))
cat(sprintf("Variance = npq = %.3f (from pmf: %.3f)\n", var_th,
            sum(x^2 * pmf) - sum(x * pmf)^2))
cat(sprintf("Skewness gamma1 = (q-p)/sqrt(npq) = %.4f\n", (q - p) / sqrt(var_th)))
cat(sprintf("Kurtosis gamma2 = (1-6pq)/(npq) = %.4f\n", (1 - 6 * p * q) / var_th))
cat(sprintf("Mode = floor((n+1)p) = %d\n", floor((n + 1) * p)))

set.seed(1)
sim <- rbinom(10000, n, p)
cat(sprintf("Simulation of 10000 values: mean %.3f, variance %.3f\n", mean(sim), var(sim)))
