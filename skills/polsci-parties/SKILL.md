---
name: polsci-parties
description: Harmonize party names, IDs and vote totals across elections and datasets. Use when the user links ParlGov, Manifesto Project, CHES, Party Facts or national results, builds a party crosswalk, or handles renamed parties, splits, mergers, joint lists, coalitions, or votes duplicated by a join.
license: CC-BY-4.0 for texts, MIT for scripts and data
---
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
