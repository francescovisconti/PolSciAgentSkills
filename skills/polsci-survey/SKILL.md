---
name: polsci-survey
description: Compare political attitudes across survey waves or countries. Use when the user works with ESS, Eurobarometer, EVS, WVS, ITANES or other opinion surveys and asks about question wording, recoding, missing answers, survey weights, strata and PSUs, trends, or whether items are comparable.
license: CC-BY-4.0 for texts, MIT for scripts and data
---
# Compare political attitudes across survey waves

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

If the researcher does not answer, use the defaults, mark the output as provisional and list the open choices. Record every choice, who made it and why. When a choice could change the conclusion, show the results under at least one alternative.

Some steps are not optional. Read the codebook of every wave, keep the original values, count each type of missing answer, state the weight used, and compare weighted and unweighted results on the same records.

## Steps

1. Map exact wording, universe, scale direction and nonresponse codes by wave.
2. Separate refusals from skips. Document strata, PSUs and weight type from the codebook. Stop design-based inference if these are unknown.
3. Define whether countries or respondents carry equal influence. Compare weighted and raw estimates on identical records.
4. Report valid N, missingness, design-based uncertainty where available and a comparability verdict per item.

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

## Common errors

- Averaging codes such as 77, 88 and 99 as if they were answers.
- Missing a reversed scale, which turns a fall into a rise.
- Treating people who were not asked as people who did not answer.
- Calling a pooled average "European opinion" without saying how countries count.
- Deleting respondents before computing standard errors, instead of analyzing a subgroup within the full design.
- Reading a difference between two estimates as real without the uncertainty of the difference.

## Report

Start with the choices made: option used, whether the researcher chose it or it is a default, and the alternatives. Then return the item map by wave, estimates with standard errors, valid N, each type of missing answer, weighted and unweighted results, and a comparability verdict per item with its reason. Say which weights, strata and PSUs were used. If any are unknown, say that the uncertainty is not design-based.

## More detail

- Read [references/reference.md](references/reference.md) for the item map, ESS weights and design variables, standard errors, and measurement invariance.
- Adapt [examples/compare.R](examples/compare.R) for a working comparison. It covers a reversed scale, four types of missing answer and a changed question. It lets the researcher change the outcome, the treatment of "don't know" and the pooling of countries, and saves the choices with the results. [examples/check.R](examples/check.R) tests it, including seven inputs that must be rejected.
