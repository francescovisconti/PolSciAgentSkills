---
name: polsci-causal-design
description: Design or review a study of a causal effect in politics. Use when the user asks about difference-in-differences, staggered reforms, event studies, parallel trends, close-election regression discontinuity, incumbency, bandwidths, conjoint or candidate-choice experiments, AMCEs, marginal means, clustered standard errors, or whether a causal claim is justified.
license: CC-BY-4.0 for texts, MIT for scripts and data
---
# Design and review causal studies in politics

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

## Which design fits

| Source of variation | Design | Compared units |
|---|---|---|
| A reform reaches places at different times | Staggered difference-in-differences | Adopters and places not yet or never treated |
| A seat is won or lost by a few votes | Close-election regression discontinuity (RDD) | Narrow winners and narrow losers |
| Profiles with randomly varied attributes | Conjoint experiment | Profiles with different levels of one attribute |
| None of these | Stop | Say that this skill does not cover the design. Do not force the data into one |

## The researcher decides

The right treatment depends on the research question. Before estimating, show the choices below that apply to the design, with the default, the alternatives and what each one changes. Ask the researcher to choose. Never present a default as the only correct option.

**Every design**

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Estimand | Average effect on the units that identify it | Another population, period or quantity | The question that is answered |
| Clustering | Level at which treatment is assigned. Respondent in a conjoint | A higher level if shocks are shared | Uncertainty |

**Staggered reform**

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Comparison group | Places that never adopt | Also places that have not adopted yet | Which trends must be parallel, and precision |
| Anticipation | None | One or more periods | The base period |
| Summary of effects | Average by cohort, then across cohorts | Average over treated observations, or effects by time since adoption | How much early adopters count |

**Close elections**

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Treatment | A party or candidate wins the seat | The winner has a trait, such as gender or party | What can be claimed. See the warning below |
| Bandwidth | Data-driven, with robust intervals | Fixed values, shown side by side | Bias against precision |
| Local fit | Linear | Quadratic | Sensitivity to curvature |

**Conjoint**

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Quantity | Marginal means | AMCE against a stated reference level | A level of support or a difference |
| Profile distribution | As randomized | A target distribution with a source | Whether the average reflects realistic candidates |
| Subgroups | None, unless planned | Marginal means by group | Number of comparisons, precision |

If the researcher does not answer, use the defaults, mark the output as provisional and list the open choices. Record every choice, who made it and why. When a choice could change the conclusion, show the results under at least one alternative.

Some steps are not optional. State the estimand before estimating, report the number of clusters, show the diagnostics even when they are unfavorable, and separate what the design identifies from what the author would like to claim.

## Steps

1. Specify units, eligibility, timing, outcome, counterfactual and estimand. Draw a timeline.
2. Identify the comparison that produces the estimate:
   - **Staggered reform:** map adoption cohorts against never-treated or not-yet-treated controls. Flag anticipation, spillovers and unsupported horizons.
   - **Close elections:** check that votes alone decide the seat, keep one row per contest, and list what else changes at the cutoff.
   - **Conjoint:** obtain the randomization probabilities and any excluded combinations. Check them against the data.
3. Check assignment-level dependence, number of clusters and post-treatment controls. Pre-trends alone cannot establish identification.
4. Run the diagnostics below.
5. Return an assumption-by-evidence matrix, falsification test and strongest justified claim.

## Diagnostics

| Design | Report | What it cannot show |
|---|---|---|
| Staggered reform | Effects before adoption, cohorts behind each horizon, a robust estimator beside two-way fixed effects | That trends would have stayed parallel |
| Close elections | Count of contests on each side, jump in earlier outcomes, several bandwidths | Effects in safe seats |
| Conjoint | Balance of levels, effect of profile position, stability across tasks | Behavior in a real election |

A test that finds nothing is weak evidence when the study has little power. Report its uncertainty, not only its p-value.

## Limits on the claim

- **Winner traits.** Comparing narrow wins by women and men, or by two parties, gives the effect of electing that type of candidate in those districts. It does not isolate the trait, because candidates who reach a close race differ in other ways.
- **Local effects.** A close-election estimate describes competitive contests.
- **AMCE and majorities.** A positive AMCE does not mean that most voters prefer the attribute.
- **Subgroups in a conjoint.** Differences between groups in AMCEs depend on the reference level. Compare marginal means.

## Common errors

- Using two-way fixed effects for staggered adoption without checking for effects that vary by cohort or over time.
- Controlling for variables that the treatment can change.
- Entering both candidates of the same contest as two observations in an RDD.
- Choosing the bandwidth after seeing the results.
- Clustering by region when a reform is assigned by country.
- Reading a uniform average over unlikely profiles as public opinion about real candidates.

## Report

Start with the choices made: option used, whether the researcher chose it or it is a default, and the alternatives. Then return the estimand, the timeline or design table, estimates with uncertainty and number of clusters, diagnostics, the assumption-by-evidence matrix, and the strongest claim that the design supports.

## More detail

- Read [references/reference.md](references/reference.md) for estimators, R packages, assumptions and sources for each design.
- Adapt the example for the design: [examples/staggered.R](examples/staggered.R), [examples/close-elections.R](examples/close-elections.R) or [examples/conjoint.R](examples/conjoint.R). Each needs [examples/common.R](examples/common.R), lets the researcher change the choices, and saves them with the results. [examples/check.R](examples/check.R) tests them, including eleven inputs that must be rejected.
