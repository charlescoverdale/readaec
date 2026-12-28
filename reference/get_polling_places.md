# Get polling place locations

The address and coordinates of every polling place at an election.

## Usage

``` r
get_polling_places(year, division = NULL, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- division:

  One or more division names, such as `"Kooyong"`, in capitals or not.
  `NULL`, the default, gives every division.

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per polling place: `state`, `division_id`,
`division`, `pollingplaceid`, `pollingplacetypeid`, `pollingplace`, the
premises' name and address (`premisesnm`, `premisesaddress1` to
`premisesaddress3`, `premisessuburb`, `premisesstateab`,
`premisespostcode`), `latitude`, `longitude` and `year`. A place that
serves several divisions has a row for each.

## Details

The rows are not all places people could walk to. `pollingplacetypeid`
tells them apart: 1 is a polling place open on the day, 2 a team that
visits hospitals, 3 a team that visits remote communities, 4 another
mobile team, such as one for prisons, and 5 an early voting centre (from
2010). The AEC does not explain the codes. These meanings are from the
names of the places.

Most mobile teams have no coordinates. In 2004 nothing does.

## Examples

``` r
if (FALSE) { # interactive()
get_polling_places(2022, division = c("Kooyong", "Higgins"))
}
```
