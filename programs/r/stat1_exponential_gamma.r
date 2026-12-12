# Course: STA169 Statistics I
# Unit 6: Probability Distributions - exponential and gamma distributions
# Lab 8: time between requests ~ Exp(rate), memoryless property, and the time
# until the k-th request ~ Gamma(k, rate); means, variances, probabilities.
# Run: Rscript stat1_exponential_gamma.r

rate <- 0.5                     # 0.5 failures per hour -> mean 2 hours
cat(sprintf("T ~ Exponential(rate = %g): mean = 1/rate = %g, var = 1/rate^2 = %g\n",
            rate, 1 / rate, 1 / rate^2))
cat(sprintf("P(T > 3) = exp(-rate*3) = %.4f (pexp: %.4f)\n",
            exp(-rate * 3), 1 - pexp(3, rate)))
cat(sprintf("P(1 < T < 4) = %.4f\n", pexp(4, rate) - pexp(1, rate)))
cat(sprintf("Median = ln2/rate = %.4f (qexp: %.4f)\n", log(2) / rate, qexp(.5, rate)))
cat(sprintf("Memoryless: P(T > 5 | T > 2) = %.4f = P(T > 3) = %.4f\n",
            (1 - pexp(5, rate)) / (1 - pexp(2, rate)), 1 - pexp(3, rate)))

k <- 3
cat(sprintf("\nTime to 3rd failure ~ Gamma(shape = %d, rate = %g)\n", k, rate))
cat(sprintf("Mean = k/rate = %g, Variance = k/rate^2 = %g\n", k / rate, k / rate^2))
cat(sprintf("P(time to 3rd failure < 4 h) = %.4f\n", pgamma(4, k, rate)))
# Gamma with integer shape (Erlang) relates to Poisson counts
cat(sprintf("Same via Poisson: P(N(4) >= 3) = %.4f\n", 1 - ppois(2, rate * 4)))

set.seed(7)
s <- colSums(matrix(rexp(3 * 20000, rate), nrow = 3))
cat(sprintf("Sum of 3 simulated exponentials: mean %.3f, var %.3f\n", mean(s), var(s)))
