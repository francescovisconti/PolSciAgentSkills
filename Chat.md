Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

## polsci-elections
# Audit turnout and party vote shares across elections

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

1. Identify election, round, district and boundary vintage. Test key uniqueness before joins.
2. Verify registered >= ballots >= valid >= party votes >= 0 for single-vote contests. Flag incompatible electoral rules and zero denominators.
3. Aggregate counts before division for national rates. Compare with the unweighted district mean and explain the different target.
4. Return a reconciliation table with numerators, denominators, percentages and changes in percentage points. Avoid individual-level inferences.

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
# Review a political reform or staggered policy evaluation

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

1. Specify units, eligibility, timing, outcome, counterfactual and estimand. Draw a timeline.
2. Map adoption cohorts against never-treated or not-yet-treated controls. Flag anticipation, spillovers and unsupported horizons.
3. Check assignment-level dependence, number of clusters and post-treatment controls. Pre-trends alone cannot establish identification.
4. Return an assumption-by-evidence matrix, falsification test and strongest justified claim.

## polsci-process-tracing
# Evaluate competing mechanisms in a political case study

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

1. Define two rival mechanisms and their observable implications before reading evidence.
2. Construct a dated source ledger with precise locators, provenance and dependence between accounts.
3. For each observation assess expectedness under both mechanisms. Distinguish missing evidence from evidence of absence.
4. Return a timeline, rival-explanation matrix, disconfirming evidence and the next discriminating source to seek.

## polsci-political-text
# Validate coding of speeches or manifestos

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

1. Define the coding unit, languages, corpus coverage and construct. Separate issue salience from position.
2. Write inclusion and exclusion rules with borderline examples. Have two coders independently annotate a stratified pilot.
3. Keep documents from the same speech out of both training and test simultaneously. Freeze the codebook before evaluation.
4. Report agreement, class-level errors by language and period, and examples requiring adjudication.

## polsci-replication
# Reconcile R and Stata estimates

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

1. Freeze a common input and compare sorted sample keys, missing codes and weights.
2. Align reference categories, fixed effects, dropped groups, variance estimator and finite-sample corrections.
3. Run each script independently. Compare N, point estimates, standard errors and intervals against declared tolerances.
4. Trace the first mismatch to sample, specification or computation. Return commands, logs and pass/fail per quantity.
