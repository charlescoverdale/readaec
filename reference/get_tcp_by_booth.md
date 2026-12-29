# Get two-candidate preferred votes by polling place

Get two-candidate preferred votes by polling place

## Usage

``` r
get_tcp_by_booth(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with two rows for each polling place, one for each of the
division's last two candidates. The columns are as in
[`get_fp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_fp_by_booth.md),
except `formal`. `swing` is as the AEC gives it: at a place with no
earlier result, or where the last two candidates are from other parties
than last time, the whole share can appear as the swing. It is missing
at early voting centres in 2010, for the reason in
[`get_tpp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_tpp_by_booth.md).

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
booths <- get_tcp_by_booth(2022)
subset(booths, division == "Kooyong")
}
```
