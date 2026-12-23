# Weigh evidence between two rival mechanisms in one case. Base R only.
# Usage: Rscript --vanilla weigh-evidence.R [--reading=RULE] [--dependent=RULE] [--cutoff=VALUE]
# These are research choices. The first option is only a default:
#   --reading=tests     straw in the wind, hoop, smoking gun or doubly decisive
#   --reading=bayes     also the range of posterior probabilities for three priors
#   --dependent=one     accounts with the same origin count once, with the weakest
#   --dependent=all     each account counts, as if the sources were independent
#   --cutoff=0.8        evidence is "expected" from this probability, and "surprising" from
#                       one minus it. Also 0.9
# The probabilities in evidence.csv are the researcher's judgments, given as ranges with a
# reason. They are not data, and the results are no more certain than they are.
# Writes result-evidence.csv and result-choices.csv to the current directory.

evidence_options <- list(reading = c("tests", "bayes"), dependent = c("one", "all"), cutoff = c("0.8", "0.9"))

check_evidence <- function(e) {
  p <- e[c("p_first_low", "p_first_high", "p_rival_low", "p_rival_high")]
  if (anyNA(e)) stop("evidence: missing values")
  if (anyDuplicated(e$id)) stop("evidence: duplicate observation")
  if (any(p <= 0 | p >= 1)) stop("evidence: a probability of 0 or 1 leaves no room for error")
  if (any(e$p_first_low > e$p_first_high | e$p_rival_low > e$p_rival_high)) stop("evidence: a range is reversed")
  if (any(!nzchar(trimws(e$why)))) stop("evidence: a judgment has no reason")
  if (anyNA(as.Date(e$date, "%Y-%m-%d"))) stop("evidence: invalid date")
}

weigh <- function(e, reading = "tests", dependent = "one", cutoff = "0.8") {
  check_choices(list(reading = reading, dependent = dependent, cutoff = cutoff), evidence_options)
  check_evidence(e)
  e <- e[order(e$date), ]
  k <- as.numeric(cutoff)
  expected <- e$p_first_low >= k - 1e-9                  # certain under the first mechanism
  surprising <- e$p_rival_high <= 1 - k + 1e-9           # unique to it
  e$test <- ifelse(expected & surprising, "doubly decisive",
                   ifelse(surprising, "smoking gun", ifelse(expected, "hoop", "straw in the wind")))
  e$ratio_low <- e$p_first_low / e$p_rival_high
  e$ratio_high <- e$p_first_high / e$p_rival_low
  e$favors <- ifelse(e$ratio_low > 1, "first", ifelse(e$ratio_high < 1, "rival", "unclear"))
  # From each origin keep the account that says least, that is, closest to a ratio of 1.
  strength <- abs(log(e$ratio_low * e$ratio_high))
  e$counted <- dependent == "all" | !duplicated(e$origin[order(strength)])[order(order(strength))]
  used <- e[e$counted, ]
  posterior <- NULL
  if (reading == "bayes") {
    prior <- c(0.25, 0.5, 0.75)
    after <- function(ratio) { o <- prior / (1 - prior) * ratio; o / (1 + o) }
    posterior <- data.frame(prior, lowest = after(prod(used$ratio_low)), highest = after(prod(used$ratio_high)))
  }
  list(evidence = e, posterior = posterior)
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  source(file.path(here, "common.R"))
  used <- read_choices(evidence_options)
  out <- weigh(read.csv(file.path(here, "evidence.csv")), used$reading, used$dependent, used$cutoff)
  show_choices(used)
  cat("\nFirst mechanism: the plant closure moved voters. Rival: immigration did\n\n")
  print(out$evidence[c("date", "id", "origin", "test", "favors", "ratio_low", "ratio_high", "counted")],
        digits = 2, row.names = FALSE)
  if (!is.null(out$posterior)) {
    cat("\nProbability of the first mechanism, if only these two are possible\n")
    print(out$posterior, digits = 2, row.names = FALSE)
  }
  cat("\nPassing a hoop test does not confirm. Failing one counts heavily against the mechanism\n")
  write.csv(out$evidence, "result-evidence.csv", row.names = FALSE)
}
