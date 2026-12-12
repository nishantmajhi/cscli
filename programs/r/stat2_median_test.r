# Course: STA215 Statistics II
# Unit 3: Two independent sample test - median test
# Lab 4: counts observations above / not above the combined median in two
# groups and applies a chi-square (and Fisher exact) test to the 2x2 table.
# Run: Rscript stat2_median_test.r

g1 <- c(23, 28, 31, 19, 35, 27, 30, 26, 33, 29, 24, 32)   # minutes, team A
g2 <- c(18, 22, 25, 17, 21, 26, 20, 19, 24, 23, 16)       # team B
med <- median(c(g1, g2))
tab <- rbind(Above = c(sum(g1 > med), sum(g2 > med)),
             NotAbove = c(sum(g1 <= med), sum(g2 <= med)))
colnames(tab) <- c("TeamA", "TeamB")
cat("Combined median =", med, "\n"); print(tab)
E <- outer(rowSums(tab), colSums(tab)) / sum(tab)
chi <- sum((tab - E)^2 / E)
cat(sprintf("Chi-square = %.4f, df = 1, p = %.4f\n", chi, 1 - pchisq(chi, 1)))
cat(sprintf("Fisher exact p = %.4f\n", fisher.test(tab)$p.value))
cat("Decision:", if (1 - pchisq(chi, 1) < .05) "medians differ" else "medians not different", "\n")
