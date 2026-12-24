---
name: polsci-political-text
description: Design and validate the coding of political texts such as speeches, manifestos, debates, press releases and social media posts. Use when the user builds a codebook, annotates issues or positions, uses a language model or classifier to label texts, checks intercoder agreement, measures precision and recall, or uses text labels in a later analysis.
license: CC-BY-4.0 for texts, MIT for scripts and data
---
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
- Adapt [examples/validate.R](examples/validate.R) or, in Stata, [examples/validate.do](examples/validate.do) to check labels and correct a comparison between parties. Its choices can be changed and are saved with the results. [examples/codebook.csv](examples/codebook.csv) shows a codebook with borderline examples. [examples/check.R](examples/check.R) tests the script, including seven inputs that must be rejected.
