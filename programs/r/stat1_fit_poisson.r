# Course: STA169 Statistics I
# Unit 6: Probability Distributions - fitting a Poisson distribution
# Lab 9: number of server crashes per week over 200 weeks; lambda = mean,
# expected frequencies by recurrence P(x+1) = lambda/(x+1) P(x), chi-square fit.
# Run: Rscript stat1_fit_poisson.r

x <- 0:6
obs <- c(55, 70, 45, 20, 7, 2, 1)
N <- sum(obs)
lambda <- sum(x * obs) / N
cat(sprintf("N = %d, lambda = mean = %.4f, variance = %.4f\n", N, lambda,
            sum(obs * (x - lambda)^2) / N))

P <- numeric(length(x)); P[1] <- exp(-lambda)
for (i in 2:length(x)) P[i] <- lambda / (i - 1) * P[i - 1]
P[length(x)] <- 1 - sum(P[-length(x)])          # last class is "6 or more"
E <- N * P
print(data.frame(x = c(0:5, "6+"), Observed = obs, P = round(P, 5),
                 Expected = round(E, 2), Rounded = round(E)), row.names = FALSE)

grp <- c(1, 2, 3, 4, 5, 5, 5)                     # pool small expected counts
O <- tapply(obs, grp, sum); Eg <- tapply(E, grp, sum)
chi <- sum((O - Eg)^2 / Eg); df <- length(O) - 2
cat(sprintf("Chi-square = %.4f, df = %d, p-value = %.4f -> %s\n", chi, df,
            1 - pchisq(chi, df),
            if (1 - pchisq(chi, df) > 0.05) "Poisson fits well" else "poor fit"))
