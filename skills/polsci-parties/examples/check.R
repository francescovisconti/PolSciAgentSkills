# Test the example and its failure cases: Rscript --vanilla check.R
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
source(file.path(here, "harmonize.R"))
results <- read.csv(file.path(here, "results.csv"))
crosswalk <- read.csv(file.path(here, "crosswalk.csv"))
votes <- function(d, year, unit) d$votes[d$year == year & d$unit %in% unit]
fails <- function(expr, message) {
  e <- tryCatch({ expr; NULL }, error = conditionMessage)
  if (is.null(e) || !grepl(message, e, fixed = TRUE)) stop("expected failure: ", message)
}

out <- harmonize(results, crosswalk)
stopifnot(nrow(out) == nrow(results), all(tapply(out$votes, out$year, sum) == 1000),
          votes(out, 2022, "P1") == 380, votes(out, 2022, "P5") == 130,
          votes(out, 2022, "P3+P4") == 210, sum(out$status == "unresolved") == 2)

imputed <- harmonize(results, crosswalk, "previous_votes")
stopifnot(all.equal(votes(imputed, 2022, c("P3", "P4")), c(150, 60)),
          sum(imputed$status == "imputed") == 2)

combined <- harmonize(results, crosswalk, splits = "combined")
stopifnot(votes(combined, 2022, "P2") == 370, !"P5" %in% combined$unit,
          votes(combined, 2018, "P2") == 350, all(tapply(combined$votes, combined$year, sum) == 1000))

fails(harmonize(rbind(results, results[1, ]), crosswalk), "duplicate year and source_id")
overlap <- crosswalk; overlap$valid_to[1] <- 2022
fails(harmonize(results, overlap), "overlapping validity")
hidden <- crosswalk; hidden$relation[hidden$source_id == 6] <- "same"
fails(harmonize(results, hidden), "not a joint list")
undocumented <- crosswalk; undocumented$evidence[1] <- ""
fails(harmonize(results, undocumented), "needs evidence")
fails(harmonize(results[results$year == 2022, ], crosswalk, "previous_votes"),
      "no separate previous result")
collision <- crosswalk; collision$party_id[collision$source_id == 5] <- "P2"
fails(harmonize(results, collision), "several source rows for one party")
orphan <- crosswalk; orphan$predecessor[orphan$source_id == 5] <- "P9"
fails(harmonize(results, orphan, splits = "combined"), "no single predecessor")
message("OK: parties example and 7 failure cases")
