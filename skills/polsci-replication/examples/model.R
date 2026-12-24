# One model with the decisions that make R and Stata disagree written as options.
# Base R only. Turnout on a reform and on high income, with municipality and year effects.
# Usage: Rscript --vanilla model.R [--errors=RULE] [--missing=RULE] [--name=TEXT]
# These are research choices. The first option is only a default:
#   --errors=nested    clustered by municipality. Municipality effects are not counted as
#                      parameters (Stata xtreg fe and reghdfe, R fixest)
#   --errors=all       clustered, counting every effect (Stata regress with dummies and areg,
#                      R sandwich on lm)
#   --errors=robust    heteroskedasticity only (Stata vce(robust), HC1)
#   --errors=classic   equal variances
#   --missing=drop     rows without income are left out
#   --missing=as_high  rows without income count as high income. This is what Stata does with
#                      generate high = income > 25, because missing is larger than any number
#   --name=r           text used in the names of the output files
# Writes result-NAME-table.csv, result-NAME-sample.csv and result-choices.csv.

model_options <- list(errors = c("nested", "all", "robust", "classic"), missing = c("drop", "as_high"))

read_panel <- function(file) {
  # Read codes as text: "001" and 1 are different keys.
  d <- read.csv(file, colClasses = c(municipality = "character"))
  if (anyDuplicated(d[c("municipality", "year")])) stop("panel: duplicate municipality and year")
  if (anyNA(d)) stop("panel: unexpected missing value")
  if (any(d$income < 0 & d$income != -99)) stop("panel: undocumented code for income")
  d$income[d$income == -99] <- NA
  d
}

run_model <- function(d, errors = "nested", missing = "drop") {
  stopifnot(errors %in% model_options$errors, missing %in% model_options$missing)
  d$high_income <- as.numeric(d$income > 25)
  if (missing == "as_high") d$high_income[is.na(d$income)] <- 1
  d <- d[!is.na(d$high_income), ]
  X <- model.matrix(~ reform + high_income + factor(municipality) + factor(year), d)
  y <- d$turnout
  n <- nrow(X); k <- ncol(X); G <- length(unique(d$municipality))
  bread <- solve(crossprod(X))
  b <- drop(bread %*% crossprod(X, y))
  e <- drop(y - X %*% b)
  V <- switch(errors,
    classic = bread * sum(e^2) / (n - k),
    robust = bread %*% crossprod(X * e) %*% bread * n / (n - k),
    bread %*% crossprod(rowsum(X * e, d$municipality)) %*% bread *
      G / (G - 1) * (n - 1) / (n - if (errors == "nested") k - (G - 1) else k))
  df <- if (errors %in% c("nested", "all")) G - 1 else n - k
  keep <- c("reform", "high_income")
  se <- sqrt(diag(V))[keep]
  list(table = data.frame(term = keep, estimate = b[keep], se, low = b[keep] - qt(0.975, df) * se,
                          high = b[keep] + qt(0.975, df) * se, n, clusters = G,
                          parameters = k, row.names = NULL),
       sample = d[order(d$municipality, d$year), c("municipality", "year", "turnout", keep)])
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  args <- commandArgs(trailingOnly = TRUE)
  used <- list(errors = "nested", missing = "drop", name = "r")
  for (a in args) {
    key <- sub("^--([a-z]+)=.*$", "\\1", a)
    if (!grepl("^--(errors|missing|name)=[a-z_]+$", a)) stop("unknown option, see the top of model.R: ", a)
    used[[key]] <- sub("^--[a-z]+=", "", a)
  }
  for (k in names(model_options)) if (!used[[k]] %in% model_options[[k]]) stop("unknown option for ", k)
  out <- run_model(read_panel(file.path(here, "panel.csv")), used$errors, used$missing)
  choices <- data.frame(choice = names(model_options), used = unlist(used[names(model_options)]),
                        set_by = ifelse(names(model_options) %in% sub("^--([a-z]+)=.*$", "\\1", args),
                                        "argument", "default"),
                        alternatives = mapply(function(all, u) paste(setdiff(all, u), collapse = "; "),
                                              model_options, used[names(model_options)]))
  cat("Research choices: confirm or change before using the results\n")
  print(choices, row.names = FALSE)
  cat("\n")
  print(out$table, digits = 4, row.names = FALSE)
  write.csv(format(out$table, digits = 15, trim = TRUE), paste0("result-", used$name, "-table.csv"),
            row.names = FALSE, quote = FALSE)
  write.csv(out$sample, paste0("result-", used$name, "-sample.csv"), row.names = FALSE, quote = FALSE)
  write.csv(choices, "result-choices.csv", row.names = FALSE)
}
