# Course: STA169 Statistics I
# Unit 2: Descriptive Statistics - constructing a grouped frequency distribution
# Builds class intervals (Sturges' rule), frequencies, relative and cumulative
# frequencies for the response times (ms) of a web server.
# Run: Rscript stat1_frequency_distribution.r

resp <- c(112, 145, 132, 160, 128, 175, 139, 150, 121, 168,
          155, 143, 136, 182, 149, 127, 158, 141, 133, 170,
          147, 163, 119, 138, 152, 144, 129, 166, 157, 135,
          124, 148, 172, 140, 131, 159, 146, 153, 137, 161)

n <- length(resp)
k <- ceiling(1 + 3.322 * log10(n))          # Sturges' number of classes
width <- ceiling((max(resp) - min(resp)) / k)
lower <- floor(min(resp) / 10) * 10
breaks <- seq(lower, by = width, length.out = k + 1)
while (max(breaks) <= max(resp)) breaks <- c(breaks, max(breaks) + width)

cat("n =", n, " range =", min(resp), "-", max(resp),
    " classes (Sturges) =", k, " width =", width, "\n\n")

classes <- cut(resp, breaks = breaks, right = FALSE)   # [a, b) intervals
f <- as.vector(table(classes))
mid <- head(breaks, -1) + width / 2

ft <- data.frame(Class = levels(classes), Mid = mid, f = f,
                 RelFreq = round(f / n, 3),
                 CumLess = cumsum(f),
                 CumMore = rev(cumsum(rev(f))))
print(ft, row.names = FALSE)
cat("\nTotal frequency:", sum(f), "\n")

cat("\nText histogram:\n")
for (i in seq_along(f))
  cat(sprintf("%-10s | %s\n", ft$Class[i], strrep("*", f[i])))
