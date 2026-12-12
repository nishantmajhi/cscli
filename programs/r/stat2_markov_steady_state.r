# Course: STA215 Statistics II
# Unit 6 / Lab 8: Steady-state distribution of a Markov chain
# Solves pi P = pi, sum(pi) = 1 by linear equations, by eigenvector and by
# power iteration, for a server whose state is Idle / Busy / Down; mean
# recurrence times 1/pi_i and long-run cost.
# Run: Rscript stat2_markov_steady_state.r

states <- c("Idle", "Busy", "Down")
P <- matrix(c(0.6, 0.35, 0.05,
              0.3, 0.6, 0.10,
              0.5, 0.0, 0.50), 3, byrow = TRUE, dimnames = list(states, states))
print(P)
k <- nrow(P)

# Method 1: (P^T - I) pi = 0 with one equation replaced by sum(pi) = 1
A <- t(P) - diag(k); A[k, ] <- 1
pi1 <- solve(A, c(rep(0, k - 1), 1))
# Method 2: left eigenvector for eigenvalue 1
ev <- eigen(t(P)); v <- Re(ev$vectors[, which.min(abs(ev$values - 1))]); pi2 <- v / sum(v)
# Method 3: power iteration
p <- rep(1 / k, k); it <- 0
repeat { q <- p %*% P; it <- it + 1; if (max(abs(q - p)) < 1e-12) break; p <- q }
cat("\nSteady state by linear equations:", round(pi1, 5), "\n")
cat("Steady state by eigenvector:     ", round(pi2, 5), "\n")
cat("Steady state by power iteration: ", round(as.vector(p), 5), "(", it, "iterations)\n")
cat("Check pi P = pi:", round(as.vector(pi1 %*% P), 5), "\n")
cat("\nMean recurrence time 1/pi:", round(1 / pi1, 3), "steps\n")
cost <- c(0, 2, 20)
cat(sprintf("Long-run average cost per step = sum(pi * cost) = %.4f\n", sum(pi1 * cost)))
cat(sprintf("Long-run availability (not Down) = %.4f\n", 1 - pi1[3]))
