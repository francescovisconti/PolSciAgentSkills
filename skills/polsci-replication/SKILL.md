---
name: polsci-replication
description: Reproduce published results, reconcile R and Stata estimates, and prepare replication packages. Use when the user replicates a paper, translates code between R and Stata, sees mismatched N, coefficients, standard errors, fixed effects, weights, missing-value handling or reference categories, checks how robust a published result is, or prepares data, code and a README for a journal or Dataverse.
license: CC-BY-4.0 for texts, MIT for scripts and data
---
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
