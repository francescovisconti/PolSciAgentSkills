# Shared helpers for measure.R, list.R and vignettes.R. Base R only.

# Read --name=value arguments. The first value of each option is only a default.
read_choices <- function(available, args = commandArgs(trailingOnly = TRUE)) {
  keys <- sub("^--([a-z]+)=.*$", "\\1", args)
  values <- sub("^--[a-z]+=", "", args)
  if (!all(grepl("^--[a-z]+=", args)) || !all(keys %in% names(available)) || anyDuplicated(keys))
    stop("options: ", paste0("--", names(available), "=", sapply(available, paste, collapse = "|"),
                             collapse = " "))
  used <- lapply(available, `[`, 1)
  used[keys] <- values
  check_choices(used, available)
  attr(used, "table") <- data.frame(
    choice = names(used), used = unlist(used),
    set_by = ifelse(names(used) %in% keys, "argument", "default"),
    alternatives = mapply(function(all, u) paste(setdiff(all, u), collapse = "; "), available, used))
  used
}

check_choices <- function(used, available)
  for (n in names(used)) if (!used[[n]] %in% available[[n]])
    stop("unknown option for ", n, ": ", used[[n]])

show_choices <- function(used) {
  cat("Research choices: confirm or change before using the results\n")
  print(attr(used, "table"), row.names = FALSE)
  write.csv(attr(used, "table"), "result-choices.csv", row.names = FALSE)
}

# Least squares with heteroskedasticity-robust errors (Stata: vce(robust)).
robust_ols <- function(X, y) {
  bread <- solve(crossprod(X))
  b <- drop(bread %*% crossprod(X, y))
  n <- length(y); k <- ncol(X)
  list(coef = b, vcov = bread %*% crossprod(X * drop(y - X %*% b)) %*% bread * n / (n - k))
}
