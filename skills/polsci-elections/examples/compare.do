* ------------------------------------------------------------
* Purpose:  compare turnout and party shares across two elections
*           when municipalities merge or split. Official Stata only.
* Usage:    do compare.do "folder with the csv files" [turnout] [share] [average]
*           These are research choices. The first option is only a default:
*             turnout   registered | voting_age
*             share     valid | ballots | registered
*             average   votes (add counts, then divide) | units (mean of areas)
* Areas:    municipalities joined until both elections cover the same areas.
*           compare.R also offers estimates on the new boundaries.
* Output:   result-elections-stata.csv in the current directory
* ------------------------------------------------------------
version 16
clear all
set more off
args here turnout share average
if "`here'" == "" local here "."
if "`turnout'" == "" local turnout "registered"
if "`share'" == "" local share "valid"
if "`average'" == "" local average "votes"
if !inlist("`turnout'", "registered", "voting_age") | ///
   !inlist("`share'", "valid", "ballots", "registered") | ///
   !inlist("`average'", "votes", "units") {
    display as error "unknown option, see the top of compare.do"
    exit 198
}
display as text "Research choices: turnout=`turnout' share=`share' average=`average'"
local parties left right centre other
local counts voting_age registered ballots valid `parties'

* 1. Code of the common area for each municipality and year
tempfile links first
import delimited using "`here'/boundaries.csv", clear varnames(1)
save `links'
keep old_code common_code
rename old_code code
duplicates drop
isid code
generate int year = 2019
save `first'
use `links', clear
keep new_code common_code
rename new_code code
duplicates drop
isid code
generate int year = 2024
append using `first'
save `links', replace

* 2. Returns and accounting checks
import delimited using "`here'/returns.csv", clear varnames(1)
isid year code
foreach v of local counts {
    assert !missing(`v') & `v' >= 0
}
assert registered >= ballots & ballots >= valid & valid > 0
assert left + right + centre + other == valid
merge 1:1 year code using `links', assert(match) nogenerate

* 3. Add counts before dividing
collapse (sum) `counts', by(common_code year)
if "`average'" == "votes" collapse (sum) `counts', by(year)
generate double turnout = 100 * ballots / `turnout'
foreach p of local parties {
    generate double share_`p' = 100 * `p' / `share'
}
if "`average'" == "units" collapse (mean) turnout share_*, by(year)
keep year turnout share_*
sort year
list, noobs

* 4. With the default choices, compare with the values from compare.R
if "`turnout'" == "registered" & "`share'" == "valid" & "`average'" == "votes" {
    assert reldif(turnout, 100 * 52528 / 86632) < 1e-10 if year == 2019
    assert reldif(turnout, 100 * 51303 / 80616) < 1e-10 if year == 2024
    assert reldif(share_right, 100 * 15340 / 50951) < 1e-10 if year == 2019
    assert reldif(share_right, 100 * 17023 / 49764) < 1e-10 if year == 2024
    display as result "OK: Stata matches the expected values"
}
export delimited using "result-elections-stata.csv", replace
