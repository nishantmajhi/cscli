# Course: STA169 Statistics I
# Unit 6: Probability Distributions - Poisson distribution
# Lab 8: number of requests per second arriving at a server ~ Poisson(lambda);
# pmf, cdf, mean = variance = lambda, and Poisson as a limit of binomial.
# Run: Rscript stat1_poisson_distribution.r

lambda <- 3
x <- 0:10
pmf <- exp(-lambda) * lambda^x / factorial(x)
cat(sprintf("X ~ Poisson(lambda = %g)\n", lambda))
print(data.frame(x = x, formula = round(pmf, 6), dpois = round(dpois(x, lambda), 6),
                 cdf = round(ppois(x, lambda), 6)), row.names = FALSE)

cat(sprintf("\nP(X = 0) = %.4f, P(X <= 2) = %.4f, P(X > 5) = %.4f\n",
            dpois(0, lambda), ppois(2, lambda), 1 - ppois(5, lambda)))
xx <- 0:60; pp <- dpois(xx, lambda)
m <- sum(xx * pp); v <- sum(xx^2 * pp) - m^2
cat(sprintf("Mean = %.4f, Variance = %.4f (both = lambda)\n", m, v))
cat(sprintf("Skewness = 1/sqrt(lambda) = %.4f, Kurtosis gamma2 = 1/lambda = %.4f\n",
            1 / sqrt(lambda), 1 / lambda))

cat("\nBinomial B(n, lambda/n) approaches Poisson as n grows, P(X = 2):\n")
for (n in c(10, 50, 200, 1000))
  cat(sprintf("  n = %4d : %.6f   (Poisson %.6f)\n", n, dbinom(2, n, lambda / n),
              dpois(2, lambda)))
