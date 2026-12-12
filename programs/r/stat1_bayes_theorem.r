# Course: STA169 Statistics I
# Unit 3: Introduction to Probability - Bayes theorem, prior and posterior
# Lab 7: three machines produce chips with different defect rates; given a
# defective chip, find the posterior probability that each machine made it.
# Run: Rscript stat1_bayes_theorem.r

bayes <- function(prior, likelihood) {
  joint <- prior * likelihood
  total <- sum(joint)                       # theorem of total probability
  data.frame(Prior = prior, Likelihood = likelihood, Joint = joint,
             Posterior = joint / total)
}

machines <- c("M1", "M2", "M3")
prior <- c(0.50, 0.30, 0.20)                # share of production
defect <- c(0.02, 0.03, 0.05)               # P(defective | machine)
res <- bayes(prior, defect); rownames(res) <- machines
cat("Example 1: chip manufacturing\n")
print(round(res, 5))
cat(sprintf("P(defective) = %.4f\n", sum(res$Joint)))
cat("Most likely source of a defective chip:", machines[which.max(res$Posterior)], "\n")

# Example 2: medical-style test for a computer virus scanner
cat("\nExample 2: virus scanner, 1% of files infected,\n")
cat("detection rate 99%, false positive rate 5%\n")
r2 <- bayes(c(Infected = 0.01, Clean = 0.99), c(0.99, 0.05))
rownames(r2) <- c("Infected", "Clean")
print(round(r2, 5))
cat(sprintf("P(infected | alarm) = %.4f  (low because infection is rare)\n",
            r2["Infected", "Posterior"]))

# Sequential updating: posterior becomes the prior for the next alarm
post <- c(0.01, 0.99)
for (k in 1:3) {
  post <- bayes(post, c(0.99, 0.05))$Posterior
  cat(sprintf("After %d independent alarm(s): P(infected) = %.4f\n", k, post[1]))
}
