# Test the example and its failure cases: Rscript --vanilla check.R
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
source(file.path(here, "compare.R"))
d <- read.csv(file.path(here, "survey.csv"))
codebook <- read.csv(file.path(here, "codebook.csv"))
fails <- function(expr, message) {
  e <- tryCatch({ expr; NULL }, error = conditionMessage)
  if (is.null(e) || !grepl(message, e, fixed = TRUE)) stop("expected failure: ", message)
}
near <- function(x, y) all(abs(x - y) < 1e-6)

# Reference values from the survey package 4.2-1, svymean() with the same strata, PSUs and weights.
out <- compare(d, codebook, "trust")$levels
stopifnot(near(out$estimate, c(39.86087413, 41.47988719, 71.87987335, 49.71520716)),
          near(out$se, c(7.88879484, 12.50886090, 9.07766986, 10.15368512)))
out <- compare(d, codebook, "trust", dontknow = "denominator")$levels
stopifnot(near(out$estimate, c(37.96170913, 35.37341772, 69.82578557, 47.49068323)),
          near(out$se, c(8.49582626, 10.03826959, 10.57629787, 10.32446246)))
out <- compare(d, codebook, "trust", outcome = "mean")$levels
stopifnot(near(out$estimate, c(4.55088157, 5.11676810, 6.81496621, 5.95497932)),
          near(out$se, c(0.51748682, 0.41997538, 0.51760164, 0.39472465)))
out <- compare(d, codebook, "trust", pool = "population")$levels[5:6, ]
stopifnot(near(out$estimate, c(45.87881587, 43.06200253)), near(out$se, c(6.69187677, 10.38438494)))
out <- compare(d, codebook, "trust", pool = "countries_equal")$levels
stopifnot(near(out$estimate[5], mean(out$estimate[c(1, 3)])),
          near(out$se[5], sqrt(sum(out$se[c(1, 3)]^2)) / 2))

satisfaction <- compare(d, codebook, "satisfaction")
stopifnot(all(is.na(satisfaction$changes$change)), all(grepl("^not comparable", satisfaction$changes$verdict)))

undocumented <- d; undocumented$trust[1] <- 55
fails(compare(undocumented, codebook, "trust"), "undocumented value")
fails(compare(rbind(d, d[1, ]), codebook, "trust"), "duplicate respondent")
unweighted <- d; unweighted$pspwght[1] <- 0
fails(compare(unweighted, codebook, "trust"), "weights must be positive")
crossed <- d; crossed$stratum[1] <- 2
fails(compare(crossed, codebook, "trust"), "a PSU belongs to several strata")
single <- d[!(d$country == "X" & d$wave == 1 & d$stratum == 1 & d$psu != 11), ]
fails(compare(single, codebook, "trust"), "a stratum has only one PSU")
fails(compare(d, codebook[-1, ], "trust"), "no entry for trust")
fails(compare(d, codebook, "trust", outcome = "mean", dontknow = "denominator"), "a mean cannot include")
message("OK: survey example and 7 failure cases")
