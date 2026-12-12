# Course: STA215 Statistics II
# Unit 1: Sampling distribution of the proportion
# Simulates the sample proportion of defective items, compares its mean and
# standard error with P and sqrt(PQ/n), and uses the normal approximation.
# Run: Rscript stat2_sampling_distribution_proportion.r

set.seed(3)
P <- 0.12                    # 12% of downloaded files are corrupted
for (n in c(25, 100, 400)) {
  phat <- rbinom(20000, n, P) / n
  cat(sprintf("n = %3d: mean(p) = %.4f, SE sim = %.4f, sqrt(PQ/n) = %.4f\n",
              n, mean(phat), sd(phat), sqrt(P * (1 - P) / n)))
}
n <- 100; se <- sqrt(P * (1 - P) / n)
cat(sprintf("\nP(sample proportion > 0.15) for n = 100:\n"))
cat(sprintf("  normal approx z = %.3f, P = %.4f\n", (0.15 - P) / se, 1 - pnorm((0.15 - P) / se)))
cat(sprintf("  exact binomial   P = %.4f\n", 1 - pbinom(15, n, P)))
# Difference of two proportions
P1 <- 0.12; P2 <- 0.08; n1 <- 200; n2 <- 250
se_d <- sqrt(P1 * (1 - P1) / n1 + P2 * (1 - P2) / n2)
cat(sprintf("\nSE of p1 - p2 (n1=%d, n2=%d) = %.4f; P(p1 - p2 < 0) = %.4f\n",
            n1, n2, se_d, pnorm((0 - (P1 - P2)) / se_d)))
