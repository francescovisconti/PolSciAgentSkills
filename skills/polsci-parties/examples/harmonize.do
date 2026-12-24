* ------------------------------------------------------------
* Purpose:  harmonize election results with a dated party crosswalk.
*           Official Stata only.
* Usage:    do harmonize.do "folder with the csv files" [allocate] [splits]
*           These are research choices. The first option is only a default:
*             allocate   none (a joint list stays one unit) | previous_votes
*                        (divide its votes by the members' previous results)
*             splits     separate (own series) | combined (added to the
*                        predecessor)
* Output:   result-parties-stata.csv in the current directory
* ------------------------------------------------------------
version 16
clear all
set more off
args here allocate splits
if "`here'" == "" local here "."
if "`allocate'" == "" local allocate "none"
if "`splits'" == "" local splits "separate"
if !inlist("`allocate'", "none", "previous_votes") | !inlist("`splits'", "separate", "combined") {
    display as error "unknown option, see the top of harmonize.do"
    exit 198
}
display as text "Research choices: allocate=`allocate' splits=`splits'"

* 1. Check both files. Every match needs evidence
import delimited using "`here'/crosswalk.csv", clear varnames(1) stringcols(2 3 4 7)
assert !missing(source_id, party_id, valid_from, valid_to) & valid_from <= valid_to
assert inlist(relation, "same", "rename", "split", "merger", "joint_list")
assert !missing(evidence)
tempfile crosswalk
save `crosswalk'

import delimited using "`here'/results.csv", clear varnames(1)
isid year source_id
assert !missing(votes) & votes >= 0
bysort year: egen double total_votes = total(votes)
tempfile results totals
save `results'
collapse (sum) before = votes, by(year)
save `totals'

* 2. Match by date. joinby makes one row for each member of a joint list, so votes
*    must not be added at this point: they would count twice
use `results', clear
joinby source_id using `crosswalk', unmatched(master)
generate byte matched = _merge == 3 & inrange(year, valid_from, valid_to)
bysort year source_id: egen byte any_match = max(matched)
bysort year source_id (matched party_id): keep if matched | (!any_match & _n == 1)
replace party_id = "" if !matched
replace relation = "unresolved" if !matched
replace predecessor = "" if !matched
drop _merge
duplicates report year source_id party_id
isid year source_id party_id, missok
bysort year source_id: generate byte members = _N
assert relation == "joint_list" if members > 1
assert members > 1 if relation == "joint_list"

* 3. Joint lists: one unit, or votes divided by the members' previous results
if "`allocate'" == "none" {
    bysort year source_id (party_id): generate str40 unit = party_id if _n == 1
    by year source_id: replace unit = unit[_n - 1] + "+" + party_id if _n > 1
    by year source_id: keep if _n == _N
}
else {
    generate str40 unit = party_id
    preserve
    * Results of parties that ran alone, as the base for the next election
    keep if members == 1 & matched
    keep year party_id votes
    rename (year votes) (base_year base_votes)
    tempfile base
    save `base'
    restore
    levelsof year, local(years)
    generate int base_year = .
    foreach y of local years {
        replace base_year = `y' if year > `y'
    }
    merge m:1 base_year party_id using `base', keep(master match) nogenerate
    bysort year source_id: egen double base_total = total(base_votes)
    assert !missing(base_votes) & base_total > 0 if relation == "joint_list"
    recast double votes
    replace votes = votes * base_votes / base_total if relation == "joint_list"
    replace relation = "imputed" if relation == "joint_list"
}

* 4. Splits: own series, or added to the predecessor
if "`splits'" == "combined" {
    generate str40 target = cond(relation == "split", predecessor, unit)
    generate byte new_party = relation == "split"
    * The predecessor must have its own result in the same year
    bysort year target: egen byte has_predecessor = max(!new_party)
    assert has_predecessor if new_party
    bysort year target: egen byte has_split = max(new_party)
    replace relation = "combined" if has_split & !new_party
    sort year target new_party name
    by year target: replace name = name[_n - 1] + " + " + name if _n > 1 & target != ""
    by year target: replace name = name[_N] if target != ""
    by year target: egen double summed = total(votes) if target != ""
    replace votes = summed if target != ""
    drop if new_party
}

* 5. One row for each party and year, and no vote gained or lost
bysort year unit: assert _N == 1 if unit != ""
merge m:1 year using `totals', assert(match) nogenerate
bysort year: egen double after = total(votes)
assert abs(before - after) < 1e-8
generate double share = 100 * votes / before
keep year name unit relation votes share
order year name unit relation votes share
sort year unit name
list, noobs sepby(year)
display as text "Rows without a party in the crosswalk"
list year name votes share if relation == "unresolved", noobs

* 6. Compare with the values from harmonize.R
assert reldif(votes, 400) < 1e-8 if year == 2018 & unit == "P1"
if "`allocate'" == "none" assert votes == 210 if year == 2022 & unit == "P3+P4"
if "`allocate'" == "previous_votes" assert votes == 150 if year == 2022 & unit == "P3"
if "`splits'" == "separate" assert votes == 240 if year == 2022 & unit == "P2"
if "`splits'" == "combined" assert votes == 370 if year == 2022 & unit == "P2"
display as result "OK: Stata matches the expected values"
export delimited using "result-parties-stata.csv", replace
