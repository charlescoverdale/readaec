# Get the full distribution of preferences by division

The count that decides each seat, step by step: who was excluded at each
count and where their votes went.

## Usage

``` r
get_dop(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with four rows per candidate for each count in each division.
`calculationtype` says what `calculationvalue` is:

- Preference Count:

  votes held after the count

- Preference Percent:

  the same as a share of formal votes

- Transfer Count:

  votes gained at the count, or lost if negative

- Transfer Percent:

  the share of the excluded candidate's votes that went to this
  candidate

The other columns are `state`, `division_id`, `division`, `countnumber`,
`ballotposition`, `candidateid`, `surname`, `given_name`, `party`,
`party_name`, `elected`, `historicelected` and `year`. `party` has the
codes of
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md),
not the few this file has of its own, such as `"GVIC"` for the Greens in
Victoria.

## Details

At count 0 each candidate holds their first preferences. At each later
count the candidate with the fewest votes is excluded and their ballot
papers pass to the next preference marked. The last count has two
candidates left.

The last count gives the same votes as
[`get_tcp()`](https://charlescoverdale.github.io/readaec/reference/get_tcp.md),
except in Kooyong, McMillan and McPherson in 2004 and Wills in 2007,
where the AEC's files are out by up to 297 votes.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  dop <- get_dop(2025)

  # The last count in a single seat
  mel <- subset(dop, division == "Melbourne" & calculationtype == "Preference Count")
  subset(mel, countnumber == max(countnumber) & calculationvalue > 0)
})
#> Downloading HouseDopByDivisionDownload-31496.csv from the AEC.
#> Error : Could not download HouseDopByDivisionDownload-31496.csv from the AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/31496/Website/Downloads/HouseDopByDivisionDownload-31496.csv>
options(op)
# }
```
