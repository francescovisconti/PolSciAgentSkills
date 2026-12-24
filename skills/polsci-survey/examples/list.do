* ------------------------------------------------------------
* Purpose:  list experiment: were voters offered a favor for their vote?
*           Official Stata only.
* Usage:    do list.do "folder with the csv files" [groups] [adjust]
*           These are research choices. The first option is only a default:
*             groups   none | area (urban and rural, with a test of the difference)
*             adjust   none | age (precision only, age was asked before the lists)
* Assumes:  the sensitive item does not change the answers to the others
*           (no design effect), and people count it truthfully (no liars)
* Output:   result-list-stata.csv in the current directory
* ------------------------------------------------------------
version 16
clear all
set more off
args here groups adjust
if "`here'" == "" local here "."
if "`groups'" == "" local groups "none"
if "`adjust'" == "" local adjust "none"
if !inlist("`groups'", "none", "area") | !inlist("`adjust'", "none", "age") {
    display as error "unknown option, see the top of list.do"
    exit 198
}
display as text "Research choices: groups=`groups' adjust=`adjust'"
local x
if "`adjust'" == "age" local x c.age

import delimited using "`here'/list.csv", clear varnames(1) asdouble
isid id
assert inlist(long_list, 0, 1) & inlist(direct, 0, 1)
assert inrange(items, 0, 4 + long_list) & items == int(items)
generate byte rural = area == "rural"

* 1. Were the two groups drawn at random? Age should be similar
tabstat age, by(long_list) statistics(mean sd n)

* 2. Floor and ceiling: people who count none or all of the other items reveal
*    their answer on the sensitive one
tabulate items long_list, column

* 3. No design effect: each implied share must be zero or more (Blair and Imai 2012)
forvalues j = 0/4 {
    quietly {
        count if long_list == 1
        local n1 = r(N)
        count if long_list == 0
        local n0 = r(N)
        count if long_list == 1 & items <= `j'
        local l = r(N) / `n1'
        count if long_list == 0 & items <= `j'
        local s = r(N) / `n0'
        count if long_list == 0 & items <= `j' - 1
        local before = r(N) / `n0'
    }
    display as text "`j' other items: adds the sensitive one " as result %7.4f `s' - `l' ///
        as text ", does not " as result %7.4f `l' - `before'
}

* 4. Difference in means, and the direct question for comparison
mean direct
regress items i.long_list `x', vce(robust)
scalar b_all = _b[1.long_list]
scalar se_all = _se[1.long_list]
if "`groups'" == "area" {
    forvalues r = 0/1 {
        regress items i.long_list `x' if rural == `r', vce(robust)
        scalar b_`r' = _b[1.long_list]
        scalar se_`r' = _se[1.long_list]
    }
    * Two groups differ only if the interaction says so
    if "`adjust'" == "age" regress items i.long_list##i.rural i.rural##c.age, vce(robust)
    else regress items i.long_list##i.rural, vce(robust)
    scalar b_gap = _b[1.long_list#1.rural]
    scalar se_gap = _se[1.long_list#1.rural]
}

* 5. With the default choices, compare with the values from list.R
if "`adjust'" == "none" {
    assert reldif(b_all, 0.2108333333) < 1e-6 & reldif(se_all, 0.03840632442) < 1e-6
    display as result "OK: Stata matches the expected values"
}
clear
local rows all
if "`groups'" == "area" local rows all 0 1 gap
local n : word count `rows'
set obs `n'
generate str8 group = ""
generate double estimate = .
generate double se = .
local i 0
foreach r of local rows {
    local ++i
    replace group = cond("`r'" == "0", "urban", cond("`r'" == "1", "rural", "`r'")) in `i'
    replace estimate = b_`r' in `i'
    replace se = se_`r' in `i'
}
list, noobs
export delimited using "result-list-stata.csv", replace
