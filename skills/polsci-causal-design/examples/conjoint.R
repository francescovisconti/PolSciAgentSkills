# Forced-choice conjoint experiment on candidates. Base R only.
# Usage: Rscript --vanilla conjoint.R [--quantity=RULE] [--profiles=RULE] [--subgroups=RULE]
# These are research choices. The first option is only a default:
#   --quantity=means       marginal mean: how often profiles with this level are chosen
#   --quantity=effects     AMCE: difference from the first level listed in profiles.csv
#   --profiles=design      average over profiles as randomized
#   --profiles=target      average over the target distribution in profiles.csv
#   --subgroups=none       all respondents
#   --subgroups=group      by respondent group, with marginal means only
# Writes result-conjoint.csv and result-choices.csv to the current directory.

conjoint_options <- list(quantity = c("means", "effects"), profiles = c("design", "target"),
                         subgroups = c("none", "group"))

check_conjoint <- function(d, profiles) {
  if (anyNA(d)) stop("conjoint: missing values")
  if (anyDuplicated(d[c("respondent", "task", "profile")])) stop("conjoint: duplicate profile")
  task <- paste(d$respondent, d$task)
  if (any(table(task) != 2)) stop("conjoint: a task does not have two profiles")
  if (any(tapply(d$chosen, task, sum) != 1)) stop("conjoint: a task does not have one choice")
  for (a in unique(profiles$attribute)) {
    p <- profiles[profiles$attribute == a, ]
    if (!setequal(p$level, unique(d[[a]]))) stop("conjoint: levels of ", a, " do not match the design")
    if (any(abs(colSums(p[c("design", "target")]) - 1) > 1e-6)) stop("profiles: shares of ", a, " do not sum to 1")
    if (chisq.test(table(factor(d[[a]], p$level)), p = p$design, rescale.p = TRUE)$p.value < 0.001)
      stop("conjoint: ", a, " does not follow the declared randomization")
  }
}

conjoint <- function(d, profiles, quantity = "means", target = "design", subgroups = "none") {
  check_choices(list(quantity = quantity, profiles = target, subgroups = subgroups), conjoint_options)
  if (quantity == "effects" && subgroups == "group")
    stop("differences between groups in AMCEs depend on the reference level, use marginal means")
  check_conjoint(d, profiles)
  d <- d[order(d$respondent, d$task, d$profile), ]
  attributes <- unique(profiles$attribute)
  # Target share divided by design share, for each attribute of each profile.
  ratio <- sapply(attributes, function(a) {
    p <- profiles[profiles$attribute == a, ]
    (p$target / p$design)[match(d[[a]], p$level)]
  })
  other <- c(rbind(seq(2, nrow(d), 2), seq(1, nrow(d), 2)))   # the opponent in the same task

  one_group <- function(rows, group) do.call(rbind, lapply(attributes, function(a) {
    levels <- profiles$level[profiles$attribute == a]
    w <- if (target == "design") rep(1, nrow(d)) else
      apply(ratio[, attributes != a, drop = FALSE], 1, prod) * apply(ratio[other, ], 1, prod)
    X <- sapply(levels, function(l) as.numeric(d[[a]] == l))
    if (quantity == "effects") X[, 1] <- 1
    m <- cluster_ols(X[rows, ], d$chosen[rows], d$respondent[rows], w[rows])
    out <- data.frame(group, attribute = a, level = levels, estimate = m$coef, se = sqrt(diag(m$vcov)),
                      respondents = m$clusters, row.names = NULL)
    if (quantity == "effects") {
      out[1, c("estimate", "se")] <- c(0, NA)
      out$level[1] <- paste(out$level[1], "(reference)")
    }
    out
  }))
  groups <- if (subgroups == "none") list(all = rep(TRUE, nrow(d))) else
    sapply(sort(unique(d$group)), function(g) d$group == g, simplify = FALSE)
  out <- do.call(rbind, Map(one_group, groups, names(groups)))
  rownames(out) <- NULL
  out
}

# Share choosing the first profile shown. It should be close to one half.
first_profile <- function(d) {
  first <- d[d$profile == 1, ]
  m <- cluster_ols(matrix(1, nrow(first)), first$chosen, first$respondent)
  c(share = m$coef[[1]], se = sqrt(m$vcov[1, 1]))
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  source(file.path(here, "common.R"))
  used <- read_choices(conjoint_options)
  d <- read.csv(file.path(here, "conjoint.csv"))
  profiles <- read.csv(file.path(here, "profiles.csv"))
  out <- conjoint(d, profiles, used$quantity, used$profiles, used$subgroups)
  show_choices(used)
  cat("\n")
  print(out, digits = 3, row.names = FALSE)
  f <- first_profile(d)
  cat(sprintf("\nFirst profile chosen: %.3f (SE %.3f)\n", f[["share"]], f[["se"]]))
  write.csv(out, "result-conjoint.csv", row.names = FALSE)
}
