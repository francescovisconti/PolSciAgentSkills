* ------------------------------------------------------------
* Purpose:  can two countries be compared on trust in institutions?
*           Reliability, confirmatory factor analysis, invariance.
*           Official Stata only.
* Usage:    do measure.do "folder with the csv files" [factors] [rule] [free]
*           These are research choices. The first option is only a default:
*             factors   two | one
*             rule      cfi (falls by more than 0.01) | lrtest (p < 0.05)
*             free      none | name of the item whose intercept may differ
*           Fit cutoffs are conventions, not tests. Freeing an item needs a
*           substantive reason, and doing it on the same data is exploration.
* Output:   result-measure-stata.csv in the current directory
* ------------------------------------------------------------
version 16
clear all
set more off
args here factors rule free
if "`here'" == "" local here "."
if "`factors'" == "" local factors "two"
if "`rule'" == "" local rule "cfi"
if "`free'" == "" local free "none"
local items parliament parties politicians courts police civil_service
local known : list free in items
if !inlist("`factors'", "two", "one") | !inlist("`rule'", "cfi", "lrtest") | ///
   !("`free'" == "none" | `known') {
    display as error "unknown option, see the top of measure.do"
    exit 198
}
display as text "Research choices: factors=`factors' rule=`rule' free=`free'"

import delimited using "`here'/institutions.csv", clear varnames(1) asdouble
isid id
foreach v of local items {
    assert inrange(`v', 0, 10)
}
encode country, generate(group)

* 1. A high alpha does not show that there is one dimension
alpha `items', item label asis
factor `items', pcf

* 2. One or two factors, both countries together
local one (Trust -> `items')
local two (Rep -> parliament parties politicians) (Enf -> courts police civil_service)
sem `one'
estat gof, stats(all)
scalar cfi_one = r(cfi)
sem `two'
estat gof, stats(all)
scalar cfi_two = r(cfi)
* Correlation between the factors and standardized loadings
sem, standardized
* What a freer model would gain. Change it only for a reason stated in words
estat mindices

* 3. Invariance across countries. Always write ginvariant(): by default sem already
*    sets loadings and intercepts equal across groups
local model ``factors''
* With free intercepts the factor means are not identified: fix them at zero in both groups
local zero means(1: Rep@0 Enf@0) means(2: Rep@0 Enf@0)
if "`factors'" == "one" local zero means(1: Trust@0) means(2: Trust@0)
sem `model', group(group) ginvariant(none) `zero'
estat gof, stats(all)
estimates store configural
scalar chi2_1 = e(chi2_ms)
scalar df_1 = e(df_ms)
scalar cfi_1 = r(cfi)
scalar rmsea_1 = r(rmsea)

sem `model', group(group) ginvariant(mcoef) `zero'
estat gof, stats(all)
estimates store metric
scalar chi2_2 = e(chi2_ms)
scalar df_2 = e(df_ms)
scalar cfi_2 = r(cfi)
scalar rmsea_2 = r(rmsea)

if "`free'" == "none" {
    sem `model', group(group) ginvariant(mcoef mcons)
}
else {
    * Equal intercepts by name, except for the item that may differ
    local intercepts
    foreach v of local items {
        if "`v'" != "`free'" local intercepts `intercepts' (`v' <- _cons@c_`v')
    }
    if "`factors'" == "two" local means means(1: Rep@0 Enf@0) means(2: Rep Enf)
    else local means means(1: Trust@0) means(2: Trust)
    sem `model' `intercepts', group(group) ginvariant(mcoef) `means'
}
estat gof, stats(all)
estimates store scalar_level
scalar chi2_3 = e(chi2_ms)
scalar df_3 = e(df_ms)
scalar cfi_3 = r(cfi)
scalar rmsea_3 = r(rmsea)
if "`free'" == "none" estat ginvariant
lrtest configural metric
lrtest metric scalar_level

* 4. Difference between countries in the average of the items
generate double index_rep = (parliament + parties + politicians) / 3
generate double index_enf = (courts + police + civil_service) / 3
regress index_rep i.group
regress index_enf i.group

* 5. Verdict under the chosen rule
clear
set obs 3
generate str10 level = word("configural metric scalar", _n)
foreach s in chi2 df cfi rmsea {
    generate double `s' = .
    forvalues i = 1/3 {
        replace `s' = `s'_`i' in `i'
    }
}
generate double lr_p = chi2tail(df - df[_n - 1], chi2 - chi2[_n - 1]) if _n > 1
generate double cfi_change = cfi - cfi[_n - 1]
generate byte holds = cfi >= 0.90 & rmsea <= 0.08 if _n == 1
if "`rule'" == "cfi" replace holds = cfi_change >= -0.01 if _n > 1
else replace holds = lr_p >= 0.05 if _n > 1
list, noobs
if !holds[1] display as result "Verdict: the factor structure does not fit, so there is nothing to compare"
else if !holds[2] display as result "Verdict: neither relationships nor means can be compared"
else if !holds[3] display as result "Verdict: relationships can be compared, means cannot"
else display as result "Verdict: relationships and means can be compared"

* 6. With two factors and no free item, compare with the values from measure.R
if "`factors'" == "two" & "`free'" == "none" {
    assert reldif(chi2, 16.72938105) < 1e-4 & df == 16 in 1
    assert reldif(chi2, 19.38339959) < 1e-4 & df == 20 in 2
    assert reldif(chi2, 194.6770166) < 1e-4 & df == 24 & reldif(cfi, 0.9524745493) < 1e-4 in 3
    display as result "OK: Stata matches the expected values"
}
export delimited using "result-measure-stata.csv", replace
