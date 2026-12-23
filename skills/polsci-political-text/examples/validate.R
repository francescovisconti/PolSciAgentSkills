# Validate labels from a language model against human coders, and correct an estimate
# for the errors that remain. Base R only. No model is called: labels are synthetic.
# Usage: Rscript --vanilla validate.R [--category=NAME] [--estimate=RULE] [--reference=RULE]
# These are research choices. The first option is only a default:
#   --category=immigration  (or economy, welfare, other) category to compare between parties
#   --estimate=corrected    model labels for all sentences, corrected with the human sample
#   --estimate=human        human sample only, weighted by its sampling probabilities
#   --estimate=model        model labels as if they were correct
#   --reference=agreed      human label after coders resolve disagreements
#   --reference=coder_a     first coder only (or coder_b)
# Writes result-validation.csv, result-shares.csv and result-choices.csv to the current directory.

categories <- c("immigration", "economy", "welfare", "other")
options_available <- list(category = categories, estimate = c("corrected", "human", "model"),
                          reference = c("agreed", "coder_a", "coder_b"))

check_labels <- function(d) {
  if (anyDuplicated(d[c("speech", "sentence")])) stop("labels: duplicate sentence")
  if (any(tapply(d$split, d$speech, function(x) length(unique(x))) > 1))
    stop("labels: a speech is in both development and evaluation")
  if (any(d$sampled[d$split == "development"] == 1))
    stop("labels: development sentences cannot be used for validation")
  if (!all(d$model %in% categories)) stop("labels: model label outside the codebook")
  e <- d[d$split == "evaluation", ]
  if (anyNA(e$probability) || any(e$probability <= 0 | e$probability > 1))
    stop("labels: every sentence needs a known sampling probability above zero")
  human <- e[e$sampled == 1, c("coder_a", "coder_b", "agreed")]
  if (!all(as.matrix(human) %in% categories)) stop("labels: missing or invalid human label")
  both <- human$coder_a == human$coder_b
  if (any(human$agreed[both] != human$coder_a[both]))
    stop("labels: agreed label differs from a label both coders chose")
}

# Krippendorff's alpha for two coders, nominal categories and no missing labels.
alpha_nominal <- function(a, b) {
  n <- 2 * length(a)
  count <- table(c(as.character(a), as.character(b)))
  expected <- n^2 - sum(count^2)
  if (expected == 0) return(NA_real_)
  1 - (n - 1) * 2 * sum(a != b) / expected
}

# Precision and recall for the whole corpus, estimated from the weighted sample.
accuracy <- function(model, human, w, category) data.frame(
  category, sample = length(model),
  precision = sum(w * (model == category & human == category)) / sum(w * (model == category)),
  recall = sum(w * (model == category & human == category)) / sum(w * (human == category)))

# Mean by party with standard errors clustered by speech, and the difference.
by_party <- function(y, w, party, speech) {
  parties <- sort(unique(party))
  X <- sapply(parties, function(p) as.numeric(party == p))
  bread <- solve(crossprod(X, w * X))
  b <- drop(bread %*% crossprod(X, w * y))
  scores <- rowsum(X * (w * drop(y - X %*% b)), speech)
  G <- nrow(scores)
  V <- bread %*% crossprod(scores) %*% bread * G / (G - 1)
  contrast <- c(-1, 1)
  data.frame(quantity = c(parties, paste(parties[2], "minus", parties[1])),
             share = 100 * c(b, sum(contrast * b)),
             se = 100 * sqrt(c(diag(V), drop(contrast %*% V %*% contrast))))
}

# Design-based supervised learning (Egami et al. 2023): predict the human label from the
# model label, then add the prediction error of the human sample divided by its probability.
corrected_outcome <- function(e, human, folds = 5) {
  fold <- match(e$speech, unique(e$speech)) %% folds
  cell <- paste(e$party, e$model)
  sampled <- e$sampled == 1
  g <- numeric(nrow(e))
  for (k in unique(fold)) {
    train <- sampled & fold != k
    w <- 1 / e$probability[train]
    means <- tapply(w * human[train], cell[train], sum) / tapply(w, cell[train], sum)
    p <- means[cell[fold == k]]
    p[is.na(p)] <- weighted.mean(human[train], w)
    g[fold == k] <- p
  }
  g + ifelse(sampled, (human - g) / e$probability, 0)
}

validate <- function(d, category = "immigration", estimate = "corrected", reference = "agreed") {
  used <- list(category = category, estimate = estimate, reference = reference)
  for (n in names(used)) if (!used[[n]] %in% options_available[[n]])
    stop("unknown option for ", n, ": ", used[[n]])
  check_labels(d)
  e <- d[d$split == "evaluation", ]
  s <- e[e$sampled == 1, ]
  if (length(unique(e$party)) != 2) stop("labels: the comparison needs two parties")

  agreement <- rbind(
    data.frame(labels = "all categories", alpha = alpha_nominal(s$coder_a, s$coder_b)),
    do.call(rbind, lapply(categories, function(k) data.frame(
      labels = paste(k, "or not"), alpha = alpha_nominal(s$coder_a == k, s$coder_b == k)))),
    do.call(rbind, lapply(sort(unique(s$language)), function(l) data.frame(
      labels = paste("language", l),
      alpha = with(s[s$language == l, ], alpha_nominal(coder_a, coder_b))))))
  score <- function(group, rows, k) cbind(group, accuracy(
    s$model[rows], s[[reference]][rows], 1 / s$probability[rows], k))
  quality <- rbind(
    do.call(rbind, lapply(categories, function(k) score("all", rep(TRUE, nrow(s)), k))),
    do.call(rbind, lapply(sort(unique(s$party)), function(p) score(p, s$party == p, category))),
    do.call(rbind, lapply(sort(unique(s$language)), function(l) score(l, s$language == l, category))))

  human <- ifelse(e$sampled == 1, as.numeric(e[[reference]] == category), 0)
  results <- list(
    corrected = by_party(corrected_outcome(e, human), rep(1, nrow(e)), e$party, e$speech),
    human = by_party(human[e$sampled == 1], 1 / s$probability, s$party, s$speech),
    model = by_party(as.numeric(e$model == category), rep(1, nrow(e)), e$party, e$speech))
  list(agreement = agreement, quality = quality, shares = results[[estimate]],
       comparison = do.call(rbind, lapply(names(results), function(n) cbind(estimate = n, results[[n]][3, ]))),
       disagreements = c(sentences = nrow(s), disagree = sum(s$coder_a != s$coder_b)))
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  args <- commandArgs(trailingOnly = TRUE)
  keys <- sub("^--([a-z]+)=.*$", "\\1", args)
  if (!all(grepl("^--(category|estimate|reference)=", args)) || anyDuplicated(keys))
    stop("usage: validate.R [--category=NAME] [--estimate=corrected|human|model] ",
         "[--reference=agreed|coder_a|coder_b]")
  used <- lapply(options_available, `[`, 1)
  used[keys] <- sub("^--[a-z]+=", "", args)
  out <- validate(read.csv(file.path(here, "labels.csv")), used$category, used$estimate, used$reference)
  choices <- data.frame(
    choice = names(used), used = unlist(used),
    set_by = ifelse(names(used) %in% keys, "argument", "default"),
    alternatives = mapply(function(all, u) paste(setdiff(all, u), collapse = "; "),
                          options_available, used))
  cat("Research choices: confirm or change before using the results\n")
  print(choices, row.names = FALSE)
  cat(sprintf("\nAgreement between coders (Krippendorff's alpha), %d sentences, %d to adjudicate\n",
              out$disagreements[["sentences"]], out$disagreements[["disagree"]]))
  print(out$agreement, digits = 2, row.names = FALSE)
  cat("\nModel against the human reference\n")
  print(out$quality, digits = 2, row.names = FALSE)
  cat("\nSentences on ", used$category, ", percent (", used$estimate, ")\n", sep = "")
  print(out$shares, digits = 3, row.names = FALSE)
  cat("\nDifference between parties under each estimate\n")
  print(out$comparison, digits = 3, row.names = FALSE)
  write.csv(out$quality, "result-validation.csv", row.names = FALSE)
  write.csv(cbind(estimate = used$estimate, out$shares), "result-shares.csv", row.names = FALSE)
  write.csv(choices, "result-choices.csv", row.names = FALSE)
}
