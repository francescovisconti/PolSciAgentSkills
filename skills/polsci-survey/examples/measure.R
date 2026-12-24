# Can two countries be compared on trust in institutions? Reliability,
# confirmatory factor analysis and measurement invariance. Base R only.
# Usage: Rscript --vanilla measure.R [--factors=RULE] [--rule=RULE] [--free=ITEM]
# These are research choices. The first option is only a default:
#   --factors=two      representative institutions and enforcement institutions
#   --factors=one      one general trust in institutions
#   --rule=cfi         a level of invariance fails if CFI falls by more than 0.01
#   --rule=lrtest      a level of invariance fails if the likelihood-ratio test has p < 0.05
#   --free=none        all intercepts equal across countries at the scalar level
#   --free=police      the intercept of this item may differ (any item can be named).
#                      Give a substantive reason: freeing items to improve fit is exploration
# The structure must first fit in both countries: here CFI at least 0.90 and RMSEA at
# most 0.08. Fit cutoffs are conventions, not tests.
# For research, use lavaan or Stata sem.
# Writes result-measure.csv and result-choices.csv to the current directory.

items <- c("parliament", "parties", "politicians", "courts", "police", "civil_service")
measure_options <- list(factors = c("two", "one"), rule = c("cfi", "lrtest"), free = c("none", items))

check_items <- function(d) {
  if (anyNA(d[c("country", items)])) stop("items: missing values, state how they are treated")
  if (anyDuplicated(d$id)) stop("items: duplicate respondent")
  if (any(d[items] < 0 | d[items] > 10)) stop("items: value outside 0 to 10")
  if (length(unique(d$country)) != 2) stop("items: this example compares two countries")
  if (any(cor(d[items]) < 0)) stop("items: an item runs in the opposite direction")
}

alpha <- function(X) {
  C <- cov(X); k <- ncol(X)
  k / (k - 1) * (1 - sum(diag(C)) / sum(C))
}

# Maximum likelihood factor model for one or more groups. The first item of each
# factor has loading 1. Intercepts and latent means are included in every model.
cfa <- function(groups, loads_on, level = "configural", free = "none") {
  p <- length(loads_on); m <- max(loads_on); G <- length(groups)
  n <- sapply(groups, nrow)
  S <- lapply(groups, function(X) cov(X) * (nrow(X) - 1) / nrow(X))
  M <- lapply(groups, colMeans)
  marker <- !duplicated(loads_on)
  pairs <- which(lower.tri(diag(m), TRUE), arr.ind = TRUE)
  equal_l <- level != "configural"; equal_i <- level == "scalar"
  # Names say which parameters are shared: the suffix is the group, or 0 if equal.
  tag <- function(name, g, equal) paste0(name, ".", ifelse(equal, 0, g))
  names_for <- function(g) list(
    l = tag(paste0("l", which(!marker)), g, equal_l), e = tag(paste0("e", 1:p), g, FALSE),
    f = tag(paste0("f", pairs[, 1], pairs[, 2]), g, FALSE),
    i = tag(paste0("i", 1:p), g, equal_i & names(loads_on) != free),
    a = if (equal_i && g > 1) tag(paste0("a", 1:m), g, FALSE) else character())
  labels <- lapply(seq_len(G), names_for)
  start <- unlist(lapply(seq_len(G), function(g) {
    v <- diag(S[[g]])
    setNames(c(rep(1, sum(!marker)), v / 2, ifelse(pairs[, 1] == pairs[, 2], 1, 0.3) * mean(v) / 2,
               M[[g]], rep(0, length(labels[[g]]$a))), unlist(labels[[g]]))
  }))
  start <- start[!duplicated(names(start))]
  parts <- function(x, g) {
    k <- labels[[g]]
    L <- matrix(0, p, m); L[cbind(which(marker), loads_on[marker])] <- 1
    L[cbind(which(!marker), loads_on[!marker])] <- x[k$l]
    F <- matrix(0, m, m); F[pairs] <- x[k$f]; F[pairs[, 2:1, drop = FALSE]] <- x[k$f]
    a <- if (length(k$a)) x[k$a] else rep(0, m)
    list(L = L, F = F, a = a, Sigma = L %*% F %*% t(L) + diag(x[k$e]), mu = x[k$i] + drop(L %*% a))
  }
  value <- function(x) sum(sapply(seq_len(G), function(g) {
    q <- parts(x, g)
    R <- tryCatch(chol(q$Sigma), error = function(e) NULL)
    if (is.null(R)) return(1e10)
    W <- chol2inv(R); gap <- M[[g]] - q$mu
    n[g] / sum(n) * (2 * sum(log(diag(R))) + sum(W * S[[g]]) + sum(gap * (W %*% gap)))
  }))
  slope <- function(x) {
    out <- setNames(numeric(length(x)), names(x))
    for (g in seq_len(G)) {
      q <- parts(x, g); k <- labels[[g]]
      W <- solve(q$Sigma); gap <- M[[g]] - q$mu
      D <- W - W %*% (S[[g]] + tcrossprod(gap)) %*% W
      u <- drop(W %*% gap)
      dL <- 2 * D %*% q$L %*% q$F - 2 * tcrossprod(u, q$a)
      dF <- crossprod(q$L, D %*% q$L)
      add <- c(dL[cbind(which(!marker), loads_on[!marker])], diag(D),
               dF[pairs] * ifelse(pairs[, 1] == pairs[, 2], 1, 2), -2 * u,
               if (length(k$a)) -2 * drop(crossprod(q$L, u)))
      out[unlist(k)] <- out[unlist(k)] + n[g] / sum(n) * add
    }
    out
  }
  fit <- optim(start, value, slope, method = "BFGS", control = list(maxit = 2000, reltol = 1e-14))
  if (fit$convergence != 0 || max(abs(slope(fit$par))) > 1e-4) stop("factor model did not converge")
  if (any(fit$par[grep("^e", names(fit$par))] <= 0)) stop("factor model has a negative error variance")
  full <- sum(n / sum(n) * sapply(S, function(s) determinant(s)$modulus + p))
  chi2 <- sum(n) * (fit$value - full)
  df <- G * p * (p + 3) / 2 - length(start)
  chi2_0 <- sum(n * sapply(S, function(s) sum(log(diag(s))) - determinant(s)$modulus))
  df_0 <- G * p * (p - 1) / 2
  est <- setNames(lapply(seq_len(G), function(g) parts(fit$par, g)), names(groups))
  # SRMR here covers variances and covariances, not means.
  srmr <- sqrt(mean(sapply(seq_len(G), function(g) {
    s <- sqrt(diag(S[[g]]))
    mean((((S[[g]] - est[[g]]$Sigma) / tcrossprod(s))[lower.tri(S[[g]], TRUE)])^2)
  })))
  list(fit = data.frame(chi2, df, p = pchisq(chi2, df, lower.tail = FALSE),
                        rmsea = sqrt(max(0, chi2 - df) * G / (sum(n) * df)),
                        cfi = 1 - max(0, chi2 - df) / max(chi2_0 - df_0, chi2 - df, 1e-12), srmr),
       loadings = lapply(est, function(q) q$L), factors = lapply(est, function(q) q$F),
       standardized = lapply(est, function(q) rowSums(sweep(q$L, 2, sqrt(diag(q$F)), `*`)) / sqrt(diag(q$Sigma))),
       latent = lapply(est, function(q) q$a), intercepts = lapply(est, function(q) q$mu - drop(q$L %*% q$a)))
}

measure <- function(d, factors = "two", rule = "cfi", free = "none") {
  check_choices(list(factors = factors, rule = rule, free = free), measure_options)
  check_items(d)
  two <- setNames(rep(1:2, each = 3), items)
  one <- setNames(rep(1L, 6), items)
  loads_on <- if (factors == "two") two else one
  X <- as.matrix(d[items])
  groups <- lapply(split(seq_len(nrow(d)), d$country), function(r) X[r, ])
  dimensions <- rbind(cbind(factors = 1, cfa(list(X), one)$fit), cbind(factors = 2, cfa(list(X), two)$fit))
  models <- lapply(c("configural", "metric", "scalar"), function(l) cfa(groups, loads_on, l, free))
  table <- cbind(level = c("configural", "metric", "scalar"), do.call(rbind, lapply(models, `[[`, "fit")))
  table$lr_p <- c(NA, pchisq(diff(table$chi2), diff(table$df), lower.tail = FALSE))
  table$cfi_change <- c(NA, diff(table$cfi))
  table$holds <- c(NA, if (rule == "cfi") diff(table$cfi) >= -0.01 else table$lr_p[-1] >= 0.05)
  table$holds[1] <- table$cfi[1] >= 0.90 && table$rmsea[1] <= 0.08
  metric <- table$holds[1] && table$holds[2]; scalar <- metric && table$holds[3]
  index <- sapply(seq_len(max(loads_on)), function(f) {
    y <- rowMeans(X[, loads_on == f])
    diff(tapply(y, d$country, mean))
  })
  list(alpha = c(all = alpha(X), representative = alpha(X[, 1:3]), enforcement = alpha(X[, 4:6])),
       dimensions = dimensions, invariance = table, loadings = models[[1]]$standardized,
       difference = data.frame(factor = if (factors == "two") c("representative", "enforcement") else "trust",
                               index = index, latent = models[[3]]$latent[[2]]),
       verdict = if (scalar) "relationships and means can be compared" else
         if (metric) "relationships can be compared, means cannot" else
           if (table$holds[1]) "neither relationships nor means can be compared" else
             "the factor structure does not fit, so there is nothing to compare",
       intercepts = models[[2]]$intercepts)
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  source(file.path(here, "common.R"))
  used <- read_choices(measure_options)
  out <- measure(read.csv(file.path(here, "institutions.csv")), used$factors, used$rule, used$free)
  show_choices(used)
  cat("\nCronbach's alpha. A high value does not show that there is one dimension\n")
  print(round(out$alpha, 3))
  cat("\nOne or two factors, both countries together\n")
  print(out$dimensions, digits = 3, row.names = FALSE)
  cat("\nStandardized loadings by country\n")
  print(round(setNames(data.frame(out$loadings, row.names = items), names(out$loadings)), 2))
  cat("\nInvariance across countries\n")
  print(out$invariance, digits = 3, row.names = FALSE)
  cat("\nVerdict under the chosen rule:", out$verdict, "\n")
  cat("\nIntercepts when only loadings are equal: where do the countries differ?\n")
  print(round(setNames(data.frame(out$intercepts, row.names = items), names(out$loadings)), 2))
  cat("\nSecond country minus first: average of items, and latent mean of the scalar model\n")
  print(out$difference, digits = 3, row.names = FALSE)
  write.csv(out$invariance, "result-measure.csv", row.names = FALSE)
}
