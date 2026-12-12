# Course: STA215 Statistics II
# Unit 3: Friedman two-way analysis of variance by ranks
# Lab 4: 8 users rank 4 text editors (blocks = users); ranks within each
# block, chi-square_r = 12/(nk(k+1)) sum R_j^2 - 3n(k+1); friedman.test().
# Run: Rscript stat2_friedman_test.r

scores <- matrix(c(7, 8, 5, 6,
                   6, 9, 4, 7,
                   8, 9, 6, 5,
                   5, 7, 4, 6,
                   7, 8, 6, 7.5,
                   6, 8, 5, 4,
                   9, 8, 7, 6,
                   6, 9, 5, 7), ncol = 4, byrow = TRUE,
                 dimnames = list(paste0("U", 1:8), c("Vim", "VSCode", "Nano", "Emacs")))
n <- nrow(scores); k <- ncol(scores)
R <- t(apply(scores, 1, rank))
cat("Ranks within each user:\n"); print(R)
Rj <- colSums(R); cat("Rank sums:", Rj, "\n")
chi_r <- 12 / (n * k * (k + 1)) * sum(Rj^2) - 3 * n * (k + 1)
cat(sprintf("Friedman chi-square = %.4f, df = %d, p = %.5f\n", chi_r, k - 1,
            1 - pchisq(chi_r, k - 1)))
print(friedman.test(scores))
