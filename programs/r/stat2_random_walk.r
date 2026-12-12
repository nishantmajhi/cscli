# Course: STA215 Statistics II
# Unit 6: Simulation of stochastic processes - simple random walk
# Simulates a +1/-1 random walk (e.g. a buffer level), compares E(S_n) = n(p-q)
# and Var(S_n) = 4npq with simulation, and the gambler's-ruin probability.
# Run: Rscript stat2_random_walk.r

set.seed(12)
p <- 0.55; q <- 1 - p; n <- 100; R <- 10000
steps <- matrix(sample(c(1, -1), n * R, TRUE, prob = c(p, q)), nrow = R)
Sn <- rowSums(steps)
cat(sprintf("Random walk with p = %.2f, n = %d steps\n", p, n))
cat(sprintf("E(S_n): theory %.3f, simulation %.3f\n", n * (p - q), mean(Sn)))
cat(sprintf("Var(S_n): theory %.3f, simulation %.3f\n", 4 * n * p * q, var(Sn)))

path <- cumsum(c(0, steps[1, 1:40]))
cat("\nOne sample path (first 40 steps):\n", path, "\n")
cat("Text plot of the path:\n")
lo <- min(path); hi <- max(path)
for (lev in hi:lo) {
  cat(sprintf("%3d |%s\n", lev, paste(ifelse(path == lev, "*", " "), collapse = "")))
}

# Gambler's ruin: start at i, absorb at 0 or N
ruin_theory <- function(i, N, p) {
  if (p == 0.5) return(1 - i / N)
  r <- (1 - p) / p; (r^i - r^N) / (1 - r^N)
}
sim_ruin <- function(i, N, p, R = 5000) mean(replicate(R, {
  x <- i; while (x > 0 && x < N) x <- x + sample(c(1, -1), 1, prob = c(p, 1 - p)); x == 0 }))
cat("\nGambler's ruin: start 5, target 10\n")
for (pp in c(0.45, 0.5, 0.55))
  cat(sprintf("  p = %.2f: P(ruin) theory %.4f, simulation %.4f\n", pp,
              ruin_theory(5, 10, pp), sim_ruin(5, 10, pp, 2000)))
