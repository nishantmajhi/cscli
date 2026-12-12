# Course: STA215 Statistics II
# Unit 2: Test for single proportion and difference of two proportions
# Lab 3: z tests computed manually, compared with prop.test()/binom.test().
# Run: Rscript stat2_proportion_tests.r

# Single proportion: vendor claims at most 5% of chips defective
x <- 18; n <- 250; P0 <- 0.05
p <- x / n; z <- (p - P0) / sqrt(P0 * (1 - P0) / n)
cat(sprintf("One proportion: p = %.4f, z = %.4f, p-value (right tail) = %.5f -> %s\n",
            p, z, 1 - pnorm(z), if (z > qnorm(.95)) "reject claim" else "claim not rejected"))
cat(sprintf("prop.test (no continuity correction) p-value = %.5f\n",
            prop.test(x, n, P0, "greater", correct = FALSE)$p.value))
cat(sprintf("Exact binom.test p-value = %.5f\n\n", binom.test(x, n, P0, "greater")$p.value))

# Two proportions: click-through rate of two web page designs (A/B test)
x1 <- 84; n1 <- 600; x2 <- 60; n2 <- 580
p1 <- x1 / n1; p2 <- x2 / n2; pp <- (x1 + x2) / (n1 + n2)
z2 <- (p1 - p2) / sqrt(pp * (1 - pp) * (1 / n1 + 1 / n2))
cat(sprintf("Two proportions: p1 = %.4f, p2 = %.4f, pooled = %.4f\n", p1, p2, pp))
cat(sprintf("z = %.4f, two-sided p-value = %.5f -> %s\n", z2, 2 * (1 - pnorm(abs(z2))),
            if (abs(z2) > 1.96) "designs differ" else "no significant difference"))
cat(sprintf("prop.test p-value = %.5f (X-squared = z^2 = %.4f)\n",
            prop.test(c(x1, x2), c(n1, n2), correct = FALSE)$p.value, z2^2))
