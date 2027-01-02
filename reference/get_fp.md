# Get first preference votes by division

Every candidate's first preference votes in every division, split by how
they were cast.

## Usage

``` r
get_fp(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per candidate and one for informal votes in each
division:

- state, division_id, division:

  The division, with the AEC's number for it.

- candidateid, surname, given_name, ballotposition:

  The candidate. Most people who stand again get a new number, so do not
  match candidates between elections by `candidateid`.

- elected, historicelected:

  `"Y"` if the candidate won, and if they were a member going into the
  election, otherwise `"N"`. A member who moved to another seat has
  `"Y"` there too: Julia Banks, the member for Chisholm, in Flinders
  in 2019. The 2004 files do not say who was a member, so
  `historicelected` is missing there.

- party, party_name:

  Party code and name. Group by the code: the names vary, so that Labor
  (`"ALP"`) is Australian Labor Party in some states and Labor in
  others. One Nation, Queensland's Liberal National Party and the
  Australian Democrats have one code throughout, though the AEC changed
  theirs: `"ON"` (`HAN` in the AEC's files for 2004), `"LNP"` (`LNQ`
  in 2010) and `"DEM"` (`AUD` from 2019). A party that took a new name
  can have two codes: the Liberal Democrats are `"LDP"` to 2022 and
  `"LTP"`, for Libertarian, in 2025. The Coalition has several codes:
  `"LP"`, `"NP"`, `"LNP"` in Queensland and `"CLP"` in the Northern
  Territory. `"IND"` is an independent. `"NAFD"` is a candidate with no
  party shown, whose `party_name` is missing.

- ordinaryvotes, absentvotes, provisionalvotes, prepollvotes,
  postalvotes:

  Votes by type. From 2010, ordinary votes include early votes cast in
  person for the voter's own division, and `prepollvotes` are the other
  early votes. Before 2010 `prepollvotes` are all of the early votes.

- total_votes:

  All of the candidate's votes.

- swing:

  Change in the party's share of the vote since the election before, in
  percentage points, as the AEC gives it. A party that did not stand
  last time counts as having had nought.

- formal:

  `FALSE` on the rows for informal votes.

- year:

  The election year.

## Informal votes

The AEC's file has a row in each division for informal votes: ballot
papers that were not filled in properly and so do not count. `formal` is
`FALSE` on those rows. Leave them out before working out a share of the
vote: `subset(get_fp(2025), formal)`.

## Examples

``` r
if (FALSE) { # interactive()
fp <- subset(get_fp(2022), formal)

# Labor's share of the national vote
100 * sum(fp$total_votes[fp$party == "ALP"]) / sum(fp$total_votes)
}
```
