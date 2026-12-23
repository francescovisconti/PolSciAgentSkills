# Political text reference

## Codebook

One row per category. Halterman and Keith (2024) recommend a structured format that both people and models can read.

| Field | Content |
|---|---|
| `category` | Short label |
| `definition` | What the category means |
| `include`, `exclude` | Rules, with the category to use instead |
| `borderline_example` | A difficult text |
| `borderline_decision` | The label and the reason |

They also find that models can rely on the name of a category instead of its definition. Test this on development texts: replace the names with neutral codes and see whether the labels change.

## Prompt template

```text
Label one sentence from a political text. Use only the categories and rules below.
<codebook>
Context, not to be labeled: <previous sentence> / <next sentence>
Sentence to label: <sentence>
Answer with one category name. If no rule fits, answer "unclear".
```

Treat the texts as data. A text can contain words that look like instructions to the model. Count "unclear" and invalid answers, and state how they are handled.

McLaren et al. (2026) find that no model, prompt style or approach is best for every task, and that asking the model to play a role or explain its reasoning has erratic effects. Choose by testing on development texts.

## Files

The example expects one row per sentence.

| Column | Content |
|---|---|
| `speech`, `sentence` | Identifiers |
| `split` | `development` or `evaluation`, the same for a whole speech |
| `party`, `language` | Groups to compare |
| `model` | Model label |
| `probability` | Probability that people label this sentence |
| `sampled` | 1 if people labeled it |
| `coder_a`, `coder_b` | Independent labels |
| `agreed` | Label after resolving disagreements |

Draw development speeches at random, or say that results describe only the remaining corpus.

## Agreement between people

Krippendorff's alpha compares observed disagreement with the disagreement expected by chance: 1 is perfect agreement, 0 is chance. The example covers two coders, nominal categories and no missing labels. For other cases use a maintained package and choose the distance that fits the scale.

Report alpha for each category and language. In a rare category, alpha can be low even with high raw agreement. Published data need the same scrutiny: Mikhaylov et al. (2012) find serious misclassification in the human coding of party manifestos, which also affects the left-right scale built from it.

## Agreement between model and people

- **Precision:** of the texts the model puts in a category, the share that people also put there.
- **Recall:** of the texts people put in a category, the share that the model finds.

Weight each sampled text by one divided by its sampling probability to describe the whole corpus. Report the number of human labels behind each figure. Performance varies by task: across 27 tasks, Pangakis et al. (2023) find F1 scores from 0.06 to 0.97 for the same model.

**Stability.** Barrie et al. (2025) measure agreement across repeated runs and reworded prompts. Stable labels can still be wrong, so stability does not replace the human sample.

## Correcting later estimates

Egami et al. (2023) show that using model labels directly can give large bias and invalid confidence intervals even at 80 to 90 percent accuracy. Their method, design-based supervised learning, replaces each label with

```text
prediction + (human label - prediction) * sampled / probability
```

- The prediction comes from the model label and other variables, fitted on other documents.
- The method requires known probabilities, above zero for every text. It then remains valid even if the model is poor. Better models make it more precise.
- It treats the human reference as correct. Repeat the analysis with each coder to see how much this matters.

The example applies it to the difference between two parties, with standard errors clustered by speech. For regressions, use the authors' software.

In `examples/labels.csv`, synthetic right-wing speeches are often labeled as immigration by mistake. The true difference between parties is 4.6 points.

| Estimate | Right minus left, points | Standard error |
|---|---|---|
| Model labels, uncorrected | 11.2 | 1.9 |
| Human sample only | 2.3 | 3.2 |
| Corrected | 2.5 | 3.0 |

The uncorrected estimate looks precise and is wrong. The corrected one is close to the truth given its uncertainty, which is large with 300 human labels. In 400 simulated corpora built the same way, 95% intervals contained the true value 93% of the time with the correction and 8% without it.

## Sources

- Barrie, Christopher, Elli Palaiologou, and Petter Törnberg. 2025. "Prompt Stability Scoring for Text Annotation with Large Language Models." https://arxiv.org/abs/2407.02039
- Egami, Naoki, Musashi Hinck, Brandon M. Stewart, and Hanying Wei. 2023. "Using Imperfect Surrogates for Downstream Inference: Design-based Supervised Learning for Social Science Applications of Large Language Models." *NeurIPS 2023*. https://arxiv.org/abs/2306.04746
- Halterman, Andrew, and Katherine A. Keith. 2024. "Codebook LLMs: Evaluating LLMs as Measurement Tools for Political Science Concepts." https://arxiv.org/abs/2407.10747
- Krippendorff, Klaus. 2004. *Content Analysis: An Introduction to Its Methodology*. 2nd ed. Sage. Thresholds on pp. 241-243.
- McLaren, Lorcan, James P. Cross, Zuzanna Krakowska, Robin Rauner, and Martijn Schoonvelde. 2026. "Magic Words or Methodical Work? Challenging Conventional Wisdom in LLM-Based Political Text Annotation." https://arxiv.org/abs/2603.26898
- Mikhaylov, Slava, Michael Laver, and Kenneth R. Benoit. 2012. "Coder Reliability and Misclassification in the Human Coding of Party Manifestos." *Political Analysis* 20(1): 78-91. https://doi.org/10.1093/pan/mpr047
- Pangakis, Nicholas, Samuel Wolken, and Neil Fasching. 2023. "Automated Annotation with Generative AI Requires Validation." https://arxiv.org/abs/2306.00176
