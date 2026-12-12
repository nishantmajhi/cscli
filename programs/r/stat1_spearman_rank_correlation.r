# Course: STA169 Statistics I
# Unit 7: Correlation - Spearman's rank correlation coefficient
# Ranks given by two judges in a coding contest (no ties), and data with tied
# ranks using the correction factor; checked with cor(method = "spearman").
# Run: Rscript stat1_spearman_rank_correlation.r

judge1 <- c(1, 5, 4, 8, 9, 6, 10, 7, 3, 2)
judge2 <- c(4, 8, 7, 6, 5, 9, 10, 3, 2, 1)
n <- length(judge1); d <- judge1 - judge2
rho <- 1 - 6 * sum(d^2) / (n * (n^2 - 1))
cat("Ranks by judge 1:", judge1, "\nRanks by judge 2:", judge2, "\nd:", d, "\n")
cat(sprintf("sum d^2 = %g, rho = 1 - 6*sum d^2/(n(n^2-1)) = %.4f\n", sum(d^2), rho))
cat(sprintf("cor(method='spearman') = %.4f\n\n", cor(judge1, judge2, method = "spearman")))

# Tied values: average ranks + correction sum (m^3 - m)/12 for each tie group
x <- c(48, 33, 40, 9, 16, 16, 65, 24, 16, 57)
y <- c(13, 13, 24, 6, 15, 4, 20, 9, 6, 19)
rx <- rank(x); ry <- rank(y)
print(data.frame(x, rank_x = rx, y, rank_y = ry, d2 = (rx - ry)^2), row.names = FALSE)
cf <- function(v) sum(sapply(table(v), function(m) (m^3 - m) / 12))
D2 <- sum((rx - ry)^2)
rho_t <- 1 - 6 * (D2 + cf(x) + cf(y)) / (n * (n^2 - 1))
cat(sprintf("sum d^2 = %g, correction = %.2f + %.2f\n", D2, cf(x), cf(y)))
cat(sprintf("rho (with tie correction) = %.4f\n", rho_t))
cat(sprintf("Pearson r of ranks (exact Spearman) = %.4f\n", cor(rx, ry)))
