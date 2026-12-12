# Course: STA215 Statistics II
# Unit 2/5: Two-way analysis of variance (one observation per cell and with
# replication) - server response time by OS (rows) and web server (columns).
# Manual sums of squares and F ratios, checked with aov().
# Run: Rscript stat2_anova_two_way.r

y <- matrix(c(20, 24, 22, 27,
              18, 21, 20, 25,
              23, 26, 24, 30), nrow = 3, byrow = TRUE,
            dimnames = list(OS = c("Ubuntu", "Debian", "Windows"),
                            Server = c("nginx", "apache", "lighttpd", "iis")))
r <- nrow(y); c_ <- ncol(y); G <- mean(y)
SSR <- c_ * sum((rowMeans(y) - G)^2)
SSC <- r * sum((colMeans(y) - G)^2)
SST <- sum((y - G)^2); SSE <- SST - SSR - SSC
dfE <- (r - 1) * (c_ - 1)
FR <- (SSR / (r - 1)) / (SSE / dfE); FC <- (SSC / (c_ - 1)) / (SSE / dfE)
print(y)
cat("\nTwo-way ANOVA (one observation per cell)\n")
print(data.frame(Source = c("Rows (OS)", "Columns (Server)", "Error", "Total"),
                 SS = c(SSR, SSC, SSE, SST), df = c(r - 1, c_ - 1, dfE, r * c_ - 1),
                 MS = c(SSR / (r - 1), SSC / (c_ - 1), SSE / dfE, NA),
                 F = c(FR, FC, NA, NA),
                 p = c(1 - pf(FR, r - 1, dfE), 1 - pf(FC, c_ - 1, dfE), NA, NA)),
      row.names = FALSE)
d <- data.frame(t = as.vector(y), OS = factor(rep(rownames(y), c_)),
                Server = factor(rep(colnames(y), each = r)))
print(summary(aov(t ~ OS + Server, d)))

cat("\nWith replication (2 observations per cell) and interaction:\n")
set.seed(4)
d2 <- d[rep(1:nrow(d), each = 2), ]
d2$t <- d2$t + round(rnorm(nrow(d2), 0, 1), 1)
print(summary(aov(t ~ OS * Server, d2)))
