# Survey comparison reference

## Item map

One row per item and wave. Add `country` when the question or codes differ by country.

| Field | Content |
|---|---|
| `item`, `wave` | Item name used in the analysis, and wave |
| `wording` | Exact question text, with codebook page |
| `min`, `max` | Valid range |
| `reversed` | `yes` if the scale runs opposite to the direction used in the analysis |
| `refusal`, `dont_know`, `no_answer`, `not_asked` | Code for each reason |
| `comparable` | `yes` or `no`, decided by the researcher |
| `note` | Reason for the verdict |

Codes differ between surveys, waves and items. A 0 to 10 item can use 77, 88 and 99, while an item with fewer categories can use 7, 8 and 9. Read them from the codebook of the release you use. The example stops at any value that the map does not explain.

## Weights in the European Social Survey

From the ESS [weighting page](https://europeansocialsurvey.org/node/81) and [guide](https://www.europeansocialsurvey.org/sites/default/files/2023-06/ESS_weighting_data_1_1.pdf) (Kaminska 2020):

| Weight | Corrects for |
|---|---|
| `dweight` | Unequal selection probabilities |
| `pspwght` | The same, plus nonresponse, noncoverage and sampling error on age, gender, education and region |
| `pweight` | Differences in population size between countries |
| `anweight` | All of these: `pspwght * pweight` |

- ESS recommends `anweight` for all types of analysis. It is in the integrated file from round 9. For rounds 1 to 8, compute it.
- For one country at a time, `pspwght` and `anweight` give the same estimates, because `pweight` is constant within a country.
- With countries pooled, `anweight` makes larger countries count more. For an average where each country counts the same, estimate each country first and then average the estimates. Both are valid and answer different questions.
- `psu` and `stratum` are in the integrated file from round 9. For earlier rounds, merge the sample design files. In rounds 1 to 6 some are missing, and codes must be made unique by country.

Other surveys have their own weights. Check the documentation of the release and do not carry ESS names over.

## Standard errors

With the R survey package:

```r
library(survey)
design <- svydesign(ids = ~psu, strata = ~stratum, weights = ~anweight, data = ess, nest = TRUE)
svyby(~trust, ~country + wave, subset(design, !is.na(trust)), svymean)
```

`nest = TRUE` handles PSU codes repeated across strata. If stratum codes are repeated across countries or waves, combine them with country and wave first.

The example computes the same estimator in base R: Taylor linearization with PSUs treated as drawn with replacement. Its results match `svymean()` in survey 4.2-1.

The standard error of a change adds the two variances. This holds for independent cross-sections. For a panel, or if waves share PSUs, use a method that includes the covariance.

In Stata, `singleunit(missing)` makes a stratum with one PSU visible instead of hiding it:

```stata
svyset cluster [pweight = pspwght], strata(strata) singleunit(missing)
svy, subpop(domain): mean y
```

## Reliability and factor models

- **Alpha** grows with the number of items, even when their correlations are low. Report it with a factor analysis.
- **Averages** of the items keep the original scale. Sums do not, and they change when an answer is missing.
- **Modification indices** show where the model misses. They do not say why.
- **Likelihood-ratio tests** compare nested models with the same items and the same respondents.

```r
library(lavaan)
model <- "representative =~ parliament + parties + politicians
          enforcement =~ courts + police + civil_service"
fit <- cfa(model, data = d, group = "country", group.equal = c("loadings", "intercepts"))
fitMeasures(fit, c("chisq", "df", "rmsea", "cfi", "srmr"))
```

```stata
sem (Rep -> parliament parties politicians) (Enf -> courts police civil_service), group(group) ginvariant(mcoef mcons)
estat gof, stats(all)
estat ginvariant
```

Always write `ginvariant()` in Stata. Without it, `sem` already sets loadings and intercepts equal across groups. When intercepts are free, fix the factor means at zero in every group, as `measure.do` does. Otherwise the model is not identified and may not converge. The example `measure.R` gives the same chi-square, degrees of freedom, CFI and latent means as lavaan 0.6-17.

In `examples/institutions.csv` alpha for the six items is 0.81, yet one factor fits badly (CFI 0.77, RMSEA 0.24) and two fit well (CFI 0.999, RMSEA 0.02). Loadings are equal across countries and intercepts are not. In country Y people rate the police higher for reasons unrelated to trust. The average of the items puts country Y 0.64 points above country X on enforcement institutions. When the intercept of the police item may differ, the gap is 0.30, which is the value used to create the data.

## Measurement invariance

Test it when an index of several items stands for a concept such as political trust, and countries or waves are compared.

| Level | What is equal across groups | What it supports |
|---|---|---|
| Configural | Which items belong to which factor | The same structure, no comparison of numbers |
| Metric | Also the loadings | Comparing associations with other variables |
| Scalar | Also the intercepts | Comparing latent means |

- Partial invariance can be enough for some comparisons, and exact tests can be too strict with many groups. Bayesian and alignment methods test approximate invariance. See Aleman et al. (2022).
- **Common rules:** compare the levels with a likelihood-ratio test, and with the change in CFI and RMSEA. Chen (2007) proposes a fall in CFI of 0.01 as the limit in samples above 300.
- **Debate:** Welzel et al. (2023) argue that the problem is overstated in cross-national research. Meuleman et al. (2023) reply that comparisons without invariance can mislead. State the position taken.
- The result depends on the scale and the countries. In ESS round 7, Davidov et al. (2018) found support for comparing two immigration scales across most countries, but not the means of a third.
- These tests assume that the items reflect one underlying attitude. If the items define the concept, as in a checklist of activities, justify the index on theoretical grounds.
- A single item cannot be tested this way. Rely on wording, translation and external evidence, and say so.

## Anchoring vignettes

Respondents rate themselves and one or more fictional people on the same scale. Because everyone reads the same descriptions, differences in the ratings of the vignettes show differences in how the scale is used (King et al. 2004).

- **Response consistency:** people use the scale in the same way for themselves and for the vignettes.
- **Vignette equivalence:** everyone understands the situation described in the same way.
- **Order:** report how many people rate the vignettes equal or in reverse. Many such answers suggest that the vignettes do not work.

In `examples/vignettes.csv` 72% of people in country X and 85% in country Y answer 3 to 5. Country Y also rates both vignettes higher. The share who place themselves above the person with little say is 73% in X and 60% in Y, so the ranking of the countries reverses.

## List experiments

Half of the sample, drawn at random, sees a list with one more item, the sensitive one. Respondents say how many items apply, not which. The difference between the two averages estimates the share for the sensitive item.

- **No design effect:** adding the item does not change the answers to the others. Blair and Imai (2012) propose a test. The example uses a simpler and more cautious version.
- **No liars:** people count the sensitive item truthfully. Those who count none or all of the other items reveal their answer, so avoid lists with many people at the floor or the ceiling.
- **Precision:** list estimates are much less precise than direct questions. Blair et al. (2020) find that sensitivity bias is often smaller than researchers expect, so check that the gain is worth the loss.

In `examples/list.csv` the true share is 21%. The list gives 21% (SE 3.8) and the direct question 10% (SE 0.6).

## Sources

- Adcock, Robert, and David Collier. 2001. "Measurement Validity: A Shared Standard for Qualitative and Quantitative Research." *American Political Science Review* 95(3): 529-546.
- Aleman, José A., Peter Schmidt, Katharina Meitinger, and Bart Meuleman. 2022. "Editorial: Comparative Political Science and Measurement Invariance: Basic Issues and Current Applications." *Frontiers in Political Science* 4: 1039744. https://doi.org/10.3389/fpos.2022.1039744
- Blair, Graeme, Alexander Coppock, and Margaret Moor. 2020. "When to Worry about Sensitivity Bias: A Social Reference Theory and Evidence from 30 Years of List Experiments." *American Political Science Review* 114(4): 1297-1315.
- Blair, Graeme, and Kosuke Imai. 2012. "Statistical Analysis of List Experiments." *Political Analysis* 20(1): 47-77.
- Chen, Fang Fang. 2007. "Sensitivity of Goodness of Fit Indexes to Lack of Measurement Invariance." *Structural Equation Modeling* 14(3): 464-504.
- Davidov, Eldad, Jan Cieciuch, and Peter Schmidt. 2018. "The Cross-Country Measurement Comparability in the Immigration Module of the European Social Survey 2014-15." *Survey Research Methods* 12(1): 15-27. https://doi.org/10.18148/srm/2018.v12i1.7212
- Davidov, Eldad, Bart Meuleman, Jan Cieciuch, Peter Schmidt, and Jaak Billiet. 2014. "Measurement Equivalence in Cross-National Research." *Annual Review of Sociology* 40: 55-75.
- Kaminska, Olena. 2020. *Guide to Using Weights and Sample Design Indicators with ESS Data*. Version 1.1. European Social Survey.
- King, Gary, Christopher J. L. Murray, Joshua A. Salomon, and Ajay Tandon. 2004. "Enhancing the Validity and Cross-Cultural Comparability of Measurement in Survey Research." *American Political Science Review* 98(1): 191-207.
- Meuleman, Bart, et al. 2023. "Why Measurement Invariance Is Important in Comparative Research. A Response to Welzel et al. (2021)." *Sociological Methods & Research* 52(3): 1401-1419.
- Welzel, Christian, Lennart Brunkert, Stefan Kruse, and Ronald F. Inglehart. 2023. "Non-invariance? An Overstated Problem With Misconceived Causes." *Sociological Methods & Research* 52(3): 1368-1400.
