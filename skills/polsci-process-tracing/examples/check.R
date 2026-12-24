# Test the two examples and their failure cases: Rscript --vanilla check.R
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
for (f in c("common.R", "select-cases.R", "weigh-evidence.R")) source(file.path(here, f))
fails <- function(expr, message) {
  e <- tryCatch({ expr; NULL }, error = conditionMessage)
  if (is.null(e) || !grepl(message, e, fixed = TRUE)) stop("expected failure: ", message)
}
near <- function(x, y) all(abs(x - y) < 1e-6)

# Case selection. Every deviant region had a plant closure, which the model leaves out.
regions <- read.csv(file.path(here, "regions.csv"))
deviant <- select_cases(regions, "deviant")
stopifnot(deviant$cases$plant_closure == 1, mean(regions$plant_closure) < 0.2,
          select_cases(regions, "deviant", "with_closure")$r2 > deviant$r2 + 0.2)
# Influence computed again by removing the region.
one <- select_cases(regions, "influential")$cases[1, ]
without <- coef(lm(share ~ unemployment + foreign + north, regions[regions$region != one$region, ]))
stopifnot(sign(one$dfbeta) == sign(deviant$coefficients["unemployment", 1] - without[["unemployment"]]))
pair <- select_cases(regions, "most_similar")$cases
stopifnot(nrow(pair) == 2, pair$north[1] == pair$north[2], abs(diff(pair$unemployment)) > 10)
stopifnot(nrow(select_cases(regions, "diverse")$cases) == 4)
gap <- regions; gap$foreign[1] <- NA
fails(select_cases(gap), "missing values")
fails(select_cases(regions[1:10, ]), "too few cases")
fails(select_cases(regions, "convenient"), "unknown option")

# Evidence. Two mechanisms that expect the same evidence equally must not be separated.
evidence <- read.csv(file.path(here, "evidence.csv"))
out <- weigh(evidence, "bayes")
stopifnot(out$evidence$test[out$evidence$id == "E2"] == "smoking gun",
          out$evidence$test[out$evidence$id == "E5"] == "hoop",
          sum(out$evidence$counted) == length(unique(evidence$origin)),
          weigh(evidence, "bayes", "all")$posterior$lowest > out$posterior$lowest)
kept <- out$evidence[out$evidence$counted, ]
stopifnot(near(out$posterior$lowest[2], 1 / (1 + 1 / prod(kept$ratio_low))))
same <- evidence
same[c("p_first_low", "p_first_high", "p_rival_low", "p_rival_high")] <- 0.5
stopifnot(near(weigh(same, "bayes")$posterior$highest, c(0.25, 0.5, 0.75)))
certain <- evidence; certain$p_rival_low[1] <- 0
fails(weigh(certain), "no room for error")
silent <- evidence; silent$why[2] <- ""
fails(weigh(silent), "no reason")
undated <- evidence; undated$date[3] <- "spring"
fails(weigh(undated), "invalid date")
swapped <- evidence; swapped$p_first_low[1] <- 0.99
fails(weigh(swapped), "a range is reversed")
message("OK: process-tracing examples and 7 failure cases")
