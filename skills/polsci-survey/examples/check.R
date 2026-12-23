# Test the four examples and their failure cases: Rscript --vanilla check.R
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
for (f in c("common.R", "compare.R", "measure.R", "list.R", "vignettes.R")) source(file.path(here, f))
data <- function(f) read.csv(file.path(here, f))
d <- read.csv(file.path(here, "survey.csv"))
codebook <- read.csv(file.path(here, "codebook.csv"))
fails <- function(expr, message) {
  e <- tryCatch({ expr; NULL }, error = conditionMessage)
  if (is.null(e) || !grepl(message, e, fixed = TRUE)) stop("expected failure: ", message)
}
near <- function(x, y) all(abs(x - y) < 1e-6)
near2 <- function(x, y, by) all(abs(x - y) < by)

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
# Measurement. Reference values from lavaan 0.6-17, maximum likelihood.
institutions <- data("institutions.csv")
m <- measure(institutions)
stopifnot(near2(m$invariance$chi2, c(16.729, 19.383, 194.677), 1e-3), m$invariance$df == c(16, 20, 24),
          near2(m$invariance$cfi[3], 0.952, 1e-3), near2(m$dimensions$chi2, c(834.474, 11.065), 1e-3),
          m$verdict == "relationships can be compared, means cannot")
freed <- measure(institutions, free = "police")
stopifnot(near2(freed$invariance$chi2[3], 20.859, 1e-3), near2(freed$difference$latent, c(-0.546, 0.304), 1e-3))
stopifnot(grepl("does not fit", measure(institutions, "one")$verdict))
reversed <- institutions; reversed$courts <- 10 - reversed$courts
fails(measure(reversed), "opposite direction")
gap <- institutions; gap$police[1] <- NA
fails(measure(gap), "missing values")

# List experiment. The estimate is a difference in means.
lists <- data("list.csv")
out <- list_experiment(lists)
stopifnot(near(out$estimates$estimate, diff(tapply(lists$items, lists$long_list, mean))), out$design$p > 0.05,
          near(sum(out$design$table$adds_sensitive), out$estimates$estimate),
          near(sum(out$design$table[2:3]), 1))
areas <- list_experiment(lists, "area")
stopifnot(near(areas$gap[["estimate"]], diff(areas$estimates$estimate)))
changed <- lists; changed$items[changed$long_list == 1] <- pmax(0, changed$items[changed$long_list == 1] - 1)
stopifnot(list_experiment(changed)$design$p < 0.05)   # the test sees a design effect
impossible <- lists; impossible$items[impossible$long_list == 0][1] <- 5
fails(list_experiment(impossible), "impossible number of items")
fails(list_experiment(lists[lists$long_list == 1, ]), "only one of the two lists")

# Vignettes. If a country moves every answer by one, the correction must not change.
people <- data("vignettes.csv")
v <- vignettes(people)
stopifnot(diff(v$raw_3_to_5) > 0, diff(v$corrected) < 0)
inner <- people[people$country == "X" & people$high < 5 & people$self < 5, ]
copy <- inner; copy$country <- "Y"; copy$id <- -copy$id
copy[c("self", "low", "high")] <- copy[c("self", "low", "high")] + 1
stopifnot(diff(vignettes(rbind(inner, copy))$corrected) == 0)
b <- vignettes(people, order = "bounds")
stopifnot(b$lowest < b$highest)
swapped <- people; names(swapped)[4:5] <- c("high", "low")
fails(vignettes(swapped), "expected order")
outside <- people; outside$self[1] <- 8
fails(vignettes(outside), "outside 1 to 5")
message("OK: survey examples and 13 failure cases")
