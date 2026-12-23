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

## When to ask and when to proceed

**Ask first.** These choices change the results. Offer two to four options with their consequences.

1. What counts as the same party over time: legal entity, organization, label or party family?
2. After a split or merger, which party continues the earlier series, if any?
3. Do joint list votes stay with the list or go to its members? If to members, by which rule?
4. What happens to unresolved parties and residual categories such as "Others"?

**Use the default and say so.**

- A joint list stays one unit. Its votes are not divided.
- Splits and mergers get new party IDs, with the predecessor recorded.
- Unresolved rows stay in the output and in the denominator.
- Shares use the total in the source file. State whether that is valid votes.

**Document and proceed.** Record each match with its evidence, dates, dataset release and any difference in spelling.

**Always do.** Test keys, keep original names and IDs, and compare vote totals before and after every join.

If nobody can answer, keep the defaults, mark the output as provisional and list the open questions.

## Steps

1. Build a dated crosswalk from source ID to party ID, country and contest. Preserve original names.
2. Classify renamings, splits, mergers and joint lists separately. Require evidence for each match.
3. Test overlapping validity intervals and join multiplicity. Never distribute coalition votes without an explicit allocation rule.
4. Deliver matched and unresolved rows, sources and vote totals before and after the join.

## Classify the change

| What happened | Relation | Treatment |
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

Return the harmonized table, the crosswalk with evidence, the unresolved rows with their vote share, and totals by election before and after the join. If votes were allocated, name the rule, label those rows as imputed and show the results without allocation too.

## More detail

- Read [references/reference.md](references/reference.md) for the crosswalk fields, Party Facts, and allocation rules.
- Adapt [examples/harmonize.R](examples/harmonize.R) for a working pipeline. It covers a renaming, a split and a joint list. [examples/check.R](examples/check.R) tests it, including six inputs that must be rejected.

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
