# Course: STA215 Statistics II
# Unit 2/5: One-way analysis of variance
# Lab 3: compares mean execution time of 4 algorithms; manual SST, SSB, SSW,
# F ratio and ANOVA table, checked with aov(); Tukey HSD for pairs.
# Run: Rscript stat2_anova_one_way.r

time <- c(12, 14, 11, 13, 15,   16, 18, 17, 15, 19,
          11, 10, 12, 13, 11,   14, 15, 13, 16, 14)
algo <- factor(rep(c("A", "B", "C", "D"), each = 5))
k <- nlevels(algo); N <- length(time); G <- mean(time)
means <- tapply(time, algo, mean); ni <- tapply(time, algo, length)
SST <- sum((time - G)^2)
SSB <- sum(ni * (means - G)^2)
SSW <- SST - SSB
F <- (SSB / (k - 1)) / (SSW / (N - k))
cat("Group means:\n"); print(means)
tab <- data.frame(Source = c("Between", "Within", "Total"),
                  SS = c(SSB, SSW, SST), df = c(k - 1, N - k, N - 1),
                  MS = c(SSB / (k - 1), SSW / (N - k), NA),
                  F = c(F, NA, NA))
print(tab, row.names = FALSE)
cat(sprintf("F critical (0.05; %d, %d) = %.4f, p-value = %.6f -> %s\n",
            k - 1, N - k, qf(.95, k - 1, N - k), 1 - pf(F, k - 1, N - k),
            if (F > qf(.95, k - 1, N - k)) "means differ" else "no difference"))
fit <- aov(time ~ algo)
cat("\naov():\n"); print(summary(fit))
print(TukeyHSD(fit))
