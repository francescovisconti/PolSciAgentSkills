# Case selection and process tracing reference

The examples use base R, official Stata commands and synthetic data.

## Choosing cases after a regression

Lieberman (2005) proposes nested analysis. If the regression is convincing, study cases that it predicts well, to test the mechanism. If it is not, study cases on and off the line, to build a better model. The choice relies on the regression, so its errors pass into the choice of cases (Rohlfing 2008).

```r
fit <- lm(share ~ unemployment + foreign + north, data = d)
d$residual <- rstandard(fit)
d$cook <- cooks.distance(fit)
d$dfbeta <- dfbetas(fit)[, "unemployment"]
```

```stata
regress share unemployment foreign north
predict double residual if e(sample), rstandard
predict double cook if e(sample), cooksd
dfbeta unemployment
```

- Use the estimation sample only. Outside it, a residual describes a case that did not inform the model.
- A typical case can show that the mechanism operates. It is a poor place to discover an omitted variable.
- Cases with unusual influence need a data check before an interpretation.
- With few cases, regression diagnostics mean little. Choose on theoretical grounds and say so.
- Seawright and Gerring (2008) describe each type of case and its uses.

In `examples/regions.csv` a party gains votes with unemployment, and 14 of 80 regions also had a large plant closure that the model leaves out. All four regions with the largest residuals had one. Adding the variable raises the R2 from 0.50 to 0.81. In real research the closure would be a new hypothesis to test on other data.

## Source ledger

| Field | Content |
|---|---|
| `id`, `date` | Identifier, and date of the event. Add the date of the source if different |
| `observation` | What the source shows, without interpretation |
| `source` | Archive, box, page, interview number or link, precise enough to find it again |
| `origin` | First origin of the information. Two sources with the same origin are one account |
| `p_first_low`, `p_first_high` | How expected it is if the first mechanism is true, as a range |
| `p_rival_low`, `p_rival_high` | The same if the rival is true |
| `why` | Reason for the judgment, including the interests of the source |

## Explicit probabilities

The four tests describe two quantities: how expected the evidence is under one mechanism, and how expected under the other (Collier 2011). Their ratio says how far the evidence should move a reader. Fairfield and Charman (2017) give guidelines for making this explicit, and warn about its limits.

- Give ranges, and show the conclusion at both ends and for several starting points.
- The final probability assumes that exactly one of the two mechanisms is true. Zaks (2017) shows that rivals can also be compatible or overlapping. In that case report the evidence for each and do not compute it.
- Accounts must be independent given the mechanism. Otherwise the evidence is counted more than once.
- Numbers make a judgment open to criticism. They do not make it objective.

In `examples/evidence.csv` a newspaper repeats what an organizer said in an interview, so both have the same origin. Starting from even odds, the probability of the first mechanism is at least 0.77 when the account counts once and at least 0.84 when it counts twice. The upper end is close to 1 in both cases, which shows how much depends on the ranges.

## Sources

- Collier, David. 2011. "Understanding Process Tracing." *PS: Political Science & Politics* 44(4): 823-830.
- Fairfield, Tasha, and Andrew E. Charman. 2017. "Explicit Bayesian Analysis for Process Tracing: Guidelines, Opportunities, and Caveats." *Political Analysis* 25(3): 363-380.
- Lieberman, Evan S. 2005. "Nested Analysis as a Mixed-Method Strategy for Comparative Research." *American Political Science Review* 99(3): 435-452.
- Rohlfing, Ingo. 2008. "What You See and What You Get: Pitfalls and Principles of Nested Analysis in Comparative Research." *Comparative Political Studies* 41(11): 1492-1514.
- Seawright, Jason. 2016. "The Case for Selecting Cases That Are Deviant or Extreme on the Independent Variable." *Sociological Methods & Research* 45(3): 493-525.
- Seawright, Jason, and John Gerring. 2008. "Case Selection Techniques in Case Study Research: A Menu of Qualitative and Quantitative Options." *Political Research Quarterly* 61(2): 294-308. https://doi.org/10.1177/1065912907313077
- Zaks, Sherry. 2017. "Relationships Among Rivals (RAR): A Framework for Analyzing Contending Hypotheses in Process Tracing." *Political Analysis* 25(3): 344-362. https://doi.org/10.1017/pan.2017.12
