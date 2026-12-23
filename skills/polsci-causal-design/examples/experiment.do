* ------------------------------------------------------------
* Purpose:  field experiment on turnout. Precincts are drawn for
*           canvassing and only some voters open the door: effect of the
*           assignment (ITT), and of contact with an instrumental variable.
*           Official Stata only.
* Usage:    do experiment.do "folder with the csv files" [quantity] [inference] [adjust]
*           These are research choices. The first option is only a default:
*             quantity    itt | late (needs the exclusion restriction)
*             inference   cluster | randomization (2000 draws, fixed seed)
*             adjust      none | previous (turnout at the last election)
* Output:   result-experiment-stata.csv in the current directory
* ------------------------------------------------------------
version 16
clear all
set more off
args here quantity inference adjust
if "`here'" == "" local here "."
if "`quantity'" == "" local quantity "itt"
if "`inference'" == "" local inference "cluster"
if "`adjust'" == "" local adjust "none"
if !inlist("`quantity'", "itt", "late") | ///
   !inlist("`inference'", "cluster", "randomization") | ///
   !inlist("`adjust'", "none", "previous") {
    display as error "unknown option, see the top of experiment.do"
    exit 198
}
display as text "Research choices: quantity=`quantity' inference=`inference' adjust=`adjust'"

* 1. Data and design. Assignment was drawn by town, for whole precincts
import delimited using "`here'/canvass.csv", clear varnames(1) asdouble
isid voter
foreach v of varlist assigned contacted voted_before voted {
    assert inlist(`v', 0, 1)
}
bysort precinct (voter): assert assigned == assigned[1] & town == town[1]
local x i.town
if "`adjust'" == "previous" local x i.town voted_before

* 2. Was the treatment delivered, and does assignment predict the past?
tabulate assigned contacted, row
regress voted_before assigned i.town, vce(cluster precinct)

* 3. Raw comparison by contact. People who open the door differ from the others
regress voted contacted `x', vce(cluster precinct)
scalar b_raw = _b[contacted]
scalar se_raw = _se[contacted]

* 4. First stage, with its F
regress contacted assigned `x', vce(cluster precinct)
scalar b_first = _b[assigned]
scalar se_first = _se[assigned]
test assigned
scalar F = r(F)

* 5. Reduced form: the effect of assignment (ITT)
regress voted assigned `x', vce(cluster precinct)
scalar b_itt = _b[assigned]
scalar se_itt = _se[assigned]
scalar G = e(N_clust)

* 6. Reduced form / first stage, with the right standard error.
*    Two regressions by hand give the same coefficient and a wrong error.
ivregress 2sls voted (contacted = assigned) `x', vce(cluster precinct) small
scalar b_late = _b[contacted]
scalar se_late = _se[contacted]
assert reldif(b_late, b_itt / b_first) < 1e-8

* 7. Anderson-Rubin interval, valid also when the instrument is weak: all effects b
*    for which assignment does not predict voted - b * contacted
generate byte both = voted + contacted
quietly regress both assigned `x', vce(cluster precinct)
scalar cross = (_se[assigned]^2 - se_itt^2 - se_first^2) / 2
scalar q = invttail(G - 1, 0.025)^2
scalar A = b_first^2 - q * se_first^2
scalar B = -2 * (b_itt * b_first - q * cross)
scalar C = b_itt^2 - q * se_itt^2
if A > 0 {
    scalar ar_low = (-B - sqrt(B^2 - 4 * A * C)) / (2 * A)
    scalar ar_high = (-B + sqrt(B^2 - 4 * A * C)) / (2 * A)
    display as text "First-stage F: " as result %6.0f F ///
        as text "   Anderson-Rubin 95% interval: " as result %5.3f ar_low " to " %5.3f ar_high
}
else display as text "Instrument too weak: the Anderson-Rubin interval is not bounded"

* 8. Randomization inference: draw precincts again within each town, under the
*    hypothesis that canvassing changed no vote. Same test for ITT and LATE.
scalar p_value = 2 * ttail(G - 1, abs(b_`quantity' / se_`quantity'))
if "`inference'" == "randomization" {
    set seed 20261223
    bysort town precinct (voter): generate byte first = _n == 1
    bysort town: egen drawn = total(first * assigned)
    generate double u = .
    generate int order = .
    generate byte z = .
    local extreme 0
    forvalues i = 1/2000 {
        quietly {
            bysort precinct (voter): replace u = runiform() if _n == 1
            by precinct: replace u = u[1]
            bysort town (u precinct voter): replace order = sum(precinct != precinct[_n - 1])
            replace z = order <= drawn
            regress voted z `x'
        }
        if abs(_b[z]) >= abs(b_itt) - 1e-12 local ++extreme
    }
    scalar p_value = (1 + `extreme') / 2001
}
display as text _newline "Effect on turnout, `quantity': " as result %6.4f b_`quantity' ///
    as text " (SE " as result %6.4f se_`quantity' as text ", `inference' p = " as result %6.4f p_value as text ")"

if "`inference'" == "randomization" {
    * Another seed gives a slightly different p-value. More draws reduce the difference
    display as text "Simulation error of the p-value: " as result %6.4f sqrt(p_value * (1 - p_value) / 2000)
}

* 9. With the default controls, compare with the values from experiment.R
if "`adjust'" == "none" {
    assert reldif(b_itt, 0.0592105365) < 1e-6 & reldif(se_itt, 0.01771703201) < 1e-6
    assert reldif(b_late, 0.1140698102) < 1e-6 & reldif(se_late, 0.03382945811) < 1e-6
    if "`quantity'" == "itt" & "`inference'" == "cluster" assert reldif(p_value, 0.001447907994) < 1e-6
    assert reldif(ar_low, 0.04605824877) < 1e-6 & reldif(ar_high, 0.1815701588) < 1e-6
    display as result "OK: Stata matches the expected values"
}
clear
set obs 4
generate str8 step = word("raw first itt late", _n)
generate double estimate = .
generate double se = .
foreach s in raw first itt late {
    replace estimate = b_`s' if step == "`s'"
    replace se = se_`s' if step == "`s'"
}
list, noobs
export delimited using "result-experiment-stata.csv", replace
