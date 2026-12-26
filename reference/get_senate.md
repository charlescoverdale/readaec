# Get Senate first preference votes

First preference votes for every Senate candidate and party in every
state and territory.

## Usage

``` r
get_senate(year, refresh = FALSE)
```

## Source

The AEC's notice of 20 February 2014,
<https://www.aec.gov.au/media/media-releases/2014/02-20.htm>, for the
void result.

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).
  2014 gives the Western Australian Senate election.

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with the columns `state`, `group` (the letter above the party's
column on the ballot paper), `candidateid`, `ballotposition` (within the
group), `candidatedetails`, `party_name`, the votes by type as in
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md),
`total_votes` and `year`.

## How the rows add up

A Senate voter can mark a party above the line or candidates below it.
For each group that had a box above the line, the row with
`ballotposition` 0 holds the votes marked there. The rows that follow
hold the votes for each of the group's candidates below the line. The
two never overlap, so a group's vote is the sum of all its rows, and all
the rows of a state add to its formal vote. There are no rows for
informal votes.

Add up by `state` and `group`, not by `party_name`. The rows of one
group can have several names: where the Liberals and Nationals run
together, the votes above the line are under a joint name and those
below it under each party's own. Candidates outside any group are in
`"UG"`.

## Western Australia in 2013 and 2014

The Senate result for Western Australia at the 2013 election was
declared void in February 2014 and voters went back to the polls on 5
April. The AEC's 2013 files still hold the void result. Use
`year = 2014` for the election that replaced it, which has rows for
Western Australia only.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  sen <- get_senate(2022)
  nsw <- subset(sen, state == "NSW")
  votes <- sort(tapply(nsw$total_votes, nsw$group, sum), decreasing = TRUE)
  round(100 * head(votes) / sum(votes), 2)
})
#> Downloading SenateFirstPrefsByStateByVoteTypeDownload-27966.csv from the AEC.
#> Error : Could not download SenateFirstPrefsByStateByVoteTypeDownload-27966.csv
#> from the AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/27966/Website/Downloads/SenateFirstPrefsByStateByVoteTypeDownload-27966.csv>
options(op)
# }
```
