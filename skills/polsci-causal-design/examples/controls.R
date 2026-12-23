# Effect of attending a public meeting on trust in local government, from
# observational data. Base R only.
# Usage: Rscript --vanilla controls.R [--estimand=RULE] [--estimator=RULE] [--controls=RULE]
# These are research choices. The first option is only a default:
#   --estimand=ate            average effect on everyone in the sample
#   --estimand=att            average effect on the people who attended
#   --estimator=adjustment    one regression per group, then average (Stata: teffects ra)
#   --estimator=weighting     inverse probability of attending (Stata: teffects ipw)
#   --estimator=regression    one regression, one slope: its estimand is a weighted
#                             average of effects, neither the ATE nor the ATT in general
#   --controls=confounders    variables with the role "confounder" in roles.csv
#   --controls=and_predictors also variables that change only the outcome, for precision
# The role of each variable is the researcher's claim. No estimator can check it.
# Writes result-controls.csv and result-choices.csv to the current directory.

controls_options <- list(estimand = c("ate", "att"),
                         estimator = c("adjustment", "weighting", "regression"),
                         controls = c("confounders", "and_predictors"))
known_roles <- c("confounder", "predictor", "instrument", "mediator", "collider")

check_roles <- function(d, roles) {
  if (anyNA(d)) stop("data: missing values")
  if (!all(d$attended %in% 0:1)) stop("data: treatment is not 0 or 1")
  if (!all(roles$role %in% known_roles)) stop("roles: unknown role")
  if (anyDuplicated(roles$variable) ||
      !setequal(roles$variable, setdiff(names(d), c("id", "attended", "trust"))))
    stop("roles: every variable needs exactly one role")
  if (any(!nzchar(trimws(roles$reason)))) stop("roles: a role has no reason")
  if (any(roles$role %in% c("confounder", "predictor", "instrument") & roles$measured != "before"))
    stop("roles: a control is measured after the treatment")
}

# Effect of attendance given a list of controls, with robust standard errors.
# Adjustment and weighting include the uncertainty of the estimated models.
effect <- function(d, controls, estimand = "ate", estimator = "adjustment") {
  t <- d$attended; y <- d$trust; n <- nrow(d)
  X <- cbind(1, as.matrix(d[controls]))
  if (estimator == "regression") {
    m <- cluster_ols(cbind(X, t), y, seq_len(n))
    k <- ncol(X) + 1
    return(data.frame(estimate = m$coef[[k]], se = sqrt(m$vcov[k, k])))
  }
  target <- if (estimand == "ate") rep(1, n) else t   # people the effect is averaged over
  if (estimator == "adjustment") {
    side <- function(g) {
      A <- solve(crossprod(X, g * X))
      b <- A %*% crossprod(X, g * y)
      list(fit = drop(X %*% b), scores = (X * (g * drop(y - X %*% b))) %*% A)
    }
    s1 <- side(t); s0 <- side(1 - t)
    estimate <- sum(target * (s1$fit - s0$fit)) / sum(target)
    center <- colSums(target * X) / sum(target)
    psi <- target * (s1$fit - s0$fit - estimate) / sum(target) + drop((s1$scores - s0$scores) %*% center)
  } else {
    p <- fitted(glm.fit(X, t, family = binomial(), control = list(epsilon = 1e-12)))
    w1 <- if (estimand == "ate") t / p else t
    w0 <- if (estimand == "ate") (1 - t) / (1 - p) else (1 - t) * p / (1 - p)
    y1 <- sum(w1 * y) / sum(w1); y0 <- sum(w0 * y) / sum(w0)
    estimate <- y1 - y0
    r1 <- w1 * (y - y1) / sum(w1); r0 <- w0 * (y - y0) / sum(w0)
    # How the estimate moves when the attendance model moves.
    slope <- if (estimand == "ate") colSums(-(1 - p) * r1 * X - p * r0 * X) else colSums(-r0 * X)
    psi <- r1 - r0 + drop((X * (t - p)) %*% solve(crossprod(X, p * (1 - p) * X)) %*% slope)
  }
  data.frame(estimate, se = sqrt(sum(psi^2)))
}

# Standardized differences between groups, before and after weighting, and overlap.
balance <- function(d, controls, estimand = "ate") {
  t <- d$attended == 1
  p <- fitted(glm(reformulate(controls, "attended"), binomial(), d))
  w <- if (estimand == "ate") ifelse(t, 1 / p, 1 / (1 - p)) else ifelse(t, 1, p / (1 - p))
  std <- function(x, w) (weighted.mean(x[t], w[t]) - weighted.mean(x[!t], w[!t])) /
    sqrt((var(x[t]) + var(x[!t])) / 2)
  list(table = data.frame(variable = controls,
                          before = sapply(d[controls], std, w = rep(1, nrow(d))),
                          after = sapply(d[controls], std, w = w), row.names = NULL),
       range = rbind(attended = range(p[t]), stayed_home = range(p[!t])))
}

# Sensitivity of the regression estimate to a confounder that nobody measured,
# from Cinelli and Hazlett (2020). Uses conventional standard errors, as they do.
sensitivity <- function(d, controls, benchmark, times = 1) {
  fit <- summary(lm(reformulate(c("attended", controls), "trust"), d))
  b <- fit$coefficients["attended", ]
  df <- fit$df[2]
  partial <- function(m, v) with(list(t = m$coefficients[v, "t value"]), t^2 / (t^2 + m$df[2]))
  robustness <- function(f2) (sqrt(f2^2 + 4 * f2) - f2) / 2
  f <- abs(b[["t value"]]) / sqrt(df)
  f_sig <- max(0, f - qt(0.975, df - 1) / sqrt(df - 1))
  # Partial R2 of a confounder `times` as strong as the benchmark, with treatment and outcome.
  r2_dx <- partial(summary(lm(reformulate(controls, "attended"), d)), benchmark)
  r2_yx <- partial(fit, benchmark)
  r2_dz <- times * r2_dx / (1 - r2_dx)
  r2_zx <- times * r2_dx^2 / ((1 - times * r2_dx) * (1 - r2_dx))
  if (r2_dz >= 1 || r2_zx >= 1) stop("sensitivity: benchmark too strong for this multiple")
  r2_yz <- min(1, ((sqrt(times) + sqrt(r2_zx)) / sqrt(1 - r2_zx))^2 * r2_yx / (1 - r2_yx))
  bias <- b[["Std. Error"]] * sqrt(df) * sqrt(r2_yz * r2_dz / (1 - r2_dz))
  data.frame(estimate = b[["Estimate"]], robustness = robustness(f^2),
             robustness_5pct = if (f_sig > 0) robustness(f_sig^2) else 0,
             benchmark, times, adjusted = sign(b[["Estimate"]]) * (abs(b[["Estimate"]]) - bias))
}

controls_study <- function(d, roles, estimand = "ate", estimator = "adjustment", controls = "confounders") {
  check_choices(list(estimand = estimand, estimator = estimator, controls = controls), controls_options)
  check_roles(d, roles)
  of <- function(role) roles$variable[roles$role %in% role]
  if (!length(of("confounder"))) stop("roles: no confounder, argue why the comparison is fair")
  used <- of(c("confounder", if (controls == "and_predictors") "predictor"))
  every <- expand.grid(estimator = controls_options$estimator, estimand = controls_options$estimand,
                       stringsAsFactors = FALSE)[1:5, ]
  every$estimand[every$estimator == "regression"] <- "weighted"
  specs <- list(none = NULL, confounders = of("confounder"),
                `+ predictor` = of(c("confounder", "predictor")),
                `+ instrument` = of(c("confounder", "instrument")),
                `+ mediator` = of(c("confounder", "mediator")),
                `+ collider` = of(c("confounder", "collider")))
  list(effect = effect(d, used, estimand, estimator),
       every = cbind(every, do.call(rbind, Map(function(e, r) effect(d, used, e, r), every$estimand,
                                              every$estimator)), row.names = NULL),
       specs = data.frame(controls = names(specs),
                          do.call(rbind, lapply(specs, function(v) effect(d, v, estimator = "regression"))),
                          row.names = NULL),
       balance = balance(d, used, estimand), used = used,
       sensitivity = do.call(rbind, lapply(1:3, function(k) sensitivity(d, used, of("confounder")[1], k))))
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  source(file.path(here, "common.R"))
  used <- read_choices(controls_options)
  roles <- read.csv(file.path(here, "roles.csv"))
  out <- controls_study(read.csv(file.path(here, "meetings.csv")), roles, used$estimand,
                        used$estimator, used$controls)
  show_choices(used)
  cat("\nRole claimed for each variable\n")
  print(roles, row.names = FALSE, right = FALSE)
  cat(sprintf("\nEffect of attending on trust (0-100): %.2f (SE %.2f)\n", out$effect$estimate, out$effect$se))
  cat("\nSame assumption, other estimators and estimands\n")
  print(out$every, digits = 3, row.names = FALSE)
  cat("\nWhat each kind of control does to the regression coefficient\n")
  print(out$specs, digits = 3, row.names = FALSE)
  cat("\nStandardized differences before and after weighting\n")
  print(out$balance$table, digits = 2, row.names = FALSE)
  cat("\nEstimated probability of attending: lowest and highest in each group\n")
  print(round(out$balance$range, 3))
  cat("\nAn unmeasured confounder one, two or three times as strong as", out$sensitivity$benchmark[1], "\n")
  print(out$sensitivity, digits = 3, row.names = FALSE)
  write.csv(rbind(cbind(table = "estimators", label = paste(out$every$estimator, out$every$estimand),
                        out$every[c("estimate", "se")]),
                  cbind(table = "controls", label = out$specs$controls, out$specs[c("estimate", "se")])),
            "result-controls.csv", row.names = FALSE)
}
