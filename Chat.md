Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

## polsci-elections
# Audit turnout and party vote shares across elections

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

## Start from the concept

Turnout and party support are concepts. A rate is one way to measure them. Before computing, write down the concept, the indicator and what the indicator leaves out. For example, ballots over registered voters measures participation among people on the register. It says nothing about citizens who are not registered.

## The researcher decides

The right measure depends on the research question. Before computing, show the choices below that apply to the data, with the default, the alternatives and what each one changes. Ask the researcher to choose. Never present a default as the only correct option.

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Turnout denominator | Registered voters | Voting-age population, or eligible population | Level and trend, above all when the register is updated or not everyone registers |
| Vote share denominator | Valid votes | All ballots, or registered voters | Whether blank votes and abstention count |
| National figure | Add counts, then divide | Mean of the units, each counting the same | Rate among voters, or the typical municipality |
| Boundary changes | Join units until areas match in both elections | Estimate old results on new boundaries | Number of units, and whether some values are estimates |
| Party continuity | As decided with polsci-parties | Combine splits, lists or mergers | Swings and volatility |
| Small parties and "Others" | Reported, outside the sum in the effective number of parties | Counted as one party, or split into small parties | Indices |
| Contest | One type of election and round | Several, reported separately | Comparability |

If the researcher does not answer, use the defaults, mark the output as provisional and list the open choices. Record every choice, who made it and why. When a choice could change the conclusion, show the results under at least one alternative.

Some steps are not optional. Keep the original counts, report numerators and denominators, label estimated values, and check that totals are the same before and after every aggregation.

## Steps

1. Identify election, round, district and boundary vintage. Test key uniqueness before joins.
2. Verify registered >= ballots >= valid >= party votes >= 0 for single-vote contests. Flag incompatible electoral rules and zero denominators.
3. Match areas between elections. Record mergers, splits and transfers with their dates and source.
4. Aggregate counts before division for national rates. Compare with the unweighted district mean and explain the different target.
5. Return a reconciliation table with numerators, denominators, percentages and changes in percentage points. Avoid individual-level inferences.

## Check comparability

| Situation | What to do |
|---|---|
| Voters abroad counted separately | State whether they are in the numerator and in the denominator |
| Postal votes reported for a wider area | Keep the wider area, or label the allocation as an estimate |
| Several votes per ballot, or split votes | Do not add party votes to valid ballots. Read the rules first |
| Runoffs | Keep rounds separate |
| Uncontested seats | Report them. Do not code turnout or shares as zero |
| Provisional and final results | Use one type, and record the release |

## From results to claims

- **Swings are net changes.** A party can keep the same share while many voters come and go. Volatility is also a net measure.
- **Aggregate data do not show individual behavior.** High support for a party where many migrants live does not show how migrants vote. Estimating vote flows needs strong assumptions. State them, check whether the estimates are possible in each unit, and compare with survey data.
- **A change after an event is not its effect.** For a causal question use polsci-causal-design, and ask where a credible comparison comes from.

## Common errors

- Averaging municipal percentages and calling the result national turnout.
- Comparing turnout over time without checking how the register changed.
- Writing "percent" for a change in percentage points.
- Dropping municipalities that merged, or matching them by name only.
- Computing volatility before deciding which parties continue.

## Report

Start with the choices made: option used, whether the researcher chose it or it is a default, and the alternatives. Then return the reconciliation table, the list of boundary changes with sources, results under the alternative definitions that matter, estimated values, and the limits of what aggregate data can show.

## More detail

- Read [references/reference.md](references/reference.md) for denominators, boundary changes, indices, vote flows and sources.
- Adapt [examples/compare.R](examples/compare.R) or [examples/compare.do](examples/compare.do) for R or Stata. They compare two elections with a merger and a split. The R version covers every choice in its header, and saves the options used. [examples/check.R](examples/check.R) tests it, including seven inputs that must be rejected.

The files under More detail are not part of Chat.md. Attach them separately if needed.

## polsci-survey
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

The files under More detail are not part of Chat.md. Attach them separately if needed.


## polsci-parties
# Harmonize parties and coalitions across datasets

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

## The researcher decides

The right treatment depends on the research question. Before harmonizing, show the choices below that apply to the data, with the default, the alternatives and what each one changes. Ask the researcher to choose. Never present a default as the only correct option.

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Joint list votes | The list stays one unit | Divide votes among members by a stated rule | Whether each member has its own figure, and how much of it is assumed |
| Party after a split | New ID, predecessor recorded | Combine it with the predecessor, or let it continue the earlier series | Size of the predecessor's gains and losses, number of parties |
| Party after a merger | New ID, predecessors recorded | Combine the predecessors in earlier elections, or continue the largest one | Whether the series is comparable before and after |
| What counts as the same party | Same organization | Legal entity, label or party family | Which changes count as renamings |
| Unresolved parties and "Others" | Kept in the output and in the denominator | Exclude them, or group small parties | Every other party's share |

If the researcher does not answer, use the defaults, mark the output as provisional and list the open choices. Record every choice, who made it and why. When a choice could change the conclusion, show the results under at least one alternative.

Some steps are not optional. Test keys, keep original names and IDs, state the denominator used for shares, record the evidence for each match, and compare vote totals before and after every join.

## Steps

1. Build a dated crosswalk from source ID to party ID, country and contest. Preserve original names.
2. Classify renamings, splits, mergers and joint lists separately. Require evidence for each match.
3. Test overlapping validity intervals and join multiplicity. Never distribute coalition votes without an explicit allocation rule.
4. Deliver matched and unresolved rows, sources and vote totals before and after the join.

## Classify the change

The treatments below are the defaults. The researcher can replace them.

| What happened | Relation | Default treatment |
|---|---|---|
| New name, same organization | `rename` | Same party ID |
| Part of a party leaves and runs alone | `split` | New ID, record the predecessor |
| Parties dissolve into a new one | `merger` | New ID, record all predecessors |
| Parties share one list and one vote count | `joint_list` | One unit with several members |
| Separate lists support the same candidate or government | none | Separate parties, record the coalition in its own column |
| Evidence is missing or conflicting | none | Leave unresolved |

A similar name is a lead, not evidence. A coalition of separate lists is not a joint list.

## Common errors

- Joining a joint list to all its members and summing. The votes are counted once per member.
- Using an undated crosswalk, which applies today's party to every past election.
- Dropping unmatched rows, which raises every other party's share.
- Reading an allocated joint list vote as an observed result.
- Giving a joint list the average position of its members without saying so.

## Report

Start with the choices made: option used, whether the researcher chose it or it is a default, and the alternatives. Then return the harmonized table, the crosswalk with evidence, the unresolved rows with their vote share, and totals by election before and after the join. If votes were allocated, name the rule, label those rows as imputed and show the results without allocation too.

## More detail

- Read [references/reference.md](references/reference.md) for the crosswalk fields, Party Facts, and allocation rules.
- Adapt [examples/harmonize.R](examples/harmonize.R) or, in Stata, [examples/harmonize.do](examples/harmonize.do) for a working pipeline. It covers a renaming, a split and a joint list, lets the researcher change the treatment of splits and joint lists, and saves the choices with the results. [examples/check.R](examples/check.R) tests it, including seven inputs that must be rejected.

The files under More detail are not part of Chat.md. Attach them separately if needed.

## polsci-causal-design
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

The files under More detail are not part of Chat.md. Attach them separately if needed.


## polsci-process-tracing
# Choose cases and evaluate competing mechanisms

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

## What the case study is for

A credible estimate still leaves questions open: the mechanism, the quality of the measures, the assumptions, and where the result applies. Combine methods by integration: one method gives the answer, and the other tests what the first takes for granted. Two studies side by side that merely agree add little.

| Design | Order | Task of the case study |
|---|---|---|
| Explanatory | Regression, then cases | Test the mechanism, the measures or an assumption behind the estimate |
| Exploratory | Cases, then regression | Find concepts, variables and hypotheses to test on other data |
| Convergent | Both on the same question | State in advance what agreement and disagreement would mean |

## The researcher decides

The right treatment depends on the research question. Before choosing cases or reading evidence, show the choices below that apply, with the default, the alternatives and what each one changes. Ask the researcher to choose. Never present a default as the only correct option.

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Purpose of the cases | None. The researcher states it before seeing names | See the table below | Which cases are chosen and what they can show |
| Number of cases | As many as can be studied in depth, with the reason | One, a pair, or one for each type | Depth against variety |
| Rival explanation | The strongest one in the literature | Several rivals, or a combination of mechanisms | What the evidence can discriminate |
| Relation between rivals | Stated for each pair | Exclusive, compatible, or one part of the other | Whether support for one counts against the other |
| Reading of the evidence | Named tests: straw in the wind, hoop, smoking gun, doubly decisive | Explicit probabilities as ranges | Precision of the judgment, and how open it is to criticism |
| Accounts with the same origin | Count once | Count separately, with a reason for independence | Strength of the conclusion |

If the researcher does not answer, use the defaults, mark the output as provisional and list the open choices. Record every choice, who made it and why. When a choice could change the conclusion, show the results under at least one alternative.

Some steps are not optional. Write the observable implications of every mechanism before reading the evidence, say how cases were chosen, report evidence against the preferred explanation, and give a precise locator for every source.

## Which case for which purpose

| Purpose | Case | How to find it after a regression |
|---|---|---|
| See whether the mechanism operates | Typical | Small residual, with low and with high values of the cause |
| Find what the model leaves out, or a bad measure | Deviant | Large residual |
| Check the cases that drive the estimate | Influential | Cook's distance, DFBETA |
| Explore | Extreme on the cause | Far from the mean of the cause |
| Cover the variation | Diverse | One for each combination of cause and outcome |
| Compare under control | Most similar | Alike in the controls, different in the cause |
| Rule out necessary causes | Most different | Different in most respects, same outcome |

For discovery, Seawright (2016) favors deviant cases and cases extreme on the cause. The same study finds typical cases, most similar pairs and cases extreme on the outcome less useful than often assumed. Residuals depend on the model: if the model is wrong, a "typical" case can be typical of nothing.

## Steps

1. State the question, the task of the case study and what result would count against the estimate or the mechanism.
2. Choose cases by the stated purpose. Report the rule, the candidates and any case dropped for lack of access.
3. Define at least two rival mechanisms as chains of steps, with who acts and why. For each step write what should be observed if it is true, and if the rival is true.
4. Construct a dated source ledger with precise locators, provenance and dependence between accounts.
5. For each observation ask two questions: how expected is it under the first mechanism, and how expected under the rival? Distinguish missing evidence from evidence of absence: would the archive have kept it?
6. Return a timeline, rival-explanation matrix, disconfirming evidence and the next discriminating source to seek.
7. Go back to the regression. A variable found in a deviant case is a hypothesis. Testing it on the same data is exploration, so look for other data or other implications.

## The four tests

| Test | Expected if the mechanism is true | Surprising if it is false | If it passes | If it fails |
|---|---|---|---|---|
| Straw in the wind | No | No | Weak support | Weakens slightly |
| Hoop | Yes | No | Remains possible | Counts heavily against |
| Smoking gun | No | Yes | Strong support | Weakens slightly |
| Doubly decisive | Yes | Yes | Strong support, and against the rival | Counts heavily against |

## Common errors

- Choosing cases because they are convenient or famous, and giving the reason afterwards.
- Choosing cases that could only illustrate the estimate, never contradict it.
- Treating support for one mechanism as evidence against a compatible one.
- Counting a newspaper that quotes a witness as a second witness.
- Reading silence in an incomplete archive as proof that nothing happened.
- Turning interviews into a treatment. In an experiment, interview both groups, or wait until outcomes are measured.
- Reporting exact probabilities for judgments that are rough.

## Report

Start with the choices made: option used, whether the researcher chose it or it is a default, and the alternatives. Then return the rule for choosing cases, the implications written in advance, the timeline, the evidence with its source and test, the evidence against the preferred explanation, and the strongest claim that the cases support. Protect the people interviewed: give no name or detail that identifies them without their consent.

## More detail

- Read [references/reference.md](references/reference.md) for case selection in R and Stata, the source ledger, explicit probabilities, and sources.
- Adapt [examples/select-cases.R](examples/select-cases.R) or [examples/select-cases.do](examples/select-cases.do) to choose cases after a regression.
- Adapt [examples/weigh-evidence.R](examples/weigh-evidence.R) to classify evidence and see how much the conclusion depends on the judgments in [examples/evidence.csv](examples/evidence.csv).
- The R files need [examples/common.R](examples/common.R). [examples/check.R](examples/check.R) tests them, including seven inputs that must be rejected.

The files under More detail are not part of Chat.md. Attach them separately if needed.


## polsci-political-text
# Code political texts and validate the labels

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

## The researcher decides

The right treatment depends on the research question. Before coding, show the choices below that apply to the project, with the default, the alternatives and what each one changes. Ask the researcher to choose. Never present a default as the only correct option.

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Concept | Issue salience and position coded separately | One combined measure | Whether talking about an issue is confused with supporting it |
| Coding unit | Sentence, or quasi-sentence for manifestos | Paragraph, whole document | How much context coders see, and how texts are weighted |
| Labels per unit | One | Several | Shares, agreement and error measures |
| Who labels | People code a random sample, a model codes the rest | People code everything, or a trained classifier | Cost, and the errors to correct |
| Human reference | Label agreed after resolving disagreements | One coder, majority of three, or all labels kept | What the model is compared with |
| Use of model labels in later analysis | Corrected with the human sample | Human sample only, or uncorrected labels with a warning | Bias and precision |
| Language | Original language, errors reported by language | Translate first | Which errors enter, and for whom |

If the researcher does not answer, use the defaults, mark the output as provisional and list the open choices. Record every choice, who made it and why. When a choice could change the conclusion, show the results under at least one alternative.

Some steps are not optional. Keep the original text, freeze the codebook and prompt before evaluation, evaluate on texts never used to write them, use a known random sample, and never describe model labels as human coding.

## Steps

1. Define the coding unit, languages, corpus coverage and construct. Separate issue salience from position.
2. Write inclusion and exclusion rules with borderline examples. Have two coders independently annotate a stratified pilot.
3. Keep documents from the same speech out of both training and test simultaneously. Freeze the codebook before evaluation.
4. If a model labels texts, follow the next section.
5. Report agreement, class-level errors by language and period, and examples requiring adjudication.

## Labels from a language model

1. **Ask before sending texts to an outside service.** Check personal data, copyright and the terms of the source. A model run locally is an alternative.
2. **Split by document.** Set aside development documents for writing the codebook and prompt. Do not use them for evaluation.
3. **Freeze and record** the codebook, full prompt, model name and version, settings, date and raw answers. If anything changes, evaluate again on new texts.
4. **Test stability.** Label a subset again with the same prompt and with a reworded one. Report agreement between runs.
5. **Draw the human sample at random**, with a known probability above zero for every text. Rare categories and small groups can be sampled more often. Coders must not see the model's label.
6. **Compare** with the human reference: precision and recall for each category, and by party, language and period.
7. **Correct** later estimates with the human sample. High accuracy is not enough when errors differ between the groups being compared.

The assistant must not play the part of the human coders or invent their labels.

## Read the results

| Finding | Likely meaning | Next step |
|---|---|---|
| Coders disagree on one category | The definition is unclear | Revise the rule, then code new texts |
| Coders agree, the model does not | The model misreads the category | Revise the prompt on development texts, or use another method |
| Low precision for one party | The model exaggerates that party's attention to the issue | Correct the estimates and report errors by party |
| Results change with the wording of the prompt | The label is unstable | Do not use uncorrected labels |
| Corrected and uncorrected estimates differ | Errors are related to the comparison | Report both, and base the claim on the corrected one |

Thresholds for agreement are conventions. Krippendorff suggests 0.80 for reliable data and 0.667 as the lowest level for tentative conclusions. Report the value and let the researcher judge it.

## Common errors

- Reporting overall accuracy when one category is rare.
- Improving the prompt on the same texts used to report its quality.
- Treating two runs of the same model as two independent coders.
- Choosing which texts people check because the model seemed unsure, without recording the probabilities.
- Computing standard errors as if sentences from the same speech were independent.
- Using human labels as the truth without reporting how often coders disagree.

## Report

Start with the choices made: option used, whether the researcher chose it or it is a default, and the alternatives. Then return the codebook, how texts were sampled, agreement by category, precision and recall by category and group, corrected and uncorrected estimates with uncertainty, examples that needed adjudication, and the model record from step 3.

## More detail

- Read [references/reference.md](references/reference.md) for the codebook format, a prompt template, agreement and error measures, the correction method, and sources.
- Adapt [examples/validate.R](examples/validate.R) or, in Stata, [examples/validate.do](examples/validate.do) to check labels and correct a comparison between parties. Its choices can be changed and are saved with the results. [examples/codebook.csv](examples/codebook.csv) shows a codebook with borderline examples. [examples/check.R](examples/check.R) tests the script, including seven inputs that must be rejected.

The files under More detail are not part of Chat.md. Attach them separately if needed.

## polsci-replication
# Reproduce results and reconcile R and Stata

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

## What kind of replication

| Task | Question | Data and model |
|---|---|---|
| Reproduce | Do the authors' data and code give the published numbers? | Same data, same model |
| Reconcile | Why do two programs or two versions differ? | Same data, model meant to be the same |
| Test robustness | Does the conclusion survive other reasonable choices? | Same data, other models |
| Replicate | Does the finding hold elsewhere? | New data |

Name the task first. A result that cannot be reproduced is not the same as a wrong conclusion, and a result that can be reproduced is not thereby right.

## The researcher decides

The right treatment depends on the research question. Before running anything, show the choices below that apply, with the default, the alternatives and what each one changes. Ask the researcher to choose. Never present a default as the only correct option.

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Reference result | The published table | The authors' output files, or one of two programs | What counts as a mismatch |
| Tolerance between programs | Relative difference below 0.000001 | A stated looser value for iterative or simulated estimates | Which differences are investigated |
| Tolerance against a published table | Agreement after rounding to the printed digits | Same sign and significance, reported as such | Strictness |
| Small-sample correction of clustered errors | The one used in the original | Fixed effects nested in clusters counted or not | Standard errors, more when each cluster has few observations |
| Robustness checks | None until the original is reproduced. Then a list written before seeing results | Every combination of stated choices | Risk of selecting results |

If the researcher does not answer, use the defaults, mark the output as provisional and list the open choices. Record every choice, who made it and why. When a choice could change the conclusion, show the results under at least one alternative.

Some steps are not optional. Leave the original files untouched, keep the logs of both programs, run each script independently in a clean session, and report every mismatch, including those that do not change the conclusion.

## Steps

1. Record what was received: files, versions, dates and checksums. Note what is missing.
2. Run the original code before editing it. List each change needed to make it run, such as paths or packages, separately from changes that affect results.
3. Freeze a common input. Give both programs the same file, and save from each the rows that it used.
4. Compare in this order and stop at the first level that differs. Later levels cannot be judged until the earlier ones agree.

| Level | Compare | Frequent causes |
|---|---|---|
| Sample | Keys of the rows used | Missing codes, filters, identifiers with leading zeros, dropped singletons |
| Data | Values of every variable on the same rows | Recoding, missing treated as a large number, numeric precision, dates |
| Specification | Terms and coefficients | Reference categories, fixed effects, interactions, type of weight |
| Standard errors | Errors, and whether their ratio is constant across terms | Constant ratio: finite-sample correction. Changing ratio: another estimator or cluster |
| Intervals | Limits and p-values | t or normal distribution, degrees of freedom |

5. Explain the difference by producing it: change one decision in one program and show that the numbers then agree. A cause that has not been reproduced is a hypothesis.
6. Return pass or fail for each quantity, the first level that differs, its cause, and the commands and logs.

## Robustness after reproduction

- Ask what each check tests: sample, measurement, specification or inference.
- Change one choice at a time first, then combinations.
- Show all the results that were run, not only those that agree or disagree.
- A result that loses significance has not become zero. Compare estimates and intervals.
- Be fair to the authors. Describe the difference, contact them before publishing, and separate errors from choices that others would make differently.

## Common errors

- Changing the code until the numbers match, without knowing why they did not.
- Comparing standard errors when the samples differ.
- In Stata, writing `x > 25` when `x` can be missing: missing counts as larger than any number.
- Reading an identifier such as 001 as a number in one program and as text in the other.
- Treating weights as the same because both programs accept them. In Stata `pweight`, `aweight` and `fweight` give different errors.
- Random numbers without a seed, and seeds expected to give the same draws in R and Stata.
- Reporting "replicated" without saying which quantities, and with what tolerance.

## Report

Start with the choices made: option used, whether the researcher chose it or it is a default, and the alternatives. Then return a table with each published quantity, the reproduced value, the tolerance and pass or fail, the first level that differs with its cause, the changes made to the code, software versions, and what could not be run and why.

## More detail

- Read [references/reference.md](references/reference.md) for a table of differences between R and Stata, the contents of a replication package, and sources.
- Adapt [examples/model.R](examples/model.R) and [examples/model.do](examples/model.do), which estimate one model with the frequent causes of disagreement written as options, and [examples/reconcile.R](examples/reconcile.R), which finds the first level that differs. [examples/check.R](examples/check.R) tests them, including four inputs that must be rejected.

The files under More detail are not part of Chat.md. Attach them separately if needed.
