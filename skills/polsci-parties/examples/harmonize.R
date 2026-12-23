# Harmonize synthetic election results with a dated party crosswalk. Base R only.
# Usage: Rscript --vanilla harmonize.R [--allocate=previous_votes]
# Default: a joint list stays one unit and its votes are not divided.
# Writes result-parties.csv to the current directory.

check_inputs <- function(results, crosswalk) {
  if (anyNA(results[c("year", "source_id", "votes")]) || any(results$votes < 0))
    stop("results: missing or negative values")
  if (anyDuplicated(results[c("year", "source_id")]))
    stop("results: duplicate year and source_id")
  if (anyNA(crosswalk[c("source_id", "party_id", "relation", "valid_from", "valid_to")]) ||
      any(crosswalk$valid_from > crosswalk$valid_to))
    stop("crosswalk: missing values or valid_from after valid_to")
  if (!all(crosswalk$relation %in% c("same", "rename", "split", "merger", "joint_list")))
    stop("crosswalk: unknown relation")
  if (any(is.na(crosswalk$evidence) | crosswalk$evidence == ""))
    stop("crosswalk: every match needs evidence")
}

harmonize <- function(results, crosswalk, allocate = "none") {
  if (!allocate %in% c("none", "previous_votes")) stop("unknown allocation rule: ", allocate)
  check_inputs(results, crosswalk)

  rows <- lapply(seq_len(nrow(results)), function(i) {
    r <- results[i, ]
    m <- crosswalk[crosswalk$source_id == r$source_id &
                   crosswalk$valid_from <= r$year & crosswalk$valid_to >= r$year, ]
    if (anyDuplicated(m$party_id))
      stop("crosswalk: overlapping validity for source_id ", r$source_id, " in ", r$year)
    if (nrow(m) > 1 && !all(m$relation == "joint_list"))
      stop("crosswalk: several parties for source_id ", r$source_id, " in ", r$year,
           " but not a joint list")
    if (nrow(m) == 1 && m$relation == "joint_list")
      stop("crosswalk: joint list with one member, source_id ", r$source_id, " in ", r$year)
    data.frame(year = r$year, source_id = r$source_id, name = r$name,
               unit = if (nrow(m)) paste(sort(m$party_id), collapse = "+") else NA,
               status = if (!nrow(m)) "unresolved" else m$relation[1],
               votes = r$votes, stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)

  if (allocate == "previous_votes") {
    parts <- lapply(seq_len(nrow(out)), function(i) {
      r <- out[i, ]
      if (r$status != "joint_list") return(r)
      members <- strsplit(r$unit, "+", fixed = TRUE)[[1]]
      earlier <- out$year[out$year < r$year]
      base <- if (length(earlier)) out[out$year == max(earlier), ] else out[0, ]
      w <- base$votes[match(members, base$unit)]
      if (anyNA(w) || sum(w) == 0)
        stop("allocation: no separate previous result for every member of ", r$unit)
      data.frame(year = r$year, source_id = r$source_id, name = r$name, unit = members,
                 status = "imputed", votes = r$votes * w / sum(w), stringsAsFactors = FALSE)
    })
    out <- do.call(rbind, parts)
  }

  matched <- out[!is.na(out$unit), ]
  if (anyDuplicated(matched[c("year", "unit")]))
    stop("several source rows for one party in the same year: confirm before summing")
  before <- tapply(results$votes, results$year, sum)
  after <- tapply(out$votes, out$year, sum)
  if (any(abs(before - after[names(before)]) > 1e-8)) stop("vote totals changed")

  out$share <- 100 * out$votes / as.numeric(before[as.character(out$year)])
  rownames(out) <- NULL
  out
}

if (sys.nframe() == 0) {
  here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) > 1 || (length(args) == 1 && !grepl("^--allocate=", args)))
    stop("usage: harmonize.R [--allocate=previous_votes]")
  rule <- if (length(args)) sub("^--allocate=", "", args) else "none"
  results <- read.csv(file.path(here, "results.csv"))
  crosswalk <- read.csv(file.path(here, "crosswalk.csv"))
  out <- harmonize(results, crosswalk, rule)
  naive <- merge(results, crosswalk, by = "source_id", all.x = TRUE)
  naive <- naive[is.na(naive$valid_from) |
                 (naive$valid_from <= naive$year & naive$valid_to >= naive$year), ]
  cat("Allocation rule:", rule, "\n\n")
  print(out)
  cat("\nVote totals by year\n")
  print(data.frame(source = tapply(results$votes, results$year, sum),
                   harmonized = tapply(out$votes, out$year, sum),
                   naive_join = tapply(naive$votes, naive$year, sum)))
  write.csv(out, "result-parties.csv", row.names = FALSE)
}
