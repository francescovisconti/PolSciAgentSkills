* ------------------------------------------------------------
* Purpose:  the model of model.R in Stata, with the decisions that make
*           the two programs disagree written as options.
*           Official Stata only.
* Usage:    do model.do "folder with the csv files" [errors] [missing] [name]
*           These are research choices. The first option is only a default:
*             errors    nested (xtreg, fe) | all (regress with dummies) |
*                       robust | classic
*             missing   drop | as_high (the slip described in step 2)
*             name      text used in the names of the output files (stata)
* Output:   result-NAME-table.csv and result-NAME-sample.csv, to compare
*           with those of model.R by means of reconcile.R
* ------------------------------------------------------------
version 16
clear all
set more off
args here errors missing name
if "`here'" == "" local here "."
if "`errors'" == "" local errors "nested"
if "`missing'" == "" local missing "drop"
if "`name'" == "" local name "stata"
if !inlist("`errors'", "nested", "all", "robust", "classic") | !inlist("`missing'", "drop", "as_high") {
    display as error "unknown option, see the top of model.do"
    exit 198
}
display as text "Research choices: errors=`errors' missing=`missing'"

* 1. Read codes as text: "001" and 1 are different keys. Use double precision
import delimited using "`here'/panel.csv", clear varnames(1) stringcols(1) asdouble
isid municipality year
assert income >= 0 | income == -99
mvdecode income, mv(-99)

* 2. Missing is larger than any number, so income > 25 is true for missing income
if "`missing'" == "drop" generate byte high_income = income > 25 if !missing(income)
else generate byte high_income = income > 25
count if missing(income)

* 3. Same model, with the variance estimator that was asked for
encode municipality, generate(unit)
xtset unit year
if "`errors'" == "nested" xtreg turnout reform high_income i.year, fe vce(cluster unit)
if "`errors'" == "all" regress turnout reform high_income i.unit i.year, vce(cluster unit)
if "`errors'" == "robust" regress turnout reform high_income i.unit i.year, vce(robust)
if "`errors'" == "classic" regress turnout reform high_income i.unit i.year
generate byte used = e(sample)
matrix T = r(table)
local n = e(N)
quietly levelsof unit if used
local clusters = r(r)
quietly levelsof year if used
* Constant, two variables, municipality and year effects
local parameters = 1 + 2 + (`clusters' - 1) + (r(r) - 1)

* 4. The sample as the program used it, then the table
preserve
keep if used
sort municipality year
export delimited municipality year turnout reform high_income using "result-`name'-sample.csv", replace
restore
clear
set obs 2
generate str12 term = cond(_n == 1, "reform", "high_income")
foreach s in estimate se low high {
    generate double `s' = .
}
replace estimate = T[1, _n]
replace se = T[2, _n]
replace low = T[5, _n]
replace high = T[6, _n]
generate long n = `n'
generate long clusters = `clusters'
generate long parameters = `parameters'
format estimate se low high %21.0g
list, noobs

* 5. With the default choices, compare with the values from model.R
if "`errors'" == "nested" & "`missing'" == "drop" {
    assert reldif(estimate, 1.7009652417555) < 1e-8 & reldif(se, 0.49412152202477) < 1e-8 in 1
    assert reldif(estimate, 1.1582465880241) < 1e-8 & reldif(se, 0.37267961636305) < 1e-8 in 2
    display as result "OK: Stata matches the expected values"
}
export delimited using "result-`name'-table.csv", replace datafmt
