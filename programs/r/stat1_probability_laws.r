# Course: STA169 Statistics I
# Unit 3: Introduction to Probability - definitions and laws of probability
# Classical, empirical (relative frequency) probability and the addition and
# multiplication laws, checked by enumerating a sample space and by simulation.
# Run: Rscript stat1_probability_laws.r

set.seed(42)
# Sample space of rolling two dice
S <- expand.grid(d1 = 1:6, d2 = 1:6)
nS <- nrow(S)
A <- S$d1 + S$d2 == 7          # event A: sum is 7
B <- S$d1 == 3                 # event B: first die shows 3
C <- S$d1 + S$d2 >= 10         # event C: sum at least 10

P <- function(e) sum(e) / nS
cat(sprintf("Classical P(A: sum=7) = %d/%d = %.4f\n", sum(A), nS, P(A)))
cat(sprintf("P(B: first=3) = %.4f, P(C: sum>=10) = %.4f\n", P(B), P(C)))

# Addition law: P(A u B) = P(A) + P(B) - P(A n B)
cat(sprintf("\nAddition law: P(AuB) = %.4f + %.4f - %.4f = %.4f (direct %.4f)\n",
            P(A), P(B), P(A & B), P(A) + P(B) - P(A & B), P(A | B)))
cat(sprintf("A and C mutually exclusive? %s -> P(AuC) = P(A)+P(C) = %.4f\n",
            P(A & C) == 0, P(A | C)))

# Multiplication law and independence
cat(sprintf("\nP(AnB) = %.4f, P(A)P(B) = %.4f -> A, B independent: %s\n",
            P(A & B), P(A) * P(B), isTRUE(all.equal(P(A & B), P(A) * P(B)))))
cat(sprintf("P(BnC) = %.4f, P(B)P(C) = %.4f -> B, C independent: %s\n",
            P(B & C), P(B) * P(C), isTRUE(all.equal(P(B & C), P(B) * P(C)))))
cat(sprintf("Complement: P(not A) = 1 - P(A) = %.4f\n", 1 - P(A)))

# Empirical (relative frequency) definition: approaches classical as n grows
cat("\nEmpirical P(sum = 7) by simulation:\n")
for (n in c(100, 1000, 10000, 100000)) {
  s <- sample(1:6, n, TRUE) + sample(1:6, n, TRUE)
  cat(sprintf("  n = %6d : %.4f\n", n, mean(s == 7)))
}

# IT example: a system works if both of two independent components work
p1 <- 0.95; p2 <- 0.90
cat(sprintf("\nSeries system reliability   = %.3f x %.3f = %.4f\n", p1, p2, p1 * p2))
cat(sprintf("Parallel system reliability = 1 - (1-%.2f)(1-%.2f) = %.4f\n",
            p1, p2, 1 - (1 - p1) * (1 - p2)))
