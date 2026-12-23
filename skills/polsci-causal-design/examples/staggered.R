# Effect of a reform adopted by regions in different years. Base R only.
# Usage: Rscript --vanilla staggered.R [--control=RULE] [--anticipation=YEARS] [--summary=RULE]
# These are research choices. The first option is only a default:
#   --control=never          compare with regions that never adopt
#   --control=not_yet        also use regions that adopt later, until they adopt
#   --anticipation=0         the last year before adoption is unaffected
#   --anticipation=1         regions may react one year before adoption
#   --summary=cohorts        average within each cohort, then across cohorts by size
#   --summary=observations   average over treated region-years, so early adopters count more
# Writes result-staggered.csv and result-choices.csv to the current directory.

staggered_options <- list(control = c("never", "not_yet"), anticipation = c("0", "1"),
                          summary = c("cohorts", "observations"))

# Group-time effects without covariates, as in Callaway and Sant'Anna (2021): the
# change since the base year among adopters, minus the same change among controls.
staggered <- function(d, control = "never", anticipation = "0", summary = "cohorts") {
  check_choices(list(control = control, anticipation = anticipation, summary = summary),
                staggered_options)
  a <- as.integer(anticipation)
  if (anyNA(d[c("region", "year", "turnout")])) stop("panel: missing values")
  if (anyDuplicated(d[c("region", "year")])) stop("panel: duplicate region and year")
  if (any(table(d$region) != length(unique(d$year)))) stop("panel: not balanced")
  if (any(tapply(d$adopted, d$region, function(x) length(unique(x))) != 1))
    stop("panel: adoption year changes within a region")
  Y <- tapply(d$turnout, list(d$region, d$year), identity)
  years <- as.integer(colnames(Y))
  if (any(diff(years) != 1)) stop("panel: years are not consecutive")
  g <- d$adopted[match(rownames(Y), d$region)]
  g[is.na(g)] <- Inf
  if (control == "never" && !any(is.infinite(g))) stop("no never-treated regions")

  cells <- list(); effects <- list()
  for (cohort in sort(unique(g[is.finite(g)]))) {
    base <- cohort - 1 - a
    if (!base %in% years) { warning("no base year for cohort ", cohort); next }
    for (year in setdiff(years, base)) {
      treated <- g == cohort
      controls <- if (control == "never") is.infinite(g) else
        g > max(year, base) + a & g != cohort
      if (!any(controls)) next
      change <- Y[, as.character(year)] - Y[, as.character(base)]
      att <- mean(change[treated]) - mean(change[controls])
      # Contribution of each region to the sampling error of this effect.
      effects[[length(effects) + 1]] <- treated * (change - mean(change[treated])) / sum(treated) -
        controls * (change - mean(change[controls])) / sum(controls)
      cells[[length(cells) + 1]] <- data.frame(cohort, year, event = year - cohort, att,
                                               treated = sum(treated), controls = sum(controls))
    }
  }
  cells <- do.call(rbind, cells)
  effects <- do.call(cbind, effects)
  average <- function(w) {
    w <- w / sum(w)
    data.frame(estimate = sum(w * cells$att), se = sqrt(sum((effects %*% w)^2)))
  }
  post <- cells$event >= 0
  w <- cells$treated * post
  if (summary == "cohorts") w <- w / ave(as.numeric(post), cells$cohort, FUN = sum)
  w[!post] <- 0
  events <- sort(unique(cells$event))
  by_event <- do.call(rbind, lapply(events, function(e) cbind(
    event = e, average(cells$treated * (cells$event == e)),
    cohorts = sum(cells$event == e), treated = sum(cells$treated[cells$event == e]))))
  list(effect = average(w), by_event = by_event, cells = cells,
       regions = c(treated = sum(is.finite(g)), never = sum(is.infinite(g))))
}

# Two-way fixed effects, shown only for comparison.
two_way <- function(d) {
  d$treated <- as.numeric(!is.na(d$adopted) & d$year >= d$adopted)
  X <- model.matrix(~ treated + factor(region) + factor(year), d)
  fit <- cluster_ols(X, d$turnout, d$region)
  data.frame(estimate = fit$coef[2], se = sqrt(fit$vcov[2, 2]))
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  source(file.path(here, "common.R"))
  used <- read_choices(staggered_options)
  d <- read.csv(file.path(here, "reform.csv"))
  out <- staggered(d, used$control, used$anticipation, used$summary)
  show_choices(used)
  cat("\nRegions:", out$regions["treated"], "adopt,", out$regions["never"], "never adopt\n")
  cat("\nAverage effect on turnout, percentage points\n")
  print(rbind(cbind(estimator = "group-time", out$effect), cbind(estimator = "two-way FE", two_way(d))),
        digits = 3, row.names = FALSE)
  cat("\nEffect by year since adoption (negative years are placebo tests)\n")
  print(out$by_event, digits = 3, row.names = FALSE)
  write.csv(out$by_event, "result-staggered.csv", row.names = FALSE)
}
