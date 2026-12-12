# Course: STA169 Statistics I
# Unit 6: Probability Distributions - joint probability distribution of two r.v.s
# Marginal and conditional distributions, covariance, correlation and an
# independence check for X = jobs submitted, Y = jobs failed.
# Run: Rscript stat1_joint_distribution.r

x <- 1:3; y <- 0:2
pxy <- matrix(c(0.20, 0.10, 0.05,
                0.15, 0.20, 0.05,
                0.05, 0.10, 0.10), nrow = 3, byrow = TRUE,
              dimnames = list(X = x, Y = y))
stopifnot(abs(sum(pxy) - 1) < 1e-12)
cat("Joint pmf p(x, y) with marginals:\n"); print(addmargins(pxy))

px <- rowSums(pxy); py <- colSums(pxy)
EX <- sum(x * px); EY <- sum(y * py)
EXY <- sum(outer(x, y) * pxy)
VX <- sum(x^2 * px) - EX^2; VY <- sum(y^2 * py) - EY^2
cov_xy <- EXY - EX * EY
cat(sprintf("\nE(X)=%.3f E(Y)=%.3f E(XY)=%.3f\n", EX, EY, EXY))
cat(sprintf("Var(X)=%.4f Var(Y)=%.4f Cov(X,Y)=%.4f rho=%.4f\n",
            VX, VY, cov_xy, cov_xy / sqrt(VX * VY)))
cat(sprintf("Var(X+Y) = Var X + Var Y + 2Cov = %.4f\n", VX + VY + 2 * cov_xy))

cat("\nConditional distribution of Y given X = 3:\n")
print(round(pxy["3", ] / px["3"], 4))
indep <- isTRUE(all.equal(pxy, outer(px, py), check.attributes = FALSE))
cat("X and Y independent (p(x,y) = p(x)p(y) for all cells)?", indep, "\n")
