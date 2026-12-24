# Compare two sets of results for the same model and find the first level at which they
# differ: sample, data, specification, standard errors or intervals. Base R only.
# Usage: Rscript --vanilla reconcile.R FIRST SECOND [--tolerance=RULE]
#   FIRST and SECOND are the names used by model.R and model.do, for example: r stata
#   --tolerance=exact     relative difference below 1e-6 (default). Two programs, same data
#   --tolerance=rounded   agreement after rounding to 3 decimals, as in a published table
# Reads result-NAME-table.csv and result-NAME-sample.csv from the current directory.
# Writes result-reconcile.csv there.

tolerances <- c("exact", "rounded")

same <- function(a, b, tolerance) {
  if (tolerance == "rounded") abs(a - b) <= 0.0005 + 1e-9 else abs(a - b) <= 1e-6 * pmax(1e-8, abs(a), abs(b))
}

reconcile <- function(first, second, tolerance = "exact") {
  if (!tolerance %in% tolerances) stop("unknown tolerance: ", tolerance)
  for (x in list(first, second)) {
    if (anyDuplicated(x$sample[c("municipality", "year")])) stop("sample: duplicate key")
    if (nrow(x$sample) != x$table$n[1]) stop("sample: the file does not have the N of the table")
    if (anyNA(x$table[c("estimate", "se")])) stop("table: missing estimate, a term may have been dropped")
  }
  key <- function(s) paste(s$municipality, s$year)
  a <- first; b <- second
  only_a <- setdiff(key(a$sample), key(b$sample)); only_b <- setdiff(key(b$sample), key(a$sample))
  result <- function(level, explanation, rows = NULL)
    list(level = level, explanation = explanation, rows = rows)
  if (length(only_a) || length(only_b)) {
    looks_padded <- !length(intersect(key(a$sample), key(b$sample)))
    return(result("sample", if (looks_padded)
      "No key in common. Check codes with leading zeros, such as 001 and 1." else
        sprintf("%d rows only in the first and %d only in the second. Check missing values, codes such as -99 and filters.",
                length(only_a), length(only_b)), c(only_a, only_b)))
  }
  B <- b$sample[match(key(a$sample), key(b$sample)), ]
  values <- setdiff(names(a$sample), c("municipality", "year"))
  if (!setequal(names(a$sample), names(b$sample))) return(result("specification", "The two samples hold different variables."))
  different <- values[sapply(values, function(v) any(!same(a$sample[[v]], B[[v]], "exact")))]
  if (length(different)) {
    rows <- key(a$sample)[!same(a$sample[[different[1]]], B[[different[1]]], "exact")]
    return(result("data", sprintf("Same rows, but %s differs in %d of them. Check recoding and numeric precision.",
                                  paste(different, collapse = ", "), length(rows)), rows))
  }
  if (!setequal(a$table$term, b$table$term))
    return(result("specification", "Different terms. Check dropped variables and reference categories."))
  t2 <- b$table[match(a$table$term, b$table$term), ]
  if (any(!same(a$table$estimate, t2$estimate, tolerance)))
    return(result("specification", "Same data, different coefficients. Check fixed effects, weights, reference categories and interactions."))
  if (any(!same(a$table$se, t2$se, tolerance))) {
    ratio <- (a$table$se / t2$se)^2
    n <- a$table$n[1]; k <- a$table$parameters[1]; G <- a$table$clusters[1]
    # Corrections that multiply every variance by the same number.
    known <- c("whether effects nested in clusters count as parameters" = (n - k) / (n - k + G - 1),
               "the factor G / (G - 1)" = G / (G - 1),
               "the factor (n - 1) / (n - k)" = (n - 1) / (n - k),
               "the factor n / (n - k)" = n / (n - k))
    constant <- diff(range(ratio)) < 1e-6 * mean(ratio)
    hit <- names(known)[abs(known / ratio[1] - 1) < 1e-6 | abs(known * ratio[1] - 1) < 1e-6]
    return(result("standard errors", if (constant && length(hit))
      paste0("Same coefficients. The variances differ by a constant that matches ", hit[1], ".") else
        if (constant) sprintf("Same coefficients. The variances differ by a constant, %.4f: a finite-sample correction.", ratio[1]) else
          "Same coefficients, and the ratio of the errors changes by term: a different variance estimator or cluster."))
  }
  if (any(!same(a$table$low, t2$low, tolerance) | !same(a$table$high, t2$high, tolerance)))
    return(result("intervals", "Same errors, different intervals. Check the distribution (t or normal) and its degrees of freedom."))
  result("none", paste("Sample, data, coefficients, errors and intervals agree. Tolerance:", tolerance))
}

read_result <- function(name, folder = ".") {
  file <- function(part) file.path(folder, paste0("result-", name, "-", part, ".csv"))
  list(table = read.csv(file("table")),
       sample = read.csv(file("sample"), colClasses = c(municipality = "character")))
}

if (sys.nframe() == 0) {
  args <- commandArgs(trailingOnly = TRUE)
  option <- grepl("^--", args)
  if (sum(!option) != 2 || any(!grepl("^--tolerance=", args[option])) || sum(option) > 1)
    stop("usage: reconcile.R FIRST SECOND [--tolerance=exact|rounded]")
  tolerance <- if (any(option)) sub("^--tolerance=", "", args[option]) else "exact"
  names <- args[!option]
  a <- read_result(names[1]); b <- read_result(names[2])
  out <- reconcile(a, b, tolerance)
  show <- function(x, name) cbind(source = name, x$table[c("term", "estimate", "se", "low", "high", "n")])
  print(rbind(show(a, names[1]), show(b, names[2])), digits = 6, row.names = FALSE)
  cat("\nFirst level that differs:", out$level, "\n")
  cat(out$explanation, "\n")
  if (length(out$rows)) cat("Rows (up to 10):", paste(utils::head(out$rows, 10), collapse = ", "), "\n")
  write.csv(data.frame(first = names[1], second = names[2], tolerance, level = out$level,
                       explanation = out$explanation), "result-reconcile.csv", row.names = FALSE)
}
