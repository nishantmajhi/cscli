# Course: STA169 Statistics I
# Unit 2: Descriptive Statistics - stem and leaf display
# Builds a stem-and-leaf display by hand (stem = tens, leaf = units) and
# compares with R's stem() function.
# Run: Rscript stat1_stem_and_leaf.r

marks <- c(45, 52, 38, 67, 71, 59, 63, 48, 55, 72, 81, 66, 59, 44, 90,
           53, 61, 77, 58, 69, 35, 62, 74, 56, 49)
stems <- marks %/% 10; leaves <- marks %% 10
cat("Manual stem-and-leaf (key: 4 | 5 means 45)\n")
for (st in min(stems):max(stems)) {
  lv <- sort(leaves[stems == st])
  cat(sprintf("%2d | %s\n", st, paste(lv, collapse = " ")))
}
cat("\nR's stem():\n")
stem(marks, scale = 2)
