* ------------------------------------------------------------
* Purpose:  effect of attending a public meeting on trust in local
*           government, from observational data. Official Stata only.
* Usage:    do controls.do "folder with the csv files" [estimand] [estimator] [controls]
*           These are research choices. The first option is only a default:
*             estimand    ate | att
*             estimator   adjustment | weighting | regression
*             controls    confounders | and_predictors
* Roles:    the reason for each control is in roles.csv. It is a claim
*           about the world, and no command below can check it.
* Output:   result-controls-stata.csv in the current directory
* ------------------------------------------------------------
version 16
clear all
set more off
args here estimand estimator controls
if "`here'" == "" local here "."
if "`estimand'" == "" local estimand "ate"
if "`estimator'" == "" local estimator "adjustment"
if "`controls'" == "" local controls "confounders"
if !inlist("`estimand'", "ate", "att") | ///
   !inlist("`estimator'", "adjustment", "weighting", "regression") | ///
   !inlist("`controls'", "confounders", "and_predictors") {
    display as error "unknown option, see the top of controls.do"
    exit 198
}
display as text "Research choices: estimand=`estimand' estimator=`estimator' controls=`controls'"
if "`estimator'" == "regression" ///
    display as text "One regression slope is a weighted average of effects, not the `estimand' in general"

* 1. Take the controls from the roles declared by the researcher
import delimited using "`here'/roles.csv", clear varnames(1) asdouble
isid variable
assert inlist(role, "confounder", "predictor", "instrument", "mediator", "collider")
assert !missing(reason)
assert measured == "before" if inlist(role, "confounder", "predictor", "instrument")
levelsof variable if role == "confounder", local(confounders) clean
levelsof variable if role == "predictor", local(predictors) clean
local used `confounders'
if "`controls'" == "and_predictors" local used `confounders' `predictors'

import delimited using "`here'/meetings.csv", clear varnames(1) asdouble
isid id
assert inlist(attended, 0, 1)
foreach v of varlist _all {
    assert !missing(`v')
}

* 2. What each kind of control does to the coefficient of attended
*    Read only that coefficient. The others answer different questions,
*    each of which would need its own diagram and controls.
regress trust attended, vce(robust)
estimates store none
regress trust attended interest age, vce(robust)
estimates store confounders
regress trust attended interest age services, vce(robust)
estimates store predictor
regress trust attended interest age distance, vce(robust)
estimates store instrument
regress trust attended interest age knowledge, vce(robust)
estimates store mediator
regress trust attended interest age newsletter, vce(robust)
estimates store collider
estimates table none confounders predictor instrument mediator collider, ///
    keep(attended) b(%6.2f) se(%6.2f)

* 3. Same assumption, other estimators
local stata_estimand = cond("`estimand'" == "ate", "ate", "atet")
teffects ipw (trust) (attended `used'), `stata_estimand'
* Balance on the variables used. It says nothing about the variables left out.
tebalance summarize
scalar b_weighting = _b[`=upper("`stata_estimand'")':r1vs0.attended]
scalar se_weighting = _se[`=upper("`stata_estimand'")':r1vs0.attended]
* Overlap: both groups need people with similar probabilities of attending
predict double p, ps tlevel(1)
tabstat p, by(attended) statistics(min p5 p50 p95 max)
teffects ra (trust `used') (attended), `stata_estimand'
scalar b_adjustment = _b[`=upper("`stata_estimand'")':r1vs0.attended]
scalar se_adjustment = _se[`=upper("`stata_estimand'")':r1vs0.attended]
regress trust attended `used', vce(robust)
scalar b_regression = _b[attended]
scalar se_regression = _se[attended]

* 4. Robustness value (Cinelli and Hazlett 2020): share of the remaining variation
*    in both attendance and trust that an unmeasured confounder must explain to
*    bring the regression estimate to zero. Uses conventional standard errors.
quietly regress trust attended `used'
scalar f2 = (_b[attended] / _se[attended])^2 / e(df_r)
scalar robustness = (sqrt(f2^2 + 4 * f2) - f2) / 2
display as text "Robustness value: " as result %5.3f robustness

display as text _newline "Effect of attending on trust (0-100): " as result %5.2f b_`estimator' ///
    as text " (SE " as result %4.2f se_`estimator' as text ")"

* 5. With the default choices, compare with the values from controls.R
if "`estimand'" == "ate" & "`controls'" == "confounders" {
    assert reldif(b_adjustment, 4.549256633) < 1e-6 & reldif(se_adjustment, 0.6215734608) < 1e-4
    assert reldif(b_weighting, 4.613945684) < 1e-6 & reldif(se_weighting, 0.6461620282) < 1e-4
    assert reldif(b_regression, 5.246475632) < 1e-6 & reldif(se_regression, 0.5787325942) < 1e-6
    assert reldif(robustness, 0.2144110741) < 1e-6
    display as result "OK: Stata matches the expected values"
}
clear
set obs 3
generate str12 estimator = word("adjustment weighting regression", _n)
generate str8 estimand = cond(estimator == "regression", "weighted", "`estimand'")
generate double estimate = .
generate double se = .
foreach e in adjustment weighting regression {
    replace estimate = b_`e' if estimator == "`e'"
    replace se = se_`e' if estimator == "`e'"
}
list, noobs
export delimited using "result-controls-stata.csv", replace
