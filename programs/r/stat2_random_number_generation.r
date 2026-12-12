# Course: STA215 Statistics II
# Unit 1 / Lab 1: Random number generation
# Linear congruential generator, inverse-transform sampling (exponential and a
# discrete distribution), Box-Muller normals, and R's built-in generators.
# Run: Rscript stat2_random_number_generation.r

# Linear congruential generator X_{k+1} = (a X_k + c) mod m
lcg <- function(n, seed = 12345, a = 1103515245, c = 12345, m = 2^31) {
  u <- numeric(n); x <- seed
  for (i in 1:n) { x <- (a * x + c) %% m; u[i] <- x / m }
  u
}
u <- lcg(10000)
cat("First 5 LCG uniforms:", round(u[1:5], 5), "\n")
cat(sprintf("Mean %.4f (0.5), variance %.4f (1/12 = %.4f)\n", mean(u), var(u), 1 / 12))
cat("Counts in 10 equal bins:", tabulate(floor(u * 10) + 1, 10), "\n")
chi <- sum((tabulate(floor(u * 10) + 1, 10) - 1000)^2 / 1000)
cat(sprintf("Chi-square uniformity test: %.3f, p = %.4f\n\n", chi, 1 - pchisq(chi, 9)))

# Inverse transform: X = -ln(1-U)/lambda is Exponential(lambda)
lambda <- 2
ex <- -log(1 - u) / lambda
cat(sprintf("Exponential(2) via inverse transform: mean %.4f (0.5), var %.4f (0.25)\n",
            mean(ex), var(ex)))

# Discrete inverse transform: X in {1,2,3,4} with probabilities p
p <- c(0.1, 0.4, 0.3, 0.2)
xd <- findInterval(u, c(0, cumsum(p)), rightmost.closed = TRUE)
cat("Discrete inverse transform relative freq:", round(tabulate(xd, 4) / length(u), 3),
    " target:", p, "\n")

# Box-Muller: two uniforms -> two independent N(0,1)
u1 <- u[1:5000]; u2 <- u[5001:10000]
z <- c(sqrt(-2 * log(u1)) * cos(2 * pi * u2), sqrt(-2 * log(u1)) * sin(2 * pi * u2))
cat(sprintf("Box-Muller normals: mean %.4f, sd %.4f, P(|Z|<1.96) = %.4f\n\n",
            mean(z), sd(z), mean(abs(z) < 1.96)))

set.seed(2024)   # reproducible built-in generators
cat("Built-in: runif:", round(runif(3), 4), " rnorm:", round(rnorm(3), 4),
    "\n          rbinom(10,0.3):", rbinom(3, 10, 0.3), " rpois(4):", rpois(3, 4), "\n")
cat("Random sample of 5 roll numbers from 1..60:", sample(60, 5), "\n")
