# Course: STA215 Statistics II
# Unit 3: Chi-square test of goodness of fit
# Lab 4: are support tickets uniformly distributed over weekdays? And does
# a die-like RNG follow given probabilities? Manual vs chisq.test().
# Run: Rscript stat2_chisq_goodness_of_fit.r

obs <- c(Sun = 52, Mon = 68, Tue = 49, Wed = 45, Thu = 51, Fri = 35)
E <- rep(sum(obs) / length(obs), length(obs))
chi <- sum((obs - E)^2 / E); df <- length(obs) - 1
print(rbind(Observed = obs, Expected = E, Contribution = round((obs - E)^2 / E, 3)))
cat(sprintf("Chi-square = %.4f, df = %d, critical = %.4f, p = %.5f -> %s\n", chi, df,
            qchisq(.95, df), 1 - pchisq(chi, df),
            if (chi > qchisq(.95, df)) "not uniform" else "uniform"))
print(chisq.test(obs))

cat("Given probabilities: grade distribution claimed A 10%, B 30%, C 40%, D 20%\n")
g <- c(A = 18, B = 52, C = 61, D = 29); p <- c(.1, .3, .4, .2)
print(chisq.test(g, p = p))
