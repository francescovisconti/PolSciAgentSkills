# Party harmonization reference

## Crosswalk fields

One row per source ID, party ID and validity period. The example keeps to one country and one type of contest. Add `country`, `dataset` and `contest` to the key when they vary.

| Field | Content |
|---|---|
| `source_id` | ID in the source file, never recoded |
| `party_id` | Harmonized ID |
| `relation` | `same`, `rename`, `split`, `merger` or `joint_list` |
| `predecessor` | Earlier party ID or IDs, for splits and mergers |
| `valid_from`, `valid_to` | First and last election year covered, both included |
| `evidence` | Document or dataset release, with page, URL or record ID |

Use election dates instead of years if a country votes more than once in a year.

Tests before any join:

- One source ID maps to one party ID per election, unless every row is `joint_list`.
- Validity periods for the same source ID and party ID do not overlap.
- Two source rows that reach the same party ID in one election need a decision before summing.

## Linking datasets with Party Facts

[Party Facts](https://partyfacts.herokuapp.com/) links party IDs from datasets such as the Manifesto Project and ParlGov through shared core parties. Check its answers against your own evidence for the elections you study.

1. Download the [external parties table](https://partyfacts.herokuapp.com/download/external-parties-csv/). Record the date, or use a stable version from its [Dataverse](https://dataverse.harvard.edu/dataverse/partyfacts).
2. Filter on `dataset_key`. Join `dataset_party_id` to the ID in your dataset. Read both as text.
3. Match the two datasets on `partyfacts_id`. There are no direct links between external datasets.
4. Count matches on both sides before and after. Inspect every ID with more than one match.

```r
links <- read.csv("external-parties.csv", colClasses = "character")
a <- links[links$dataset_key == "manifesto" & links$partyfacts_id != "", ]
b <- links[links$dataset_key == "parlgov" & links$partyfacts_id != "", ]
pairs <- merge(a[c("dataset_party_id", "partyfacts_id")],
               b[c("dataset_party_id", "partyfacts_id")],
               by = "partyfacts_id", suffixes = c("_manifesto", "_parlgov"))
repeated <- pairs[duplicated(pairs$partyfacts_id) |
                  duplicated(pairs$partyfacts_id, fromLast = TRUE), ]
```

Points from its [codebook](https://partyfacts.herokuapp.com/documentation/codebook/) that affect a join:

- An external party can link to several core parties. One is the primary link, chosen by the longest overlap in time.
- An alliance is normally a core party only if it ran in at least two elections. Others go to a technical category.
- Linking of small parties may be incomplete, and so is the coding of party changes and names.

Party Facts gives a link between IDs. It does not decide whether a party after a split is the same party for your research question.

## Splits and mergers

| Treatment | Suits questions about | Main weakness |
|---|---|---|
| New ID for the new party | Party system change, number of parties | The earlier series shows a break |
| Combine with predecessors or successors | Long-term support for a political area | Hides competition between the parts |
| One party continues the earlier series | Organizations and their survival | Needs a defensible rule for who continues |

For a merger, combining means summing the predecessors in earlier elections. The example script can combine a split. It does not combine mergers.

## Dividing joint list votes

Divide votes only if the question needs one figure per party and the researcher chooses the rule.

| Rule | Assumption | Main weakness |
|---|---|---|
| No allocation | None | No figure for each member |
| Previous separate votes | Relative strength has not changed | Fails for new parties and after large shifts |
| Seats won by each member | Seats reflect votes | Reflects bargaining over candidate places |
| Survey vote intention | Respondents distinguish the members | Sampling error, small groups |

Report the main result under at least two treatments, one of them without allocation. If the conclusion changes, say so.

## Joint list or coalition: Italy 2022

In the 2022 general election Alleanza Verdi e Sinistra was a joint list of Europa Verde and Sinistra Italiana, with one vote count. Fratelli d'Italia, Lega and Forza Italia were in the same coalition but ran separate lists in the proportional part, so each has its own votes. Code the first as `joint_list`. Keep the others as separate parties with a coalition column. Cite the official results when you use either case.

## Citation

Döring, Holger, and Sven Regel. 2019. "Party Facts: A Database of Political Parties Worldwide." *Party Politics* 25(2): 97-109. https://doi.org/10.1177/1354068818820671
