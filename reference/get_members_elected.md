# Get members elected to the House of Representatives

Get members elected to the House of Representatives

## Usage

``` r
get_members_elected(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per seat: `division_id`, `division`, `state`,
`candidateid`, `given_name`, `surname`, `party_name`, `party`, `partyab`
and `year`. `partyab` is the same as `party`: versions up to 0.2.1 had
only that name, and it is kept so that older code still works. These are
the members elected on polling day, not those who won later
by-elections.

## Examples

``` r
if (FALSE) { # interactive()
members <- get_members_elected(2022)
sort(table(members$party), decreasing = TRUE)
}
```
