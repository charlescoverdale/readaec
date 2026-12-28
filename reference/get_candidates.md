# Get everyone who stood at an election

Get everyone who stood at an election

## Usage

``` r
get_candidates(year, chamber = "house", refresh = FALSE)
```

## Source

The AEC's notice of 20 February 2014,
<https://www.aec.gov.au/media/media-releases/2014/02-20.htm>, for the
void result.

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).
  With `chamber = "senate"`, 2014 gives the Western Australian Senate
  election.

- chamber:

  `"house"` or `"senate"`.

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per candidate: `state`, `party`, `party_name`,
`candidateid`, `surname`, `given_name`, `elected`, `historicelected`
(both `"Y"` or `"N"`, as in
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md))
and `year`, with `division_id` and `division` for the House. `party` has
the codes of
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md),
not the few this file has of its own, such as `"GVIC"` for the Greens in
Victoria.

## Western Australia's senators in 2013

The Senate result for Western Australia at the 2013 election was
declared void in February 2014, and voters went back to the polls on 5
April. In the AEC's 2013 file `elected` still marks the winners of the
void election. Use `year = 2014` for the election that replaced it,
which has rows for Western Australia only.

## Examples

``` r
if (FALSE) { # interactive()
house <- get_candidates(2022)
subset(house, division == "Kooyong")

senate <- get_candidates(2022, chamber = "senate")
subset(senate, elected == "Y" & state == "ACT")
}
```
