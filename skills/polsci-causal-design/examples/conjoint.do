* ------------------------------------------------------------
* Purpose:  forced-choice conjoint experiment on candidates.
*           Official Stata only.
* Usage:    do conjoint.do "folder with the csv files" [quantity] [profiles] [subgroups]
*           These are research choices. The first option is only a default:
*             quantity    means (marginal means) | effects (AMCE against the
*                         first level listed in profiles.csv)
*             profiles    design (as randomized) | target (shares in profiles.csv)
*             subgroups   none | group (marginal means only)
* Output:   result-conjoint-stata.csv in the current directory
* ------------------------------------------------------------
version 16
clear all
set more off
args here quantity profiles subgroups
if "`here'" == "" local here "."
if "`quantity'" == "" local quantity "means"
if "`profiles'" == "" local profiles "design"
if "`subgroups'" == "" local subgroups "none"
if !inlist("`quantity'", "means", "effects") | ///
   !inlist("`profiles'", "design", "target") | ///
   !inlist("`subgroups'", "none", "group") {
    display as error "unknown option, see the top of conjoint.do"
    exit 198
}
if "`quantity'" == "effects" & "`subgroups'" == "group" {
    display as error "differences between groups in AMCEs depend on the reference level, use marginal means"
    exit 198
}
display as text "Research choices: quantity=`quantity' profiles=`profiles' subgroups=`subgroups'"

* 1. Levels in the order of profiles.csv, with target share / design share
import delimited using "`here'/profiles.csv", clear varnames(1) asdouble
generate int row = _n
bysort attribute (row): generate byte code = _n
generate double ratio = target / design
levelsof attribute, local(attributes) clean
foreach a of local attributes {
    preserve
    keep if attribute == "`a'"
    count
    local n_`a' = r(N)
    forvalues i = 1/`n_`a'' {
        local `a'_`i' = level[`i']
    }
    keep level code ratio design
    rename (level code ratio design) (`a' code_`a' ratio_`a' design_`a')
    tempfile f_`a'
    save `f_`a''
    restore
}

* 2. One choice in each pair, and levels as frequent as the design says
import delimited using "`here'/conjoint.csv", clear varnames(1) asdouble
isid respondent task profile
bysort respondent task: assert _N == 2
bysort respondent task: egen byte chosen_once = total(chosen)
assert chosen_once == 1
foreach a of local attributes {
    merge m:1 `a' using `f_`a'', assert(match) nogenerate
    display as text "`a': observed share of each level and share in the design"
    tabstat design_`a', by(`a') statistics(count mean)
}

* 3. Marginal means or AMCE, one attribute at a time
encode group, generate(group_code)
tempname all
tempfile table
postfile `all' str10 group str12 attribute str20 level double(estimate se) respondents using `table'
levelsof group_code, local(groups)
if "`subgroups'" == "none" local groups 0
foreach g of local groups {
    local name "all"
    if `g' > 0 local name : label (group_code) `g'
    foreach a of local attributes {
        * Weight for the other attributes of this profile and for the whole opponent
        generate double weight = 1
        if "`profiles'" == "target" {
            generate double whole = 1
            foreach b of local attributes {
                quietly replace whole = whole * ratio_`b'
            }
            bysort respondent task (profile): replace weight = whole / ratio_`a' * whole[3 - _n]
            drop whole
        }
        if "`quantity'" == "means" {
            regress chosen ibn.code_`a' [aweight = weight] if `g' == 0 | group_code == `g', ///
                noconstant vce(cluster respondent)
        }
        else regress chosen i.code_`a' [aweight = weight], vce(cluster respondent)
        forvalues i = 1/`n_`a'' {
            if "`quantity'" == "effects" & `i' == 1 {
                post `all' ("`name'") ("`a'") ("``a'_`i'' (ref.)") (0) (.) (e(N_clust))
            }
            else post `all' ("`name'") ("`a'") ("``a'_`i''") (_b[`i'.code_`a']) (_se[`i'.code_`a']) (e(N_clust))
        }
        drop weight
    }
}
postclose `all'

* 4. Position on the screen should not matter
regress chosen if profile == 1, vce(cluster respondent)

* 5. With the default choices, compare with the values from conjoint.R
use `table', clear
if "`quantity'" == "means" & "`profiles'" == "design" & "`subgroups'" == "none" {
    assert reldif(estimate, 0.5078031212) < 1e-6 & reldif(se, 0.01333700071) < 1e-6 if level == "national"
    display as result "OK: Stata matches the expected values"
}
list, noobs sepby(group attribute)
export delimited using "result-conjoint-stata.csv", replace
