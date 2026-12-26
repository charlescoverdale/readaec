# Get by-election two-candidate preferred votes by polling place

Get by-election two-candidate preferred votes by polling place

## Usage

``` r
get_by_election_tcp(division, year = NULL, refresh = FALSE)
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

A tibble with two rows for each polling place, one for each of the last
two candidates, with the columns of
[`get_tcp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_tcp_by_booth.md)
and `date`, the polling day, in place of `year`.

## Which votes are included

The AEC's polling place files hold ordinary votes only: those cast in
person for the voter's own division, on the day or at an early voting
centre. Postal and other declaration votes are left out, so rows here do
not add up to the result. In Dunkley in 2024 they hold 39,033 of the
winner's 48,019 votes on the two-candidate count. The final result is in
[`get_by_election_result()`](https://charlescoverdale.github.io/readaec/reference/get_by_election_result.md).

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  get_by_election_tcp("Mayo", year = 2018)
})
#> Downloading HouseTcpByCandidateByPollingPlaceDownload-22695.csv from the AEC.
#> Error : Could not download HouseTcpByCandidateByPollingPlaceDownload-22695.csv
#> from the AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/22695/Website/Downloads/HouseTcpByCandidateByPollingPlaceDownload-22695.csv>
options(op)
# }
```
