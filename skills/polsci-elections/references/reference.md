# Election results reference

## Turnout denominators

| Denominator | Includes | Main weakness |
|---|---|---|
| Registered voters | People on the register | Registers can keep people who died or moved, and miss citizens who never registered |
| Voting-age population | Residents above the voting age | An estimate, which can include people without the right to vote |
| Eligible population | People with the right to vote | Needs several sources and assumptions |

International IDEA publishes the first two and explains [their limits](https://www.idea.int/data-tools/data/voter-turnout-database/). Definitions vary by source, so read the one you use. The choice can reverse a conclusion: McDonald and Popkin (2001) show that the apparent decline in turnout in the United States after 1972 came from growth in the number of ineligible residents, not from more abstention.

This is a question of measurement validity. Adcock and Collier (2001) separate the concept, its definition, the indicator and the scores. Ask at which of these steps two studies differ.

## Boundary changes

1. List mergers, splits and transfers between the two dates, with the legal date and source. For Italy, Istat publishes [municipal codes and changes](https://www.istat.it/classificazione/codici-dei-comuni-delle-province-e-delle-regioni/) through SITUAS.
2. Match by official code, not by name.
3. **Common areas.** Join units until each area is the same in both elections. Results are exact, with fewer units.
4. **New boundaries.** Divide old counts with a share, usually population. This keeps more units, and assumes that voters are the same across the divided municipality. Label these values as estimates.
5. Apply shares to counts, then compute percentages.

The German Election Database documents a large application of this approach, and the errors that come from allocating postal votes reported for several municipalities together (Heddesheimer et al. 2025).

Columns in `examples/boundaries.csv`:

| Column | Content |
|---|---|
| `old_code`, `new_code` | Municipality in the first and second election |
| `old_share` | Share of the old municipality that goes to the new one. Sums to 1 for each old code |
| `common_code` | Smallest area that is the same in both elections |
| `change`, `evidence` | Type of change and its source |

## Party system indices

Shares are proportions of valid votes, unless stated otherwise.

- **Effective number of parties** (Laakso and Taagepera 1979): `1 / sum(share^2)`.
- **Volatility** (Pedersen 1979): `sum(abs(share_2 - share_1)) / 2`.
- **Disproportionality**, the least squares index (Gallagher 1991): `sqrt(sum((votes - seats)^2) / 2)`, with votes and seats as percentages.

"Others" is not a party. For these indices, Gallagher's [notes](https://www.tcd.ie/Political_Science/about/people/Michael.Gallagher/ElSystems/Docts/IndicesCalc.pdf) usually prefer to enter it but leave it out of the sum, and warn never to treat it as one party in the least squares index. Report its size. If it is large, the indices are uncertain.

Volatility depends on decisions about splits, mergers and small parties. Casal Bértoa et al. (2016) find that decisions about continuity matter most, and suggest reporting two versions as bounds: one that links few parties across a split or merger, and one that combines all the parts. Make these decisions with polsci-parties. They also suggest leaving out "Others". The example counts it as one party, which affects volatility, so report which version you use.

## Vote flows and ecological inference

Shively (1969) reviews the problem raised by Robinson: a relationship between areas can be much stronger than the one between individuals, or different. Methods that estimate flows, such as Goodman's regression or King's model, need assumptions about how behavior varies between areas. Kuriwaki and McCartan (2026) argue that versions without covariates rest on an assumption that is often implausible, and recommend covariates and sensitivity analysis.

Before reporting flows:

- use small units with stable boundaries;
- account for people who entered or left the electorate;
- report how many estimates fall outside 0 to 100 percent before any correction;
- compare with survey or panel data;
- call the result an estimate of flows, not observed behavior.

The example does not estimate flows.

## The example

`examples/returns.csv` has ten synthetic municipalities in each election. Two merge, one splits, and the register is cleaned between the elections.

| Change in turnout, points | Counts added first | Mean of municipalities |
|---|---|---|
| Registered voters | +3.0 | +1.8 |
| Voting-age population | -2.7 | -5.0 |

The same data support "turnout rose" and "turnout fell". Say which definition the claim uses, and why it fits the question.

## Sources

- Adcock, Robert, and David Collier. 2001. "Measurement Validity: A Shared Standard for Qualitative and Quantitative Research." *American Political Science Review* 95(3): 529-546. https://doi.org/10.1017/S0003055401003100
- Casal Bértoa, Fernando, Kevin Deegan-Krause, and Tim Haughton. 2016. "The Volatility of Volatility: Assessing Uses of the Pedersen Index to Measure Changes in Party Vote Shares." NICEP Working Paper 2016-10. https://nottingham.ac.uk/research/groups/nicep/documents/working-papers/2016-10-casal-bertoa-deegan-krause-haughton.pdf
- Gallagher, Michael. 1991. "Proportionality, Disproportionality and Electoral Systems." *Electoral Studies* 10(1): 33-51.
- Heddesheimer, Vincent, Hanno Hilbig, Florian Sichart, and Andreas Wiedemann. 2025. "GERDA: The German Election Database." *Scientific Data*. https://doi.org/10.1038/s41597-025-04811-5
- Kuriwaki, Shiro, and Cory McCartan. 2026. "The Role of Confounders and Linearity in Ecological Inference: A Reassessment." https://arxiv.org/abs/2601.07668
- Laakso, Markku, and Rein Taagepera. 1979. "'Effective' Number of Parties: A Measure with Application to West Europe." *Comparative Political Studies* 12(1): 3-27. https://doi.org/10.1177/001041407901200101
- McDonald, Michael P., and Samuel L. Popkin. 2001. "The Myth of the Vanishing Voter." *American Political Science Review* 95(4): 963-974.
- Pedersen, Mogens N. 1979. "The Dynamics of European Party Systems: Changing Patterns of Electoral Volatility." *European Journal of Political Research* 7(1): 1-26.
- Shively, W. Phillips. 1969. "'Ecological' Inference: The Use of Aggregate Data to Study Individuals." *American Political Science Review* 63(4): 1183-1196. https://doi.org/10.2307/1955079
