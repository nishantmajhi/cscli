# Course: STA169 Statistics I
# Unit 2: Descriptive Statistics - five number summary and box-and-whisker plot
# Lab 3: computes the five number summary, IQR fences and outliers, judges
# skewness from the box plot, and draws a text box plot (and a PNG in tempdir).
# Run: Rscript stat1_box_whisker_plot.r

x <- c(52, 57, 61, 63, 64, 66, 67, 68, 70, 71, 73, 75, 78, 84, 99)  # page load (ms)
s <- sort(x); n <- length(s)
med_of <- function(v) median(v)
Q2 <- med_of(s)
lowerhalf <- s[1:floor(n / 2)]; upperhalf <- s[(ceiling(n / 2) + 1):n]
Q1 <- med_of(lowerhalf); Q3 <- med_of(upperhalf)        # Tukey's hinges
five <- c(Min = min(s), Q1 = Q1, Median = Q2, Q3 = Q3, Max = max(s))
cat("Five number summary:\n"); print(five)
cat("fivenum() gives:", fivenum(x), "\n")

IQR_ <- Q3 - Q1
lf <- Q1 - 1.5 * IQR_; uf <- Q3 + 1.5 * IQR_
out <- s[s < lf | s > uf]
cat(sprintf("IQR = %g, inner fences = [%g, %g]\n", IQR_, lf, uf))
cat("Outliers:", if (length(out)) out else "none", "\n")
wl <- min(s[s >= lf]); wu <- max(s[s <= uf])
cat(sprintf("Whiskers extend from %g to %g\n", wl, wu))

cat("\nSkewness from box plot: ")
if ((Q3 - Q2) > (Q2 - Q1)) cat("right part of box longer -> positively skewed\n") else
if ((Q3 - Q2) < (Q2 - Q1)) cat("left part of box longer -> negatively skewed\n") else
  cat("median in centre -> symmetric\n")
cat(sprintf("Bowley's coefficient = %.4f\n", (Q3 + Q1 - 2 * Q2) / (Q3 - Q1)))

# Text box plot on a 60-character axis
lo <- min(s); hi <- max(s); W <- 60
pos <- function(v) round((v - lo) / (hi - lo) * (W - 1)) + 1
line <- rep(" ", W)
line[pos(wl):pos(wu)] <- "-"
line[pos(Q1):pos(Q3)] <- "="
line[c(pos(Q1), pos(Q3))] <- "|"; line[pos(Q2)] <- "M"
for (o in out) line[pos(o)] <- "o"
cat("\n", paste(line, collapse = ""), "\n", sep = "")
cat(sprintf("%-30g%30g\n", lo, hi))

png_file <- file.path(tempdir(), "boxplot.png")
ok <- try({ png(png_file); boxplot(x, horizontal = TRUE, main = "Page load time");
            dev.off() }, silent = TRUE)
if (!inherits(ok, "try-error")) cat("Graphical box plot saved to", png_file, "\n")
