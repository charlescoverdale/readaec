# Get two-candidate preferred votes by division

Votes for the last two candidates in every division, once the
preferences of all the others are passed on. The one with more votes
wins the seat.

## Usage

``` r
get_tcp(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with two rows per division and the columns of
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md),
except `formal`. `swing` is as the AEC gives it: where the last two
candidates came from different parties last time, a candidate's whole
share can appear as the swing.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  subset(get_tcp(2022), division == "Kooyong")
})
#> Downloading HouseTcpByCandidateByVoteTypeDownload-27966.csv from the AEC.
#> Error : Could not download HouseTcpByCandidateByVoteTypeDownload-27966.csv from
#> the AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/27966/Website/Downloads/HouseTcpByCandidateByVoteTypeDownload-27966.csv>
options(op)
# }
```
