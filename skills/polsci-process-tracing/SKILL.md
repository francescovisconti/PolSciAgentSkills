---
name: polsci-process-tracing
description: Choose cases and test rival causal mechanisms within them. Use when the user asks about process tracing, hoop or smoking-gun tests, within-case evidence, archival or interview sources, event timelines, rival explanations, case selection, typical, deviant or most similar cases, nested analysis, mixed or multi-method designs, combining a regression with case studies, or how strongly the evidence supports a mechanism.
license: CC-BY-4.0 for texts, MIT for scripts and data
---
# Choose cases and evaluate competing mechanisms

Work in the user's language. Preserve raw files. Use synthetic or approved de-identified inputs. Record source, release, unit, exclusions and software versions. Separate observations, assumptions and interpretations. Ask before changing the estimand, sample or identifying assumptions. Never invent sources or claim execution without logs.

## What the case study is for

A credible estimate still leaves questions open: the mechanism, the quality of the measures, the assumptions, and where the result applies. Combine methods by integration: one method gives the answer, and the other tests what the first takes for granted. Two studies side by side that merely agree add little.

| Design | Order | Task of the case study |
|---|---|---|
| Explanatory | Regression, then cases | Test the mechanism, the measures or an assumption behind the estimate |
| Exploratory | Cases, then regression | Find concepts, variables and hypotheses to test on other data |
| Convergent | Both on the same question | State in advance what agreement and disagreement would mean |

## The researcher decides

The right treatment depends on the research question. Before choosing cases or reading evidence, show the choices below that apply, with the default, the alternatives and what each one changes. Ask the researcher to choose. Never present a default as the only correct option.

| Choice | Default | Alternatives | What it changes |
|---|---|---|---|
| Purpose of the cases | None. The researcher states it before seeing names | See the table below | Which cases are chosen and what they can show |
| Number of cases | As many as can be studied in depth, with the reason | One, a pair, or one for each type | Depth against variety |
| Rival explanation | The strongest one in the literature | Several rivals, or a combination of mechanisms | What the evidence can discriminate |
| Relation between rivals | Stated for each pair | Exclusive, compatible, or one part of the other | Whether support for one counts against the other |
| Reading of the evidence | Named tests: straw in the wind, hoop, smoking gun, doubly decisive | Explicit probabilities as ranges | Precision of the judgment, and how open it is to criticism |
| Accounts with the same origin | Count once | Count separately, with a reason for independence | Strength of the conclusion |

If the researcher does not answer, use the defaults, mark the output as provisional and list the open choices. Record every choice, who made it and why. When a choice could change the conclusion, show the results under at least one alternative.

Some steps are not optional. Write the observable implications of every mechanism before reading the evidence, say how cases were chosen, report evidence against the preferred explanation, and give a precise locator for every source.

## Which case for which purpose

| Purpose | Case | How to find it after a regression |
|---|---|---|
| See whether the mechanism operates | Typical | Small residual, with low and with high values of the cause |
| Find what the model leaves out, or a bad measure | Deviant | Large residual |
| Check the cases that drive the estimate | Influential | Cook's distance, DFBETA |
| Explore | Extreme on the cause | Far from the mean of the cause |
| Cover the variation | Diverse | One for each combination of cause and outcome |
| Compare under control | Most similar | Alike in the controls, different in the cause |
| Rule out necessary causes | Most different | Different in most respects, same outcome |

For discovery, Seawright (2016) favors deviant cases and cases extreme on the cause. The same study finds typical cases, most similar pairs and cases extreme on the outcome less useful than often assumed. Residuals depend on the model: if the model is wrong, a "typical" case can be typical of nothing.

## Steps

1. State the question, the task of the case study and what result would count against the estimate or the mechanism.
2. Choose cases by the stated purpose. Report the rule, the candidates and any case dropped for lack of access.
3. Define at least two rival mechanisms as chains of steps, with who acts and why. For each step write what should be observed if it is true, and if the rival is true.
4. Construct a dated source ledger with precise locators, provenance and dependence between accounts.
5. For each observation ask two questions: how expected is it under the first mechanism, and how expected under the rival? Distinguish missing evidence from evidence of absence: would the archive have kept it?
6. Return a timeline, rival-explanation matrix, disconfirming evidence and the next discriminating source to seek.
7. Go back to the regression. A variable found in a deviant case is a hypothesis. Testing it on the same data is exploration, so look for other data or other implications.

## The four tests

| Test | Expected if the mechanism is true | Surprising if it is false | If it passes | If it fails |
|---|---|---|---|---|
| Straw in the wind | No | No | Weak support | Weakens slightly |
| Hoop | Yes | No | Remains possible | Counts heavily against |
| Smoking gun | No | Yes | Strong support | Weakens slightly |
| Doubly decisive | Yes | Yes | Strong support, and against the rival | Counts heavily against |

## Common errors

- Choosing cases because they are convenient or famous, and giving the reason afterwards.
- Choosing cases that could only illustrate the estimate, never contradict it.
- Treating support for one mechanism as evidence against a compatible one.
- Counting a newspaper that quotes a witness as a second witness.
- Reading silence in an incomplete archive as proof that nothing happened.
- Turning interviews into a treatment. In an experiment, interview both groups, or wait until outcomes are measured.
- Reporting exact probabilities for judgments that are rough.

## Report

Start with the choices made: option used, whether the researcher chose it or it is a default, and the alternatives. Then return the rule for choosing cases, the implications written in advance, the timeline, the evidence with its source and test, the evidence against the preferred explanation, and the strongest claim that the cases support. Protect the people interviewed: give no name or detail that identifies them without their consent.

## More detail

- Read [references/reference.md](references/reference.md) for case selection in R and Stata, the source ledger, explicit probabilities, and sources.
- Adapt [examples/select-cases.R](examples/select-cases.R) or [examples/select-cases.do](examples/select-cases.do) to choose cases after a regression.
- Adapt [examples/weigh-evidence.R](examples/weigh-evidence.R) to classify evidence and see how much the conclusion depends on the judgments in [examples/evidence.csv](examples/evidence.csv).
- The R files need [examples/common.R](examples/common.R). [examples/check.R](examples/check.R) tests them, including seven inputs that must be rejected.
