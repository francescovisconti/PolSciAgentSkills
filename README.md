# PolSciAgentSkills · 0.1.0

Research protocols for political science. Each skill can be read independently. The executable examples use synthetic data.

- [polsci-elections](skills/polsci-elections/SKILL.md) — Audit turnout and party vote shares across elections
- [polsci-survey](skills/polsci-survey/SKILL.md) — Measure political attitudes and compare them across waves and countries
- [polsci-parties](skills/polsci-parties/SKILL.md) — Harmonize parties and coalitions across datasets
- [polsci-causal-design](skills/polsci-causal-design/SKILL.md) — Choose controls and review studies of reforms, close elections, experiments and instrumental variables
- [polsci-process-tracing](skills/polsci-process-tracing/SKILL.md) — Choose cases and evaluate competing mechanisms within them
- [polsci-political-text](skills/polsci-political-text/SKILL.md) — Code political texts, with or without a language model, and validate the labels
- [polsci-replication](skills/polsci-replication/SKILL.md) — Reproduce results, reconcile R and Stata, and prepare replication packages

## Acknowledgments

PolSciAgentSkills draws on two projects in economics:

- [Antonio Mele — awesome-econ-ai-stuff](https://github.com/meleantonio/awesome-econ-ai-stuff) inspired the modular catalog organized around research tasks.
- [Jonas Weinert — EconAgentSkills](https://github.com/JonasWeinert/EconAgentSkills) inspired the reproducibility checks and the practice of reserving key methodological decisions for the researcher.

The political science protocols and synthetic election example were written for this project. Neither upstream repository is required to run them.

## Quick start

In ChatGPT or Claude attach Chat.md and examples/votes.csv to a dedicated project or conversation. Ask “Apply polsci-elections. Show national turnout and the unweighted district mean for 2020. Explain why they differ.” Expect 75% versus 70%. Use polsci-replication for an independent review.

For Codex and Claude Code on macOS or Linux, run the installer from any directory and give the project to install into. Without an argument it uses the current directory.

    sh path/to/PolSciAgentSkills/install.sh path/to/project

Restart the session. Ask Codex for $polsci-elections or invoke /polsci-elections in Claude Code. The installer copies each skill with its references and examples, and skips existing skills. For updates compare copies manually.

## Reproduce from the repository root

    Rscript --vanilla examples/run.R
    stata-se -b do examples/run.do
    Rscript --vanilla examples/check.R

Alternatively use a fresh Stata session in this directory and run `do examples/run.do`. The do-file clears memory. Use a clean folder to avoid stale output. The check requires both exports and absolute differences below 1e-8 percentage points. The demo assumes one vote per ballot, stable districts and complete counts. No external R or Stata packages required.

A longer election example compares two elections in which municipalities merge and split. The R check must end with `OK: elections example and 7 failure cases`, and the Stata file prints `OK: Stata matches the expected values`.

    Rscript --vanilla skills/polsci-elections/examples/compare.R
    Rscript --vanilla skills/polsci-elections/examples/check.R
    stata-se -b do skills/polsci-elections/examples/compare.do skills/polsci-elections/examples

Turnout rises by 3.0 points among registered voters and falls by 2.7 points in the voting-age population. The scripts accept other definitions, listed at the top of each file.

The party example exists in R and in Stata. The R check must end with `OK: parties example and 7 failure cases`, and the do-file prints `OK: Stata matches the expected values`.

    Rscript --vanilla skills/polsci-parties/examples/harmonize.R
    Rscript --vanilla skills/polsci-parties/examples/check.R
    stata-se -b do skills/polsci-parties/examples/harmonize.do skills/polsci-parties/examples

A joint list keeps its 210 votes as one unit. A naive join counts them twice and raises the 2022 total from 1,000 to 1,210.

How to treat joint lists and splits is a research choice. The script prints the option used and its alternatives, saves them in `result-choices.csv`, and accepts `--allocate=previous_votes` and `--splits=combined`. With splits combined, the Liberal Union gains 2 points in 2022 instead of losing 11.

The survey examples exist in R and in Stata. The last R command must end with `OK: survey examples and 13 failure cases`, and each do-file prints `OK: Stata matches the expected values`.

    Rscript --vanilla skills/polsci-survey/examples/compare.R
    Rscript --vanilla skills/polsci-survey/examples/measure.R
    Rscript --vanilla skills/polsci-survey/examples/vignettes.R
    Rscript --vanilla skills/polsci-survey/examples/list.R
    Rscript --vanilla skills/polsci-survey/examples/check.R
    stata-se -b do skills/polsci-survey/examples/measure.do skills/polsci-survey/examples

The first compares trust in parliament across two waves. In wave 1 the scale is reversed, and "don't know" is coded 88. In country Y the raw codes show the share scoring 6 to 10 rising from 27% to 67%. After recoding and weighting it falls from 72% to 50%, with a standard error of 13.6 points for the change. The script accepts `--outcome=mean`, `--dontknow=denominator` and `--pool=countries_equal` or `--pool=population`, and saves the options used. The other three test whether two countries can be compared on a scale, correct for a different use of the answers with vignettes, and estimate a sensitive behavior with a list experiment.

The causal design examples exist in R and in Stata. The last R command must end with `OK: causal-design examples and 19 failure cases`, and each do-file prints `OK: Stata matches the expected values`.

    Rscript --vanilla skills/polsci-causal-design/examples/controls.R
    Rscript --vanilla skills/polsci-causal-design/examples/experiment.R
    Rscript --vanilla skills/polsci-causal-design/examples/staggered.R
    Rscript --vanilla skills/polsci-causal-design/examples/close-elections.R
    Rscript --vanilla skills/polsci-causal-design/examples/conjoint.R
    Rscript --vanilla skills/polsci-causal-design/examples/check.R
    stata-se -b do skills/polsci-causal-design/examples/controls.do skills/polsci-causal-design/examples

The Stata versions of the other four files run in the same way. The examples cover the choice of control variables, a canvassing experiment analyzed with an instrumental variable, a reform adopted in different years, narrowly won seats and a candidate-choice experiment. In the first, the coefficient falls from 5.2 to 3.1 when a variable affected by both treatment and outcome is added as a control. In the staggered example the true average effect is 2.11 points. The group-time estimate is 1.88 and two-way fixed effects give 1.50. Each script accepts other research choices, listed at the top of the file.

The process tracing examples choose cases after a regression, in R and in Stata, and weigh evidence between two mechanisms, in R. The last R command must end with `OK: process-tracing examples and 7 failure cases`, and the do-file prints `OK: Stata matches the expected values`.

    Rscript --vanilla skills/polsci-process-tracing/examples/select-cases.R
    Rscript --vanilla skills/polsci-process-tracing/examples/weigh-evidence.R
    Rscript --vanilla skills/polsci-process-tracing/examples/check.R
    stata-se -b do skills/polsci-process-tracing/examples/select-cases.do skills/polsci-process-tracing/examples

The four regions that the regression predicts worst all had a plant closure, which the model leaves out.

The political text example exists in R and in Stata and calls no language model: its labels are synthetic. The R check must end with `OK: political-text example and 7 failure cases`, and the do-file prints `OK: Stata matches the expected values`.

    Rscript --vanilla skills/polsci-political-text/examples/validate.R
    Rscript --vanilla skills/polsci-political-text/examples/check.R
    stata-se -b do skills/polsci-political-text/examples/validate.do skills/polsci-political-text/examples

The model labels put the gap between two parties at 11.2 points. The true gap is 4.6. Corrected with a sample coded by people, the estimate is 2.5 with a standard error of 3.0.

The replication example estimates one model in R and in Stata and finds the first level at which two results differ. The third command must report no difference, and the last must end with `OK: replication example and 4 failure cases`.

    Rscript --vanilla skills/polsci-replication/examples/model.R
    stata-se -b do skills/polsci-replication/examples/model.do skills/polsci-replication/examples
    Rscript --vanilla skills/polsci-replication/examples/reconcile.R r stata
    Rscript --vanilla skills/polsci-replication/examples/check.R

## Contribute

Use any skill with an examples folder as a model. State every methodological default with its alternatives, and leave the decision to the researcher. Propose a focused SKILL.md with a synthetic example, expected output and failure case. For example, duplicate a district-year in a disposable copy. Both scripts should stop. Never commit research microdata.

## License and citation

Scripts and synthetic data are under the [MIT License](LICENSE). Texts, including the skills, are under [CC BY 4.0](LICENSE-CONTENT.md). To cite the project use [CITATION.cff](CITATION.cff).
