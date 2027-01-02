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
`turnoutpercentage`, `turnoutswing` (the AEC's own figure for the change
in turnout, in percentage points: see below) and `year`.

## Change in turnout

Do not use `turnoutswing` where boundaries have moved. The AEC measures
it from an estimate of turnout last time, and some of the estimates are
too low: those for New South Wales, Victoria, Western Australia and the
Northern Territory in 2025, and for Western Australia in 2016. Greenway
has a rise of 12.8 points in 2025, when its turnout went from 91.4 to
92.9 per cent. Across Australia `turnoutswing` averages 2.5 points that
year, and turnout rose by 0.9. Compare `turnoutpercentage` at the two
elections instead.

## Examples

``` r
if (FALSE) { # interactive()
turnout <- get_turnout(2022)
head(turnout[order(turnout$turnoutpercentage), ])
}
```
