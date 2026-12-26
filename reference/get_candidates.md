# Get all candidates for an election

Get all candidates for an election

## Usage

``` r
get_candidates(year, chamber = "house", refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).
  With `chamber = "senate"`, 2014 gives the Western Australian Senate
  election.

- chamber:

  `"house"` or `"senate"`.

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per candidate: `state`, `party`, `party_name`,
`candidateid`, `surname`, `given_name`, `elected`, `historicelected`
(both `"Y"` or `"N"`, as in
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md))
and `year`, with `division_id` and `division` for the House. `party` has
the codes of
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md),
not the few this file has of its own, such as `"GVIC"` for the Greens in
Victoria.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  get_candidates(2022)
  get_candidates(2022, chamber = "senate")
})
#> Downloading HouseCandidatesDownload-27966.csv from the AEC.
#> Error : Could not download HouseCandidatesDownload-27966.csv from the AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/27966/Website/Downloads/HouseCandidatesDownload-27966.csv>
options(op)
# }
```
