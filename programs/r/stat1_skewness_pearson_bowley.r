# Course: STA169 Statistics I
# Unit 2: Descriptive Statistics - Karl Pearson's and Bowley's skewness
# Lab 3: Karl Pearson's coefficient (mean - mode)/SD and 3(mean - median)/SD,
# and Bowley's quartile coefficient (Q3 + Q1 - 2Q2)/(Q3 - Q1).
# Run: Rscript stat1_skewness_pearson_bowley.r

x <- c(12, 15, 15, 18, 20, 15, 22, 25, 30, 35, 40, 18, 15, 28, 50)  # API latency ms
cat("Data:", sort(x), "\n")
xbar <- mean(x); s <- sqrt(mean((x - xbar)^2)); med <- median(x)
tab <- table(x); mo <- as.numeric(names(tab)[which.max(tab)])
cat(sprintf("Mean = %.3f, Median = %.3f, Mode = %g, SD = %.3f\n", xbar, med, mo, s))

skp1 <- (xbar - mo) / s
skp2 <- 3 * (xbar - med) / s
cat(sprintf("Karl Pearson Sk (using mode)   = %.4f\n", skp1))
cat(sprintf("Karl Pearson Sk (using median) = %.4f\n", skp2))

q <- quantile(x, c(.25, .5, .75), type = 6)
skb <- (q[3] + q[1] - 2 * q[2]) / (q[3] - q[1])
cat(sprintf("Q1 = %.2f, Q2 = %.2f, Q3 = %.2f\n", q[1], q[2], q[3]))
cat(sprintf("Bowley's Sk = %.4f  (always between -1 and 1)\n", skb))
cat("Interpretation:", if (skp2 > 0) "positively skewed (long right tail)"
    else if (skp2 < 0) "negatively skewed" else "symmetric", "\n")
