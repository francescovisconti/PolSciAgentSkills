* ------------------------------------------------------------
* Purpose:  effect of a reform adopted by regions in different years.
*           Official Stata only.
* Usage:    do staggered.do "folder with the csv files" [control] [anticipation] [summary]
*           These are research choices. The first option is only a default:
*             control        never | not_yet
*             anticipation   0 | 1 (years before adoption that may be affected)
*             summary        cohorts | observations
*           For research, consider the community command csdid or, from
*           Stata 18, the official xthdidregress.
* Output:   result-staggered-stata.csv in the current directory
* ------------------------------------------------------------
version 16
clear all
set more off
args here control anticipation summary
if "`here'" == "" local here "."
if "`control'" == "" local control "never"
if "`anticipation'" == "" local anticipation "0"
if "`summary'" == "" local summary "cohorts"
if !inlist("`control'", "never", "not_yet") | ///
   !inlist("`anticipation'", "0", "1") | ///
   !inlist("`summary'", "cohorts", "observations") {
    display as error "unknown option, see the top of staggered.do"
    exit 198
}
display as text "Research choices: control=`control' anticipation=`anticipation' summary=`summary'"

* 1. Balanced panel, one adoption year for each region
import delimited using "`here'/reform.csv", clear varnames(1) asdouble
destring adopted, replace force
xtset region year
assert !missing(turnout)
bysort region (year): assert adopted == adopted[1] & year == year[1] + _n - 1
by region: generate int years = _N
summarize years, meanonly
assert r(min) == r(max)

* 2. Two-way fixed effects, for comparison. With adoption at different times it also
*    compares new adopters with regions that already have the reform.
generate byte treated = year >= adopted & !missing(adopted)
xtreg turnout treated i.year, fe vce(cluster region)
regress turnout treated i.region i.year, vce(cluster region)
scalar b_twfe = _b[treated]
scalar se_twfe = _se[treated]

* 3. One effect for each cohort and year: change since the last unaffected year among
*    adopters, minus the same change among the comparison regions
levelsof adopted, local(cohorts)
levelsof year, local(calendar)
keep region year adopted turnout
reshape wide turnout, i(region) j(year)
generate double cohort = cond(missing(adopted), 9999, adopted)
if "`control'" == "never" {
    count if cohort == 9999
    assert r(N) > 0
}
tempname cells
tempfile table
postfile `cells' cohort year event double(att) treated controls using `table'
local k 0
foreach g of local cohorts {
    local base = `g' - 1 - `anticipation'
    foreach t of local calendar {
        if `t' == `base' continue
        quietly {
            if "`control'" == "never" generate byte comparison = cohort == 9999
            else generate byte comparison = cohort > max(`t', `base') + `anticipation' & cohort != `g'
            generate byte adopter = cohort == `g'
            generate double change = turnout`t' - turnout`base'
            count if comparison
            local n0 = r(N)
            if `n0' > 0 {
                regress change adopter if adopter | comparison, vce(robust)
                local att = _b[adopter]
                count if adopter
                local n1 = r(N)
                * Contribution of each region to the sampling error of this effect
                local ++k
                predict double e, residuals
                generate double psi`k' = cond(adopter, e / `n1', cond(comparison, -e / `n0', 0))
                post `cells' (`g') (`t') (`t' - `g') (`att') (`n1') (`n0')
                drop e
            }
            drop comparison adopter change
        }
    }
}
postclose `cells'
keep region psi*
tempfile errors
save `errors'

* 4. Weights for the average effect after adoption, and for each event year
use `table', clear
generate byte after = event >= 0
bysort cohort: egen int after_years = total(after)
sort cohort year
generate double w = treated * after
if "`summary'" == "cohorts" replace w = w / after_years
summarize w, meanonly
replace w = w / r(sum)
list cohort year event att treated controls, noobs sepby(cohort)
levelsof event, local(events)
tempname out
tempfile averages
postfile `out' str10 estimator event double(estimate se) cohorts treated using `averages'
foreach e in all `events' {
    preserve
    if "`e'" != "all" {
        replace w = treated * (event == `e')
        summarize w, meanonly
        replace w = w / r(sum)
    }
    generate double part = w * att
    summarize part, meanonly
    local estimate = r(sum)
    count if w > 0
    local n = r(N)
    summarize treated if w > 0, meanonly
    local regions = r(sum)
    forvalues i = 1/`k' {
        local w`i' = w[`i']
    }
    use `errors', clear
    generate double psi = 0
    forvalues i = 1/`k' {
        replace psi = psi + `w`i'' * psi`i'
    }
    generate double square = psi^2
    summarize square, meanonly
    local se = sqrt(r(sum))
    restore
    if "`e'" == "all" {
        scalar b_main = `estimate'
        scalar se_main = `se'
        post `out' ("average") (.) (`estimate') (`se') (.) (.)
    }
    else post `out' ("event") (`e') (`estimate') (`se') (`n') (`regions')
}
post `out' ("two-way FE") (.) (b_twfe) (se_twfe) (.) (.)
postclose `out'

* 5. With the default choices, compare with the values from staggered.R
if "`control'" == "never" & "`anticipation'" == "0" & "`summary'" == "cohorts" {
    assert reldif(b_main, 1.87601481) < 1e-6 & reldif(se_main, 0.2209026584) < 1e-6
    assert reldif(b_twfe, 1.49764070) < 1e-6 & reldif(se_twfe, 0.24417177) < 1e-6
    display as result "OK: Stata matches the expected values"
}
use `averages', clear
display as text "Negative event years are placebo tests"
list, noobs sepby(estimator)
export delimited using "result-staggered-stata.csv", replace
