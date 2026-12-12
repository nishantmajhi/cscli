# Course: STA169 Statistics I
# Unit 2: Descriptive Statistics - coefficient of variation for comparison
# Lab 2: decides which of two servers has the more consistent response time
# using CV = SD / mean * 100 (smaller CV = more consistent/uniform).
# Run: Rscript stat1_coefficient_of_variation.r

serverA <- c(120, 135, 128, 142, 118, 131, 125, 139, 122, 140)
serverB <- c(95, 160, 110, 180, 85, 150, 100, 175, 90, 155)

cv <- function(x) {
  s <- sqrt(mean((x - mean(x))^2))     # population SD as in most textbooks
  c(mean = mean(x), sd = s, cv = s / mean(x) * 100)
}
res <- rbind(ServerA = cv(serverA), ServerB = cv(serverB))
print(round(res, 3))

better <- rownames(res)[which.min(res[, "cv"])]
cat("\nInterpretation:", better, "has the smaller CV, so its response time is more",
    "consistent (less variable relative to its mean).\n")
faster <- rownames(res)[which.min(res[, "mean"])]
cat("On average,", faster, "is faster (smaller mean response time).\n")
