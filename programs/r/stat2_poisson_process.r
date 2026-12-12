# Course: STA215 Statistics II
# Unit 6 / Lab 8: Counting process - Poisson process and its simulation
# Simulates arrivals with exponential inter-arrival times (rate lambda),
# verifies N(t) ~ Poisson(lambda t), and shows splitting/merging properties.
# Run: Rscript stat2_poisson_process.r

set.seed(17)
lambda <- 4                               # 4 requests per minute
sim_arrivals <- function(lambda, Tmax) {
  t <- 0; out <- c()
  repeat { t <- t + rexp(1, lambda); if (t > Tmax) break; out <- c(out, t) }
  out
}
a <- sim_arrivals(lambda, 3)
cat(sprintf("Arrival times in [0, 3] min (%d arrivals):\n", length(a)))
print(round(a, 3))

Tm <- 2; R <- 10000
Nt <- replicate(R, length(sim_arrivals(lambda, Tm)))
cat(sprintf("\nN(%g): mean %.3f, var %.3f (theory both lambda t = %g)\n", Tm, mean(Nt), var(Nt), lambda * Tm))
k <- 0:12
cat("P(N(2) = k) theory vs simulation:\n")
print(round(rbind(k = k, theory = dpois(k, lambda * Tm), sim = tabulate(Nt + 1, 13)[1:13] / R), 4))

# Splitting: each request is "API" with prob 0.25 -> Poisson(lambda * 0.25)
api <- sapply(1:R, function(i) sum(runif(rpois(1, lambda * Tm)) < 0.25))
cat(sprintf("\nThinned process mean %.3f, var %.3f (theory %g)\n", mean(api), var(api), lambda * Tm * 0.25))
# Merging two independent processes with rates 4 and 2 -> rate 6
m <- rpois(R, 4 * Tm) + rpois(R, 2 * Tm)
cat(sprintf("Merged process mean %.3f, var %.3f (theory %g)\n", mean(m), var(m), 6 * Tm))
cat(sprintf("P(no request in 30 s) = exp(-lambda*0.5) = %.4f\n", exp(-lambda * 0.5)))
