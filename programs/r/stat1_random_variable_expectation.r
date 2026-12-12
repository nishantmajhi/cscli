# Course: STA169 Statistics I
# Unit 5: Random Variables and Mathematical Expectation
# Discrete probability distribution of X = number of failed servers per day:
# E(X), E(X^2), Var(X), E(aX+b), and the addition / multiplication theorems
# of expectation verified by enumeration; plus a continuous pdf by integration.
# Run: Rscript stat1_random_variable_expectation.r

x <- 0:4
p <- c(0.30, 0.35, 0.20, 0.10, 0.05)
stopifnot(abs(sum(p) - 1) < 1e-12, all(p >= 0))   # valid pmf
cat("x   :", x, "\np(x):", p, "\nF(x):", cumsum(p), "\n\n")

EX <- sum(x * p); EX2 <- sum(x^2 * p); VX <- EX2 - EX^2
cat(sprintf("E(X) = %.4f, E(X^2) = %.4f, Var(X) = %.4f, SD = %.4f\n",
            EX, EX2, VX, sqrt(VX)))
a <- 500; b <- 200                         # repair cost = 500 X + 200
cat(sprintf("E(500X + 200) = 500 E(X) + 200 = %.2f\n", a * EX + b))
cat(sprintf("Var(500X + 200) = 500^2 Var(X) = %.2f\n", a^2 * VX))

# Second independent variable Y = number of failed switches per day
y <- 0:2; q <- c(0.6, 0.3, 0.1)
EY <- sum(y * q)
joint <- outer(p, q)                       # independence: p(x, y) = p(x) q(y)
EXplusY <- sum(outer(x, y, "+") * joint)
EXY <- sum(outer(x, y, "*") * joint)
cat(sprintf("\nE(Y) = %.4f\n", EY))
cat(sprintf("Addition theorem: E(X+Y) = %.4f = E(X)+E(Y) = %.4f\n", EXplusY, EX + EY))
cat(sprintf("Multiplication theorem (independent): E(XY) = %.4f = E(X)E(Y) = %.4f\n",
            EXY, EX * EY))

# Continuous r.v.: f(x) = 3x^2 on [0, 1]
f <- function(t) 3 * t^2
cat(sprintf("\nContinuous pdf f(x)=3x^2 on [0,1]: total = %.4f\n", integrate(f, 0, 1)$value))
m1 <- integrate(function(t) t * f(t), 0, 1)$value
m2 <- integrate(function(t) t^2 * f(t), 0, 1)$value
cat(sprintf("E(X) = %.4f (exact 0.75), Var(X) = %.4f (exact 0.0375)\n", m1, m2 - m1^2))
cat(sprintf("P(0.5 < X < 1) = %.4f\n", integrate(f, 0.5, 1)$value))
