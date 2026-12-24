# List experiment on a sensitive question: were voters offered a favor for their
# vote? Base R only.
# Usage: Rscript --vanilla list.R [--groups=RULE] [--adjust=RULE]
# These are research choices. The first option is only a default:
#   --groups=none     all respondents
#   --groups=area     urban and rural respondents, with a test of the difference
#   --adjust=none     difference between the two lists
#   --adjust=age      also adjusts for age, measured before the lists. For precision only
# The estimate needs two assumptions: adding the sensitive item does not change the
# answers to the others (no design effect), and people count it truthfully (no liars).
# Survey weights are left out here. Use them when the sample has unequal probabilities.
# Writes result-list.csv and result-choices.csv to the current directory.

list_options <- list(groups = c("none", "area"), adjust = c("none", "age"))
other_items <- 4   # items on the short list

check_list <- function(d) {
  if (anyNA(d)) stop("list: missing values, compare them between the two lists")
  if (anyDuplicated(d$id)) stop("list: duplicate respondent")
  if (!all(c(d$long_list, d$direct) %in% 0:1)) stop("list: list and direct answer must be 0 or 1")
  if (any(d$items < 0 | d$items > other_items + d$long_list | d$items != round(d$items)))
    stop("list: impossible number of items")
  if (length(unique(d$long_list)) != 2) stop("list: only one of the two lists is present")
}

difference <- function(d, adjust = "none") {
  X <- cbind(1, d$long_list, if (adjust == "age") d$age)
  m <- robust_ols(X, d$items)
  data.frame(estimate = m$coef[2], se = sqrt(m$vcov[2, 2]), n = nrow(d))
}

# Implied shares of respondents who would count j of the other items and who would, or
# would not, add the sensitive one (Blair and Imai 2012). All must be zero or more.
# The p-value uses a Bonferroni correction, simpler and more cautious than their test.
design_effect <- function(d) {
  long <- d$items[d$long_list == 1]; short <- d$items[d$long_list == 0]
  below <- function(x, j) mean(x <= j)
  se <- function(a, b) sqrt(a * (1 - a) / length(long) + b * (1 - b) / length(short))
  out <- do.call(rbind, lapply(0:other_items, function(j) {
    l <- below(long, j); s <- below(short, j); before <- below(short, j - 1)
    data.frame(other_items = j, adds_sensitive = s - l, does_not = l - before,
               z_adds = if (j == other_items) (s - l) / sqrt(l * (1 - l) / length(long)) else (s - l) / se(l, s),
               z_not = (l - before) / se(l, before))
  }))
  z <- c(out$z_adds, out$z_not)
  z <- z[is.finite(z)]
  list(table = out[1:3], p = min(1, length(z) * pnorm(min(z))))
}

list_experiment <- function(d, groups = "none", adjust = "none") {
  check_choices(list(groups = groups, adjust = adjust), list_options)
  check_list(d)
  estimates <- cbind(group = "all", difference(d, adjust))
  gap <- NULL
  if (groups == "area") {
    rural <- as.numeric(d$area == "rural")
    estimates <- do.call(rbind, lapply(c("urban", "rural"), function(a)
      cbind(group = a, difference(d[d$area == a, ], adjust))))
    m <- robust_ols(cbind(1, d$long_list, rural, d$long_list * rural,
                          if (adjust == "age") cbind(d$age, d$age * rural)), d$items)
    gap <- c(estimate = m$coef[[4]], se = sqrt(m$vcov[4, 4]))
  }
  direct <- robust_ols(matrix(1, nrow(d)), d$direct)
  short <- d$items[d$long_list == 0]
  list(estimates = estimates, gap = gap, direct = c(share = direct$coef[[1]], se = sqrt(direct$vcov[1, 1])),
       design = design_effect(d), floor = mean(short == 0), ceiling = mean(short == other_items),
       age = tapply(d$age, d$long_list, mean))
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  source(file.path(here, "common.R"))
  used <- read_choices(list_options)
  out <- list_experiment(read.csv(file.path(here, "list.csv")), used$groups, used$adjust)
  show_choices(used)
  cat("\nShare offered a favor, from the list\n")
  print(out$estimates, digits = 3, row.names = FALSE)
  if (!is.null(out$gap)) cat(sprintf("Rural minus urban: %.3f (SE %.3f)\n", out$gap[["estimate"]], out$gap[["se"]]))
  cat(sprintf("\nShare who say so when asked directly: %.3f (SE %.3f)\n", out$direct[["share"]], out$direct[["se"]]))
  cat("\nImplied shares by number of other items. None should be clearly negative\n")
  print(out$design$table, digits = 2, row.names = FALSE)
  cat(sprintf("Design effect: p = %.2f\n", out$design$p))
  cat(sprintf("\nShort list: %.0f%% count none (floor), %.0f%% count all (ceiling)\n",
              100 * out$floor, 100 * out$ceiling))
  write.csv(out$estimates, "result-list.csv", row.names = FALSE)
}
