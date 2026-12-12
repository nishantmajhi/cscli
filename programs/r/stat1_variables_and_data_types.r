# Course: STA169 Statistics I
# Unit 1: Introduction - scales of measurement, variables and types of data
# Classifies the columns of a small survey of IT students into nominal, ordinal,
# interval and ratio scales and builds a frequency table for each kind.
# Run: Rscript stat1_variables_and_data_types.r

survey <- data.frame(
  os        = c("Linux", "Windows", "macOS", "Linux", "Windows", "Linux",
                "Windows", "Windows", "macOS", "Linux"),          # nominal
  skill     = c("Beginner", "Expert", "Intermediate", "Expert", "Beginner",
                "Intermediate", "Intermediate", "Beginner", "Expert", "Expert"),
  room_temp = c(22, 24, 21, 23, 25, 22, 24, 23, 21, 22),          # interval (deg C)
  ram_gb    = c(8, 16, 16, 32, 4, 8, 16, 8, 16, 32),              # ratio, discrete
  boot_sec  = c(12.4, 20.1, 9.8, 11.2, 30.5, 13.0, 18.7, 25.3, 10.1, 9.4) # ratio, continuous
)

# Ordinal data: categories with a natural order
survey$skill <- factor(survey$skill,
                       levels = c("Beginner", "Intermediate", "Expert"),
                       ordered = TRUE)

scale_of <- c(os = "Nominal (qualitative)", skill = "Ordinal (qualitative)",
              room_temp = "Interval (quantitative, no true zero)",
              ram_gb = "Ratio (quantitative, discrete)",
              boot_sec = "Ratio (quantitative, continuous)")

cat("Variable      Scale of measurement\n")
for (v in names(scale_of)) cat(sprintf("%-13s %s\n", v, scale_of[v]))

cat("\nFrequency table of OS (nominal): only counting / mode makes sense\n")
tab <- table(survey$os)
print(cbind(Frequency = tab, Relative = round(prop.table(tab), 2)))
cat("Mode:", names(tab)[which.max(tab)], "\n")

cat("\nOrdinal data can be ranked; median category of skill:\n")
cat(as.character(levels(survey$skill)[median(as.integer(survey$skill))]), "\n")

cat("\nInterval data: differences meaningful, ratios not.\n")
cat("Difference between max and min temperature:",
    diff(range(survey$room_temp)), "deg C\n")

cat("\nRatio data: ratios meaningful. 32 GB is", 32 / 8, "times 8 GB.\n")
cat("Mean boot time:", round(mean(survey$boot_sec), 2), "s\n")

cat("\nStructure of the data frame (R's view of each type):\n")
str(survey)
