# Causal design reference

The examples use base R, official Stata commands and synthetic data. For research, prefer the maintained packages named below and record their versions.

## Selection on observables

- **Assumption:** among people with the same values of the controls, treatment is as good as random. It cannot be tested. It is equivalent to saying that the diagram contains every common cause.
- **One coefficient:** Keele et al. (2020) show that reading several coefficients of one regression as effects needs a separate identification argument for each. Westreich and Greenland (2013) call the mistake the Table 2 fallacy.
- **Consequences of treatment:** controlling for them, or dropping cases because of them, biases even a randomized experiment (Montgomery et al. 2018).
- **Good and bad controls:** Cinelli et al. (2024) work through the diagrams, including instruments, which can amplify the bias from missing confounders.
- **Estimators:** regression, matching and weighting rest on the same assumption. They differ in what they model and in whose effect they average. A single regression slope weights groups by how much treatment varies within them, so it need not equal the ATE or the ATT.
- **Overlap:** compare estimated probabilities of treatment. Where one group has no similar people in the other, the estimate comes from the model. Consider restricting the sample, and say that this changes the estimand.
- **Sensitivity:** Cinelli and Hazlett (2020) ask how strong an unmeasured confounder must be to change the conclusion. The robustness value is the share of remaining variation in treatment and outcome that it must explain to bring the estimate to zero. Compare it with a measured confounder that matters.

```stata
teffects ra (trust interest age) (attended), ate
teffects ipw (trust) (attended interest age), ate
tebalance summarize
sensemakr trust attended interest age, treat(attended) benchmark(interest)   // community command, not run here
```

In `examples/meetings.csv` the true average effect of attending a meeting is 4.9 points for everyone and 6.0 for those who attended. Without controls the difference is 8.9. With the two confounders the estimates are 4.5 (ATE, SE 0.6), 5.6 (ATT, SE 0.6) and 5.2 (single regression, SE 0.6). Adding a mediator lowers the regression coefficient to 3.6 and adding a collider lowers it to 3.1, although both "improve" the model. A confounder that explains 21% of the remaining variation in both variables would bring the coefficient to zero, and one twice as strong as political interest would do so.

## Experiments and instrumental variables

- **Natural experiments:** Dunning (2012) distinguishes comparison with a control group, random assignment and manipulation by the researcher. The further the assignment is from a lottery, the more it has to be argued.
- **Assignment and treatment:** analyze units as they were assigned. If some do not take the treatment, the effect of assignment (ITT) remains valid but answers another question.
- **Randomization inference:** repeat the draw as it was actually made, with the same blocks and clusters. The p-value refers to the hypothesis of no effect on any unit. It depends on the random draws, so report their number and do not expect the same digits from two programs. In the example below it settles near 0.004 with many draws, while the 2,000 draws of the do-file give 0.009.
- **IV estimate:** the reduced form divided by the first stage.

| Assumption | Meaning | Evidence |
|---|---|---|
| Relevance | The instrument changes the treatment | First stage. The only one that data can establish |
| Independence | The instrument is as good as random | Balance, in part |
| Exclusion | The instrument matters only through the treatment | Argument only |
| Monotonicity | It pushes nobody in the opposite direction | Argument only |
| No interference | One unit's instrument does not affect another | Argument only |

With all five the estimate is the effect on units moved by the instrument (Angrist et al. 1996).

- **Weak instruments:** the usual threshold is a first-stage F of 10. The F must allow for clustering and heteroskedasticity. An Anderson-Rubin interval is valid at any strength, so report it beside the usual one.
- **Evidence from the field:** Lal et al. (2024) replicated 67 political science papers. Conventional tests often understated uncertainty, and most IV estimates were much larger than OLS. In non-experimental studies the gap was wider when instruments were weaker, a sign of possible violations of the assumptions.
- **What to report:** OLS, the first stage with its F, the reduced form, the IV estimate and the units it describes, and the argument for exclusion.

```stata
regress contacted assigned i.town, vce(cluster precinct)                    // first stage
regress voted assigned i.town, vce(cluster precinct)                        // reduced form, ITT
ivregress 2sls voted (contacted = assigned) i.town, vce(cluster precinct) small
```

In `examples/canvass.csv` 60 precincts are drawn within 10 towns, and 52% of voters in assigned precincts open the door. Contact raises turnout by about 12 points among them. Comparing contacted voters with all others gives 24 points, because people who open the door vote more anyway. Assignment raises turnout by 5.9 points (SE 1.8), and the IV estimate is 11.4 (SE 3.4, Anderson-Rubin 95% interval 4.6 to 18.2).

## Reforms and difference-in-differences

- **One reform, one date:** show the three comparisons in turn: adopters and others afterwards, adopters before and after, and the difference between the two changes. Each has its own assumption.
- **The comparison group** does not have to resemble adopters. It has to show how they would have changed.
- **Scale:** trends that are parallel in points are generally not parallel in logs or odds.
- **Evidence for parallel trends:** similar earlier trends over several periods, placebo dates, groups and outcomes estimated with the same model, and knowledge of why these places adopted. Passing is a clue, not proof. Rambachan and Roth (2023) show how the conclusion changes if trends differ by a stated amount.
- **Threats to argue about:** another change at the same time, anticipation, a changing population in repeated surveys, spillovers and few treated units.
- **Repeated surveys** follow the territory, not the person. Cluster by territory.

```stata
regress y i.reform##i.after, vce(cluster region)
xtreg y treated i.year, fe vce(cluster region)
```

Placebo tests need the same care as the main estimate (Eggers et al. 2024). Roth et al. (2023) review recent methods.

### Adoption in stages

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

In Stata, `csdid` is a community command and `xthdidregress` is official from version 18. `examples/staggered.do` computes the same estimates as the R example with official commands only.

In `examples/reform.csv` the true average across cohorts is 2.11 points. The group-time estimate is 1.88 (SE 0.22) and two-way fixed effects give 1.50 (SE 0.24). The example's standard errors treat cohort sizes as fixed.

## Close elections

- **First step:** plot the outcome against the margin with a line on each side. The jump is the difference between the two constants. Then report the estimate with a data-driven bandwidth.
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

- Angrist, Joshua D., Guido W. Imbens, and Donald B. Rubin. 1996. "Identification of Causal Effects Using Instrumental Variables." *Journal of the American Statistical Association* 91(434): 444-455.
- Bansak, Kirk, Jens Hainmueller, Daniel J. Hopkins, and Teppei Yamamoto. 2023. "Using Conjoint Experiments to Analyze Election Outcomes: The Essential Role of the Average Marginal Component Effect." *Political Analysis* 31(4): 500-518. https://doi.org/10.1017/pan.2022.16
- Bertoli, Andrew, and Chad Hazlett. 2025. "Seeing Like a District: Understanding What Close-Election Designs for Leader Characteristics Can and Cannot Tell Us." *Political Analysis* 33(4): 393-411. https://doi.org/10.1017/pan.2025.5
- Callaway, Brantly, and Pedro H. C. Sant'Anna. 2021. "Difference-in-Differences with Multiple Time Periods." *Journal of Econometrics* 225(2): 200-230.
- Calonico, Sebastian, Matias D. Cattaneo, and Rocio Titiunik. 2014. "Robust Nonparametric Confidence Intervals for Regression-Discontinuity Designs." *Econometrica* 82(6): 2295-2326.
- Chiu, Albert, Xingchen Lan, Ziyi Liu, and Yiqing Xu. 2026. "Causal Panel Analysis under Parallel Trends: Lessons from a Large Reanalysis Study." *American Political Science Review* 120(1): 245-266. https://doi.org/10.1017/S0003055425000243
- Cinelli, Carlos, Andrew Forney, and Judea Pearl. 2024. "A Crash Course in Good and Bad Controls." *Sociological Methods & Research* 53(3): 1071-1104.
- Cinelli, Carlos, and Chad Hazlett. 2020. "Making Sense of Sensitivity: Extending Omitted Variable Bias." *Journal of the Royal Statistical Society: Series B* 82(1): 39-67.
- de la Cuesta, Brandon, Naoki Egami, and Kosuke Imai. 2022. "Improving the External Validity of Conjoint Analysis: The Essential Role of Profile Distribution." *Political Analysis* 30(1): 19-45. https://doi.org/10.1017/pan.2020.40
- Dunning, Thad. 2012. *Natural Experiments in the Social Sciences: A Design-Based Approach*. Cambridge University Press.
- Eggers, Andrew C., Guadalupe Tuñón, and Allan Dafoe. 2024. "Placebo Tests for Causal Inference." *American Journal of Political Science* 68(3): 1106-1121. https://doi.org/10.1111/ajps.12818
- Hainmueller, Jens, Daniel J. Hopkins, and Teppei Yamamoto. 2014. "Causal Inference in Conjoint Analysis: Understanding Multidimensional Choices via Stated Preference Experiments." *Political Analysis* 22(1): 1-30.
- Keele, Luke, Randolph T. Stevenson, and Felix Elwert. 2020. "The Causal Interpretation of Estimated Associations in Regression Models." *Political Science Research and Methods* 8(1): 1-13. https://doi.org/10.1017/psrm.2019.31
- Lal, Apoorva, Mackenzie Lockhart, Yiqing Xu, and Ziwen Zu. 2024. "How Much Should We Trust Instrumental Variable Estimates in Political Science? Practical Advice Based on 67 Replicated Studies." *Political Analysis* 32(4): 521-540. https://doi.org/10.1017/pan.2024.2
- Leeper, Thomas J., Sara B. Hobolt, and James Tilley. 2020. "Measuring Subgroup Preferences in Conjoint Experiments." *Political Analysis* 28(2): 207-221.
- Marshall, John. 2024. "Can Close Election Regression Discontinuity Designs Identify Effects of Winning Politician Characteristics?" *American Journal of Political Science*. https://doi.org/10.1111/ajps.12741
- Montgomery, Jacob M., Brendan Nyhan, and Michelle Torres. 2018. "How Conditioning on Posttreatment Variables Can Ruin Your Experiment and What to Do about It." *American Journal of Political Science* 62(3): 760-775. https://doi.org/10.1111/ajps.12357
- Rambachan, Ashesh, and Jonathan Roth. 2023. "A More Credible Approach to Parallel Trends." *Review of Economic Studies* 90(5): 2555-2591.
- Roth, Jonathan, Pedro H. C. Sant'Anna, Alyssa Bilinski, and John Poe. 2023. "What's Trending in Difference-in-Differences? A Synthesis of the Recent Econometrics Literature." *Journal of Econometrics* 235(2): 2218-2244.
- Stommes, Drew, P. M. Aronow, and Fredrik Sävje. 2023. "On the Reliability of Published Findings Using the Regression Discontinuity Design in Political Science." https://arxiv.org/abs/2109.14526
- Westreich, Daniel, and Sander Greenland. 2013. "The Table 2 Fallacy: Presenting and Interpreting Confounder and Modifier Coefficients." *American Journal of Epidemiology* 177(4): 292-298.
