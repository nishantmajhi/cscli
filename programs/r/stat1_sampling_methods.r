# Course: STA169 Statistics I
# Unit 4: Sampling - types of sampling, sampling error
# Draws simple random (with/without replacement), systematic, stratified and
# cluster samples from a population of 120 students and compares the sample
# mean with the population (census) mean to show sampling error.
# Run: Rscript stat1_sampling_methods.r

set.seed(2079)
N <- 120
pop <- data.frame(id = 1:N,
                  faculty = rep(c("CSIT", "BCA", "BIT"), times = c(60, 40, 20)),
                  section = rep(1:12, each = 10))
pop$gpa <- round(ifelse(pop$faculty == "CSIT", 3.2, ifelse(pop$faculty == "BCA", 3.0, 2.8)) +
                 rnorm(N, 0, 0.3), 2)
mu <- mean(pop$gpa)
cat(sprintf("Census (population) mean GPA = %.4f\n\n", mu))
n <- 12
report <- function(name, idx) {
  m <- mean(pop$gpa[idx])
  cat(sprintf("%-28s n=%2d mean=%.4f sampling error=%+.4f\n",
              name, length(idx), m, m - mu))
}

report("SRS without replacement", sample(N, n))
report("SRS with replacement", sample(N, n, replace = TRUE))

k <- N / n; start <- sample(1:k, 1)                  # systematic: every k-th unit
report(sprintf("Systematic (k=%d, start=%d)", k, start), seq(start, N, by = k))

# Stratified with proportional allocation n_h = n * N_h / N
strata <- split(pop$id, pop$faculty)
alloc <- round(n * sapply(strata, length) / N)
idx <- unlist(mapply(function(ids, nh) sample(ids, nh), strata, alloc))
report("Stratified (proportional)", idx)
cat("   allocation:", paste(names(alloc), alloc, sep = "=", collapse = ", "), "\n")

# Cluster sampling: choose whole sections
cl <- sample(unique(pop$section), 2)
report(sprintf("Cluster (sections %s)", paste(cl, collapse = ",")),
       pop$id[pop$section %in% cl])

cat("\nSampling error shrinks as n grows (SRS, average |error| over 500 samples):\n")
for (nn in c(5, 10, 30, 60)) {
  err <- replicate(500, mean(pop$gpa[sample(N, nn)]) - mu)
  cat(sprintf("  n = %2d : mean |error| = %.4f\n", nn, mean(abs(err))))
}
