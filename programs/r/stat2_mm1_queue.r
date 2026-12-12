# Course: STA215 Statistics II
# Unit 6: M/M/1 queuing system - evaluating system performance
# Formulas for utilization, L, Lq, W, Wq, P(n in system) and Little's law,
# checked with an event-driven simulation of a single web server.
# Run: Rscript stat2_mm1_queue.r

lambda <- 8; mu <- 10                 # requests/s arriving, served
rho <- lambda / mu
stopifnot(rho < 1)                    # stable queue
L <- rho / (1 - rho); Lq <- rho^2 / (1 - rho)
W <- 1 / (mu - lambda); Wq <- rho / (mu - lambda)
cat(sprintf("lambda = %g/s, mu = %g/s, utilization rho = %.3f\n", lambda, mu, rho))
cat(sprintf("L = %.4f, Lq = %.4f, W = %.4f s, Wq = %.4f s\n", L, Lq, W, Wq))
cat(sprintf("Little's law: L = lambda W -> %.4f = %.4f\n", L, lambda * W))
cat("P(n in system) = (1-rho) rho^n, n = 0..5:", round((1 - rho) * rho^(0:5), 4), "\n")
cat(sprintf("P(more than 5 in system) = rho^6 = %.4f\n", rho^6))

set.seed(1)
n <- 100000
arr <- cumsum(rexp(n, lambda)); svc <- rexp(n, mu)
start <- numeric(n); dep <- numeric(n)
for (i in 1:n) {
  start[i] <- if (i == 1) arr[1] else max(arr[i], dep[i - 1])
  dep[i] <- start[i] + svc[i]
}
Wsim <- mean(dep - arr); Wqsim <- mean(start - arr)
cat(sprintf("\nSimulation of %d customers: W = %.4f, Wq = %.4f\n", n, Wsim, Wqsim))
cat(sprintf("Estimated L = lambda_hat * W = %.4f, utilization = %.4f\n",
            n / dep[n] * Wsim, sum(svc) / dep[n]))
cat("\nEffect of load on waiting time (mu = 10):\n")
for (l in c(5, 7, 8, 9, 9.5)) cat(sprintf("  lambda = %4.1f rho = %.2f W = %.3f s\n", l, l / mu, 1 / (mu - l)))
