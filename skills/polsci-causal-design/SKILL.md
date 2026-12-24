---
name: polsci-causal-design
description: Design or review a study of a causal effect in politics. Use when the user asks which control variables to include, about causal diagrams (DAGs), confounders, mediators, colliders, selection on observables, matching or weighting, omitted-variable sensitivity, field or natural experiments, randomization inference, noncompliance, instrumental variables, weak instruments, difference-in-differences, staggered reforms, parallel trends, regression discontinuity, close elections, conjoint experiments, AMCEs, marginal means, or whether a causal claim is justified.
license: CC-BY-4.0 for texts, MIT for scripts and data
---
# Design and review causal studies in politics

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

## Where does the comparison come from

A coefficient always describes an association. Whether it is an effect depends on the comparison behind it, not on the estimator or the sample size. Start with one question: what would we have to believe for this number to be the effect of interest?

| Source of variation | Design | Compared units | What must be believed | What data can check |
|---|---|---|---|---|
| The researcher or a lottery assigns treatment | Experiment | Assigned and not assigned | The draw was respected, no spillovers, no selective attrition | Balance, delivery, attrition |
| Something outside the study pushes some units into treatment | Instrumental variable (IV) | Units pushed and not pushed | The push is as good as random and matters only through treatment | Strength of the push, balance |
| A rule assigns treatment at a threshold, such as winning a seat by a few votes | Regression discontinuity (RDD) | Units just above and just below | Nothing else jumps at the threshold, no sorting | Placebo outcomes, counts on each side |
| A reform reaches some places, at one time or in stages | Difference-in-differences | Changes in adopters and in places not yet or never treated | Without the reform, both would have changed by the same amount | Earlier trends, placebos |
| Profiles have randomly varied attributes | Conjoint experiment | Profiles with different levels of one attribute | No carryover or order effects | Balance, position, task |
| None of these, but the common causes are measured | Selection on observables | People with the same values of the controls | No common cause is missing. The diagram is complete | Balance and overlap on measured variables only |
| None of these, and important common causes are missing | Stop | | | Report an association, or look for another design |

## The researcher decides

The right treatment depends on the research question. Before estimating, show the choices below that apply to the design, with the default, the alternatives and what each one changes. Ask the researcher to choose. Never present a default as the only correct option.

**Every design**

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Estimand | Average effect on the units that identify it | Another population, period or quantity | The question that is answered |
| Clustering | Level at which treatment is assigned. Respondent in a conjoint | A higher level if shocks are shared | Uncertainty |
| Scale of the outcome | As measured, in points | Logs or odds | Whether trends are parallel, and the sign of interactions |

**Selection on observables**

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Role of each variable | None. The researcher states it with a reason | | Which variables are controls. See the table below |
| Target of the average | Everyone in the sample (ATE) | The people treated (ATT) | Whose effect is reported |
| Estimator | One regression per group, then average | Weighting, matching, or a single regression | Model of the outcome or of the treatment. All rely on the same assumption |
| Variables that change only the outcome | Left out | Included | Precision |

**Experiment or instrumental variable**

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Quantity | Effect of assignment (ITT) | Effect of the treatment on those whom the assignment moved (LATE) | The LATE needs the exclusion restriction and monotonicity |
| Inference | Errors clustered by unit of assignment | Randomization inference | Reliability with few units |
| Covariates | Only those used in the draw | Others measured before treatment and chosen in advance | Precision, not identification |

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

## Which variables to control for

Draw the causal diagram first. A missing arrow is a strong claim, so give the reason for it. Then classify every candidate:

| Role | Control? |
|---|---|
| Common cause of treatment and outcome (confounder) | Yes |
| Changed by the treatment (mediator, anything measured afterwards) | No, unless the question is about a direct effect, which needs further assumptions |
| Caused by both treatment and outcome, or by their causes (collider) | No |
| Changes only the outcome | Optional. It can add precision |
| Changes only the treatment (instrument) | No. It can amplify the bias from missing confounders |
| Changes the size of the effect | Consider an interaction, if measured before treatment |

- Selecting the sample is also controlling: voters only, panel stayers only, respondents who passed an attention check.
- In a survey, attitudes measured in the same wave can be consequences of the treatment.
- One question needs one diagram, one set of controls and one coefficient to interpret. Report the coefficients of the controls if useful, and say that they are not effects.

## Steps

1. Specify units, eligibility, timing, outcome, counterfactual and estimand. Draw a timeline and, when treatment was not randomized, the causal diagram.
2. Identify the comparison that produces the estimate:
   - **Selection on observables:** give each variable a role and a reason, and check that both groups contain similar people.
   - **Experiment:** find who made the draw, at what level and within which blocks. Check that treatment was delivered.
   - **Instrumental variable:** argue independence and exclusion separately. A random instrument can still violate exclusion.
   - **Reform:** map adoption cohorts against never-treated or not-yet-treated controls. Flag anticipation, spillovers, other changes at the same time and unsupported horizons.
   - **Close elections:** check that votes alone decide the seat, keep one row per contest, and list what else changes at the cutoff.
   - **Conjoint:** obtain the randomization probabilities and any excluded combinations. Check them against the data.
3. Check assignment-level dependence, number of clusters and post-treatment controls. Pre-trends alone cannot establish identification.
4. Run the diagnostics below.
5. Ask what case knowledge can say about each assumption: who assigned the treatment, why these units, what else happened. Most threats are settled there, not by a test.
6. Return an assumption-by-evidence matrix, falsification test and strongest justified claim.

## Diagnostics

| Design | Report | What it cannot show |
|---|---|---|
| Selection on observables | Standardized differences before and after adjustment, overlap, sensitivity to an unmeasured confounder | That no common cause is missing |
| Experiment | Treatment received by group, joint balance test, attrition by group | Effects outside the setting |
| Instrumental variable | OLS, first stage and its F, reduced form, IV estimate, Anderson-Rubin interval | That the instrument matters only through treatment |
| Staggered reform | Effects before adoption, cohorts behind each horizon, a robust estimator beside two-way fixed effects | That trends would have stayed parallel |
| Close elections | Count of contests on each side, jump in earlier outcomes, several bandwidths | Effects in safe seats |
| Conjoint | Balance of levels, effect of profile position, stability across tasks | Behavior in a real election |

A test that finds nothing is weak evidence when the study has little power. Report its uncertainty, not only its p-value.

## Limits on the claim

- **Compliers.** An IV estimate describes units that the instrument moved. It can exceed OLS because those units differ, or because exclusion fails.
- **Treated units.** Difference-in-differences gives the effect on places that adopted, not on all places.
- **Winner traits.** Comparing narrow wins by women and men, or by two parties, gives the effect of electing that type of candidate in those districts. It does not isolate the trait, because candidates who reach a close race differ in other ways.
- **Local effects.** A close-election estimate describes competitive contests.
- **AMCE and majorities.** A positive AMCE does not mean that most voters prefer the attribute.
- **Subgroups in a conjoint.** Differences between groups in AMCEs depend on the reference level. Compare marginal means.

## Common errors

- Using two-way fixed effects for staggered adoption without checking for effects that vary by cohort or over time.
- Adding controls to improve fit, or to make a coefficient look robust. A control is a claim about causes, and a stable coefficient is not proof.
- Controlling for variables that the treatment can change.
- Reading the coefficients of the controls as effects.
- Running the two stages of an IV by hand. The coefficient is right and the standard error is wrong.
- Calling an instrument valid because it is strong, or because it is random.
- Comparing people who received a treatment with people who refused it, inside an experiment.
- Concluding that two effects differ because only one is significant. Test the difference.
- Reading an interval that includes zero as proof of no effect.
- Entering both candidates of the same contest as two observations in an RDD.
- Choosing the bandwidth after seeing the results.
- Clustering by region when a reform is assigned by country.
- Reading a uniform average over unlikely profiles as public opinion about real candidates.

## Report

Start with the choices made: option used, whether the researcher chose it or it is a default, and the alternatives. Then return the estimand, the timeline or design table, estimates with uncertainty and number of clusters, diagnostics, the assumption-by-evidence matrix, and the strongest claim that the design supports.

## More detail

- Read [references/reference.md](references/reference.md) for estimators, R and Stata commands, assumptions and sources for each design.
- Adapt the example for the design. Each exists in R and in Stata, lets the researcher change the choices, and prints them:
  - controls and sensitivity: [examples/controls.R](examples/controls.R), [examples/controls.do](examples/controls.do), with the declared roles in [examples/roles.csv](examples/roles.csv)
  - experiment and instrumental variable: [examples/experiment.R](examples/experiment.R), [examples/experiment.do](examples/experiment.do)
  - staggered reform: [examples/staggered.R](examples/staggered.R), [examples/staggered.do](examples/staggered.do)
  - close elections: [examples/close-elections.R](examples/close-elections.R), [examples/close-elections.do](examples/close-elections.do)
  - conjoint: [examples/conjoint.R](examples/conjoint.R), [examples/conjoint.do](examples/conjoint.do)
- The R files need [examples/common.R](examples/common.R). [examples/check.R](examples/check.R) tests them, including nineteen inputs that must be rejected.
