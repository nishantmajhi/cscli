# Course: STA215 Statistics II
# Unit 3: Chi-square test of independence (contingency table)
# Lab 4: is preferred smartphone OS independent of faculty? Expected
# frequencies E = row total * column total / N; Yates for a 2x2 table.
# Run: Rscript stat2_chisq_independence.r

tab <- matrix(c(45, 30, 25,
                30, 35, 15,
                15, 25, 35), nrow = 3, byrow = TRUE,
              dimnames = list(Faculty = c("Science", "Management", "Humanities"),
                              OS = c("Android", "iOS", "Other")))
N <- sum(tab)
E <- outer(rowSums(tab), colSums(tab)) / N
cat("Observed:\n"); print(tab)
cat("Expected:\n"); print(round(E, 2))
chi <- sum((tab - E)^2 / E); df <- (nrow(tab) - 1) * (ncol(tab) - 1)
cat(sprintf("Chi-square = %.4f, df = %d, critical = %.4f, p = %.5f -> %s\n",
            chi, df, qchisq(.95, df), 1 - pchisq(chi, df),
            if (chi > qchisq(.95, df)) "OS preference depends on faculty" else "independent"))
cat(sprintf("Contingency coefficient C = %.4f, Cramer's V = %.4f\n",
            sqrt(chi / (chi + N)), sqrt(chi / (N * (min(dim(tab)) - 1)))))
print(chisq.test(tab))

t2 <- matrix(c(30, 10, 15, 25), 2, dimnames = list(c("Passed", "Failed"), c("Online", "Offline")))
a <- t2[1, 1]; b <- t2[1, 2]; c <- t2[2, 1]; d <- t2[2, 2]; n <- sum(t2)
yates <- n * (abs(a * d - b * c) - n / 2)^2 / ((a + b) * (c + d) * (a + c) * (b + d))
cat(sprintf("2x2 table with Yates correction: chi-square = %.4f (chisq.test: %.4f)\n",
            yates, chisq.test(t2)$statistic))
