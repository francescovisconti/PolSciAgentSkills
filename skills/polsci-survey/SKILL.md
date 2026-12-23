---
name: polsci-survey
description: Measure and compare political attitudes with surveys. Use when the user works with ESS, Eurobarometer, EVS, WVS, ITANES or other opinion surveys and asks about question wording, recoding, missing answers, survey weights, strata and PSUs, trends, validity, Cronbach's alpha, scales and indices, factor analysis, CFA fit, measurement invariance, anchoring vignettes, list experiments on sensitive questions, or whether items or countries are comparable.
license: CC-BY-4.0 for texts, MIT for scripts and data
---
# Measure and compare political attitudes

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

## The researcher decides

The right treatment depends on the research question. Before comparing, show the choices below that apply to the data, with the default, the alternatives and what each one changes. Ask the researcher to choose. Never present a default as the only correct option.

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Items with different wording or scales | Report levels, no change over time | Compare with a stated caution, use only the common categories, or drop the item | Whether a trend can be claimed |
| "Don't know" answers | Missing, counted in a separate column | Keep them in the denominator, or study them as an outcome | Shares, above all where "don't know" is common or changes over time |
| Outcome | Share above a stated cutoff | Mean, full distribution, or another cutoff | Whether shifts at the extremes are visible |
| Several countries together | Results by country only | Each country counts the same, or countries count by population | The meaning of the average. Large countries can drive it |
| Weights | The weight recommended by the data producer | Design weight only, or no weight | Which population the result describes |
| Scales built from several items | Report items separately | Build an index and test measurement invariance | Whether countries can be compared on the concept |

**Scales and factor models**

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Number of factors | The structure that theory predicts, stated before looking at fit | A rival structure, shown beside it | What the score means |
| Rule for invariance | CFI falls by no more than 0.01 | Likelihood-ratio test, which rejects small differences in large samples | Whether means are compared |
| Items that may differ across groups | None | Named items, each with a substantive reason | The estimated difference in means |
| Treatment of answers with few categories | Continuous, from about five categories | Ordinal model | Loadings and fit |

**Different use of the scale and sensitive questions**

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Vignettes rated equal or reversed | Leave out and report how many | Bounds that include them | Sample and precision |
| Sensitive question | List estimate beside the direct question | Direct question only | Precision against possible misreporting |
| Groups in a list experiment | None, unless planned | Groups defined before the lists, with a test of the difference | Number of comparisons, precision |

If the researcher does not answer, use the defaults, mark the output as provisional and list the open choices. Record every choice, who made it and why. When a choice could change the conclusion, show the results under at least one alternative.

Some steps are not optional. Read the codebook of every wave, keep the original values, count each type of missing answer, state the weight used, and compare weighted and unweighted results on the same records.

## From the concept to the score

Validity concerns systematic error and reliability concerns random error. A score can be reliable and still measure something else. Move through four levels and write each one down (Adcock and Collier 2001):

1. **Background concept:** the meanings that the term has in the debate.
2. **Systematized concept:** the definition used in this study.
3. **Indicators:** the exact items, and why they reflect it.
4. **Scores:** the answers of each respondent, and how they are combined.

Ask whether the concept causes the answers. If it does, as with trust, a factor model fits the idea. If the items define the concept, as in a checklist of activities, factor analysis and alpha do not apply. Dropping an item to improve fit can change the concept. Say so and check on other data.

## Steps

1. Map exact wording, universe, scale direction and nonresponse codes by wave.
2. Separate refusals from skips. Document strata, PSUs and weight type from the codebook. Stop design-based inference if these are unknown.
3. Define whether countries or respondents carry equal influence. Compare weighted and raw estimates on identical records.
4. If several items form a scale, compare the theoretical structure with a rival one, then test configural, metric and scalar invariance in that order. Stop at the first level that fails.
5. If groups may use the scale differently, look for anchoring vignettes. If people may hide their answer, consider a list experiment, and check its assumptions.
6. Report valid N, missingness, design-based uncertainty where available and a comparability verdict per item.

## Judge comparability

These verdicts are a starting point. The researcher makes the final call for each item.

| What differs between waves or countries | Default verdict |
|---|---|
| Only the direction or the numeric codes | Comparable after recoding |
| Translation, with the same source question | Comparable with a note. Check known translation problems |
| Who was asked | Compare only the shared population |
| Number of scale points or labels | Not comparable without a stated conversion |
| Question wording or response options | Not comparable |
| Interview mode, such as face to face or web | Comparable with a caution. A change can come from the mode |
| The codebook does not say | Unresolved |

## What each level of invariance allows

| Holds | You can compare |
|---|---|
| Structure (configural) | Nothing numeric yet |
| Also loadings (metric) | Relationships with other variables |
| Also intercepts (scalar) | Means |

Conventional signs of good fit are RMSEA up to 0.05 (acceptable to 0.08), CFI from 0.95 (some accept 0.90) and SRMR up to 0.08. They are conventions, not tests, and can disagree. The chi-square test rejects almost any model in a large sample.

## Common errors

- Taking a high alpha as proof that the items measure one thing.
- Freeing parameters because the software suggests it. Free one at a time, with a reason, and report each change. On the same data this is exploration.
- Comparing country means of an index without testing scalar invariance.
- Reading a list experiment without checking for a design effect, floors and ceilings.
- Averaging codes such as 77, 88 and 99 as if they were answers.
- Missing a reversed scale, which turns a fall into a rise.
- Treating people who were not asked as people who did not answer.
- Calling a pooled average "European opinion" without saying how countries count.
- Deleting respondents before computing standard errors, instead of analyzing a subgroup within the full design.
- Reading a difference between two estimates as real without the uncertainty of the difference.

## Report

Start with the choices made: option used, whether the researcher chose it or it is a default, and the alternatives. Then return the item map by wave, estimates with standard errors, valid N, each type of missing answer, weighted and unweighted results, and a comparability verdict per item with its reason. For a scale, add the full wording of the items, the model and estimator, chi-square with degrees of freedom, RMSEA, CFI, SRMR, standardized loadings, correlations between factors, reliability, every modification with its reason, and the invariance tests. Say which weights, strata and PSUs were used. If any are unknown, say that the uncertainty is not design-based.

## More detail

- Read [references/reference.md](references/reference.md) for the item map, ESS weights and design variables, standard errors, factor models, invariance, vignettes and list experiments, with R and Stata commands.
- Adapt the example for the question. Each exists in R and in Stata, lets the researcher change the choices, and prints them:
  - comparison across waves, with a reversed scale, four types of missing answer and a changed question: [examples/compare.R](examples/compare.R), [examples/compare.do](examples/compare.do)
  - reliability, factor model and invariance: [examples/measure.R](examples/measure.R), [examples/measure.do](examples/measure.do)
  - anchoring vignettes: [examples/vignettes.R](examples/vignettes.R), [examples/vignettes.do](examples/vignettes.do)
  - list experiment: [examples/list.R](examples/list.R), [examples/list.do](examples/list.do)
- The last three R files need [examples/common.R](examples/common.R). [examples/check.R](examples/check.R) tests all four, including thirteen inputs that must be rejected.
