# Effect of narrowly winning a seat on the next vote share. Base R only.
# Usage: Rscript --vanilla close-elections.R [--bandwidth=POINTS] [--fit=RULE]
# These are research choices. The first option is only a default:
#   --bandwidth=10 (or 5, 20)  use elections decided by up to this many points
#   --fit=linear               straight line on each side of the cutoff
#   --fit=quadratic            curve on each side of the cutoff
# The bandwidth here is fixed for teaching. For research, use the data-driven
# bandwidth and robust intervals of the rdrobust package.
# Writes result-close.csv and result-choices.csv to the current directory.

close_options <- list(bandwidth = c("10", "5", "20"), fit = c("linear", "quadratic"))

check_close <- function(d) {
  if (anyNA(d)) stop("elections: missing values")
  if (anyDuplicated(d[c("district", "election")]))
    stop("elections: more than one row per contest, keep one side only")
  if (any(d$votes_a == d$votes_b)) stop("elections: tie, state how it was resolved")
  if (any(d$seat_a != (d$votes_a > d$votes_b)))
    stop("elections: seat does not follow the vote, the design is not sharp")
}

# Jump at a zero margin: weighted regression with triangular weights, clustered by district.
jump <- function(d, outcome, bandwidth, fit = "linear") {
  margin <- 100 * (d$votes_a - d$votes_b) / (d$votes_a + d$votes_b)
  inside <- abs(margin) < bandwidth
  x <- margin[inside]
  won <- as.numeric(x > 0)
  X <- cbind(1, won, x, won * x)
  if (fit == "quadratic") X <- cbind(X, x^2, won * x^2)
  m <- cluster_ols(X, d[[outcome]][inside], d$district[inside], 1 - abs(x) / bandwidth)
  data.frame(outcome, bandwidth, fit, estimate = m$coef[2], se = sqrt(m$vcov[2, 2]),
             lost = sum(won == 0), won = sum(won == 1), row.names = NULL)
}

close_elections <- function(d, bandwidth = "10", fit = "linear") {
  check_choices(list(bandwidth = bandwidth, fit = fit), close_options)
  check_close(d)
  margin <- 100 * (d$votes_a - d$votes_b) / (d$votes_a + d$votes_b)
  near <- abs(margin) < 2
  every <- expand.grid(bandwidth = sort(as.numeric(close_options$bandwidth)), fit = close_options$fit,
                       stringsAsFactors = FALSE)
  list(effect = jump(d, "next_share", as.numeric(bandwidth), fit),
       placebo = jump(d, "previous_share", as.numeric(bandwidth), fit),
       every = do.call(rbind, Map(function(b, f) jump(d, "next_share", b, f), every$bandwidth, every$fit)),
       near = c(lost = sum(near & margin < 0), won = sum(near & margin > 0),
                p = binom.test(sum(near & margin > 0), sum(near))$p.value))
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  source(file.path(here, "common.R"))
  used <- read_choices(close_options)
  out <- close_elections(read.csv(file.path(here, "close.csv")), used$bandwidth, used$fit)
  show_choices(used)
  cat("\nEffect on the next vote share, and placebo on the previous one\n")
  print(rbind(out$effect, out$placebo), digits = 3, row.names = FALSE)
  cat("\nEvery bandwidth and fit\n")
  print(out$every, digits = 3, row.names = FALSE)
  cat(sprintf("\nContests within 2 points: %d lost, %d won (binomial p = %.2f)\n",
              out$near[["lost"]], out$near[["won"]], out$near[["p"]]))
  write.csv(rbind(out$effect, out$placebo, out$every), "result-close.csv", row.names = FALSE)
}
