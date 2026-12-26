# Get enrolment by division

How many people were on the electoral roll in each division.

## Usage

``` r
get_enrolment(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per division: `division_id`, `division`, `state`,
`closeofrollsenrolment` (enrolled when the rolls closed), the additions
and deletions made after that (`notebookrolladditions`,
`notebookrolldeletions` and the four `reinstatements` columns),
`enrolment` (the final figure, which turnout is measured against) and
`year`.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  get_enrolment(2022)
})
#> Downloading GeneralEnrolmentByDivisionDownload-27966.csv from the AEC.
#> Error : Could not download GeneralEnrolmentByDivisionDownload-27966.csv from the
#> AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/27966/Website/Downloads/GeneralEnrolmentByDivisionDownload-27966.csv>
options(op)
# }
```
