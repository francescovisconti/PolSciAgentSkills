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

1. Map exact wording, universe, scale direction and nonresponse codes by wave.
2. Separate refusals from skips. Document strata, PSUs and weight type from the codebook. Stop design-based inference if these are unknown.
3. Define whether countries or respondents carry equal influence. Compare weighted and raw estimates on identical records.
4. Report valid N, missingness, design-based uncertainty where available and a comparability verdict per item.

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
