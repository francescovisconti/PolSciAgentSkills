# Compare synthetic survey items across two waves and two countries. Base R only.
# Usage: Rscript --vanilla compare.R [--outcome=RULE] [--dontknow=RULE] [--pool=RULE]
# These are research choices. The first option is only a default:
#   --outcome=share            weighted share scoring 6 to 10
#   --outcome=mean             weighted mean on the 0 to 10 scale
#   --dontknow=exclude         "don't know" is missing
#   --dontknow=denominator     "don't know" counts as not scoring 6 to 10 (share only)
#   --pool=none                results by country only
#   --pool=countries_equal     add an average in which each country counts the same
#   --pool=population          add an average in which larger countries count more
# Writes result-survey.csv, result-changes.csv and result-choices.csv to the current directory.

options_available <- list(outcome = c("share", "mean"),
                          dontknow = c("exclude", "denominator"),
                          pool = c("none", "countries_equal", "population"))
missing_codes <- c("refusal", "dont_know", "no_answer", "not_asked")

check_inputs <- function(d, codebook) {
  design <- c("id", "country", "wave", "stratum", "psu", "pspwght", "pweight")
  if (anyNA(d[design])) stop("survey: missing ID, design or weight values")
  if (anyDuplicated(d[c("country", "wave", "id")])) stop("survey: duplicate respondent")
  if (any(d$pspwght <= 0 | d$pweight <= 0)) stop("survey: weights must be positive")
  if (anyDuplicated(codebook[c("item", "wave")])) stop("codebook: duplicate item and wave")
  strata_per_psu <- tapply(d$stratum, paste(d$country, d$wave, d$psu),
                           function(x) length(unique(x)))
  if (any(strata_per_psu > 1)) stop("survey: a PSU belongs to several strata")
}

# Put every wave on the same direction and keep the reason for each missing answer.
recode_item <- function(d, codebook, item) {
  value <- rep(NA_real_, nrow(d))
  status <- rep(NA_character_, nrow(d))
  for (wave in unique(d$wave)) {
    k <- codebook[codebook$item == item & codebook$wave == wave, ]
    if (nrow(k) != 1) stop("codebook: no entry for ", item, " in wave ", wave)
    rows <- which(d$wave == wave)
    raw <- d[[item]][rows]
    s <- ifelse(raw >= k$min & raw <= k$max, "valid", NA)
    for (code in missing_codes) s[raw == k[[code]]] <- code
    if (anyNA(s)) stop("survey: undocumented value for ", item, " in wave ", wave)
    x <- ifelse(s == "valid", raw, NA)
    value[rows] <- if (k$reversed == "yes") k$min + k$max - x else x
    status[rows] <- s
  }
  data.frame(value, status)
}

# Weighted mean with a Taylor-linearized standard error: strata, PSUs drawn with
# replacement. Records outside the domain stay in the design with zero weight.
estimate <- function(y, inside, w, stratum, psu) {
  w <- ifelse(inside, w, 0)
  y <- ifelse(inside, y, 0)
  if (sum(w) == 0) stop("no valid answers")
  mean_y <- sum(w * y) / sum(w)
  totals <- aggregate(z ~ psu + stratum, data.frame(z = w * (y - mean_y) / sum(w), psu, stratum), sum)
  v <- tapply(totals$z, totals$stratum, function(z) {
    if (length(z) < 2) stop("design: a stratum has only one PSU")
    length(z) * var(z)
  })
  c(estimate = mean_y, se = sqrt(sum(v)))
}

compare <- function(d, codebook, item, outcome = "share", dontknow = "exclude", pool = "none") {
  used <- list(outcome = outcome, dontknow = dontknow, pool = pool)
  for (n in names(used)) if (!used[[n]] %in% options_available[[n]])
    stop("unknown option for ", n, ": ", used[[n]])
  if (outcome == "mean" && dontknow == "denominator")
    stop("a mean cannot include \"don't know\" answers")
  check_inputs(d, codebook)
  r <- recode_item(d, codebook, item)
  y <- if (outcome == "share") 100 * (r$value >= 6) else r$value
  inside <- r$status == "valid"
  if (dontknow == "denominator") {
    y[r$status == "dont_know"] <- 0
    inside <- inside | r$status == "dont_know"
  }
  stratum <- paste(d$country, d$wave, d$stratum)
  psu <- paste(stratum, d$psu)

  row <- function(country, wave, rows, result) data.frame(
    item, country, wave, asked = sum(r$status[rows] != "not_asked"), n_used = sum(inside[rows]),
    refusal = sum(r$status[rows] == "refusal"), dont_know = sum(r$status[rows] == "dont_know"),
    no_answer = sum(r$status[rows] == "no_answer"),
    unweighted = mean(y[rows & inside]), estimate = result[["estimate"]], se = result[["se"]])
  by_country <- function(country, wave) {
    rows <- d$country == country & d$wave == wave
    row(country, wave, rows, estimate(y[rows], inside[rows], d$pspwght[rows], stratum[rows], psu[rows]))
  }
  cells <- unique(d[c("country", "wave")])
  levels <- do.call(rbind, Map(by_country, cells$country, cells$wave))
  if (pool != "none") {
    pooled <- lapply(sort(unique(d$wave)), function(wave) {
      rows <- d$wave == wave
      part <- levels[levels$wave == wave, ]
      result <- if (pool == "countries_equal")
        c(estimate = mean(part$estimate), se = sqrt(sum(part$se^2)) / nrow(part))
      else
        estimate(y[rows], inside[rows], (d$pspwght * d$pweight)[rows], stratum[rows], psu[rows])
      row("pooled", wave, rows, result)
    })
    levels <- rbind(levels, do.call(rbind, pooled))
  }
  rownames(levels) <- NULL

  # Waves are independent samples, so variances add. No change is given for items
  # that the codebook marks as not comparable.
  k <- codebook[codebook$item == item, ]
  comparable <- all(k$comparable == "yes")
  waves <- range(d$wave)
  first <- levels[levels$wave == waves[1], ]
  last <- levels[levels$wave == waves[2], ]
  last <- last[match(first$country, last$country), ]
  changes <- data.frame(item, country = first$country,
                        change = if (comparable) last$estimate - first$estimate else NA_real_,
                        se = if (comparable) sqrt(first$se^2 + last$se^2) else NA_real_,
                        verdict = if (comparable) "comparable according to codebook" else
                          paste("not comparable:", paste(unique(k$note[k$comparable != "yes"]), collapse = "; ")))
  list(levels = levels, changes = changes)
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  args <- commandArgs(trailingOnly = TRUE)
  keys <- sub("^--([a-z]+)=.*$", "\\1", args)
  if (!all(grepl("^--(outcome|dontknow|pool)=", args)) || anyDuplicated(keys))
    stop("usage: compare.R [--outcome=share|mean] [--dontknow=exclude|denominator] ",
         "[--pool=none|countries_equal|population]")
  used <- lapply(options_available, `[`, 1)
  used[keys] <- sub("^--[a-z]+=", "", args)
  d <- read.csv(file.path(here, "survey.csv"))
  codebook <- read.csv(file.path(here, "codebook.csv"))
  results <- lapply(unique(codebook$item), function(item)
    compare(d, codebook, item, used$outcome, used$dontknow, used$pool))
  levels <- do.call(rbind, lapply(results, `[[`, "levels"))
  changes <- do.call(rbind, lapply(results, `[[`, "changes"))
  choices <- data.frame(
    choice = names(used), used = unlist(used),
    set_by = ifelse(names(used) %in% keys, "argument", "default"),
    alternatives = mapply(function(all, u) paste(setdiff(all, u), collapse = "; "),
                          options_available, used))
  cat("Research choices: confirm or change before using the results\n")
  print(choices, row.names = FALSE)
  cat("\nLevels by wave\n")
  print(levels, digits = 3, row.names = FALSE)
  cat("\nChange between waves\n")
  print(changes, digits = 3, row.names = FALSE)
  write.csv(levels, "result-survey.csv", row.names = FALSE)
  write.csv(changes, "result-changes.csv", row.names = FALSE)
  write.csv(choices, "result-choices.csv", row.names = FALSE)
}
