# Course: STA169 Statistics I
# Unit 6: Probability Distributions - normal distribution and standardization
# Lab 8: Z = (X - mu)/sigma, areas under the normal curve using pnorm(),
# the empirical 68-95-99.7 rule and inverse look-up with qnorm().
# Run: Rscript stat1_normal_distribution.r

mu <- 250; sigma <- 40        # battery life of laptops (minutes)
cat(sprintf("X ~ N(mu = %g, sigma = %g)\n\n", mu, sigma))
z <- function(x) (x - mu) / sigma

x1 <- 200; x2 <- 300
cat(sprintf("P(X < %g):  z = %.3f, P = %.4f\n", x1, z(x1), pnorm(z(x1))))
cat(sprintf("P(X > %g):  z = %.3f, P = %.4f\n", x2, z(x2), 1 - pnorm(z(x2))))
cat(sprintf("P(%g < X < %g) = %.4f\n", x1, x2, pnorm(z(x2)) - pnorm(z(x1))))
cat(sprintf("Same with pnorm(x, mu, sigma): %.4f\n", pnorm(x2, mu, sigma) - pnorm(x1, mu, sigma)))

cat("\nEmpirical rule:\n")
for (k in 1:3) cat(sprintf("  P(|Z| < %d) = %.4f\n", k, pnorm(k) - pnorm(-k)))

cat(sprintf("\nGuarantee time so that only 5%% fail earlier: x = mu + z*sigma = %.2f min\n",
            mu + qnorm(0.05) * sigma))
cat(sprintf("Top 10%% batteries last more than %.2f min\n", qnorm(0.9, mu, sigma)))

# Density value computed from the formula
f <- function(x) exp(-(x - mu)^2 / (2 * sigma^2)) / (sigma * sqrt(2 * pi))
cat(sprintf("\nf(250) by formula = %.6f, dnorm = %.6f\n", f(250), dnorm(250, mu, sigma)))
cat(sprintf("Mean deviation = 0.7979 sigma = %.3f, QD = 0.6745 sigma = %.3f\n",
            sqrt(2 / pi) * sigma, qnorm(0.75) * sigma))
