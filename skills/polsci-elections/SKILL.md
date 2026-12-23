---
name: polsci-elections
description: Audit turnout and party vote shares across elections. Use for elections tasks in political science.
---
# Audit turnout and party vote shares across elections

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

1. Identify election, round, district and boundary vintage. Test key uniqueness before joins.
2. Verify registered >= ballots >= valid >= party votes >= 0 for single-vote contests. Flag incompatible electoral rules and zero denominators.
3. Aggregate counts before division for national rates. Compare with the unweighted district mean and explain the different target.
4. Return a reconciliation table with numerators, denominators, percentages and changes in percentage points. Avoid individual-level inferences.
