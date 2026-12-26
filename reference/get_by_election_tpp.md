# Get by-election two-party preferred votes by polling place

Votes for Labor and for the Coalition at every polling place once
preferences are passed on to one or the other. Where the last two
candidates were not Labor and the Coalition this is not the count that
decided the seat: use
[`get_by_election_tcp()`](https://charlescoverdale.github.io/readaec/reference/get_by_election_tcp.md).

## Usage

``` r
get_by_election_tpp(division, year = NULL, refresh = FALSE)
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

A tibble with one row per polling place, with the columns of
[`get_tpp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_tpp_by_booth.md)
and `date`, the polling day, in place of `year`. `alp_swing` is the
swing to Labor since the last general election.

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
  get_by_election_tpp("Dunkley")
})
#> Downloading HouseTppByPollingPlaceDownload-29778.csv from the AEC.
#> Error : Could not download HouseTppByPollingPlaceDownload-29778.csv from the
#> AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/29778/Website/Downloads/HouseTppByPollingPlaceDownload-29778.csv>
options(op)
# }
```
