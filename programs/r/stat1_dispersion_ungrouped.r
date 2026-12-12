# Course: STA169 Statistics I
# Unit 2: Descriptive Statistics - measures of dispersion (ungrouped data)
# Lab 2: range, quartile deviation, mean deviation, variance, standard
# deviation and their relative measures (coefficients), incl. CV.
# Run: Rscript stat1_dispersion_ungrouped.r

x <- c(23, 31, 18, 27, 35, 29, 22, 40, 26, 33)   # daily logins on a portal
n <- length(x); xbar <- mean(x)
cat("Data:", x, "\n\n")

R <- max(x) - min(x)
cat(sprintf("Range = %g - %g = %g, coefficient of range = %.4f\n",
            max(x), min(x), R, R / (max(x) + min(x))))

q <- quantile(x, c(.25, .75), type = 6)
cat(sprintf("Q1 = %.2f, Q3 = %.2f, QD = %.3f, coeff. of QD = %.4f\n",
            q[1], q[2], (q[2] - q[1]) / 2, (q[2] - q[1]) / (q[2] + q[1])))

md_mean <- mean(abs(x - xbar)); md_med <- mean(abs(x - median(x)))
cat(sprintf("Mean deviation about mean = %.3f (coeff %.4f)\n", md_mean, md_mean / xbar))
cat(sprintf("Mean deviation about median = %.3f (coeff %.4f)\n",
            md_med, md_med / median(x)))

pop_var <- sum((x - xbar)^2) / n           # population variance (divisor n)
samp_var <- sum((x - xbar)^2) / (n - 1)    # sample variance (divisor n-1)
cat(sprintf("\nVariance (divisor n)   = %.4f, SD = %.4f\n", pop_var, sqrt(pop_var)))
cat(sprintf("Variance (divisor n-1) = %.4f, SD = %.4f  (var(): %.4f, sd(): %.4f)\n",
            samp_var, sqrt(samp_var), var(x), sd(x)))
cat(sprintf("Shortcut: sum(x^2)/n - mean^2 = %.4f\n", sum(x^2) / n - xbar^2))
cat(sprintf("Coefficient of variation CV = SD/mean*100 = %.2f%%\n",
            sqrt(pop_var) / xbar * 100))
