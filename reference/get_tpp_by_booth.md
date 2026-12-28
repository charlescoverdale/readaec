# Get two-party preferred votes by polling place

Votes for Labor and for the Coalition at every polling place once
preferences are passed on to one or the other.

## Usage

``` r
get_tpp_by_booth(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per polling place:

- state, division_id, division, pollingplaceid, pollingplace:

  Where the votes were cast.

- alp_votes, alp_pct, lnp_votes, lnp_pct, total_votes:

  Votes and shares for Labor and for the Coalition, as in
  [`get_tpp()`](https://charlescoverdale.github.io/readaec/reference/get_tpp.md).
  The shares are missing where nobody voted.

- alp_swing:

  Swing to Labor in percentage points since the last election. Missing
  where the AEC has no earlier result for the polling place, such as a
  new one. The file does not say which those are: it gives the whole
  share as the swing. That also happens where the side had no votes at
  all last time, so a few very small places are missing too.

- year:

  The election year.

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
if (FALSE) { # interactive()
booths <- get_tpp_by_booth(2022)
subset(booths, division == "Bean")
}
```
