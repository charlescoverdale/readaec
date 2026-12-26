# Get first preference votes by polling place

Get first preference votes by polling place

## Usage

``` r
get_fp_by_booth(year, state = NULL, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- state:

  One or more state abbreviations, such as `"VIC"`. `NULL`, the default,
  gives all of them, in one file per state.

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per candidate at each polling place, and one for
informal votes. `formal` is `FALSE` on the rows for informal votes. The
other columns are as in
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md),
with `pollingplaceid` and `pollingplace` added and `ordinaryvotes` the
only count. `pollingplaceid` matches
[`get_polling_places()`](https://charlescoverdale.github.io/readaec/reference/get_polling_places.md).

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
  get_fp_by_booth(2022, state = "TAS")
})
#> Downloading HouseStateFirstPrefsByPollingPlaceDownload-27966-TAS.csv from the
#> AEC.
#> Error : Could not download
#> HouseStateFirstPrefsByPollingPlaceDownload-27966-TAS.csv from the AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/27966/Website/Downloads/HouseStateFirstPrefsByPollingPlaceDownload-27966-TAS.csv>
options(op)
# }
```
