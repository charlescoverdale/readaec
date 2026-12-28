# Get turnout by division

How many people voted for the House of Representatives in each division,
including those whose votes were informal.

## Usage

``` r
get_turnout(year, refresh = FALSE)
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
`enrolment` (people on the roll), `turnout` (people who voted),
`turnoutpercentage`, `turnoutswing` (change in turnout since the
election before, in percentage points) and `year`.

## Examples

``` r
if (FALSE) { # interactive()
turnout <- get_turnout(2022)
head(turnout[order(turnout$turnoutpercentage), ])
}
```
