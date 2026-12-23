# Compare turnout and party shares across two elections when boundaries change. Base R only.
# Usage: Rscript --vanilla compare.R [--turnout=RULE] [--share=RULE] [--average=RULE] [--boundaries=RULE]
# These are research choices. The first option is only a default:
#   --turnout=registered      ballots as a share of registered voters
#   --turnout=voting_age      ballots as a share of the voting-age population
#   --share=valid             party votes as a share of valid votes
#   --share=ballots           ... of all ballots
#   --share=registered        ... of registered voters
#   --average=votes           national rate: add counts, then divide
#   --average=units           mean of municipal rates: every municipality counts the same
#   --boundaries=common       join municipalities until both elections cover the same areas
#   --boundaries=new          estimate old results on new boundaries with population shares
# Writes result-elections.csv, result-units.csv and result-choices.csv to the current directory.

options_available <- list(turnout = c("registered", "voting_age"),
                          share = c("valid", "ballots", "registered"),
                          average = c("votes", "units"), boundaries = c("common", "new"))
parties <- c("left", "right", "centre", "other")
counts <- c("voting_age", "registered", "ballots", "valid", parties)

check_inputs <- function(d, b) {
  if (anyNA(d)) stop("returns: missing values")
  if (anyDuplicated(d[c("year", "code")])) stop("returns: duplicate municipality and year")
  if (length(unique(d$year)) != 2) stop("returns: the comparison needs two elections")
  if (any(d[counts] < 0) || any(d$valid == 0)) stop("returns: negative count or no valid votes")
  if (any(d$registered < d$ballots | d$ballots < d$valid))
    stop("returns: need registered >= ballots >= valid")
  if (any(rowSums(d[parties]) != d$valid)) stop("returns: party votes do not add up to valid votes")
  if (anyDuplicated(b[c("old_code", "new_code")])) stop("boundaries: duplicate link")
  if (any(abs(tapply(b$old_share, b$old_code, sum) - 1) > 1e-8))
    stop("boundaries: shares of an old municipality do not sum to 1")
  if (any(tapply(b$common_code, b$old_code, function(x) length(unique(x))) > 1) ||
      any(tapply(b$common_code, b$new_code, function(x) length(unique(x))) > 1))
    stop("boundaries: a municipality belongs to two common areas")
  years <- sort(unique(d$year))
  if (!setequal(d$code[d$year == years[1]], b$old_code) || !setequal(d$code[d$year == years[2]], b$new_code))
    stop("boundaries: codes do not match the returns")
}

# Counts for the same areas in both elections.
same_areas <- function(d, b, boundaries) {
  years <- sort(unique(d$year))
  old <- d[d$year == years[1], ]
  new <- d[d$year == years[2], ]
  if (boundaries == "common") {
    old$area <- b$common_code[match(old$code, b$old_code)]
    new$area <- b$common_code[match(new$code, b$new_code)]
    estimated <- character(0)
  } else {
    link <- old[match(b$old_code, old$code), ]
    link[counts] <- link[counts] * b$old_share
    link$area <- b$new_code
    old <- link
    new$area <- new$code
    estimated <- b$new_code[b$old_share < 1]
  }
  out <- aggregate(. ~ area + year, rbind(old, new)[c("area", "year", counts)], sum)
  out$estimated <- out$year == years[1] & out$area %in% estimated
  if (any(abs(rowsum(out[counts], out$year) - rowsum(d[counts], d$year)) > 1e-6))
    stop("totals changed after harmonizing boundaries")
  out
}

rates <- function(d, turnout, share) {
  out <- data.frame(turnout = 100 * d$ballots / d[[turnout]], 100 * d[parties] / d[[share]])
  out
}

elections <- function(d, b, turnout = "registered", share = "valid", average = "votes",
                      boundaries = "common") {
  used <- list(turnout = turnout, share = share, average = average, boundaries = boundaries)
  for (n in names(used)) if (!used[[n]] %in% options_available[[n]])
    stop("unknown option for ", n, ": ", used[[n]])
  check_inputs(d, b)
  areas <- same_areas(d, b, boundaries)
  total <- aggregate(. ~ year, areas[c("year", counts)], sum)
  summarize <- function(turnout, share, average) {
    if (average == "votes") return(rates(total, turnout, share))
    aggregate(rates(areas, turnout, share), list(year = areas$year), mean)[-1]
  }
  with_change <- function(x) rbind(x, x[2, ] - x[1, ])
  national <- data.frame(row = c(total$year, "change"), with_change(summarize(turnout, share, average)),
                         row.names = NULL)

  every <- expand.grid(turnout = options_available$turnout, average = options_available$average,
                       stringsAsFactors = FALSE)
  every$change <- mapply(function(t, a) diff(summarize(t, share, a)$turnout), every$turnout, every$average)

  # Party system indices use national shares of valid votes.
  p <- as.matrix(total[parties]) / total$valid
  named <- p[, parties != "other"]
  indices <- data.frame(year = total$year,
                        effective_parties = 1 / rowSums(named^2),
                        if_other_is_one_party = 1 / rowSums(p^2),
                        other_percent = 100 * p[, "other"])
  list(national = national, every = every, indices = indices,
       volatility = 100 * sum(abs(p[2, ] - p[1, ])) / 2,
       units = cbind(areas, rates(areas, turnout, share)[1]), totals = total)
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  args <- commandArgs(trailingOnly = TRUE)
  keys <- sub("^--([a-z]+)=.*$", "\\1", args)
  if (!all(grepl("^--(turnout|share|average|boundaries)=", args)) || anyDuplicated(keys))
    stop("usage: compare.R [--turnout=registered|voting_age] [--share=valid|ballots|registered] ",
         "[--average=votes|units] [--boundaries=common|new]")
  used <- lapply(options_available, `[`, 1)
  used[keys] <- sub("^--[a-z]+=", "", args)
  out <- elections(read.csv(file.path(here, "returns.csv")), read.csv(file.path(here, "boundaries.csv")),
                   used$turnout, used$share, used$average, used$boundaries)
  choices <- data.frame(
    choice = names(used), used = unlist(used),
    set_by = ifelse(names(used) %in% keys, "argument", "default"),
    alternatives = mapply(function(all, u) paste(setdiff(all, u), collapse = "; "),
                          options_available, used))
  cat("Research choices: confirm or change before using the results\n")
  print(choices, row.names = FALSE)
  cat("\nCounts\n")
  print(out$totals, row.names = FALSE)
  cat("\nTurnout and party shares, percent\n")
  print(out$national, digits = 3, row.names = FALSE)
  cat("\nChange in turnout under each definition, percentage points\n")
  print(out$every, digits = 3, row.names = FALSE)
  cat("\nParty system, shares of valid votes\n")
  print(out$indices, digits = 3, row.names = FALSE)
  cat(sprintf("Volatility: %.1f\n", out$volatility))
  if (any(out$units$estimated))
    cat("\nEstimated areas in the first election:", out$units$area[out$units$estimated], "\n")
  write.csv(out$national, "result-elections.csv", row.names = FALSE)
  write.csv(out$units, "result-units.csv", row.names = FALSE)
  write.csv(choices, "result-choices.csv", row.names = FALSE)
}
