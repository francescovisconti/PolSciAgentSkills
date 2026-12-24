* ------------------------------------------------------------
* Purpose:  compare a survey item across two waves and two countries,
*           with weights, strata and PSUs. Official Stata only.
* Usage:    do compare.do "folder with the csv files" [outcome] [dontknow]
*           These are research choices. The first option is only a default:
*             outcome    share (scoring 6 to 10) | mean
*             dontknow   exclude | denominator (counts as not scoring 6 to 10)
*           compare.R also offers averages across countries.
* Output:   result-survey-stata.csv in the current directory
* ------------------------------------------------------------
version 16
clear all
set more off
args here outcome dontknow
if "`here'" == "" local here "."
if "`outcome'" == "" local outcome "share"
if "`dontknow'" == "" local dontknow "exclude"
if !inlist("`outcome'", "share", "mean") | !inlist("`dontknow'", "exclude", "denominator") {
    display as error "unknown option, see the top of compare.do"
    exit 198
}
if "`outcome'" == "mean" & "`dontknow'" == "denominator" {
    display as error "a mean cannot include don't know answers"
    exit 198
}
display as text "Research choices: outcome=`outcome' dontknow=`dontknow'"

* 1. Codebook: one row for each item and wave
import delimited using "`here'/codebook.csv", clear varnames(1) asdouble
isid item wave
levelsof item, local(items) clean
bysort item: egen byte all_comparable = min(comparable == "yes")
keep item wave min max reversed refusal dont_know no_answer not_asked all_comparable
tempfile codebook
save `codebook'

* 2. Survey and design. PSU and stratum codes repeat across countries and waves
import delimited using "`here'/survey.csv", clear varnames(1) asdouble
isid country wave id
assert pspwght > 0 & !missing(pspwght, stratum, psu)
egen long strata = group(country wave stratum)
egen long cluster = group(country wave stratum psu)
svyset cluster [pweight = pspwght], strata(strata) vce(linearized) singleunit(missing)

tempname out
tempfile results
postfile `out' str20 item str10 country wave asked n_used double(unweighted estimate se) comparable using `results'
foreach item of local items {
    preserve
    generate str20 item = "`item'"
    merge m:1 item wave using `codebook', keep(match master)
    assert _merge == 3
    * 3. One direction for every wave, and a reason for each missing answer
    generate byte valid = inrange(`item', min, max)
    assert valid | inlist(`item', refusal, dont_know, no_answer, not_asked)
    generate double value = cond(reversed == "yes", min + max - `item', `item') if valid
    generate byte used = valid
    generate double y = value
    if "`outcome'" == "share" {
        replace y = 100 * (value >= 6) if valid
        if "`dontknow'" == "denominator" {
            replace used = 1 if `item' == dont_know
            replace y = 0 if `item' == dont_know
        }
    }
    tabulate country wave if `item' == dont_know
    * 4. Estimates for a subpopulation: nobody is deleted from the design
    levelsof country, local(countries) clean
    levelsof wave, local(waves)
    foreach c of local countries {
        foreach w of local waves {
            generate byte domain = used & country == "`c'" & wave == `w'
            count if country == "`c'" & wave == `w' & `item' != not_asked
            local asked = r(N)
            summarize y if domain, meanonly
            local raw = r(mean)
            local n = r(N)
            svy, subpop(domain): mean y
            local ok = all_comparable[1]
            post `out' ("`item'") ("`c'") (`w') (`asked') (`n') (`raw') (_b[y]) (_se[y]) (`ok')
            drop domain
        }
    }
    restore
}
postclose `out'

* 5. Change between waves, only for comparable items. The waves are separate samples,
*    so the variances add
use `results', clear
bysort item country (wave): generate double change = estimate[_N] - estimate[1] if comparable & _n == _N
by item country: generate double se_change = sqrt(se[_N]^2 + se[1]^2) if comparable & _n == _N
list item country wave n_used estimate se change se_change, noobs sepby(item) abbreviate(12)

* 6. With the default choices, compare with the values from compare.R
if "`outcome'" == "share" & "`dontknow'" == "exclude" {
    assert reldif(estimate, 39.86087413) < 1e-6 & reldif(se, 7.88879484) < 1e-6 if item == "trust" & country == "X" & wave == 1
    assert reldif(estimate, 49.71520716) < 1e-6 & reldif(se, 10.15368512) < 1e-6 if item == "trust" & country == "Y" & wave == 2
    display as result "OK: Stata matches the expected values"
}
export delimited using "result-survey-stata.csv", replace
