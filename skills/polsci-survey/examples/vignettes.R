# Compare how much say people feel they have in politics when two countries use the
# answer scale differently, with anchoring vignettes. Base R only.
# Usage: Rscript --vanilla vignettes.R [--above=VIGNETTE] [--order=RULE]
# These are research choices. The first option is only a default:
#   --above=low       share who place themselves above the person with little say
#   --above=high      share who place themselves above the person with a lot of say
#   --order=exclude   leave out people who rate the two vignettes equal or reversed
#   --order=bounds    keep them and report the lowest and highest possible share
# The correction needs two assumptions: people rate themselves and the vignettes with the
# same scale (response consistency), and everyone understands each vignette in the same
# way (vignette equivalence). Neither is tested here.
# Writes result-vignettes.csv and result-choices.csv to the current directory.

vignette_options <- list(above = c("low", "high"), order = c("exclude", "bounds"))

check_vignettes <- function(d) {
  if (anyNA(d)) stop("vignettes: missing values")
  if (anyDuplicated(d$id)) stop("vignettes: duplicate respondent")
  if (!all(unlist(d[c("self", "low", "high")]) %in% 1:5)) stop("vignettes: answer outside 1 to 5")
  if (length(unique(d$country)) != 2) stop("vignettes: this example compares two countries")
}

share <- function(y) {
  m <- robust_ols(matrix(1, length(y)), y)
  c(estimate = m$coef[[1]], se = sqrt(m$vcov[1, 1]))
}

vignettes <- function(d, above = "low", order = "exclude") {
  check_choices(list(above = above, order = order), vignette_options)
  check_vignettes(d)
  in_order <- d$low < d$high
  if (mean(in_order) < 0.5) stop("vignettes: most people do not rate them in the expected order")
  # Position relative to the vignettes, from 1 (below both) to 5 (above both), as in
  # King et al. (2004). With equal or reversed ratings several positions are possible.
  true_if <- with(d, cbind(self < low, self == low, self > low & self < high, self == high, self > high))
  first <- max.col(true_if, "first"); last <- max.col(true_if, "last")
  above_from <- if (above == "low") 3 else 5
  lowest <- as.numeric(first >= above_from); highest <- as.numeric(last >= above_from)
  do.call(rbind, lapply(sort(unique(d$country)), function(k) {
    here <- d$country == k
    raw <- share(as.numeric(d$self[here] >= 3))
    out <- data.frame(country = k, raw_3_to_5 = raw[["estimate"]], out_of_order = mean(!in_order[here]),
                      low_rating = mean(d$low[here]), high_rating = mean(d$high[here]))
    if (order == "exclude") {
      s <- share(lowest[here & in_order])
      cbind(out, corrected = s[["estimate"]], se = s[["se"]], n = sum(here & in_order))
    } else {
      a <- share(lowest[here]); b <- share(highest[here])
      cbind(out, lowest = a[["estimate"]], highest = b[["estimate"]], se = max(a[["se"]], b[["se"]]), n = sum(here))
    }
  }))
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  source(file.path(here, "common.R"))
  used <- read_choices(vignette_options)
  out <- vignettes(read.csv(file.path(here, "vignettes.csv")), used$above, used$order)
  show_choices(used)
  cat("\nRaw share answering 3 to 5, and share above the", used$above, "vignette\n")
  print(out, digits = 3, row.names = FALSE)
  cat("\nBoth countries read the same vignettes. Different average ratings mean a different use of the scale\n")
  write.csv(out, "result-vignettes.csv", row.names = FALSE)
}
