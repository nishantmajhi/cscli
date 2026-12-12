# Course: STA215 Statistics II
# Unit 5 / Lab 7: Completely Randomized Design (CRD)
# Random allocation of treatments to units, then the one-way ANOVA table
# from correction factor formulas, critical difference (LSD) for pairs.
# Run: Rscript stat2_crd.r

set.seed(21)
treat <- c("T1", "T2", "T3", "T4")       # four caching strategies
reps <- c(5, 4, 5, 4)
alloc <- sample(rep(treat, reps))         # randomization over 18 servers
cat("Random layout (server: treatment):\n"); print(setNames(alloc, paste0("S", 1:18)))

# observed throughput (requests/s, hundreds) arranged by treatment
y <- list(T1 = c(20, 22, 19, 21, 23), T2 = c(25, 27, 26, 24),
          T3 = c(18, 17, 20, 19, 18), T4 = c(23, 24, 22, 25))
all <- unlist(y); N <- length(all); G <- sum(all); CF <- G^2 / N
Ti <- sapply(y, sum); ni <- sapply(y, length)
TSS <- sum(all^2) - CF
SST <- sum(Ti^2 / ni) - CF
SSE <- TSS - SST
t <- length(y); dfT <- t - 1; dfE <- N - t
F <- (SST / dfT) / (SSE / dfE)
cat(sprintf("\nG = %g, CF = G^2/N = %.3f\n", G, CF))
print(data.frame(Source = c("Treatments", "Error", "Total"), df = c(dfT, dfE, N - 1),
                 SS = round(c(SST, SSE, TSS), 3), MSS = round(c(SST / dfT, SSE / dfE, NA), 3),
                 F = round(c(F, NA, NA), 3)), row.names = FALSE)
cat(sprintf("F tab (5%%) = %.3f -> %s\n", qf(.95, dfT, dfE),
            if (F > qf(.95, dfT, dfE)) "treatments differ" else "no difference"))
MSE <- SSE / dfE; means <- Ti / ni
cat("\nTreatment means:", round(means, 3), "\n")
for (i in 1:(t - 1)) for (j in (i + 1):t) {
  CD <- qt(.975, dfE) * sqrt(MSE * (1 / ni[i] + 1 / ni[j]))
  cat(sprintf("  %s vs %s: |diff| = %.3f, CD = %.3f %s\n", names(y)[i], names(y)[j],
              abs(means[i] - means[j]), CD, if (abs(means[i] - means[j]) > CD) "*" else ""))
}
d <- data.frame(y = all, trt = factor(rep(names(y), ni)))
print(summary(aov(y ~ trt, d)))
