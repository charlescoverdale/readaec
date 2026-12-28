# Get two-candidate preferred votes by division

Votes for the last two candidates in every division, once the
preferences of all the others are passed on. The one with more votes
wins the seat.

## Usage

``` r
get_tcp(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with two rows per division and the columns of
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md),
except `formal`. `swing` is as the AEC gives it: where the last two
candidates came from different parties last time, a candidate's whole
share can appear as the swing.

## Examples

``` r
if (FALSE) { # interactive()
subset(get_tcp(2022), division == "Kooyong")
}
```
