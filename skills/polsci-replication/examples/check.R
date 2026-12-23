# Test the example and its failure cases: Rscript --vanilla check.R
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
for (f in c("model.R", "reconcile.R")) source(file.path(here, f))
fails <- function(expr, message) {
  e <- tryCatch({ expr; NULL }, error = conditionMessage)
  if (is.null(e) || !grepl(message, e, fixed = TRUE)) stop("expected failure: ", message)
}
near <- function(x, y) all(abs(x - y) < 1e-6)
panel <- file.path(here, "panel.csv")
d <- read_panel(panel)
nested <- run_model(d)

# Reference values: lm() with sandwich 3.1.0, and the correction for nested effects.
all_effects <- run_model(d, "all")$table
stopifnot(near(all_effects$estimate, c(1.700965242, 1.158246588)), near(all_effects$se, c(0.5448093185, 0.4109097029)))
stopifnot(near(run_model(d, "robust")$table$se, c(0.4223327963, 0.3688170332)))

# Each planted difference must be found at its own level.
found <- function(second, level, text = "", tolerance = "exact") {
  out <- reconcile(nested, second, tolerance)
  if (out$level != level || !grepl(text, out$explanation, fixed = TRUE)) stop("expected ", level, ", found ", out$level)
}
found(nested, "none")
found(run_model(d, missing = "as_high"), "sample", "14 only in the second")
found(run_model(d, "all"), "standard errors", "nested in clusters")
found(run_model(d, "robust"), "standard errors", "changes by term")
padded <- nested; padded$sample$municipality <- as.character(as.integer(padded$sample$municipality))
found(padded, "sample", "leading zeros")
recoded <- nested; recoded$sample$high_income[1:3] <- 1 - recoded$sample$high_income[1:3]
found(recoded, "data", "high_income differs in 3")
other <- nested; other$table$estimate[1] <- other$table$estimate[1] + 0.01
found(other, "specification")
normal <- nested; normal$table$low <- with(nested$table, estimate - qnorm(0.975) * se)
found(normal, "intervals")
published <- nested; published$table[2:5] <- round(published$table[2:5], 3)
found(published, "specification")
found(published, "none", tolerance = "rounded")

short <- nested; short$sample <- short$sample[-1, ]
fails(reconcile(nested, short), "does not have the N of the table")
twice <- nested; twice$sample <- rbind(twice$sample, twice$sample[1, ]); twice$table$n <- twice$table$n + 1
fails(reconcile(nested, twice), "duplicate key")
dropped <- nested; dropped$table$estimate[2] <- NA
fails(reconcile(nested, dropped), "may have been dropped")
file <- tempfile(fileext = ".csv")
bad <- read.csv(panel, colClasses = c(municipality = "character")); bad$income[1] <- -88
write.csv(bad, file, row.names = FALSE)
fails(read_panel(file), "undocumented code")
message("OK: replication example and 4 failure cases")
