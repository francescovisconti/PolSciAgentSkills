# Test the three examples and their failure cases: Rscript --vanilla check.R
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
for (f in c("common.R", "staggered.R", "close-elections.R", "conjoint.R")) source(file.path(here, f))
data <- function(f) read.csv(file.path(here, f))
fails <- function(expr, message) {
  e <- tryCatch({ expr; NULL }, error = conditionMessage)
  if (is.null(e) || !grepl(message, e, fixed = TRUE)) stop("expected failure: ", message)
}
near <- function(x, y) all(abs(unlist(x) - y) < 1e-6)

# Staggered reform. Without noise the estimator must return the true effects:
# cohort 2019 gains 1, 2, ... 5 points and cohort 2021 gains 0.5, 1, 1.5.
reform <- data("reform.csv")
exact <- reform
gain <- ifelse(is.na(exact$adopted), 0, pmax(0, exact$year - exact$adopted + 1))
exact$turnout <- exact$region + 2 * (exact$year - 2015) + gain * ifelse(exact$adopted %in% 2019, 1, 0.5)
for (control in c("never", "not_yet")) {
  stopifnot(near(staggered(exact, control)$effect$estimate, (25 * 3 + 20 * 1) / 45),
            near(staggered(exact, control, summary = "observations")$effect$estimate,
                 (25 * 15 + 20 * 3) / (25 * 5 + 20 * 3)))
}
stopifnot(two_way(exact)$estimate < 2,   # below both true averages, 2.11 and 2.35
          near(staggered(reform)$effect$estimate, 1.87601481),
          near(two_way(reform), c(1.49764070, 0.24417177)))
fails(staggered(rbind(reform, reform[1, ])), "duplicate region and year")
fails(staggered(reform[-1, ]), "not balanced")
changing <- reform; changing$adopted[1] <- 2016
fails(staggered(changing), "adoption year changes")
fails(staggered(reform[!is.na(reform$adopted), ]), "no never-treated regions")

# Close elections. Reference values: lm() with sandwich 3.1.0 vcovCL().
close <- data("close.csv")
stopifnot(near(close_elections(close)$effect[c("estimate", "se")], c(5.61369083, 1.15806591)),
          near(close_elections(close, "10", "quadratic")$effect[c("estimate", "se")], c(5.05784544, 1.60835032)))
both <- close; both[2, c("district", "election")] <- both[1, c("district", "election")]
fails(close_elections(both), "more than one row per contest")
fuzzy <- close; fuzzy$seat_a[1] <- 1 - fuzzy$seat_a[1]
fails(close_elections(fuzzy), "not sharp")
tie <- close; tie$votes_a[1] <- tie$votes_b[1]
fails(close_elections(tie), "tie")

# Conjoint. Same reference method, with target weights computed separately.
experiment <- data("conjoint.csv")
profiles <- data("profiles.csv")
amce <- conjoint(experiment, profiles, "effects")
stopifnot(near(amce[4:5, c("estimate", "se")], c(0.11221229, 0.06804409, 0.02345157, 0.02297647)))
amce <- conjoint(experiment, profiles, "effects", "target")
stopifnot(near(amce[4:5, c("estimate", "se")], c(0.10311808, -0.03868492, 0.03647170, 0.03639853)))
fails(conjoint(experiment, profiles, "effects", subgroups = "group"), "depend on the reference level")
fails(conjoint(experiment[-1, ], profiles), "does not have two profiles")
none <- experiment; none$chosen[1:2] <- 0
fails(conjoint(none, profiles), "does not have one choice")
skewed <- profiles; skewed$design[1:2] <- c(0.8, 0.2)
fails(conjoint(experiment, skewed), "does not follow the declared randomization")
message("OK: causal-design examples and 11 failure cases")
