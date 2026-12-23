# Harmonize synthetic election results with a dated party crosswalk. Base R only.
# Usage: Rscript --vanilla harmonize.R [--allocate=RULE] [--splits=RULE]
# These are research choices. The first option is only a default:
#   --allocate=none            a joint list stays one unit
#   --allocate=previous_votes  divide its votes by the members' previous results
#   --splits=separate          a party born from a split has its own series
#   --splits=combined          add its votes to those of its predecessor
# Writes result-parties.csv and result-choices.csv to the current directory.

options_available <- list(allocate = c("none", "previous_votes"),
                          splits = c("separate", "combined"))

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

harmonize <- function(results, crosswalk, allocate = "none", splits = "separate") {
  if (!allocate %in% options_available$allocate) stop("unknown allocation rule: ", allocate)
  if (!splits %in% options_available$splits) stop("unknown split rule: ", splits)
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

  if (splits == "combined") {
    for (i in which(out$status == "split")) {
      m <- crosswalk[crosswalk$source_id == out$source_id[i] & crosswalk$party_id == out$unit[i] &
                     crosswalk$valid_from <= out$year[i] & crosswalk$valid_to >= out$year[i], ]
      j <- which(out$year == out$year[i] & out$unit == m$predecessor)
      if (length(j) != 1) stop("splits: no single predecessor result for ", out$unit[i])
      out$votes[j] <- out$votes[j] + out$votes[i]
      out$name[j] <- paste(out$name[j], out$name[i], sep = " + ")
      out$source_id[j] <- paste(out$source_id[j], out$source_id[i], sep = "+")
      out$status[j] <- "combined"
    }
    out <- out[out$status != "split", ]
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
  keys <- sub("^--([a-z]+)=.*$", "\\1", args)
  if (!all(grepl("^--(allocate|splits)=", args)) || anyDuplicated(keys))
    stop("usage: harmonize.R [--allocate=none|previous_votes] [--splits=separate|combined]")
  used <- lapply(options_available, `[`, 1)
  used[keys] <- sub("^--[a-z]+=", "", args)
  results <- read.csv(file.path(here, "results.csv"))
  crosswalk <- read.csv(file.path(here, "crosswalk.csv"))
  out <- harmonize(results, crosswalk, used$allocate, used$splits)
  naive <- merge(results, crosswalk, by = "source_id", all.x = TRUE)
  naive <- naive[is.na(naive$valid_from) |
                 (naive$valid_from <= naive$year & naive$valid_to >= naive$year), ]
  choices <- data.frame(
    choice = names(used), used = unlist(used),
    set_by = ifelse(names(used) %in% keys, "argument", "default"),
    alternatives = mapply(function(all, u) paste(setdiff(all, u), collapse = "; "),
                          options_available, used))
  cat("Research choices: confirm or change before using the results\n")
  print(choices, row.names = FALSE)
  cat("\n")
  print(out)
  cat("\nVote totals by year\n")
  print(data.frame(source = tapply(results$votes, results$year, sum),
                   harmonized = tapply(out$votes, out$year, sum),
                   naive_join = tapply(naive$votes, naive$year, sum)))
  write.csv(out, "result-parties.csv", row.names = FALSE)
  write.csv(choices, "result-choices.csv", row.names = FALSE)
}
