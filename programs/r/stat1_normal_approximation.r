# Course: STA169 Statistics I
# Unit 6: Probability Distributions - normal approximation to binomial and Poisson
# Compares exact binomial/Poisson probabilities with the normal approximation
# using the continuity correction.
# Run: Rscript stat1_normal_approximation.r

n <- 100; p <- 0.3                     # 100 users, each clicks an ad w.p. 0.3
mu <- n * p; s <- sqrt(n * p * (1 - p))
cat(sprintf("Binomial(n=%d, p=%.1f): np=%.1f, nq=%.1f both >= 5 -> normal OK\n",
            n, p, mu, n * (1 - p)))
cat(sprintf("P(25 <= X <= 35): exact %.5f\n", pbinom(35, n, p) - pbinom(24, n, p)))
cat(sprintf("  normal with continuity correction %.5f\n",
            pnorm(35.5, mu, s) - pnorm(24.5, mu, s)))
cat(sprintf("  normal without correction        %.5f\n",
            pnorm(35, mu, s) - pnorm(25, mu, s)))
cat(sprintf("P(X >= 40): exact %.5f, approx %.5f\n",
            1 - pbinom(39, n, p), 1 - pnorm(39.5, mu, s)))

lambda <- 50                            # emails per hour
cat(sprintf("\nPoisson(lambda=%d) ~ N(%d, %d)\n", lambda, lambda, lambda))
cat(sprintf("P(X <= 45): exact %.5f, approx %.5f\n",
            ppois(45, lambda), pnorm(45.5, lambda, sqrt(lambda))))
cat(sprintf("P(X > 60):  exact %.5f, approx %.5f\n",
            1 - ppois(60, lambda), 1 - pnorm(60.5, lambda, sqrt(lambda))))
