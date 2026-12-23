# Causal design reference

The examples use base R and synthetic data. For research, prefer the maintained packages named below and record their versions.

## Staggered reforms

Two-way fixed effects can compare late adopters with early adopters that are already treated. If effects grow or differ by cohort, the coefficient can be far from the average effect. Callaway and Sant'Anna (2021) estimate one effect per cohort and period against untreated places, then average them.

- **Assumptions:** parallel trends between adopters and the comparison group, no anticipation beyond the stated periods, no spillovers, and adoption that is not reversed.
- **Comparison group:** never-treated places must be numerous and similar enough. Adding not-yet-treated places uses more data but also restricts some trends before treatment.
- **Horizons:** later effects rest only on early cohorts. A change across horizons can reflect a different mix of places. Report the cohorts behind each one.
- **Few clusters:** cluster-robust standard errors can be too small with few treated or untreated units. Consider randomization inference or a wild cluster bootstrap, and say what was used.
- **Evidence from the field:** Chiu et al. (2026) reanalyzed 49 political science studies. Robust estimators gave qualitatively similar but highly variable results, and many studies had little power once violations of parallel trends were considered.

```r
library(did)   # not run here
d$cohort <- ifelse(is.na(d$adopted), 0, d$adopted)
fit <- att_gt(yname = "turnout", tname = "year", idname = "region", gname = "cohort",
              data = d, control_group = "nevertreated", clustervars = "region")
aggte(fit, type = "group")
aggte(fit, type = "dynamic")
```

In `examples/reform.csv` the true average across cohorts is 2.11 points. The group-time estimate is 1.88 (SE 0.22) and two-way fixed effects give 1.50 (SE 0.24). The example's standard errors treat cohort sizes as fixed.

## Close elections

- **Assumption:** potential outcomes change smoothly at the cutoff. Parties must not be able to decide exactly which side of it they land on.
- **Unit:** one row per contest, from the viewpoint of one party or one randomly chosen candidate. If a district appears in several elections, cluster by district.
- **Running variable:** the margin that decides the seat. In proportional systems the margin for the last seat depends on the allocation formula and needs its own derivation.
- **Several cutoffs or rules:** check population thresholds and other rules that change at the same point.
- **Inference:** Stommes et al. (2023) find that published political science RDDs often use methods that make standard errors too small, and that most were underpowered for all but large effects. Use robust bias-corrected intervals (Calonico et al. 2014).

```r
library(rdrobust)   # not run here
fit <- rdrobust(y = d$next_share, x = d$margin, c = 0, cluster = d$district)
summary(fit)   # report the robust interval
library(rddensity)
summary(rddensity(d$margin, c = 0))
```

In `examples/close.csv` the true effect at the cutoff is 4 points. The example gives 5.6 (SE 1.2) with a bandwidth of 10 and a linear fit. The Python version of rdrobust gives the same linear and quadratic point estimates at that bandwidth. With its data-driven bandwidth the robust 95% interval is 3.1 to 7.8.

**Traits of the winner.** Marshall (2024) shows that comparing narrow winners with different traits does not isolate the trait: conditioning on a close race makes other characteristics differ too. Bertoli and Hazlett (2025) describe what remains identified, the effect on districts of electing one type of candidate instead of another. State the claim at that level.

## Conjoint experiments

- **Assumptions:** randomized attributes, no carryover between tasks, and no effect of profile order (Hainmueller et al. 2014). Inspect results by task and by position.
- **Marginal mean:** the share of times a profile with a level is chosen, averaged over the other attributes. With two profiles and a forced choice, 0.5 means no preference.
- **AMCE:** the average change in that share when an attribute moves from a reference level to another. State the reference level.
- **Majorities:** the AMCE combines the direction and strength of preferences. It corresponds to an effect on expected vote share, not to what most voters prefer (Bansak et al. 2023).
- **Subgroups:** Leeper et al. (2020) show that differences in conditional AMCEs change with the reference level, and recommend marginal means and an omnibus test.
- **Profile distribution:** the results average over the other attributes. De la Cuesta et al. (2022) show that a uniform distribution and a realistic one can give different answers, and propose designs and estimators for a target distribution (R package factorEx). Give a source for the target shares.
- **Excluded combinations:** if some profiles were ruled out, attributes are not independent. The example does not cover this case.

In `examples/conjoint.csv`, national experience raises support by 6.8 points (SE 2.3) when all profiles are equally likely. With the target distribution, where most candidates favor lower taxes, the estimate is -3.9 points (SE 3.6). The example weights both profiles in a task and assumes that attributes are independent in the target. Weights make the estimates less precise.

## Assumption-by-evidence matrix

| Assumption | Why it could fail here | Evidence for | Evidence against | Verdict |
|---|---|---|---|---|
| One row for each | A concrete political reason | Test, document or institutional rule | Same | Supported, uncertain or contradicted |

Institutional knowledge counts as evidence: who decided the timing of a reform, who counts the votes, who drew the profiles.

## Sources

- Bansak, Kirk, Jens Hainmueller, Daniel J. Hopkins, and Teppei Yamamoto. 2023. "Using Conjoint Experiments to Analyze Election Outcomes: The Essential Role of the Average Marginal Component Effect." *Political Analysis* 31(4): 500-518. https://doi.org/10.1017/pan.2022.16
- Bertoli, Andrew, and Chad Hazlett. 2025. "Seeing Like a District: Understanding What Close-Election Designs for Leader Characteristics Can and Cannot Tell Us." *Political Analysis* 33(4): 393-411. https://doi.org/10.1017/pan.2025.5
- Callaway, Brantly, and Pedro H. C. Sant'Anna. 2021. "Difference-in-Differences with Multiple Time Periods." *Journal of Econometrics* 225(2): 200-230.
- Calonico, Sebastian, Matias D. Cattaneo, and Rocio Titiunik. 2014. "Robust Nonparametric Confidence Intervals for Regression-Discontinuity Designs." *Econometrica* 82(6): 2295-2326.
- Chiu, Albert, Xingchen Lan, Ziyi Liu, and Yiqing Xu. 2026. "Causal Panel Analysis under Parallel Trends: Lessons from a Large Reanalysis Study." *American Political Science Review* 120(1): 245-266. https://doi.org/10.1017/S0003055425000243
- de la Cuesta, Brandon, Naoki Egami, and Kosuke Imai. 2022. "Improving the External Validity of Conjoint Analysis: The Essential Role of Profile Distribution." *Political Analysis* 30(1): 19-45. https://doi.org/10.1017/pan.2020.40
- Hainmueller, Jens, Daniel J. Hopkins, and Teppei Yamamoto. 2014. "Causal Inference in Conjoint Analysis: Understanding Multidimensional Choices via Stated Preference Experiments." *Political Analysis* 22(1): 1-30.
- Leeper, Thomas J., Sara B. Hobolt, and James Tilley. 2020. "Measuring Subgroup Preferences in Conjoint Experiments." *Political Analysis* 28(2): 207-221.
- Marshall, John. 2024. "Can Close Election Regression Discontinuity Designs Identify Effects of Winning Politician Characteristics?" *American Journal of Political Science*. https://doi.org/10.1111/ajps.12741
- Stommes, Drew, P. M. Aronow, and Fredrik Sävje. 2023. "On the Reliability of Published Findings Using the Regression Discontinuity Design in Political Science." https://arxiv.org/abs/2109.14526
