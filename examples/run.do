version 16
clear
import delimited using "examples/votes.csv", clear
isid district year
assert !missing(registered,ballots,valid,party_a)
assert registered >= ballots & ballots >= valid & valid >= party_a & party_a >= 0 & valid > 0
collapse (sum) registered ballots valid party_a, by(year)
generate double turnout=100*ballots/registered
generate double share=100*party_a/valid
keep year turnout share
format turnout share %18.12f
list
export delimited using "result-stata.csv", replace datafmt
