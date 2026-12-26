# Get referendum results by polling place

Votes for Yes and No at every polling place.

## Usage

``` r
get_referendum_by_booth(year = 2023, state = NULL, refresh = FALSE)
```

## Arguments

- year:

  Referendum year. See
  [`list_referendums()`](https://charlescoverdale.github.io/readaec/reference/list_referendums.md).

- state:

  One or more state abbreviations, such as `"VIC"`. `NULL`, the default,
  gives all of them, in one file per state.

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per polling place: `state`, `division_id`,
`division`, `pollingplaceid`, `pollingplace`, `questionno`, `yesvotes`,
`yespercentage`, `novotes`, `nopercentage`, `formalvotes`,
`formalpercentage`, `informalvotes`, `informalpercentage`, `total_votes`
and `year`.

## Which votes are included

The AEC's polling place files hold ordinary votes only: those cast in
person for the voter's own division, on the day or at an early voting
centre. Postal, absent, provisional and other declaration votes are left
out, so rows here do not add up to the result. For New South Wales they
hold 1,694,477 of the 2,058,764 votes for Yes. The final result is in
[`get_referendum_result()`](https://charlescoverdale.github.io/readaec/reference/get_referendum_result.md).

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  get_referendum_by_booth(2023, state = "TAS")
})
#> Downloading ReferendumPollingPlaceResultsByStateDownload-29581-TAS.csv from the
#> AEC.
#> Error : Could not download
#> ReferendumPollingPlaceResultsByStateDownload-29581-TAS.csv from the AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/29581/Website/Downloads/ReferendumPollingPlaceResultsByStateDownload-29581-TAS.csv>
options(op)
# }
```
