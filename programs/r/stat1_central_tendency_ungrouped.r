# Course: STA169 Statistics I
# Unit 2: Descriptive Statistics - measures of central tendency (ungrouped data)
# Lab 1: arithmetic, weighted, geometric and harmonic mean, median and mode,
# computed from formulas and checked against R built-ins.
# Run: Rscript stat1_central_tendency_ungrouped.r

# Number of bugs found per module in a software project
x <- c(4, 7, 2, 9, 7, 3, 5, 7, 6, 8, 2, 5)
n <- length(x)

am <- sum(x) / n
cat("Data:", x, "\n\n")
cat(sprintf("Arithmetic mean  = sum(x)/n = %d/%d = %.4f  (mean(): %.4f)\n",
            sum(x), n, am, mean(x)))

# Median: middle value(s) of the sorted data
s <- sort(x)
med <- if (n %% 2 == 1) s[(n + 1) / 2] else (s[n / 2] + s[n / 2 + 1]) / 2
cat(sprintf("Median           = %.4f  (median(): %.4f)\n", med, median(x)))

# Mode: most frequent value (R has no built-in statistical mode)
tab <- table(x)
mode_val <- as.numeric(names(tab)[tab == max(tab)])
cat("Mode             =", mode_val, " (occurs", max(tab), "times)\n")

# Geometric mean: growth rates, e.g. yearly growth factors of users
growth <- c(1.10, 1.25, 0.95, 1.40)
gm <- prod(growth)^(1 / length(growth))
cat(sprintf("\nGeometric mean of growth factors %s = %.4f\n",
            paste(growth, collapse = ", "), gm))
cat(sprintf("  via logs: exp(mean(log(x))) = %.4f\n", exp(mean(log(growth)))))

# Harmonic mean: average speed when equal distances are covered
speeds <- c(40, 60)   # Mbps download speeds for equal-sized files
hm <- length(speeds) / sum(1 / speeds)
cat(sprintf("Harmonic mean of speeds %s = %.4f\n",
            paste(speeds, collapse = ", "), hm))

# Weighted mean: CGPA from grade points weighted by credit hours
gp <- c(3.7, 3.3, 4.0, 2.7)
credits <- c(3, 3, 2, 1)
cat(sprintf("Weighted mean (CGPA) = %.4f  (weighted.mean(): %.4f)\n",
            sum(gp * credits) / sum(credits), weighted.mean(gp, credits)))

cat(sprintf("\nCheck AM >= GM >= HM for positive data %s: %.3f >= %.3f >= %.3f\n",
            paste(x, collapse = " "), mean(x), exp(mean(log(x))), n / sum(1 / x)))

# Choosing an appropriate measure: a single outlier distorts the mean
y <- c(x, 95)
cat(sprintf("\nWith an outlier 95: mean = %.2f, median = %.2f -> median is more robust\n",
            mean(y), median(y)))
