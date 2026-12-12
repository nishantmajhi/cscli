# Course: STA215 Statistics II
# Unit 6: Counting process - Bernoulli/binomial process
# In each time frame a packet arrives with prob p. N(n) ~ Binomial(n, p),
# inter-arrival frames ~ Geometric(p); checked by simulation.
# Run: Rscript stat2_binomial_process.r

set.seed(5)
p <- 0.2; frames <- 50
x <- rbinom(frames, 1, p)                     # Bernoulli process
cat("Arrivals per frame:", paste(x, collapse = ""), "\n")
cat("Counting process N(n):", cumsum(x)[seq(5, frames, 5)], "(every 5th frame)\n\n")

R <- 20000; n <- 30
N30 <- rbinom(R, n, p)
cat(sprintf("N(30): E theory %.2f sim %.3f | Var theory %.2f sim %.3f\n",
            n * p, mean(N30), n * p * (1 - p), var(N30)))
cat(sprintf("P(N(30) >= 10): theory %.4f, sim %.4f\n", 1 - pbinom(9, n, p), mean(N30 >= 10)))

# Inter-arrival times (number of frames until next arrival) are geometric
long <- rbinom(200000, 1, p); arr <- which(long == 1); gaps <- diff(arr)
cat(sprintf("\nInter-arrival frames: mean theory 1/p = %.2f, sim %.3f\n", 1 / p, mean(gaps)))
cat(sprintf("Var theory (1-p)/p^2 = %.2f, sim %.3f\n", (1 - p) / p^2, var(gaps)))
cat("P(gap = k), k = 1..5: theory", round(dgeom(0:4, p), 4), "\n")
cat("                      sim   ", round(tabulate(gaps, 5) / length(gaps), 4), "\n")
cat(sprintf("Memoryless: P(gap > 5 | gap > 2) = %.4f vs P(gap > 3) = %.4f\n",
            mean(gaps[gaps > 2] > 5), mean(gaps > 3)))
