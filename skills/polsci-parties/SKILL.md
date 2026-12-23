---
name: polsci-parties
description: Harmonize party names, IDs and vote totals across elections and datasets. Use when the user links ParlGov, Manifesto Project, CHES, Party Facts or national results, builds a party crosswalk, or handles renamed parties, splits, mergers, joint lists, coalitions, or votes duplicated by a join.
license: CC-BY-4.0 for texts, MIT for scripts and data
---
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
