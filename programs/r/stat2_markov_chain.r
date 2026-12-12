# Course: STA215 Statistics II
# Unit 6 / Lab 8: Markov chain - transition matrix approach
# A web user moves between pages Home, Products, Cart. Computes n-step
# transition matrices P^n, the distribution after n steps, and simulates a
# path to estimate transition probabilities from data.
# Run: Rscript stat2_markov_chain.r

states <- c("Home", "Products", "Cart")
P <- matrix(c(0.2, 0.7, 0.1,
              0.3, 0.4, 0.3,
              0.5, 0.2, 0.3), 3, byrow = TRUE, dimnames = list(states, states))
stopifnot(all(abs(rowSums(P) - 1) < 1e-12))     # stochastic matrix
cat("One-step transition matrix P:\n"); print(P)

matpow <- function(M, n) { R <- diag(nrow(M)); while (n > 0) { R <- R %*% M; n <- n - 1 }; R }
P2 <- matpow(P, 2); dimnames(P2) <- dimnames(P)
cat("\nTwo-step matrix P^2:\n"); print(round(P2, 4))
cat(sprintf("P(Cart after 2 clicks | start Home) = %.4f\n", P2["Home", "Cart"]))

p0 <- c(1, 0, 0)                                  # start at Home
cat("\nState distribution p(n) = p(0) P^n:\n")
for (n in c(1, 2, 3, 5, 10, 20)) {
  pn <- p0 %*% matpow(P, n)
  cat(sprintf("  n = %2d : %s\n", n, paste(sprintf("%.4f", pn), collapse = "  ")))
}

set.seed(8)
n <- 5000; path <- integer(n); path[1] <- 1
for (i in 2:n) path[i] <- sample(1:3, 1, prob = P[path[i - 1], ])
counts <- table(factor(path[-n], 1:3), factor(path[-1], 1:3))
est <- counts / rowSums(counts); dimnames(est) <- dimnames(P)
cat("\nTransition matrix estimated from a simulated path of 5000 clicks:\n")
print(round(unclass(est), 3))
cat("First 15 states:", states[path[1:15]], "\n")
