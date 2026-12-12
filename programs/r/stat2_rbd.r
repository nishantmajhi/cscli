# Course: STA215 Statistics II
# Unit 5 / Lab 7: Randomized Block Design (RBD)
# ANOVA with blocks and treatments, efficiency of RBD relative to CRD, and
# estimation of one missing value y = (r B + t T - G)/((r-1)(t-1)).
# Run: Rscript stat2_rbd.r

# rows = blocks (5 data sets), columns = treatments (4 compression algorithms)
y <- matrix(c(32, 28, 35, 30,
              35, 32, 37, 34,
              31, 26, 33, 28,
              39, 36, 41, 38,
              33, 31, 37, 31), nrow = 5, byrow = TRUE,
            dimnames = list(paste0("B", 1:5), c("A", "B", "C", "D")))
rbd <- function(y) {
  r <- nrow(y); t <- ncol(y); G <- sum(y); CF <- G^2 / (r * t)
  TSS <- sum(y^2) - CF
  SSB <- sum(rowSums(y)^2) / t - CF
  SST <- sum(colSums(y)^2) / r - CF
  SSE <- TSS - SSB - SST
  df <- c(r - 1, t - 1, (r - 1) * (t - 1), r * t - 1)
  MS <- c(SSB, SST, SSE) / df[1:3]
  list(table = data.frame(Source = c("Blocks", "Treatments", "Error", "Total"), df = df,
                          SS = round(c(SSB, SST, SSE, TSS), 3), MS = round(c(MS, NA), 3),
                          F = round(c(MS[1:2] / MS[3], NA, NA), 3)), MS = MS, r = r, t = t)
}
res <- rbd(y); print(y); print(res$table, row.names = FALSE)
cat(sprintf("F tab: blocks %.3f, treatments %.3f\n",
            qf(.95, res$r - 1, (res$r - 1) * (res$t - 1)),
            qf(.95, res$t - 1, (res$r - 1) * (res$t - 1))))

# Relative efficiency of RBD over CRD
r <- res$r; t <- res$t; MSB <- res$MS[1]; MSE <- res$MS[3]
mse_crd <- ((r - 1) * MSB + r * (t - 1) * MSE) / (r * t - 1)
cat(sprintf("\nEstimated CRD error MS = %.4f; efficiency of RBD vs CRD = %.2f%%\n",
            mse_crd, 100 * mse_crd / MSE))

# Missing value: suppose y[3, "C"] was lost
ym <- y; ym[3, "C"] <- NA
B <- sum(ym[3, ], na.rm = TRUE); Tt <- sum(ym[, "C"], na.rm = TRUE); G <- sum(ym, na.rm = TRUE)
est <- (r * B + t * Tt - G) / ((r - 1) * (t - 1))
cat(sprintf("\nMissing value estimate for B3, C = (rB + tT - G)/((r-1)(t-1)) = %.3f (true 33)\n", est))
ym[3, "C"] <- est
cat("ANOVA with the estimated value (error df reduced by 1 in practice):\n")
tb <- rbd(ym)$table; tb$df[3] <- tb$df[3] - 1; tb$df[4] <- tb$df[4] - 1; print(tb, row.names = FALSE)

d <- data.frame(v = as.vector(y), blk = factor(rep(rownames(y), t)),
                trt = factor(rep(colnames(y), each = r)))
print(summary(aov(v ~ blk + trt, d)))
