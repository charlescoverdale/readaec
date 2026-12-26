# Get by-election candidates

Get by-election candidates

## Usage

``` r
get_by_election_candidates(division, year = NULL, refresh = FALSE)
```

## Arguments

- division:

  Division name, such as `"Dunkley"`.

- year:

  Year of the by-election. Only needed for a division that has had more
  than one (Mayo, in 2008 and 2018).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per candidate, with the columns of
[`get_candidates()`](https://charlescoverdale.github.io/readaec/reference/get_candidates.md)
and `date`, the polling day, in place of `year`.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  get_by_election_candidates("Dunkley")
})
#> Downloading HouseCandidatesDownload-29778.csv from the AEC.
#> Error : Could not download HouseCandidatesDownload-29778.csv from the AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/29778/Website/Downloads/HouseCandidatesDownload-29778.csv>
options(op)
# }
```
