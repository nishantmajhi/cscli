# Course: CSC413 Information Retrieval
# Unit 7: Text categorization with multinomial Naive Bayes (lab 6)
# Groups news headlines into sports, entertainment and politics. Trains
# P(class) and P(word | class) with Laplace (add-one) smoothing on built-in
# headlines, classifies new ones by the largest log posterior, and reports
# accuracy and the most indicative words per class.
# Run: python3 ir_naive_bayes_news.py ["headline" ...]   (default: built-in test set)

import math
import re
import sys
from collections import Counter

TRAIN = [
    ("sports", "Nepal beats UAE by six wickets in cricket qualifier"),
    ("sports", "Football team wins gold at South Asian Games"),
    ("sports", "Captain scores century as Nepal wins the series"),
    ("sports", "Coach names squad for World Cup football match"),
    ("sports", "Athletes win medals in marathon and swimming"),
    ("sports", "Cricket board announces new league season"),
    ("entertainment", "New Nepali film breaks box office record"),
    ("entertainment", "Singer releases album with folk songs"),
    ("entertainment", "Actor and actress star in romantic movie"),
    ("entertainment", "Music festival draws large crowd in Pokhara"),
    ("entertainment", "Film director wins award at festival"),
    ("entertainment", "Comedy show and concert tickets sold out"),
    ("politics", "Prime minister presents budget to parliament"),
    ("politics", "Election commission announces vote date"),
    ("politics", "Parliament passes new bill after long debate"),
    ("politics", "Minister resigns as coalition government splits"),
    ("politics", "Party leaders meet to discuss election alliance"),
    ("politics", "Government and opposition clash over budget"),
]
TEST = [
    ("sports", "Nepal wins football match against India"),
    ("politics", "Minister defends budget in parliament debate"),
    ("entertainment", "Actress wins award for best film"),
    ("politics", "Election date announced by government"),
    ("entertainment", "Folk singer performs at music concert"),
    ("sports", "Cricket captain scores fifty in league match"),
]
STOP = {"the", "a", "an", "in", "at", "by", "to", "for", "of", "and", "as", "with", "over", "after"}


def words(text):
    return [w for w in re.findall(r"[a-z]+", text.lower()) if w not in STOP]


class NaiveBayes:
    def fit(self, data):
        self.classes = sorted({c for c, _ in data})
        self.prior = {c: sum(1 for k, _ in data if k == c) / len(data) for c in self.classes}
        self.counts = {c: Counter() for c in self.classes}
        for c, text in data:
            self.counts[c].update(words(text))
        self.vocab = set().union(*self.counts.values())
        self.total = {c: sum(self.counts[c].values()) for c in self.classes}
        return self

    def log_p_word(self, w, c):                      # Laplace smoothing
        return math.log((self.counts[c][w] + 1) / (self.total[c] + len(self.vocab)))

    def scores(self, text):
        return {c: math.log(self.prior[c]) + sum(self.log_p_word(w, c)
                                                 for w in words(text) if w in self.vocab)
                for c in self.classes}

    def predict(self, text):
        s = self.scores(text)
        return max(s, key=s.get)


if __name__ == "__main__":
    nb = NaiveBayes().fit(TRAIN)
    print(f"Trained on {len(TRAIN)} headlines, vocabulary {len(nb.vocab)} words")
    for c in nb.classes:
        top = sorted(nb.vocab, key=lambda w: nb.log_p_word(w, c)
                     - max(nb.log_p_word(w, o) for o in nb.classes if o != c), reverse=True)[:5]
        print(f"  {c:14} prior {nb.prior[c]:.2f}  indicative words: {top}")
    if len(sys.argv) > 1:
        for h in sys.argv[1:]:
            print(f"{nb.predict(h):14} <- {h}")
    else:
        correct = 0
        print("\nTest headlines:")
        for truth, h in TEST:
            pred = nb.predict(h)
            correct += pred == truth
            print(f"  {'ok ' if pred == truth else 'BAD'} {pred:14} {h}")
        print(f"Accuracy: {correct}/{len(TEST)}")
