# Course: STA215 Statistics II
# Unit 5 / Lab 7: Latin Square Design (LSD), m x m with one observation per cell
# ANOVA with rows, columns and treatments; missing value estimate
# y = [m(R + C + T) - 2G]/((m-1)(m-2)); efficiency of LSD relative to RBD.
# Run: Rscript stat2_lsd.r

# Rows = days, columns = time slots, letters = 4 load-balancing algorithms
trt <- matrix(c("A", "B", "C", "D",
                "B", "C", "D", "A",
                "C", "D", "A", "B",
                "D", "A", "B", "C"), 4, byrow = TRUE)
y <- matrix(c(18, 21, 25, 11,
              22, 12, 15, 19,
              15, 20, 23, 24,
              22, 21, 10, 17), 4, byrow = TRUE)
m <- 4
cat("Layout (treatment:yield):\n")
for (i in 1:m) cat(paste0(trt[i, ], ":", y[i, ], collapse = "  "), "\n")

lsd <- function(y) {
  G <- sum(y); CF <- G^2 / m^2
  TSS <- sum(y^2) - CF
  SSR <- sum(rowSums(y)^2) / m - CF
  SSC <- sum(colSums(y)^2) / m - CF
  Tk <- tapply(y, trt, sum)
  SST <- sum(Tk^2) / m - CF
  SSE <- TSS - SSR - SSC - SST
  dfE <- (m - 1) * (m - 2)
  MS <- c(SSR, SSC, SST) / (m - 1); MSE <- SSE / dfE
  list(tab = data.frame(Source = c("Rows", "Columns", "Treatments", "Error", "Total"),
                        df = c(m - 1, m - 1, m - 1, dfE, m^2 - 1),
                        SS = round(c(SSR, SSC, SST, SSE, TSS), 3),
                        MS = round(c(MS, MSE, NA), 3),
                        F = round(c(MS / MSE, NA, NA), 3)), MS = c(MS, MSE), Tk = Tk)
}
res <- lsd(y); print(res$tab, row.names = FALSE)
cat(sprintf("F tab (5%%; %d, %d) = %.3f\n", m - 1, (m - 1) * (m - 2),
            qf(.95, m - 1, (m - 1) * (m - 2))))
cat("Treatment totals:", res$Tk, "\n")

MSR <- res$MS[1]; MSC <- res$MS[2]; MSE <- res$MS[4]
cat(sprintf("\nEfficiency of LSD vs RBD (rows as blocks) = %.2f%%\n",
            100 * (MSC + (m - 1) * MSE) / (m * MSE)))
cat(sprintf("Efficiency of LSD vs RBD (columns as blocks) = %.2f%%\n",
            100 * (MSR + (m - 1) * MSE) / (m * MSE)))

# Missing value: suppose cell (2,3) (treatment D) is lost
ym <- y; ym[2, 3] <- NA
R <- sum(ym[2, ], na.rm = TRUE); C <- sum(ym[, 3], na.rm = TRUE)
Tt <- sum(ym[trt == trt[2, 3]], na.rm = TRUE); G <- sum(ym, na.rm = TRUE)
est <- (m * (R + C + Tt) - 2 * G) / ((m - 1) * (m - 2))
cat(sprintf("\nMissing value estimate for row 2, col 3 = %.3f (actual 15)\n", est))

d <- data.frame(v = as.vector(y), row = factor(rep(1:m, m)),
                col = factor(rep(1:m, each = m)), trt = factor(as.vector(trt)))
print(summary(aov(v ~ row + col + trt, d)))
