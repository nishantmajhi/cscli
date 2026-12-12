# Course: STA215 Statistics II
# Unit 3: Non-parametric one-sample test - binomial test
# Lab 4: of 20 users, 15 prefer the new UI; is the preference rate above 0.5?
# Exact p-value from binomial probabilities, checked with binom.test().
# Run: Rscript stat2_binomial_test.r

n <- 20; x <- 15; p0 <- 0.5
cat(sprintf("H0: p = %.1f vs H1: p > %.1f; observed x = %d of n = %d\n", p0, p0, x, n))
pv <- sum(dbinom(x:n, n, p0))
cat(sprintf("Exact p-value = P(X >= %d) = sum of binomial terms = %.5f\n", x, pv))
cat("Decision at 5%:", if (pv < 0.05) "reject H0 - users prefer the new UI" else
  "do not reject H0", "\n")
z <- (x - 0.5 - n * p0) / sqrt(n * p0 * (1 - p0))
cat(sprintf("Normal approximation with continuity correction: z = %.4f, p = %.5f\n",
            z, 1 - pnorm(z)))
print(binom.test(x, n, p0, alternative = "greater"))
