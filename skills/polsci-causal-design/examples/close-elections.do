* ------------------------------------------------------------
* Purpose:  effect of narrowly winning a seat on the next vote share.
*           Official Stata only.
* Usage:    do close-elections.do "folder with the csv files" [bandwidth] [fit]
*           These are research choices. The first option is only a default:
*             bandwidth   10 | 5 | 20 (points of margin)
*             fit         linear | quadratic
*           The bandwidth is fixed for teaching. For research, report the
*           robust interval of the community command rdrobust:
*             rdrobust next_share margin, c(0) vce(cluster district)
* Output:   result-close-stata.csv in the current directory
* ------------------------------------------------------------
version 16
clear all
set more off
args here bandwidth fit
if "`here'" == "" local here "."
if "`bandwidth'" == "" local bandwidth "10"
if "`fit'" == "" local fit "linear"
if !inlist("`bandwidth'", "5", "10", "20") | !inlist("`fit'", "linear", "quadratic") {
    display as error "unknown option, see the top of close-elections.do"
    exit 198
}
display as text "Research choices: bandwidth=`bandwidth' fit=`fit'"

* 1. One row per contest, no ties, and votes alone decide the seat
import delimited using "`here'/close.csv", clear varnames(1) asdouble
isid district election
assert !missing(votes_a, votes_b, seat_a, previous_share, next_share)
assert votes_a != votes_b
assert seat_a == (votes_a > votes_b)
generate double margin = 100 * (votes_a - votes_b) / (votes_a + votes_b)
generate byte won = margin > 0

* 2. Look first. The design is only as credible as this picture
twoway (scatter next_share margin, msize(tiny) mcolor(gs10)) ///
       (lfit next_share margin if won == 0 & abs(margin) < `bandwidth') ///
       (lfit next_share margin if won == 1 & abs(margin) < `bandwidth'), ///
       xline(0) legend(off) xtitle("Margin (points)") ytitle("Next vote share") nodraw

* 3. Sorting: narrow wins and narrow losses should be about as frequent
bitest won == 0.5 if abs(margin) < 2

* 4. Two lines, one for each side. The jump is the difference between the constants
generate double weight = 1 - abs(margin) / `bandwidth' if abs(margin) < `bandwidth'
local curve c.margin
if "`fit'" == "quadratic" local curve c.margin c.margin#c.margin
regress next_share `curve' [aweight = weight] if won == 1
scalar right = _b[_cons]
regress next_share `curve' [aweight = weight] if won == 0
scalar left = _b[_cons]

* 5. The same jump in one regression, with errors clustered by district
regress next_share i.won##(`curve') [aweight = weight], vce(cluster district)
scalar b_next = _b[1.won]
scalar se_next = _se[1.won]
assert reldif(b_next, right - left) < 1e-6

* 6. Placebo: the seat cannot change the previous election
regress previous_share i.won##(`curve') [aweight = weight], vce(cluster district)
scalar b_previous = _b[1.won]
scalar se_previous = _se[1.won]

* 7. Every bandwidth and fit, so that the choice is visible
tempname all
tempfile table
postfile `all' str14 outcome bandwidth str9 fit double(estimate se) using `table'
post `all' ("next_share") (`bandwidth') ("`fit'") (b_next) (se_next)
post `all' ("previous_share") (`bandwidth') ("`fit'") (b_previous) (se_previous)
foreach f in linear quadratic {
    local curve = cond("`f'" == "linear", "c.margin", "c.margin c.margin#c.margin")
    foreach h in 5 10 20 {
        quietly replace weight = cond(abs(margin) < `h', 1 - abs(margin) / `h', .)
        quietly regress next_share i.won##(`curve') [aweight = weight], vce(cluster district)
        post `all' ("next_share") (`h') ("`f'") (_b[1.won]) (_se[1.won])
    }
}
postclose `all'

* 8. With the default choices, compare with the values from close-elections.R
if "`bandwidth'" == "10" & "`fit'" == "linear" {
    assert reldif(b_next, 5.61369083) < 1e-6 & reldif(se_next, 1.15806591) < 1e-6
    display as result "OK: Stata matches the expected values"
}
use `table', clear
list, noobs separator(2)
export delimited using "result-close-stata.csv", replace
