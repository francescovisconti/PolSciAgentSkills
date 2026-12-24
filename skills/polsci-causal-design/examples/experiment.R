# Field experiment on turnout: precincts are drawn for canvassing, and only
# some voters open the door. Base R only.
# Usage: Rscript --vanilla experiment.R [--quantity=RULE] [--inference=RULE] [--adjust=RULE]
# These are research choices. The first option is only a default:
#   --quantity=itt             effect of being assigned to canvassing (reduced form)
#   --quantity=late            effect of contact on voters reached because of the
#                              assignment (instrumental variable). Needs the exclusion
#                              restriction: assignment matters only through contact
#   --inference=cluster        standard errors clustered by precinct
#   --inference=randomization  reassign precincts within towns and compare
#   --adjust=none              town effects only, because the draw was made by town
#   --adjust=previous          also whether the voter turned out at the last election
# Writes result-experiment.csv and result-choices.csv to the current directory.

experiment_options <- list(quantity = c("itt", "late"), inference = c("cluster", "randomization"),
                           adjust = c("none", "previous"))

check_experiment <- function(d) {
  if (anyNA(d)) stop("experiment: missing values, report attrition by group")
  if (anyDuplicated(d$voter)) stop("experiment: duplicate voter")
  if (!all(unlist(d[c("assigned", "contacted", "voted_before", "voted")]) %in% 0:1))
    stop("experiment: a variable is not 0 or 1")
  if (any(tapply(d$assigned, d$precinct, function(x) length(unique(x))) != 1) ||
      any(tapply(d$town, d$precinct, function(x) length(unique(x))) != 1))
    stop("experiment: assignment or town varies within a precinct")
  p <- d[!duplicated(d$precinct), ]
  if (any(tapply(p$assigned, p$town, function(x) length(unique(x))) != 2))
    stop("experiment: a town has no comparison between precincts")
}

design <- function(d, adjust) {
  X <- model.matrix(~ factor(town), d)
  if (adjust == "previous") X <- cbind(X, d$voted_before)
  X
}

# Coefficient and clustered error of assignment.
on_assigned <- function(d, outcome, adjust) {
  m <- cluster_ols(cbind(d$assigned, design(d, adjust)), d[[outcome]], d$precinct)
  c(estimate = m$coef[[1]], se = sqrt(m$vcov[1, 1]), clusters = m$clusters)
}

# Two-stage least squares with one instrument, clustered by precinct. The errors use
# observed contact, not predicted contact: running two regressions by hand gets them wrong.
late <- function(d, adjust) {
  X <- cbind(d$contacted, design(d, adjust))
  Z <- cbind(d$assigned, design(d, adjust))
  bread <- solve(crossprod(Z, X))
  b <- bread %*% crossprod(Z, d$voted)
  meat <- crossprod(rowsum(Z * drop(d$voted - X %*% b), d$precinct))
  G <- length(unique(d$precinct)); n <- nrow(d); k <- ncol(X)
  V <- bread %*% meat %*% t(bread) * G / (G - 1) * (n - 1) / (n - k)
  c(estimate = b[1], se = sqrt(V[1, 1]), clusters = G)
}

# Anderson-Rubin interval: effects b for which assignment does not predict
# voted - b * contacted. It stays valid when the instrument is weak.
anderson_rubin <- function(d, adjust, level = 0.95) {
  y <- on_assigned(d, "voted", adjust); f <- on_assigned(d, "contacted", adjust)
  both <- d; both$sum <- d$voted + d$contacted
  cross <- (on_assigned(both, "sum", adjust)[["se"]]^2 - y[["se"]]^2 - f[["se"]]^2) / 2
  q <- qt(1 - (1 - level) / 2, y[["clusters"]] - 1)^2
  # (y - b f)^2 <= q (Vy - 2 b C + b^2 Vf) is quadratic in b.
  A <- f[["estimate"]]^2 - q * f[["se"]]^2
  B <- -2 * (y[["estimate"]] * f[["estimate"]] - q * cross)
  C <- y[["estimate"]]^2 - q * y[["se"]]^2
  if (A <= 0) return(c(low = -Inf, high = Inf))   # too weak for a bounded interval
  (-B + c(low = -1, high = 1) * sqrt(B^2 - 4 * A * C)) / (2 * A)
}

# Randomization p-value under the sharp null that canvassing changes no vote.
# The test is the same for the ITT and the LATE.
randomization <- function(d, adjust, draws = 10000, seed = 1) {
  set.seed(seed)
  # Residualize once, then each draw needs only sums by precinct.
  X <- design(d, adjust)
  Q <- qr(X)
  p <- d[!duplicated(d$precinct), c("precinct", "town", "assigned")]
  M <- model.matrix(~ 0 + factor(precinct, levels = p$precinct), d)
  y <- drop(crossprod(M, qr.resid(Q, d$voted)))
  S <- crossprod(M, qr.resid(Q, M))
  stat <- function(z) sum(z * y) / drop(z %*% S %*% z)
  observed <- stat(p$assigned)
  drawn <- replicate(draws, stat(ave(p$assigned, p$town, FUN = function(z) z[sample.int(length(z))])))
  (1 + sum(abs(drawn) >= abs(observed) - 1e-12)) / (draws + 1)
}

experiment <- function(d, quantity = "itt", inference = "cluster", adjust = "none") {
  check_choices(list(quantity = quantity, inference = inference, adjust = adjust), experiment_options)
  check_experiment(d)
  first <- on_assigned(d, "contacted", adjust)
  if (first[["estimate"]] == 0) stop("experiment: assignment does not change contact")
  itt <- on_assigned(d, "voted", adjust)
  cace <- late(d, adjust)
  naive <- cluster_ols(cbind(d$contacted, design(d, adjust)), d$voted, d$precinct)
  main <- if (quantity == "itt") itt else cace
  q <- qt(0.975, main[["clusters"]] - 1)
  list(effect = data.frame(quantity, estimate = main[["estimate"]], se = main[["se"]],
                           low = main[["estimate"]] - q * main[["se"]],
                           high = main[["estimate"]] + q * main[["se"]],
                           p = if (inference == "randomization") randomization(d, adjust) else
                             2 * pt(-abs(main[["estimate"]] / main[["se"]]), main[["clusters"]] - 1)),
       steps = data.frame(step = c("Contacted against not contacted (not a fair comparison)",
                                   "First stage: assignment on contact", "Reduced form: assignment on voting (ITT)",
                                   "Reduced form / first stage (LATE)"),
                          estimate = c(naive$coef[[1]], first[["estimate"]], itt[["estimate"]], cace[["estimate"]]),
                          se = c(sqrt(naive$vcov[1, 1]), first[["se"]], itt[["se"]], cace[["se"]])),
       F = (first[["estimate"]] / first[["se"]])^2, ar = anderson_rubin(d, adjust),
       balance = on_assigned(d, "voted_before", "none"),
       contact = tapply(d$contacted, d$assigned, mean),
       precincts = tapply(d$precinct, d$assigned, function(x) length(unique(x))))
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  source(file.path(here, "common.R"))
  used <- read_choices(experiment_options)
  out <- experiment(read.csv(file.path(here, "canvass.csv")), used$quantity, used$inference, used$adjust)
  show_choices(used)
  cat("\nPrecincts:", out$precincts[["1"]], "assigned to canvassing,", out$precincts[["0"]], "not assigned\n")
  cat(sprintf("Voters contacted: %.0f%% if assigned, %.0f%% if not\n", 100 * out$contact[["1"]],
              100 * out$contact[["0"]]))
  cat("\nEffect on turnout, as a proportion\n")
  print(out$effect, digits = 3, row.names = FALSE)
  if (used$inference == "randomization")
    cat(sprintf("Simulation error of the p-value: %.4f. Another seed gives a slightly different p\n",
                sqrt(out$effect$p * (1 - out$effect$p) / 10000)))
  cat("\nFrom the raw comparison to the instrumental variable\n")
  print(out$steps, digits = 3, row.names = FALSE, right = FALSE)
  cat(sprintf("\nFirst-stage F, clustered: %.0f\nAnderson-Rubin 95%% interval for the LATE: %.3f to %.3f\n",
              out$F, out$ar[["low"]], out$ar[["high"]]))
  cat(sprintf("Placebo, voted at the last election: %.3f (SE %.3f)\n", out$balance[["estimate"]],
              out$balance[["se"]]))
  write.csv(out$steps, "result-experiment.csv", row.names = FALSE)
}
