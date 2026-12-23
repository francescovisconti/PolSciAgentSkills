# Choose regions for a case study after a regression. Base R only.
# Usage: Rscript --vanilla select-cases.R [--purpose=RULE] [--model=RULE]
# These are research choices. The first option is only a default:
#   --purpose=typical       well predicted, one with low and one with high unemployment:
#                           look for the mechanism
#   --purpose=deviant       badly predicted: look for what the model leaves out
#   --purpose=influential   change the estimate most when removed: check their data first
#   --purpose=extreme_x     unusual unemployment: explore
#   --purpose=diverse       one for each combination of low and high unemployment and vote
#   --purpose=most_similar  a pair alike in the controls and far apart in unemployment
#   --model=initial         unemployment, share of foreign residents, north
#   --model=with_closure    adds plant closure, the variable that a deviant case suggested
# State the purpose before looking at the names. Convenience is not a purpose.
# Writes result-cases.csv and result-choices.csv to the current directory.

case_options <- list(purpose = c("typical", "deviant", "influential", "extreme_x", "diverse", "most_similar"),
                     model = c("initial", "with_closure"))

fit_model <- function(d, model = "initial") {
  if (anyNA(d)) stop("regions: missing values, the residuals would refer to another sample")
  if (anyDuplicated(d$region)) stop("regions: duplicate region")
  if (nrow(d) < 20) stop("regions: too few cases for a regression, choose cases on other grounds")
  formula <- share ~ unemployment + foreign + north
  if (model == "with_closure") formula <- update(formula, . ~ . + plant_closure)
  lm(formula, d)
}

select_cases <- function(d, purpose = "typical", model = "initial") {
  check_choices(list(purpose = purpose, model = model), case_options)
  fit <- fit_model(d, model)
  d$predicted <- fitted(fit)
  d$residual <- rstandard(fit)
  d$cook <- cooks.distance(fit)
  # Change in the unemployment coefficient, in standard errors, if the region is removed.
  d$dfbeta <- dfbetas(fit)[, "unemployment"]
  high_x <- d$unemployment > median(d$unemployment)
  high_y <- d$share > median(d$share)
  first <- function(score, among = rep(TRUE, nrow(d)), n = 1) {
    rows <- which(among)
    rows[order(score[rows], d$region[rows])][seq_len(min(n, length(rows)))]
  }
  rows <- switch(purpose,
    typical = c(first(abs(d$residual), !high_x), first(abs(d$residual), high_x)),
    deviant = first(-abs(d$residual), n = 4),
    influential = first(-d$cook, n = 4),
    extreme_x = first(-abs(d$unemployment - mean(d$unemployment)), n = 2),
    diverse = c(first(abs(d$residual), !high_x & !high_y), first(abs(d$residual), !high_x & high_y),
                first(abs(d$residual), high_x & !high_y), first(abs(d$residual), high_x & high_y)),
    most_similar = {
      pair <- t(combn(nrow(d), 2))
      alike <- d$north[pair[, 1]] == d$north[pair[, 2]] &
        abs(d$foreign[pair[, 1]] - d$foreign[pair[, 2]]) <= 0.1 * sd(d$foreign)
      if (model == "with_closure") alike <- alike & d$plant_closure[pair[, 1]] == d$plant_closure[pair[, 2]]
      if (!any(alike)) stop("regions: no pair is similar enough")
      far <- abs(d$unemployment[pair[, 1]] - d$unemployment[pair[, 2]])
      pair[alike, , drop = FALSE][which.max(far[alike]), ]
    })
  list(cases = d[rows, ], all = d, coefficients = summary(fit)$coefficients, r2 = summary(fit)$r.squared)
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  source(file.path(here, "common.R"))
  used <- read_choices(case_options)
  d <- read.csv(file.path(here, "regions.csv"))
  out <- select_cases(d, used$purpose, used$model)
  show_choices(used)
  cat(sprintf("\nVote share of the party, %d regions (R2 = %.2f)\n", nrow(d), out$r2))
  print(round(out$coefficients[, 1:2], 2))
  cat("\nCases for this purpose\n")
  show <- c("region", "share", "predicted", "residual", "cook", "dfbeta", "unemployment", "foreign", "north",
            if (used$model == "with_closure") "plant_closure")
  print(out$cases[show], digits = 2, row.names = FALSE)
  cat("\nBefore the fieldwork, write what each case could show against the estimate\n")
  write.csv(out$cases, "result-cases.csv", row.names = FALSE)
}
