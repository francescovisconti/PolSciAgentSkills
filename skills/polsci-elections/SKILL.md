---
name: polsci-elections
description: Audit election results and compare turnout and party vote shares from district, municipal or polling-station counts. Use when the user works with electoral returns, turnout, registered voters or voting-age population, valid or blank ballots, swings, volatility, the effective number of parties, municipal mergers or boundary changes, vote flows, or a national rate that does not match the district average.
license: CC-BY-4.0 for texts, MIT for scripts and data
---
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
