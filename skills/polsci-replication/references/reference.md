# Replication reference

The example uses base R, official Stata commands and synthetic data.

## Where R and Stata differ

| Topic | R | Stata | What to do |
|---|---|---|---|
| Missing values in comparisons | `NA > 25` is `NA` | `. > 25` is true | In Stata add `if !missing(x)` |
| Missing rows in a model | Left out by default | Left out | Save the rows used: `model.frame()`, `e(sample)` |
| Reference category | First level of the factor, alphabetical by default | Lowest value, unless `ib#.` | State it in both |
| Numbers in memory | Double precision | `generate` creates `float` unless `double` is written | Use `generate double` |
| Text identifiers | `read.csv` turns 001 into 1 | `import delimited` does the same | `colClasses`, `stringcols()` |
| Robust errors | `sandwich::vcovHC` uses HC3 by default | `vce(robust)` uses HC1 in linear regression | Name the type |
| Clustered errors | `sandwich::vcovCL` on `lm` counts all dummies | `regress` with dummies and `areg` count them. `xtreg, fe` does not count effects nested in clusters | See below |
| Intervals after clustering | Depends on the package | t with G - 1 degrees of freedom in linear regression | State distribution and degrees of freedom |
| Quantiles | `quantile()` offers nine types | `summarize, detail` uses another rule than the R default | Name the type (R type 2 matches Stata) |
| Random numbers | Own generator | Own generator | Same seed, different draws. Compare with simulation error |

Defaults change between versions. Check the documentation of the version in use.

## Clustered errors with fixed effects

The usual correction is G / (G - 1) * (n - 1) / (n - k). Programs differ in k when the fixed effects are nested in the clusters, for example municipality effects with errors clustered by municipality:

- Not counted: `xtreg, fe`, `reghdfe`, and `feols` of the R package fixest.
- Counted: `regress` with dummies, `areg`, and `vcovCL` on `lm`. In fixest, `ssc(K.fixef = "full")` gives the same errors.

The fixest vignette compares these programs and lists changes between versions. With few observations in each cluster the choice matters: in the example it changes the standard error of the reform from 0.49 to 0.54.

## The example

`examples/panel.csv` has 45 municipalities in six years, and income is coded -99 in 14 rows. Both `model.R` and `model.do` save a table and the rows used.

```
Rscript --vanilla model.R
stata-se -b do model.do .
Rscript --vanilla reconcile.R r stata
```

To see how a cause is found, compare variants of the R model:

| Variant | N | Effect of high income | First level that differs |
|---|---|---|---|
| Default | 256 | 1.16 (SE 0.37) | |
| `--missing=as_high --name=slip` | 270 | 0.87 (SE 0.34) | Sample: 14 more rows |
| `--errors=all --name=lm` | 256 | 1.16 (SE 0.41) | Standard errors: nested effects counted |

## Replication package

Journals set their own rules, so read those of the target journal. *Political Analysis* (guidelines of spring 2025) asks for a README, code that runs without interaction or absolute paths, a master script, seeds, software and package versions, hardware and computing time. A common structure:

- `README`: availability of data and code, requirements, instructions, and which script makes each table and figure. The Social Science Data Editors offer a template (Vilhuber et al.).
- `data/raw` never edited, and `data/analysis` made by a script.
- `code` numbered in order, with one master script.
- `output` made entirely by the code.
- Codebook for every variable. Remove or protect what could identify people, and say how restricted data can be obtained.

Test the package on another computer, or at least in an empty folder, before sending it.

## Evidence on reproducibility

Brodeur et al. (2026) examined 110 articles in economics and political science published in 2022 and 2023 in twelve leading journals. About 85% of claims could be reproduced, about 25% of the studies had coding errors, and 72% of significant estimates stayed significant in the same direction in robustness checks. The articles are not a random sample.

## Sources

- Bergé, Laurent. "On Standard-Errors." Vignette of the R package fixest. https://cran.r-project.org/web/packages/fixest/vignettes/standard_errors.html
- Brodeur, Abel, et al. 2026. "Reproducibility and Robustness of Economics and Political Science Research." *Nature* 652: 151-156. https://doi.org/10.1038/s41586-026-10251-x
- Gould, William. "Logical Expressions and Missing Values." Stata FAQ. https://www.stata.com/support/faqs/data-management/logical-expressions-and-missing-values
- *Political Analysis*. 2025. Replication Guidelines, Spring 2025. https://cambridge.org/core/services/aop-file-manager/file/678f5f7189ee789cdb3a1df2/replication-guidelines-2025-v1.pdf
- Vilhuber, Lars, Miklós Koren, Joan Llull, Marie Connolly, and Peter Morrow. *A Template README for Social Science Replication Packages*. https://doi.org/10.5281/zenodo.7293838
