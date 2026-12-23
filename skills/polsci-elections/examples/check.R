# Test the example and its failure cases: Rscript --vanilla check.R
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
source(file.path(here, "compare.R"))
d <- read.csv(file.path(here, "returns.csv"))
b <- read.csv(file.path(here, "boundaries.csv"))
fails <- function(expr, message) {
  e <- tryCatch({ expr; NULL }, error = conditionMessage)
  if (is.null(e) || !grepl(message, e, fixed = TRUE)) stop("expected failure: ", message)
}
near <- function(x, y) all(abs(unlist(x) - y) < 1e-8)

# National figures from the raw counts.
out <- elections(d, b)
stopifnot(near(out$national$turnout[1:2], 100 * c(52528 / 86632, 51303 / 80616)),
          near(out$national$right[1:2], 100 * c(15340 / 50951, 17023 / 49764)))
# The direction of change depends on the definition of turnout.
stopifnot(out$every$change[out$every$turnout == "registered"] > 0,
          out$every$change[out$every$turnout == "voting_age"] < 0)
# Boundaries change municipal figures, not national ones.
new <- elections(d, b, boundaries = "new")
stopifnot(near(out$national[-1], unlist(new$national[-1])),
          nrow(out$units) == 18, nrow(new$units) == 20, sum(new$units$estimated) == 2)
merged <- out$units[out$units$area == 120 & out$units$year == 2019, ]
stopifnot(near(merged$turnout, 100 * (666 + 1022) / (981 + 1512)))

# Known cases: volatility of 10, and three equal parties.
simple <- data.frame(year = c(1, 2), code = 1, voting_age = 300, registered = 300, ballots = 100, valid = 100,
                     left = c(65, 65), right = c(25, 15), centre = c(10, 20), other = 0)
one <- data.frame(old_code = 1, new_code = 1, old_share = 1, common_code = 1)
stopifnot(near(elections(simple, one)$volatility, 10))
equal <- simple
equal[c("ballots", "valid")] <- 99
equal[c("left", "right", "centre")] <- 33
stopifnot(near(elections(equal, one)$indices$effective_parties, 3))

fails(elections(rbind(d, d[1, ]), b), "duplicate municipality and year")
excess <- d; excess$registered[1] <- 10
fails(elections(excess, b), "registered >= ballots")
adding <- d; adding$left[1] <- adding$left[1] + 1
fails(elections(adding, b), "do not add up")
partial <- b; partial$old_share[partial$old_code == 110] <- c(0.7, 0.2)
fails(elections(d, partial), "do not sum to 1")
fails(elections(d, b[-1, ]), "codes do not match")
split <- b; split$common_code[1] <- 101
fails(elections(d, split), "two common areas")
fails(elections(d[d$year == 2024, ], b), "needs two elections")
message("OK: elections example and 7 failure cases")
