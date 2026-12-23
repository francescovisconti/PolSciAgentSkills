# Shared helpers for the three examples. Base R only.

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

# Weighted least squares with cluster-robust variance and the usual
# G/(G-1) * (n-1)/(n-k) correction.
cluster_ols <- function(X, y, cluster, w = rep(1, length(y))) {
  bread <- solve(crossprod(X, w * X))
  b <- drop(bread %*% crossprod(X, w * y))
  scores <- rowsum(X * (w * drop(y - X %*% b)), as.character(cluster))
  G <- nrow(scores); n <- length(y); k <- ncol(X)
  if (G < 2) stop("at least two clusters are needed")
  list(coef = b, vcov = bread %*% crossprod(scores) %*% bread * G / (G - 1) * (n - 1) / (n - k),
       clusters = G)
}
