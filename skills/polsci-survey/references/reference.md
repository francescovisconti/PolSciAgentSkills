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

## Measurement invariance

Test it when an index of several items stands for a concept such as political trust, and countries or waves are compared.

| Level | What is equal across groups | What it supports |
|---|---|---|
| Configural | Which items belong to which factor | The same structure, no comparison of numbers |
| Metric | Also the loadings | Comparing associations with other variables |
| Scalar | Also the intercepts | Comparing latent means |

- Partial invariance can be enough for some comparisons, and exact tests can be too strict with many groups. Bayesian and alignment methods test approximate invariance. See Aleman et al. (2022).
- The result depends on the scale and the countries. In ESS round 7, Davidov et al. (2018) found support for comparing two immigration scales across most countries, but not the means of a third.
- These tests assume that the items reflect one underlying attitude. If the items define the concept, as in a checklist of activities, justify the index on theoretical grounds.
- A single item cannot be tested this way. Rely on wording, translation and external evidence, and say so.

## Sources

- Aleman, José A., Peter Schmidt, Katharina Meitinger, and Bart Meuleman. 2022. "Editorial: Comparative Political Science and Measurement Invariance: Basic Issues and Current Applications." *Frontiers in Political Science* 4: 1039744. https://doi.org/10.3389/fpos.2022.1039744
- Davidov, Eldad, Jan Cieciuch, and Peter Schmidt. 2018. "The Cross-Country Measurement Comparability in the Immigration Module of the European Social Survey 2014-15." *Survey Research Methods* 12(1): 15-27. https://doi.org/10.18148/srm/2018.v12i1.7212
- Kaminska, Olena. 2020. *Guide to Using Weights and Sample Design Indicators with ESS Data*. Version 1.1. European Social Survey.
