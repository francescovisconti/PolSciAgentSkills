* ------------------------------------------------------------
* Purpose:  validate labels from a language model against human coders,
*           and correct a comparison between parties for the errors that
*           remain. Official Stata only. No model is called.
* Usage:    do validate.do "folder with the csv files" [category] [estimate] [reference]
*           These are research choices. The first option is only a default:
*             category    immigration | economy | welfare | other
*             estimate    corrected | human | model
*             reference   agreed | coder_a | coder_b
* Output:   result-shares-stata.csv in the current directory
* ------------------------------------------------------------
version 16
clear all
set more off
args here category estimate reference
if "`here'" == "" local here "."
if "`category'" == "" local category "immigration"
if "`estimate'" == "" local estimate "corrected"
if "`reference'" == "" local reference "agreed"
if !inlist("`category'", "immigration", "economy", "welfare", "other") | ///
   !inlist("`estimate'", "corrected", "human", "model") | ///
   !inlist("`reference'", "agreed", "coder_a", "coder_b") {
    display as error "unknown option, see the top of validate.do"
    exit 198
}
display as text "Research choices: category=`category' estimate=`estimate' reference=`reference'"

* 1. The evaluation sample must be separate, drawn with known probabilities
import delimited using "`here'/labels.csv", clear varnames(1) asdouble
generate long row = _n
isid speech sentence
bysort speech (row): assert split == split[1]
assert sampled == 0 if split == "development"
keep if split == "evaluation"
assert probability > 0 & probability <= 1
foreach v in model coder_a coder_b agreed {
    assert inlist(`v', "immigration", "economy", "welfare", "other") if sampled | "`v'" == "model"
}
assert agreed == coder_a if sampled & coder_a == coder_b
encode party, generate(party_code)
summarize party_code, meanonly
assert r(max) == 2

* 2. Agreement between coders: Krippendorff's alpha, nominal, two coders
quietly count if sampled
local n = 2 * r(N)
quietly count if sampled & coder_a != coder_b
local disagree = r(N)
local squares 0
foreach k in immigration economy welfare other {
    quietly count if sampled & coder_a == "`k'"
    local c = r(N)
    quietly count if sampled & coder_b == "`k'"
    local c = `c' + r(N)
    local squares = `squares' + `c'^2
}
scalar alpha = 1 - (`n' - 1) * 2 * `disagree' / (`n'^2 - `squares')
display as text "Krippendorff's alpha: " as result %5.3f alpha

* 3. Precision and recall for the corpus, weighted by the sampling probabilities
generate double weight = 1 / probability
generate byte human = `reference' == "`category'" if sampled
generate byte machine = model == "`category'"
quietly summarize human [aweight = weight] if machine
display as text "Precision: " as result %5.3f r(mean)
quietly summarize machine [aweight = weight] if human == 1
display as text "Recall:    " as result %5.3f r(mean)

* 4. Corrected outcome (Egami et al. 2023): predict the human label from the model
*    label with the other folds, then add the error found in the human sample
sort row
generate long first_row = row
bysort speech (row): replace first_row = row[1]
egen long order = group(first_row)
generate byte fold = mod(order, 5)
egen int cell = group(party model)
generate double wy = cond(sampled, weight * human, 0)
generate double ws = cond(sampled, weight, 0)
bysort cell: egen double cell_y = total(wy)
by cell: egen double cell_w = total(ws)
bysort cell fold: egen double part_y = total(wy)
by cell fold: egen double part_w = total(ws)
bysort fold: egen double fold_y = total(wy)
by fold: egen double fold_w = total(ws)
egen double all_y = total(wy)
egen double all_w = total(ws)
generate double predicted = (cell_y - part_y) / (cell_w - part_w) if cell_w - part_w > 1e-9
replace predicted = (all_y - fold_y) / (all_w - fold_w) if missing(predicted)
generate double y_corrected = 100 * (predicted + cond(sampled, (human - predicted) * weight, 0))
generate double y_human = 100 * human
generate double y_model = 100 * machine
generate double w_corrected = 1
generate double w_model = 1
generate double w_human = weight

* 5. Difference between the parties under each estimate, clustered by speech
tempname out
tempfile table
postfile `out' str10 estimate double(first se_first second se_second difference se) using `table'
foreach e in corrected human model {
    mean y_`e' [pweight = w_`e'], over(party_code) vce(cluster speech)
    matrix b = e(b)
    matrix V = e(V)
    post `out' ("`e'") (b[1, 1]) (sqrt(V[1, 1])) (b[1, 2]) (sqrt(V[2, 2])) ///
        (b[1, 2] - b[1, 1]) (sqrt(V[1, 1] + V[2, 2] - 2 * V[1, 2]))
}
postclose `out'
local name1 : label (party_code) 1
local name2 : label (party_code) 2
use `table', clear
display as text "Sentences on `category', percent. First: `name1'. Second: `name2'"
list, noobs
display as text "Estimate chosen: `estimate'"
list if estimate == "`estimate'", noobs

* 6. With the default category and reference, compare with the values from validate.R
if "`category'" == "immigration" & "`reference'" == "agreed" {
    assert reldif(difference, 2.45972272) < 1e-6 & reldif(se, 2.99781965) < 1e-6 if estimate == "corrected"
    assert reldif(difference, 2.25077161) < 1e-6 & reldif(se, 3.20514438) < 1e-6 if estimate == "human"
    assert reldif(difference, 11.25) < 1e-6 & reldif(se, 1.94319354) < 1e-6 if estimate == "model"
    display as result "OK: Stata matches the expected values"
}
export delimited using "result-shares-stata.csv", replace
