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
- Adapt [examples/harmonize.R](examples/harmonize.R) for a working pipeline. It covers a renaming, a split and a joint list, lets the researcher change the treatment of splits and joint lists, and saves the choices with the results. [examples/check.R](examples/check.R) tests it, including seven inputs that must be rejected.

The files under More detail are not part of Chat.md. Attach them separately if needed.

## polsci-causal-design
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
- Adapt [examples/validate.R](examples/validate.R) to check labels and correct a comparison between parties. Its choices can be changed and are saved with the results. [examples/codebook.csv](examples/codebook.csv) shows a codebook with borderline examples. [examples/check.R](examples/check.R) tests the script, including seven inputs that must be rejected.

The files under More detail are not part of Chat.md. Attach them separately if needed.

## polsci-replication
# Reconcile R and Stata estimates

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

1. Freeze a common input and compare sorted sample keys, missing codes and weights.
2. Align reference categories, fixed effects, dropped groups, variance estimator and finite-sample corrections.
3. Run each script independently. Compare N, point estimates, standard errors and intervals against declared tolerances.
4. Trace the first mismatch to sample, specification or computation. Return commands, logs and pass/fail per quantity.
