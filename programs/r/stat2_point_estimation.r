# Course: STA215 Statistics II
# Unit 1: Estimation - methods of estimation and properties of a good estimator
# Compares unbiasedness and efficiency of estimators by simulation, and finds
# estimates by method of moments and maximum likelihood (optimize/optim).
# Run: Rscript stat2_point_estimation.r

set.seed(10)
mu <- 50; sigma <- 10; n <- 10; R <- 20000
samples <- matrix(rnorm(n * R, mu, sigma), nrow = R)

v_n  <- apply(samples, 1, function(s) mean((s - mean(s))^2))  # divisor n
v_n1 <- apply(samples, 1, var)                                 # divisor n-1
cat("Unbiasedness of variance estimators (true sigma^2 = 100):\n")
cat(sprintf("  E[S^2 with divisor n]   = %.3f (biased)\n", mean(v_n)))
cat(sprintf("  E[s^2 with divisor n-1] = %.3f (unbiased)\n\n", mean(v_n1)))

means <- rowMeans(samples); meds <- apply(samples, 1, median)
cat("Efficiency: mean vs median as estimators of mu for normal data:\n")
cat(sprintf("  Var(mean) = %.3f, Var(median) = %.3f, relative efficiency = %.3f\n\n",
            var(means), var(meds), var(means) / var(meds)))

cat("Consistency: sample mean gets closer to mu as n grows\n")
for (nn in c(10, 100, 1000, 10000))
  cat(sprintf("  n = %5d : mean = %.4f\n", nn, mean(rnorm(nn, mu, sigma))))

# Method of moments and MLE for exponential inter-arrival times
x <- rexp(200, rate = 0.25)
cat(sprintf("\nExponential data (true rate 0.25), n = %d\n", length(x)))
cat(sprintf("  Method of moments: rate = 1/mean = %.4f\n", 1 / mean(x)))
loglik <- function(r) sum(dexp(x, r, log = TRUE))
mle <- optimize(loglik, c(0.01, 5), maximum = TRUE)$maximum
cat(sprintf("  MLE by numerical maximisation = %.4f (closed form 1/mean)\n", mle))

# MLE for normal (mu, sigma) using optim
y <- rnorm(100, 30, 5)
nll <- function(th) -sum(dnorm(y, th[1], exp(th[2]), log = TRUE))
fit <- optim(c(0, 0), nll)
cat(sprintf("\nNormal MLE: mu = %.4f (mean %.4f), sigma = %.4f (sqrt(S^2) %.4f)\n",
            fit$par[1], mean(y), exp(fit$par[2]), sqrt(mean((y - mean(y))^2))))
