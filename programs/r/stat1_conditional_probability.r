# Course: STA169 Statistics I
# Unit 3: Introduction to Probability - conditional probability
# Lab 7: computes P(A|B) = P(A n B)/P(B) from a contingency table of students
# by programme and preferred language, plus total probability.
# Run: Rscript stat1_conditional_probability.r

tab <- matrix(c(40, 25, 15,
                20, 30, 10,
                10, 15, 35), nrow = 3, byrow = TRUE,
              dimnames = list(Programme = c("CSIT", "BCA", "BIT"),
                              Language = c("Python", "Java", "C")))
N <- sum(tab)
cat("Contingency table:\n"); print(addmargins(tab))

P <- tab / N
cat("\nJoint probabilities:\n"); print(round(addmargins(P), 4))

pA_B <- tab["CSIT", "Python"] / sum(tab[, "Python"])
cat(sprintf("\nP(CSIT | Python) = P(CSIT n Python)/P(Python) = %.4f/%.4f = %.4f\n",
            P["CSIT", "Python"], sum(P[, "Python"]), pA_B))
cat(sprintf("P(Python | CSIT) = %.4f\n", tab["CSIT", "Python"] / sum(tab["CSIT", ])))
cat(sprintf("P(C | BIT) = %.4f\n", tab["BIT", "C"] / sum(tab["BIT", ])))

cat("\nConditional distribution of Language given Programme (row proportions):\n")
print(round(prop.table(tab, 1), 4))

# Independence check: P(Python | CSIT) vs P(Python)
cat(sprintf("\nP(Python) = %.4f vs P(Python|CSIT) = %.4f -> %s\n",
            sum(P[, "Python"]), tab["CSIT", "Python"] / sum(tab["CSIT", ]),
            "not equal, so programme and language are dependent"))

# Drawing without replacement: 2 defective chips among 10, pick 2
cat(sprintf("\nP(both picked chips defective) = P(D1) P(D2|D1) = 2/10 * 1/9 = %.4f\n",
            2 / 10 * 1 / 9))
