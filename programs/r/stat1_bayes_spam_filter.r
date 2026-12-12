# Course: STA169 Statistics I
# Unit 3: Introduction to Probability - Bayes theorem application
# Lab 7: a tiny naive Bayes spam filter: word likelihoods estimated from
# training counts, posterior P(spam | words) for new messages.
# Run: Rscript stat1_bayes_spam_filter.r

# Number of training mails (out of 100 spam, 200 ham) containing each word
words <- c("free", "win", "meeting", "project", "offer")
spam_cnt <- c(60, 45, 5, 8, 50)
ham_cnt  <- c(10, 6, 80, 90, 12)
n_spam <- 100; n_ham <- 200
prior_spam <- n_spam / (n_spam + n_ham)

# Laplace smoothing avoids zero probabilities
p_w_spam <- (spam_cnt + 1) / (n_spam + 2)
p_w_ham  <- (ham_cnt + 1) / (n_ham + 2)
print(data.frame(word = words, P_word_given_spam = round(p_w_spam, 3),
                 P_word_given_ham = round(p_w_ham, 3)), row.names = FALSE)
cat(sprintf("Prior P(spam) = %.3f\n\n", prior_spam))

classify <- function(msg_words) {
  present <- words %in% msg_words
  # naive independence assumption: multiply likelihoods of present/absent words
  l_spam <- prod(ifelse(present, p_w_spam, 1 - p_w_spam))
  l_ham  <- prod(ifelse(present, p_w_ham, 1 - p_w_ham))
  post <- prior_spam * l_spam / (prior_spam * l_spam + (1 - prior_spam) * l_ham)
  cat(sprintf("Message {%s}: P(spam | words) = %.4f -> %s\n",
              paste(msg_words, collapse = ", "), post,
              if (post > 0.5) "SPAM" else "HAM"))
}
classify(c("free", "win", "offer"))
classify(c("meeting", "project"))
classify(c("free", "project"))
