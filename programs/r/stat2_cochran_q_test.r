# Course: STA215 Statistics II
# Unit 3: Cochran's Q test (k related samples with binary outcomes)
# Lab 4: 10 testers try 3 browsers; 1 = page rendered correctly. Is the
# success rate the same for all browsers?  Q ~ chi-square(k-1).
# Run: Rscript stat2_cochran_q_test.r

X <- matrix(c(1, 1, 0,
              1, 0, 0,
              1, 1, 1,
              0, 0, 0,
              1, 1, 0,
              1, 0, 0,
              1, 1, 0,
              1, 1, 1,
              1, 0, 0,
              1, 1, 0), ncol = 3, byrow = TRUE,
            dimnames = list(paste0("T", 1:10), c("Chrome", "Firefox", "Edge")))
k <- ncol(X); G <- colSums(X); L <- rowSums(X); N <- sum(X)
Q <- (k - 1) * (k * sum(G^2) - N^2) / (k * N - sum(L^2))
print(X); cat("Column totals G:", G, "\n")
cat(sprintf("Q = (k-1)(k sum G^2 - N^2)/(k N - sum L^2) = %.4f, df = %d, p = %.5f\n",
            Q, k - 1, 1 - pchisq(Q, k - 1)))
cat("Decision:", if (1 - pchisq(Q, k - 1) < .05) "success rates differ across browsers"
    else "no difference", "\n")
