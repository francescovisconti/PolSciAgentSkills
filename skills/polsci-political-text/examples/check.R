# Test the example and its failure cases: Rscript --vanilla check.R
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
source(file.path(here, "validate.R"))
d <- read.csv(file.path(here, "labels.csv"))
codebook <- read.csv(file.path(here, "codebook.csv"))
fails <- function(expr, message) {
  e <- tryCatch({ expr; NULL }, error = conditionMessage)
  if (is.null(e) || !grepl(message, e, fixed = TRUE)) stop("expected failure: ", message)
}
near <- function(x, y) all(abs(unlist(x) - y) < 1e-6)
stopifnot(setequal(codebook$category, categories), !anyNA(codebook))

# Worked example in Krippendorff, "Computing Krippendorff's Alpha-Reliability", section B.
ben <- strsplit("aabbdcccedda", "")[[1]]
gerry <- strsplit("babbbccceddd", "")[[1]]
stopifnot(round(alpha_nominal(ben, gerry), 3) == 0.692)

# If people label every sentence, the correction must remove all model errors.
full <- d[d$split == "evaluation", ]
full$sampled <- 1
full$probability <- 1
full$agreed <- full$coder_a <- full$coder_b <- rep_len(categories, nrow(full))
out <- validate(full)$comparison
stopifnot(near(out$share[1], out$share[2]), near(out$se[1], out$se[2]), abs(out$share[3] - out$share[1]) > 1)

# If the model is always right, the three estimates agree.
right <- full
right$agreed <- right$coder_a <- right$coder_b <- right$model
stopifnot(diff(range(validate(right)$comparison$share)) < 1e-6)

out <- validate(d)
stopifnot(near(out$comparison$share, c(2.45972272, 2.25077161, 11.25000000)),
          near(out$comparison$se, c(2.99781965, 3.20514438, 1.94319354)))

leak <- d; leak$split[1] <- "development"
fails(validate(leak), "both development and evaluation")
tuned <- d; tuned$sampled[tuned$split == "development"][1] <- 1
fails(validate(tuned), "cannot be used for validation")
unknown <- d; unknown$probability[1] <- 0
fails(validate(unknown), "known sampling probability")
invented <- d; invented$model[1] <- "defence"
fails(validate(invented), "outside the codebook")
fails(validate(rbind(d, d[1, ])), "duplicate sentence")
uncoded <- d; uncoded$coder_b[which(d$sampled == 1)[1]] <- NA
fails(validate(uncoded), "missing or invalid human label")
overruled <- d
i <- which(d$sampled == 1 & d$coder_a == d$coder_b & d$coder_a != "other")[1]
overruled$agreed[i] <- "other"
fails(validate(overruled), "differs from a label both coders chose")
message("OK: political-text example and 7 failure cases")
