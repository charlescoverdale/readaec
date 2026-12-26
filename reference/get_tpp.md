# Get two-party preferred votes by division

Votes for Labor and for the Coalition in every division once preferences
are passed on to one or the other, whoever the last two candidates were.

## Usage

``` r
get_tpp(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per division:

- division, division_id, state:

  The division.

- party:

  Code of the party that leads the two-party count. This is not always
  the party that won the seat: see
  [`get_members_elected()`](https://charlescoverdale.github.io/readaec/reference/get_members_elected.md).

- alp_votes, alp_pct:

  Labor's two-party votes and share.

- lnp_votes, lnp_pct:

  The Coalition's. Here `lnp` stands for the Liberal and National
  parties together, not only Queensland's Liberal National Party.

- total_votes:

  Formal votes.

- alp_swing:

  Swing to Labor in percentage points. Negative is a swing to the
  Coalition.

- year:

  The election year.

## Swing

The AEC gives one swing for each division. In some years it is the swing
to Labor and in others the swing to the Coalition, depending on which
was in government. `alp_swing` is the swing to Labor in every year. It
is measured from the result the AEC works out for the last election on
the present boundaries, so it differs from the change in `alp_pct` where
boundaries have moved. It is missing in the few divisions where the
AEC's file has no earlier result (Whitlam in 2019; Bendigo, Brisbane and
Nicholls in 2025).

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  tpp <- get_tpp(2022)
  # The national result
  100 * sum(tpp$alp_votes) / sum(tpp$total_votes)
})
#> Downloading HouseTppByDivisionDownload-27966.csv from the AEC.
#> Error : Could not download HouseTppByDivisionDownload-27966.csv from the AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/27966/Website/Downloads/HouseTppByDivisionDownload-27966.csv>
options(op)
# }
```
