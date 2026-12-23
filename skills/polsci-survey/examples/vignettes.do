* ------------------------------------------------------------
* Purpose:  compare how much say people feel they have in politics when two
*           countries use the answer scale differently, with anchoring
*           vignettes. Official Stata only.
* Usage:    do vignettes.do "folder with the csv files" [above] [order]
*           These are research choices. The first option is only a default:
*             above   low | high (vignette used as the threshold)
*             order   exclude (leave out equal or reversed ratings) | bounds
* Assumes:  people use the same scale for themselves and for the vignettes
*           (response consistency), and understand each vignette in the same
*           way (vignette equivalence)
* Output:   result-vignettes-stata.csv in the current directory
* ------------------------------------------------------------
version 16
clear all
set more off
args here above order
if "`here'" == "" local here "."
if "`above'" == "" local above "low"
if "`order'" == "" local order "exclude"
if !inlist("`above'", "low", "high") | !inlist("`order'", "exclude", "bounds") {
    display as error "unknown option, see the top of vignettes.do"
    exit 198
}
display as text "Research choices: above=`above' order=`order'"

import delimited using "`here'/vignettes.csv", clear varnames(1) asdouble
isid id
foreach v of varlist self low high {
    assert inlist(`v', 1, 2, 3, 4, 5)
}
encode country, generate(group)
generate byte in_order = low < high

* 1. The same two people are described in both countries. Different average ratings
*    show a different use of the scale
tabstat low high in_order, by(country) statistics(mean)

* 2. Raw comparison
generate byte raw = self >= 3
mean raw, over(group)

* 3. Position relative to the vignettes, from 1 (below both) to 5 (above both). With
*    equal or reversed ratings several positions are possible (King et al. 2004)
generate byte first = cond(self < low, 1, cond(self == low, 2, ///
    cond(self > low & self < high, 3, cond(self == high, 4, 5))))
generate byte last = cond(self > high, 5, cond(self == high, 4, ///
    cond(self > low & self < high, 3, cond(self == low, 2, 1))))
assert first == last if in_order
local from = cond("`above'" == "low", 3, 5)
generate byte lowest = first >= `from'
generate byte highest = last >= `from'
local sample = cond("`order'" == "exclude", "if in_order", "")

* 4. Corrected comparison
tempname out
tempfile results
postfile `out' str10 country double(raw lowest se_lowest highest se_highest) n using `results'
levelsof group, local(groups)
foreach g of local groups {
    local name : label (group) `g'
    summarize raw if group == `g', meanonly
    local r = r(mean)
    local where = cond("`order'" == "exclude", "in_order & group == `g'", "group == `g'")
    regress lowest if `where', vce(robust)
    local l = _b[_cons]
    local sl = _se[_cons]
    regress highest if `where', vce(robust)
    post `out' ("`name'") (`r') (`l') (`sl') (_b[_cons]) (_se[_cons]) (e(N))
}
postclose `out'
regress lowest i.group `sample', vce(robust)

use `results', clear
list, noobs
* 5. With the default choices, compare with the values from vignettes.R
if "`above'" == "low" & "`order'" == "exclude" {
    assert reldif(lowest, 0.7314974182) < 1e-6 & reldif(se_lowest, 0.01840206816) < 1e-6 in 1
    assert reldif(lowest, 0.5954861111) < 1e-6 & reldif(se_lowest, 0.02046767983) < 1e-6 in 2
    display as result "OK: Stata matches the expected values"
}
export delimited using "result-vignettes-stata.csv", replace
