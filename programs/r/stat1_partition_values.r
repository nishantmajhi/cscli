# Course: STA169 Statistics I
# Unit 2: Descriptive Statistics - partition values (quartiles, deciles, percentiles)
# Lab 1: computes partition values for ungrouped data with the (n+1)p rule and
# for grouped data with the interpolation formula; compares with quantile().
# Run: Rscript stat1_partition_values.r

# ---------- Ungrouped data: CPU utilisation (%) of 15 servers ----------
x <- c(45, 62, 38, 71, 55, 49, 83, 66, 58, 41, 77, 52, 69, 60, 47)
s <- sort(x); n <- length(s)
cat("Sorted data:", s, "\n")

pos_value <- function(s, p) {          # value at position (n+1)p
  pos <- (length(s) + 1) * p
  lo <- floor(pos); fr <- pos - lo
  if (lo < 1) return(s[1])
  if (lo >= length(s)) return(s[length(s)])
  s[lo] + fr * (s[lo + 1] - s[lo])
}
for (q in 1:3)
  cat(sprintf("Q%d (position %.2f) = %.2f\n", q, (n + 1) * q / 4, pos_value(s, q / 4)))
cat(sprintf("D7 = %.2f,  P90 = %.2f\n", pos_value(s, 0.7), pos_value(s, 0.9)))
cat("quantile(type = 6) uses the same (n+1)p rule:\n")
print(quantile(x, c(.25, .5, .75, .7, .9), type = 6))

# ---------- Grouped data ----------
lower <- c(0, 20, 40, 60, 80); h <- 20
f <- c(8, 15, 25, 18, 9); N <- sum(f); cf <- cumsum(f)
grouped_partition <- function(p) {
  target <- N * p
  i <- which(cf >= target)[1]
  prev <- if (i == 1) 0 else cf[i - 1]
  lower[i] + (target - prev) / f[i] * h
}
cat("\nGrouped data (classes of width 20):\n")
print(data.frame(Class = paste(lower, lower + h, sep = "-"), f = f, cf = cf),
      row.names = FALSE)
cat(sprintf("Q1 = %.3f, Q2 (median) = %.3f, Q3 = %.3f\n",
            grouped_partition(.25), grouped_partition(.5), grouped_partition(.75)))
cat(sprintf("D4 = %.3f, P85 = %.3f\n", grouped_partition(.4), grouped_partition(.85)))
cat(sprintf("Quartile deviation = (Q3-Q1)/2 = %.3f\n",
            (grouped_partition(.75) - grouped_partition(.25)) / 2))
