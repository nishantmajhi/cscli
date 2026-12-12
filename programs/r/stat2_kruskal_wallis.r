# Course: STA215 Statistics II
# Unit 3: Kruskal-Wallis H test (k independent samples)
# Lab 4: compares battery drain of phones from 3 brands without assuming
# normality: H = 12/(N(N+1)) sum R_i^2/n_i - 3(N+1); kruskal.test().
# Run: Rscript stat2_kruskal_wallis.r

a <- c(12.5, 14.1, 11.8, 13.6, 15.0)
b <- c(16.2, 17.8, 15.5, 18.4, 16.9, 17.1)
c3 <- c(13.9, 12.2, 14.8, 13.1, 12.7)
x <- c(a, b, c3); g <- factor(rep(c("A", "B", "C"), c(length(a), length(b), length(c3))))
r <- rank(x); N <- length(x)
Ri <- tapply(r, g, sum); ni <- tapply(r, g, length)
H <- 12 / (N * (N + 1)) * sum(Ri^2 / ni) - 3 * (N + 1)
cat("Rank sums:", Ri, " sizes:", ni, "\n")
cat(sprintf("H = %.4f, df = %d, critical = %.4f, p = %.5f -> %s\n", H, nlevels(g) - 1,
            qchisq(.95, 2), 1 - pchisq(H, 2),
            if (H > qchisq(.95, 2)) "brands differ" else "no difference"))
print(kruskal.test(x, g))
