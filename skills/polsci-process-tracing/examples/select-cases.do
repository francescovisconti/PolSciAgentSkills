* ------------------------------------------------------------
* Purpose:  choose regions for a case study after a regression.
*           Official Stata only.
* Usage:    do select-cases.do "folder with the csv files" [purpose] [model]
*           These are research choices. The first option is only a default:
*             purpose   typical | deviant | influential | extreme_x | diverse
*             model     initial | with_closure (adds the variable that a
*                       deviant case suggested)
*           State the purpose before looking at the names.
*           select-cases.R also offers most similar pairs.
* Output:   result-cases-stata.csv in the current directory
* ------------------------------------------------------------
version 16
clear all
set more off
args here purpose model
if "`here'" == "" local here "."
if "`purpose'" == "" local purpose "typical"
if "`model'" == "" local model "initial"
if !inlist("`purpose'", "typical", "deviant", "influential", "extreme_x", "diverse") | ///
   !inlist("`model'", "initial", "with_closure") {
    display as error "unknown option, see the top of select-cases.do"
    exit 198
}
display as text "Research choices: purpose=`purpose' model=`model'"

import delimited using "`here'/regions.csv", clear varnames(1) asdouble
isid region
foreach v of varlist share unemployment foreign north plant_closure {
    assert !missing(`v')
}
local x unemployment foreign north
if "`model'" == "with_closure" local x `x' plant_closure

* 1. The estimate, and how far each region is from it
regress share `x'
predict double predicted if e(sample)
predict double residual if e(sample), rstandard
predict double cook if e(sample), cooksd
dfbeta unemployment, stub(dfbeta)
generate double distance = abs(residual)

* 2. Low and high values of the cause and of the outcome
foreach v in unemployment share {
    summarize `v', detail
    generate byte high_`v' = `v' > r(p50)
}

* 3. Cases for the stated purpose. Ties are broken by name
generate byte chosen = 0
if "`purpose'" == "typical" {
    * Well predicted, one with low and one with high unemployment: the mechanism
    bysort high_unemployment (distance region): replace chosen = _n == 1
}
if "`purpose'" == "diverse" {
    bysort high_unemployment high_share (distance region): replace chosen = _n == 1
}
if "`purpose'" == "deviant" {
    * Badly predicted: what does the model leave out?
    gsort -distance region
    replace chosen = _n <= 4
}
if "`purpose'" == "influential" {
    * Check the data of these regions before interpreting them
    gsort -cook region
    replace chosen = _n <= 4
}
if "`purpose'" == "extreme_x" {
    summarize unemployment, meanonly
    generate double far = abs(unemployment - r(mean))
    gsort -far region
    replace chosen = _n <= 2
}
sort region
list region share predicted residual cook dfbeta1 unemployment foreign north if chosen, noobs
display as text "Before the fieldwork, write what each case could show against the estimate"

* 4. Compare with the values from select-cases.R
if "`model'" == "initial" {
    assert reldif(residual, 2.711097809) < 1e-6 & reldif(cook, 0.1315664523) < 1e-6 & reldif(dfbeta1, -0.133672266) < 1e-5 if region == "R39"
    if "`purpose'" == "deviant" assert chosen == inlist(region, "R39", "R59", "R30", "R06")
    if "`purpose'" == "typical" assert chosen == inlist(region, "R77", "R21")
    display as result "OK: Stata matches the expected values"
}
keep if chosen
export delimited region share predicted residual cook dfbeta1 `x' using "result-cases-stata.csv", replace
