# Get two-candidate preferred votes by polling place

Get two-candidate preferred votes by polling place

## Usage

``` r
get_tcp_by_booth(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with two rows for each polling place, one for each of the
division's last two candidates. The columns are as in
[`get_fp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_fp_by_booth.md),
except `formal`.

## Which votes are included

The AEC's polling place files hold ordinary votes only: those cast in
person for the voter's own division on the day or, from 2010, at an
early voting centre. Postal, absent, provisional and other declaration
votes are counted for the whole division and belong to no polling place,
so rows here do not add up to the result. In 2025 they held 80% of all
formal votes. Use
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md)
for division totals.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  get_tcp_by_booth(2022)
})
#> Downloading HouseTcpByCandidateByPollingPlaceDownload-27966.csv from the AEC.
#> Error : Could not download HouseTcpByCandidateByPollingPlaceDownload-27966.csv
#> from the AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/27966/Website/Downloads/HouseTcpByCandidateByPollingPlaceDownload-27966.csv>
options(op)
# }
```
