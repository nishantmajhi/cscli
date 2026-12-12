# Course: STA215 Statistics II
# Unit 6: Queuing system - Bernoulli single-server queuing process with
# limited capacity C. In each frame: arrival w.p. pA, service completion
# w.p. pS. Builds the Markov chain on states 0..C, its steady state and
# performance measures, and checks Little's law L = lambda W by simulation.
# Run: Rscript stat2_bernoulli_single_server_queue.r

pA <- 0.3; pS <- 0.4; C <- 5        # frame = 1 ms, buffer capacity 5 jobs
k <- C + 1
P <- matrix(0, k, k, dimnames = list(0:C, 0:C))
P[1, 1] <- 1 - pA; P[1, 2] <- pA
for (i in 2:k) {
  up <- pA * (1 - pS); down <- pS * (1 - pA)
  if (i == k) { up <- 0; down <- pS * (1 - pA) }       # full: arrivals rejected
  P[i, i - 1] <- down
  if (i < k) P[i, i + 1] <- up
  P[i, i] <- 1 - sum(P[i, ])
}
cat("Transition matrix:\n"); print(round(P, 3))
A <- t(P) - diag(k); A[k, ] <- 1
pi <- solve(A, c(rep(0, k - 1), 1))
cat("\nSteady-state distribution:", round(pi, 4), "\n")
L <- sum((0:C) * pi)
# an arrival is lost only if the buffer is full and no job leaves in that frame
lambda_eff <- pA * (1 - pi[k] * (1 - pS))   # accepted arrivals per frame
cat(sprintf("Expected number in system L = %.4f\n", L))
cat(sprintf("P(server idle) = %.4f, P(buffer full) = %.4f, P(arrival rejected) = %.4f\n",
            pi[1], pi[k], pi[k] * (1 - pS)))
cat(sprintf("Effective arrival rate = %.4f per frame, W = L/lambda = %.4f frames\n",
            lambda_eff, L / lambda_eff))

set.seed(3); n <- 200000; x <- 0; tot <- 0; acc <- 0
for (f in 1:n) {
  arr <- runif(1) < pA; srv <- x > 0 && runif(1) < pS
  if (srv) x <- x - 1
  if (arr && x < C) { x <- x + 1; acc <- acc + 1 }
  tot <- tot + x
}
cat(sprintf("Simulation: L = %.4f, accepted rate = %.4f\n", tot / n, acc / n))
