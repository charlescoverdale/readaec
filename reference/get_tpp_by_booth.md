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

  Swing to Labor in percentage points since the last election, as the
  AEC measures it. See the section on swings.

- year:

  The election year.

## Swings at polling places

Four in five new polling places have a swing, though they have no
earlier result. The AEC works out a share for them to start from, and
the file does not say how or for which places. So use the swing of a new
place with care:
[`get_polling_places()`](https://charlescoverdale.github.io/readaec/reference/get_polling_places.md)
for the election before shows whether it was there.

For the rest of them the file gives the whole share as the swing, and
`alp_swing` is missing. So it is where a side had no votes at all last
time, at a few very small places.

It is missing for every early voting centre in 2010 ("PPVC" or "PREPOLL"
in the name), the first year with a result for each of them. The AEC
measured those from the early votes of the whole division in 2007 and,
in some divisions, from the wrong side's share: its file has a swing of
45 points against Labor in Mildura, where 2 or 3 is about right.

A single row can also have a mistake in the count. In the 2025 file the
centre at Wodonga, in Indi, has 1 vote for Labor out of 3,705.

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
