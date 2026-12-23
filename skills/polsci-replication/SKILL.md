---
name: polsci-replication
description: Find out why R and Stata give different estimates for the same model. Use when the user replicates a paper, translates code between R and Stata, or sees mismatched N, coefficients, standard errors, fixed effects, weights, missing-value handling or reference categories.
license: CC-BY-4.0
---
# Reconcile R and Stata estimates

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

1. Freeze a common input and compare sorted sample keys, missing codes and weights.
2. Align reference categories, fixed effects, dropped groups, variance estimator and finite-sample corrections.
3. Run each script independently. Compare N, point estimates, standard errors and intervals against declared tolerances.
4. Trace the first mismatch to sample, specification or computation. Return commands, logs and pass/fail per quantity.
